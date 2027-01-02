--!strict
local U = require(script.Parent.UIComponents)
-- Màn hình Cây kỹ năng tỏa tròn (GĐ4.3, CX-023) theo chuẩn Tactical Comic-Tactile.
-- Bảng mạch nút tỏa từ CORE ra 3 nhánh (Combat / Survival / Scavenging), kéo-thả pan + thu phóng,
-- cột phải xem nút đang chọn, cộng điểm, dùng nhanh Sách XP và Respec mất tiền tại căn cứ.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)
local ProgressionConfig = require(ReplicatedStorage.Shared.Config.Progression)
local Progression = require(ReplicatedStorage.Shared.Systems.Progression)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Compact = require(script.Parent.SkillTreeCompact)
local ScreenDim = require(script.Parent.ScreenDim)
local Theme = require(script.Parent.Theme)
local TopbarGap = require(script.Parent.TopbarGap)

export type ProgressView = {
	xp: number,
	level: number,
	maxLevel: number,
	needXp: number,
	skillPoints: number,
	skills: { [string]: number },
	money: number,
	isBase: boolean,
	respecCost: number,
	books: { Progression.BookSummary },
}

export type Screen = {
	show: (view: ProgressView) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	onClose: (cb: () -> ()) -> (),
}

-- Bảng màu Tactical Comic-Tactile (UI-STYLE-RULE.md; không gắn UIStroke lên chữ).
local C = {
	chassis = Color3.fromRGB(44, 50, 61),
	edgeDark = Color3.fromRGB(21, 30, 41),
	edgeHi = Color3.fromRGB(89, 99, 112),
	wallet = Color3.fromRGB(28, 34, 44),
	body = Color3.fromRGB(242, 239, 231),
	tray = Color3.fromRGB(223, 220, 210),
	trayBorder = Color3.fromRGB(189, 184, 170),
	card = Color3.fromRGB(255, 255, 255),
	ink = Color3.fromRGB(22, 26, 34),
	textDark = Color3.fromRGB(22, 25, 32),
	textSub = Color3.fromRGB(92, 98, 112),
	textLight = Color3.fromRGB(245, 245, 240),
	textSubLight = Color3.fromRGB(164, 172, 185),
	canvas = Color3.fromRGB(33, 39, 49),
	lineDim = Color3.fromRGB(77, 87, 104),
	nodeLocked = Color3.fromRGB(54, 62, 75),
	nodeLockedBorder = Color3.fromRGB(85, 96, 112),
	yel = Color3.fromRGB(244, 185, 42),
	yelBase = Color3.fromRGB(201, 143, 20),
	grn = Color3.fromRGB(47, 138, 86),
	grnHi = Color3.fromRGB(78, 179, 120),
	red = Color3.fromRGB(201, 55, 55),
	redHi = Color3.fromRGB(228, 92, 92),
	blue = Color3.fromRGB(58, 123, 213),
	sel = Color3.fromRGB(240, 93, 35),
}

local BRANCH_COLOR: { [ProgressionConfig.BranchId]: Color3 } = {
	combat = C.redHi,
	survival = C.grnHi,
	scavenging = C.yel,
}

local BRANCH_BG: { [ProgressionConfig.BranchId]: Color3 } = {
	combat = Color3.fromRGB(255, 245, 245),
	survival = Color3.fromRGB(241, 251, 245),
	scavenging = Color3.fromRGB(255, 251, 240),
}

local BRANCH_KEY: { [ProgressionConfig.BranchId]: string } = {
	combat = "skills.branch.combat",
	survival = "skills.branch.survival",
	scavenging = "skills.branch.scavenging",
}

local CANVAS_HALF_X = 330
local CANVAS_HALF_Y = 235
local NODE_SIZE = 50
local CORE_SIZE = 62

local SkillTreeScreen = {}

local function addCorner(inst: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = inst
end

local function addBorder(inst: Instance, color: Color3, thickness: number): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = inst
	return stroke
end

local function makeLabel(parent: Instance, size: number, bold: boolean, color: Color3): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.FontFace = if bold then Theme.font else Theme.fontRegular
	lbl.TextSize = size
	lbl.TextColor3 = color
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextWrapped = true
	lbl.Text = ""
	lbl.Parent = parent
	return lbl
end

local function makeButton(parent: Instance, bg: Color3, textColor: Color3, textSize: number): TextButton
	local btn = Instance.new("TextButton")
	btn.AutoButtonColor = true
	btn.BackgroundColor3 = bg
	btn.BorderSizePixel = 0
	btn.FontFace = Theme.font
	btn.TextSize = textSize
	btn.TextColor3 = textColor
	btn.Text = ""
	addCorner(btn, 7)
	addBorder(btn, C.ink, 2)
	btn.Parent = parent
	return btn
end

function SkillTreeScreen.create(onAction: (action: string, arg: string?) -> ()): Screen
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "SkillTreeScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 35
	gui.Enabled = false

	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(20, 26, 36)
	backdrop.BackgroundTransparency = 0.35
	backdrop.BorderSizePixel = 0
	backdrop.Active = true
	backdrop.Parent = gui
	Theme.freeMouse(backdrop)
	ScreenDim.cover(backdrop)

	local window = Instance.new("Frame")
	window.Name = "Window"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromOffset(1080, 620)
	window.BackgroundTransparency = 1
	U.Chassis(window, 1080, 632).Position = UDim2.fromOffset(0, -12)
	window.Parent = backdrop

	local uiScale = Instance.new("UIScale")
	uiScale.Parent = window
	-- Điện thoại: bảng riêng 744 x 380 (SkillTreeCompact), chữ đúng cỡ thay vì thu nhỏ cả bảng máy tính.
	local phone = Instance.new("Frame")
	phone.Name = "Phone"
	phone.AnchorPoint = Vector2.new(0.5, 0.5)
	phone.Position = UDim2.fromScale(0.5, 0.5)
	phone.Size = UDim2.fromOffset(Compact.width, Compact.height)
	phone.BackgroundTransparency = 1
	phone.Visible = false
	phone.Parent = backdrop
	local phoneScale = Instance.new("UIScale")
	phoneScale.Parent = phone
	local phoneShell = Instance.new("Frame")
	phoneShell.Name = "Shell"
	phoneShell.BackgroundTransparency = 1
	phoneShell.Size = UDim2.fromScale(1, 1)
	phoneShell.Parent = phone
	local phoneCanvas = phoneShell:Clone()
	phoneCanvas.Name = "Canvas"
	phoneCanvas.Parent = phone
	local small = false
	local redraw: () -> () = function() end

	local function rescale()
		local area = backdrop.AbsoluteSize
		if area.X <= 0 or area.Y <= 0 then
			return
		end
		small = area.Y < 560 or area.X < 700
		window.Visible = not small
		phone.Visible = small
		-- Bản máy tính đặt ZIndex theo cả màn, bộ khung mẫu C của bản điện thoại đặt theo từng khung.
		gui.ZIndexBehavior = if small then Enum.ZIndexBehavior.Sibling else Enum.ZIndexBehavior.Global
		if small then
			phoneScale.Scale = math.min(area.X / (Compact.width + 8), area.Y / (Compact.height + 8))
			if #phoneShell:GetChildren() == 0 then
				U.Window(phoneShell, Compact.width, Compact.height, Compact.header)
			end
		else
			uiScale.Scale = math.clamp(math.min((area.X - 24) / 1080, (area.Y - 24) / 620), 0.52, 1.15)
		end
		redraw()
	end

	-- Header bar
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 52)
	header.BackgroundTransparency = 1
	header.Parent = window

	local titleLabel = makeLabel(header, 20, true, C.textLight)
	titleLabel.Position = UDim2.fromOffset(18, 12)
	titleLabel.Size = UDim2.fromOffset(170, 28)

	local subPill = Instance.new("Frame")
	subPill.Position = UDim2.fromOffset(186, 15)
	subPill.Size = UDim2.fromOffset(210, 22)
	subPill.BackgroundColor3 = Color3.fromRGB(255, 246, 220)
	subPill.BorderSizePixel = 0
	addCorner(subPill, 5)
	addBorder(subPill, C.yelBase, 1.5)
	subPill.Parent = header
	local subLabel = makeLabel(subPill, 11, true, Color3.fromRGB(124, 85, 0))
	subLabel.Size = UDim2.fromScale(1, 1)
	subLabel.TextXAlignment = Enum.TextXAlignment.Center

	local closeBtn = makeButton(header, C.red, C.textLight, 18)
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.Position = UDim2.new(1, -14, 0.5, 0)
	closeBtn.Size = UDim2.fromOffset(32, 32)
	closeBtn.Text = "×"

	local moneyPill = Instance.new("Frame")
	moneyPill.AnchorPoint = Vector2.new(1, 0.5)
	moneyPill.Position = UDim2.new(1, -56, 0.5, 0)
	moneyPill.Size = UDim2.fromOffset(92, 30)
	moneyPill.BackgroundColor3 = C.wallet
	moneyPill.BorderSizePixel = 0
	addCorner(moneyPill, 7)
	addBorder(moneyPill, C.edgeDark, 2)
	moneyPill.Parent = header
	local moneyLabel = makeLabel(moneyPill, 13, true, C.yel)
	U.Coin(moneyPill, 5, 6, 18)
	moneyLabel.Position = UDim2.fromOffset(26, 0)
	moneyLabel.Size = UDim2.new(1, -30, 1, 0)
	moneyLabel.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = 13
	cap.Parent = moneyLabel
	moneyLabel.TextXAlignment = Enum.TextXAlignment.Center

	local pointsPill = Instance.new("Frame")
	pointsPill.AnchorPoint = Vector2.new(1, 0.5)
	pointsPill.Position = UDim2.new(1, -156, 0.5, 0)
	pointsPill.Size = UDim2.fromOffset(106, 30)
	pointsPill.BackgroundColor3 = C.wallet
	pointsPill.BorderSizePixel = 0
	addCorner(pointsPill, 7)
	addBorder(pointsPill, C.edgeDark, 2)
	pointsPill.Parent = header
	local pointsLabel = makeLabel(pointsPill, 13, true, C.yel)
	pointsLabel.Size = UDim2.fromScale(1, 1)
	pointsLabel.TextXAlignment = Enum.TextXAlignment.Center

	local xpPill = Instance.new("Frame")
	xpPill.AnchorPoint = Vector2.new(1, 0.5)
	xpPill.Position = UDim2.new(1, -270, 0.5, 0)
	xpPill.Size = UDim2.fromOffset(224, 30)
	xpPill.BackgroundColor3 = C.wallet
	xpPill.BorderSizePixel = 0
	addCorner(xpPill, 7)
	addBorder(xpPill, C.edgeDark, 2)
	xpPill.Parent = header
	local xpHeaderLabel = makeLabel(xpPill, 12, true, Color3.fromRGB(111, 168, 255))
	xpHeaderLabel.Size = UDim2.fromScale(1, 1)
	xpHeaderLabel.TextXAlignment = Enum.TextXAlignment.Center

	-- Body frame
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Position = UDim2.fromOffset(10, 56)
	body.Size = UDim2.new(1, -20, 1, -66)
	body.BackgroundColor3 = C.body
	body.BorderSizePixel = 0
	addCorner(body, 8)
	addBorder(body, C.ink, 2)
	body.Parent = window

	-- Left: Radial Node-Graph Canvas
	local canvas = Instance.new("Frame")
	canvas.Name = "Canvas"
	canvas.Position = UDim2.fromOffset(10, 10)
	canvas.Size = UDim2.new(0.68, -14, 1, -20)
	canvas.BackgroundColor3 = C.canvas
	canvas.BorderSizePixel = 0
	canvas.ClipsDescendants = true
	canvas.Active = true
	addCorner(canvas, 8)
	addBorder(canvas, C.ink, 2)
	canvas.Parent = body

	local graphLayer = Instance.new("Frame")
	graphLayer.Name = "GraphLayer"
	graphLayer.AnchorPoint = Vector2.new(0.5, 0.5)
	graphLayer.Position = UDim2.fromScale(0.5, 0.48)
	graphLayer.Size = UDim2.fromOffset(720, 520)
	graphLayer.BackgroundTransparency = 1
	graphLayer.Parent = canvas

	local graphScale = Instance.new("UIScale")
	graphScale.Scale = 1
	graphScale.Parent = graphLayer

	-- Branch badges
	local function makeBranchBadge(bg: Color3, fg: Color3, anchor: Vector2, pos: UDim2): TextLabel
		local tag = Instance.new("Frame")
		tag.AnchorPoint = anchor
		tag.Position = pos
		tag.Size = UDim2.fromOffset(168, 24)
		tag.BackgroundColor3 = bg
		tag.BorderSizePixel = 0
		tag.ZIndex = 10
		addCorner(tag, 5)
		addBorder(tag, C.ink, 2)
		tag.Parent = canvas
		local lbl = makeLabel(tag, 11, true, fg)
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.TextXAlignment = Enum.TextXAlignment.Center
		lbl.ZIndex = 11
		return lbl
	end

	local branchBadges: { [ProgressionConfig.BranchId]: TextLabel } = {
		combat = makeBranchBadge(C.red, C.textLight, Vector2.new(0, 0), UDim2.fromOffset(10, 10)),
		survival = makeBranchBadge(C.grn, C.textLight, Vector2.new(1, 0), UDim2.new(1, -10, 0, 10)),
		scavenging = makeBranchBadge(C.yel, C.textDark, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -10)),
	}

	-- Canvas hint + zoom buttons
	local hintFrame = Instance.new("Frame")
	hintFrame.AnchorPoint = Vector2.new(0, 1)
	hintFrame.Position = UDim2.new(0, 10, 1, -10)
	hintFrame.Size = UDim2.fromOffset(230, 24)
	hintFrame.BackgroundColor3 = C.edgeDark
	hintFrame.BackgroundTransparency = 0.15
	hintFrame.BorderSizePixel = 0
	hintFrame.ZIndex = 10
	addCorner(hintFrame, 5)
	addBorder(hintFrame, C.edgeHi, 1)
	hintFrame.Parent = canvas
	local hintLabel = makeLabel(hintFrame, 10, false, C.textSubLight)
	hintLabel.Size = UDim2.fromScale(1, 1)
	hintLabel.TextXAlignment = Enum.TextXAlignment.Center
	hintLabel.ZIndex = 11

	local zoomResetBtn = makeButton(canvas, C.chassis, C.textLight, 11)
	zoomResetBtn.AnchorPoint = Vector2.new(1, 1)
	zoomResetBtn.Position = UDim2.new(1, -10, 1, -10)
	zoomResetBtn.Size = UDim2.fromOffset(56, 28)
	zoomResetBtn.ZIndex = 10

	local zoomInBtn = makeButton(canvas, C.chassis, C.textLight, 15)
	zoomInBtn.AnchorPoint = Vector2.new(1, 1)
	zoomInBtn.Position = UDim2.new(1, -72, 1, -10)
	zoomInBtn.Size = UDim2.fromOffset(28, 28)
	zoomInBtn.Text = "+"
	zoomInBtn.ZIndex = 10

	local zoomOutBtn = makeButton(canvas, C.chassis, C.textLight, 15)
	zoomOutBtn.AnchorPoint = Vector2.new(1, 1)
	zoomOutBtn.Position = UDim2.new(1, -106, 1, -10)
	zoomOutBtn.Size = UDim2.fromOffset(28, 28)
	zoomOutBtn.Text = "−"
	zoomOutBtn.ZIndex = 10

	-- Pan & zoom state
	local panX, panY = 0, 0
	local zoom = 1
	local dragging = false
	local dragStart = Vector2.zero
	local panStart = Vector2.zero

	local function applyTransform()
		panX = math.clamp(panX, -220, 220)
		panY = math.clamp(panY, -160, 160)
		zoom = math.clamp(zoom, 0.7, 1.45)
		graphLayer.Position = UDim2.new(0.5, panX, 0.48, panY)
		graphScale.Scale = zoom
	end

	canvas.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			panStart = Vector2.new(panX, panY)
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if not gui.Enabled then
			return
		end
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			local dx = input.Position.X - dragStart.X
			local dy = input.Position.Y - dragStart.Y
			panX = panStart.X + dx
			panY = panStart.Y + dy
			applyTransform()
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			zoom += input.Position.Z * 0.1
			applyTransform()
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = false
		end
	end)

	zoomInBtn.Activated:Connect(function()
		zoom += 0.15
		applyTransform()
	end)
	zoomOutBtn.Activated:Connect(function()
		zoom -= 0.15
		applyTransform()
	end)
	zoomResetBtn.Activated:Connect(function()
		panX, panY, zoom = 0, 0, 1
		applyTransform()
	end)

	-- Center CORE node
	local coreFrame = Instance.new("Frame")
	coreFrame.Name = "CoreNode"
	coreFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	coreFrame.Position = UDim2.fromScale(0.5, 0.5)
	coreFrame.Size = UDim2.fromOffset(CORE_SIZE, CORE_SIZE)
	coreFrame.BackgroundColor3 = C.chassis
	coreFrame.BorderSizePixel = 0
	coreFrame.ZIndex = 4
	addCorner(coreFrame, CORE_SIZE)
	addBorder(coreFrame, C.yel, 3)
	coreFrame.Parent = graphLayer
	local coreLabel = makeLabel(coreFrame, 12, true, C.yel)
	coreLabel.Size = UDim2.fromScale(1, 1)
	coreLabel.TextXAlignment = Enum.TextXAlignment.Center
	coreLabel.ZIndex = 5

	-- Node coordinates in graphLayer pixel space (center = 360, 260)
	local function pixelPos(nx: number, ny: number): Vector2
		return Vector2.new(360 + nx * CANVAS_HALF_X, 260 + ny * CANVAS_HALF_Y)
	end

	type NodeWidget = {
		def: ProgressionConfig.NodeDef,
		btn: TextButton,
		stroke: UIStroke,
		sym: TextLabel,
		rankBadge: Frame,
		rankLabel: TextLabel,
		line: Frame,
	}

	local nodeWidgets: { [string]: NodeWidget } = {}
	local selectedNodeId = "combat_1"
	local currentView: ProgressView? = nil

	local function createConnector(p1: Vector2, p2: Vector2): Frame
		local diff = p2 - p1
		local len = diff.Magnitude
		local mid = (p1 + p2) * 0.5
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromOffset(mid.X, mid.Y)
		line.Size = UDim2.fromOffset(len, 4)
		line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
		line.BackgroundColor3 = C.lineDim
		line.BorderSizePixel = 0
		line.ZIndex = 2
		line.Parent = graphLayer
		return line
	end

	local render: () -> ()

	for _, node in ProgressionConfig.nodes do
		local p2 = pixelPos(node.x, node.y)
		local p1 = Vector2.new(360, 260)
		if node.requires then
			local parentDef = ProgressionConfig.nodeById[node.requires]
			if parentDef then
				p1 = pixelPos(parentDef.x, parentDef.y)
			end
		end
		local line = createConnector(p1, p2)

		local btn = Instance.new("TextButton")
		btn.Name = `Node_{node.id}`
		btn.AnchorPoint = Vector2.new(0.5, 0.5)
		btn.Position = UDim2.fromOffset(p2.X, p2.Y)
		btn.Size = UDim2.fromOffset(NODE_SIZE, NODE_SIZE)
		btn.BackgroundColor3 = C.card
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 4
		addCorner(btn, 9)
		local stroke = addBorder(btn, C.ink, 2.5)
		btn.Parent = graphLayer

		local sym = makeLabel(btn, 18, true, C.textDark)
		sym.Size = UDim2.fromScale(1, 1)
		sym.TextXAlignment = Enum.TextXAlignment.Center
		if node.symbol == "$" then
			sym.Text = ""
			local coin = U.Coin(btn, math.floor(NODE_SIZE / 2) - 11, math.floor(NODE_SIZE / 2) - 12, 22)
			coin.ZIndex = 5
			for _, part in coin:GetDescendants() do
				if part:IsA("GuiObject") then
					part.ZIndex = if part.Name == "CurrencyMark" then 7 else 6
				end
			end
		else
			sym.Text = node.symbol
		end
		sym.ZIndex = 5

		local rankBadge = Instance.new("Frame")
		rankBadge.AnchorPoint = Vector2.new(0.5, 0.5)
		rankBadge.Position = UDim2.new(0.5, 0, 1, 2)
		rankBadge.Size = UDim2.fromOffset(38, 16)
		rankBadge.BackgroundColor3 = C.chassis
		rankBadge.BorderSizePixel = 0
		rankBadge.ZIndex = 6
		addCorner(rankBadge, 4)
		addBorder(rankBadge, C.ink, 1.5)
		rankBadge.Parent = btn

		local rankLabel = makeLabel(rankBadge, 10, true, C.textLight)
		rankLabel.Size = UDim2.fromScale(1, 1)
		rankLabel.TextXAlignment = Enum.TextXAlignment.Center
		rankLabel.ZIndex = 7

		btn.Activated:Connect(function()
			selectedNodeId = node.id
			render()
		end)

		nodeWidgets[node.id] = {
			def = node,
			btn = btn,
			stroke = stroke,
			sym = sym,
			rankBadge = rankBadge,
			rankLabel = rankLabel,
			line = line,
		}
	end

	-- Right: Inspector card
	local inspector = Instance.new("Frame")
	inspector.Name = "Inspector"
	inspector.AnchorPoint = Vector2.new(1, 0)
	inspector.Position = UDim2.new(1, -10, 0, 10)
	inspector.Size = UDim2.new(0.32, -10, 1, -20)
	inspector.BackgroundColor3 = C.card
	inspector.BorderSizePixel = 0
	addCorner(inspector, 8)
	addBorder(inspector, C.ink, 2)
	inspector.Parent = body

	local inspPad = Instance.new("UIPadding")
	inspPad.PaddingTop = UDim.new(0, 12)
	inspPad.PaddingBottom = UDim.new(0, 12)
	inspPad.PaddingLeft = UDim.new(0, 12)
	inspPad.PaddingRight = UDim.new(0, 12)
	inspPad.Parent = inspector

	local tierLabel = makeLabel(inspector, 11, true, C.red)
	tierLabel.Size = UDim2.new(0.7, 0, 0, 18)

	local rankRightLabel = makeLabel(inspector, 12, true, C.textDark)
	rankRightLabel.AnchorPoint = Vector2.new(1, 0)
	rankRightLabel.Position = UDim2.fromScale(1, 0)
	rankRightLabel.Size = UDim2.new(0.3, 0, 0, 18)
	rankRightLabel.TextXAlignment = Enum.TextXAlignment.Right

	local nodeTitleLabel = makeLabel(inspector, 18, true, C.textDark)
	nodeTitleLabel.Position = UDim2.fromOffset(0, 22)
	nodeTitleLabel.Size = UDim2.new(1, 0, 0, 26)

	local descTray = Instance.new("Frame")
	descTray.Position = UDim2.fromOffset(0, 54)
	descTray.Size = UDim2.new(1, 0, 0, 74)
	descTray.BackgroundColor3 = C.tray
	descTray.BorderSizePixel = 0
	addCorner(descTray, 7)
	addBorder(descTray, C.trayBorder, 1.5)
	descTray.Parent = inspector
	local descLabel = makeLabel(descTray, 12, false, C.textDark)
	descLabel.Position = UDim2.fromOffset(8, 6)
	descLabel.Size = UDim2.new(1, -16, 1, -12)

	local prereqLabel = makeLabel(inspector, 12, true, C.grn)
	prereqLabel.Position = UDim2.fromOffset(0, 134)
	prereqLabel.Size = UDim2.new(1, 0, 0, 20)

	local allocateBtn = makeButton(inspector, C.yel, C.textDark, 14)
	allocateBtn.Position = UDim2.fromOffset(0, 160)
	allocateBtn.Size = UDim2.new(1, 0, 0, 42)
	allocateBtn.Activated:Connect(function()
		onAction("allocate", selectedNodeId)
	end)

	-- XP Books tray
	local booksTray = Instance.new("Frame")
	booksTray.Position = UDim2.fromOffset(0, 214)
	booksTray.Size = UDim2.new(1, 0, 0, 178)
	booksTray.BackgroundColor3 = C.tray
	booksTray.BorderSizePixel = 0
	addCorner(booksTray, 7)
	addBorder(booksTray, C.trayBorder, 1.5)
	booksTray.Parent = inspector

	local booksHeader = makeLabel(booksTray, 11, true, C.textDark)
	booksHeader.Position = UDim2.fromOffset(8, 8)
	booksHeader.Size = UDim2.new(1, -16, 0, 16)

	local xpTrack = Instance.new("Frame")
	xpTrack.Position = UDim2.fromOffset(8, 28)
	xpTrack.Size = UDim2.new(1, -16, 0, 10)
	xpTrack.BackgroundColor3 = C.wallet
	xpTrack.BorderSizePixel = 0
	addCorner(xpTrack, 5)
	addBorder(xpTrack, C.ink, 1.5)
	xpTrack.Parent = booksTray

	local xpFill = Instance.new("Frame")
	xpFill.Size = UDim2.fromScale(0, 1)
	xpFill.BackgroundColor3 = C.blue
	xpFill.BorderSizePixel = 0
	addCorner(xpFill, 4)
	xpFill.Parent = xpTrack

	local booksList = Instance.new("Frame")
	booksList.Position = UDim2.fromOffset(8, 46)
	booksList.Size = UDim2.new(1, -16, 1, -54)
	booksList.BackgroundTransparency = 1
	booksList.Parent = booksTray

	local booksLayout = Instance.new("UIListLayout")
	booksLayout.SortOrder = Enum.SortOrder.LayoutOrder
	booksLayout.Padding = UDim.new(0, 6)
	booksLayout.Parent = booksList

	-- Respec footer
	local respecMetaLabel = makeLabel(inspector, 11, false, C.textSub)
	respecMetaLabel.AnchorPoint = Vector2.new(0, 1)
	respecMetaLabel.Position = UDim2.new(0, 0, 1, -46)
	respecMetaLabel.Size = UDim2.new(1, 0, 0, 18)

	local respecBtn = makeButton(inspector, C.red, C.textLight, 13)
	respecBtn.AnchorPoint = Vector2.new(0, 1)
	respecBtn.Position = UDim2.fromScale(0, 1)
	respecBtn.Size = UDim2.new(1, 0, 0, 40)
	respecBtn.Activated:Connect(function()
		onAction("respec", nil)
	end)

	local closeCallbacks: { () -> () } = {}
	local function requestClose()
		for _, cb in closeCallbacks do
			cb()
		end
	end
	closeBtn.Activated:Connect(requestClose)

	local camera: Compact.Camera = { x = 0, y = 0, zoom = 1 } -- chỗ đang kéo và thu phóng trên điện thoại
	local booksScroll = { y = 0 }

	local function progressOf(view: ProgressView)
		return { xp = view.xp, level = view.level, skillPoints = view.skillPoints, skills = view.skills }
	end

	-- Màu của một nút theo trạng thái: đã có điểm, mở được, còn khóa, đang chọn. Dùng cho cả hai bản.
	local function nodeLook(progress: any, def: ProgressionConfig.NodeDef): Compact.Look
		local parentMet = def.requires == nil or Progression.rankOf(progress, def.requires) >= 1
		local branchColor = BRANCH_COLOR[def.branch]
		local look: Compact.Look = if Progression.rankOf(progress, def.id) > 0
			then {
				fill = BRANCH_BG[def.branch],
				symbol = branchColor,
				badge = branchColor,
				badgeText = if def.branch == "scavenging" then C.textDark else C.textLight,
				line = branchColor,
				border = branchColor,
				weight = 2.5,
			}
			elseif parentMet then {
				fill = C.card,
				symbol = C.textSub,
				badge = C.chassis,
				badgeText = C.textLight,
				line = C.lineDim,
				border = C.ink,
				weight = 2,
			}
			else {
				fill = C.nodeLocked,
				symbol = C.textSubLight,
				badge = C.chassis,
				badgeText = C.textSubLight,
				line = C.lineDim,
				border = C.nodeLockedBorder,
				weight = 2,
			}
		if def.id == selectedNodeId then
			look.border = C.sel
			look.weight = 3.5
		end
		return look
	end

	-- Dòng nói nút đang chọn cộng được hay chưa, và vì sao.
	local function nodeStatus(progress: any, def: ProgressionConfig.NodeDef): (boolean, string, Color3)
		local canAlloc, allocErr = Progression.canAllocate(progress, def.id)
		if Progression.rankOf(progress, def.id) >= def.maxRank then
			return canAlloc, Text.get("skills.prereq.maxed"), C.textSub
		elseif def.requires and Progression.rankOf(progress, def.requires) < 1 then
			local reqDef = ProgressionConfig.nodeById[def.requires]
			local name = if reqDef then Text.get(reqDef.nameKey) else def.requires
			return canAlloc, Text.get("skills.prereq.locked", { name = name }), C.red
		elseif canAlloc then
			return true, Text.get("skills.prereq.ready"), C.grn
		end
		return false, if allocErr then Text.get(allocErr) else "", C.red
	end

	local function renderPhone(view: ProgressView)
		local progress = progressOf(view)
		local node = ProgressionConfig.nodeById[selectedNodeId] or ProgressionConfig.nodes[1]
		local canAlloc, status, statusColor = nodeStatus(progress, node)
		phoneCanvas:ClearAllChildren()
		Compact.render(phoneCanvas, {
			level = view.level,
			maxLevel = view.maxLevel,
			xp = view.xp,
			needXp = view.needXp,
			points = view.skillPoints,
			money = view.money,
			isBase = view.isBase,
			respecCost = view.respecCost,
			books = view.books,
			node = node,
			rank = function(id: string): number
				return Progression.rankOf(progress, id)
			end,
			look = function(def: ProgressionConfig.NodeDef): Compact.Look
				return nodeLook(progress, def)
			end,
			branchColor = function(branch: ProgressionConfig.BranchId): Color3
				return if branch == "scavenging" then C.yel elseif branch == "combat" then C.red else C.grn
			end,
			branchTint = function(branch: ProgressionConfig.BranchId): Color3
				return BRANCH_BG[branch]
			end,
			status = status,
			statusColor = statusColor,
			canAllocate = canAlloc,
			canRespec = view.isBase and Progression.spentPoints(progress) > 0 and view.money >= view.respecCost,
			camera = camera,
			booksScroll = booksScroll,
		}, {
			select = function(id: string)
				selectedNodeId = id
				render()
			end,
			send = onAction,
			close = requestClose,
		}, TopbarGap.left(backdrop, Compact.width, phoneScale.Scale))
	end

	render = function()
		local view = currentView
		if view == nil or not gui.Enabled then
			return
		end
		if small then
			renderPhone(view)
			return
		end
		local progress = progressOf(view)

		titleLabel.Text = Text.get("skills.title")
		subLabel.Text = Text.get("skills.header.subtitle", {
			key = KeyHint.inputFor("skills") or "K",
		})
		if view.level >= view.maxLevel then
			xpHeaderLabel.Text = Text.get("skills.header.level_max", {
				level = Text.number(view.level),
				max = Text.number(view.maxLevel),
			})
			xpFill.Size = UDim2.fromScale(1, 1)
		else
			xpHeaderLabel.Text = Text.get("skills.header.level_xp", {
				level = Text.number(view.level),
				max = Text.number(view.maxLevel),
				xp = Text.number(view.xp),
				need = Text.number(view.needXp),
			})
			local ratio = math.clamp(if view.needXp > 0 then view.xp / view.needXp else 0, 0, 1)
			xpFill.Size = UDim2.fromScale(ratio, 1)
		end
		pointsLabel.Text = Text.get("skills.header.points", { count = Text.number(view.skillPoints) })
		moneyLabel.Text = Text.number(view.money)
		coreLabel.Text = Text.get("skills.canvas.core")
		hintLabel.Text = Text.get("skills.canvas.hint")
		zoomResetBtn.Text = Text.get("skills.canvas.reset")

		for _, name in ProgressionConfig.branches do
			-- Ghi rõ kiểu: biến vòng lặp bị bộ kiểm kiểu nới từ tên nhánh thành string.
			local branch: ProgressionConfig.BranchId = name :: ProgressionConfig.BranchId
			branchBadges[branch].Text = Text.get("skills.branch.tag", {
				name = Text.get(BRANCH_KEY[branch]),
				spent = Text.number(Progression.branchSpent(progress, branch)),
				max = Text.number(Progression.branchMax(branch)),
			})
		end

		for id, w in nodeWidgets do
			local rank = Progression.rankOf(progress, id)
			w.rankLabel.Text = Text.get("skills.node.rank", {
				rank = Text.number(rank),
				max = Text.number(w.def.maxRank),
			})

			local look = nodeLook(progress, w.def)
			w.btn.BackgroundColor3 = look.fill
			w.sym.TextColor3 = look.symbol
			w.rankBadge.BackgroundColor3 = look.badge
			w.rankLabel.TextColor3 = look.badgeText
			w.line.BackgroundColor3 = look.line
			w.stroke.Color = look.border
			w.stroke.Thickness = look.weight
		end

		-- Inspector for selected node
		local sel = ProgressionConfig.nodeById[selectedNodeId] or ProgressionConfig.nodes[1]
		local selRank = Progression.rankOf(progress, sel.id)
		tierLabel.Text = Text.get("skills.node.tier_badge", {
			branch = Text.get(BRANCH_KEY[sel.branch]),
			tier = Text.number(sel.tier),
		})
		tierLabel.TextColor3 = BRANCH_COLOR[sel.branch]
		rankRightLabel.Text = Text.get("skills.node.rank", {
			rank = Text.number(selRank),
			max = Text.number(sel.maxRank),
		})
		nodeTitleLabel.Text = Text.get(sel.nameKey)
		descLabel.Text = Text.get(sel.descKey)

		local canAlloc, status, statusColor = nodeStatus(progress, sel)
		prereqLabel.Text = status
		prereqLabel.TextColor3 = statusColor

		allocateBtn.Text = Text.get("skills.allocate")
		allocateBtn.BackgroundTransparency = if canAlloc then 0 else 0.55

		-- Books quick-use list
		booksHeader.Text = Text.get("skills.books.title")
		for _, child in booksList:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		if #view.books == 0 then
			local emptyLbl = makeLabel(booksList, 11, false, C.textSub)
			emptyLbl.Size = UDim2.new(1, 0, 0, 24)
			emptyLbl.Text = Text.get("skills.books.empty")
		else
			for idx, book in view.books do
				local row = Instance.new("Frame")
				row.LayoutOrder = idx
				row.Size = UDim2.new(1, 0, 0, 30)
				row.BackgroundTransparency = 1
				row.Parent = booksList

				local nameLbl = makeLabel(row, 11, true, C.textDark)
				nameLbl.Size = UDim2.new(1, -66, 1, 0)
				nameLbl.Text = Text.get("skills.books.entry", {
					name = Text.get(`item.{book.id}.name`),
					xp = Text.number(book.xp),
					count = Text.number(book.count),
				})

				local useBtn = makeButton(row, C.grn, C.textLight, 11)
				useBtn.AnchorPoint = Vector2.new(1, 0.5)
				useBtn.Position = UDim2.fromScale(1, 0.5)
				useBtn.Size = UDim2.fromOffset(58, 26)
				useBtn.Text = Text.get("skills.books.use")
				useBtn.BackgroundTransparency = if view.isBase then 0 else 0.55
				useBtn.Activated:Connect(function()
					onAction("use_book", book.id)
				end)
			end
		end

		local spent = Progression.spentPoints(progress)
		respecMetaLabel.Text = Text.get("skills.respec.meta", {
			spent = Text.number(spent),
			rate = Text.number(ProgressionConfig.respecCostPerPoint),
		})
		respecBtn.Text = Text.get("skills.respec", { cost = Text.number(view.respecCost) })
		local canRespec = view.isBase and spent > 0 and view.money >= view.respecCost
		respecBtn.BackgroundTransparency = if canRespec then 0 else 0.55
	end

	gui.Parent = playerGui
	redraw = render
	rescale()
	backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(rescale)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(rescale)

	return {
		show = function(view: ProgressView)
			currentView = view
			gui.Enabled = true
			render()
		end,
		hide = function()
			gui.Enabled = false
		end,
		isOpen = function(): boolean
			return gui.Enabled
		end,
		onClose = function(cb: () -> ())
			table.insert(closeCallbacks, cb)
		end,
	}
end

return SkillTreeScreen
