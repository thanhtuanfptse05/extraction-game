--!strict
local U = require(script.Parent.UIComponents)
local TopbarGap = require(script.Parent.TopbarGap)
-- Mảnh dựng UI dùng chung cho hệ thống nhiệm vụ GĐ4.2 theo chuẩn Tactical Comic-Tactile (UI-STYLE-RULE.md).
-- Không gắn UIStroke lên chữ; nút bấm 2D có đúng 1 viền mực #161A22 và 3 lớp màu highlight/face/base.

local Tokens = require(script.Parent.Kit.Tokens)

local Widgets = {}
local BUTTON_TEXT_SIZE = 16

Widgets.Color = {
	chassis = Color3.fromHex("2C323D"),
	edgeDark = Color3.fromHex("151E29"),
	edgeHi = Color3.fromHex("596370"),
	badge = Color3.fromHex("343C4B"),
	wallet = Color3.fromHex("1C222C"),

	body = Color3.fromHex("F2EFE7"),
	tray = Color3.fromHex("DFDCD2"),
	trayBorder = Color3.fromHex("BDB8AA"),
	empty = Color3.fromHex("CCC8BC"),
	emptyBorder = Color3.fromHex("B0ABA0"),

	card = Color3.fromHex("FFFFFF"),
	ink = Color3.fromHex("161A22"),
	cardLip = Color3.fromHex("C5C2B7"),
	textDark = Color3.fromHex("161920"),
	textSub = Color3.fromHex("5C6270"),
	textLight = Color3.fromHex("F5F5F0"),
	textSubLight = Color3.fromHex("A4ACB9"),

	selected = Color3.fromHex("F05D23"),
	readyBg = Color3.fromHex("E4F5EB"),
	readyText = Color3.fromHex("1E603A"),
	activeBg = Color3.fromHex("FFF6DC"),
	activeText = Color3.fromHex("7C5500"),
	dailyBg = Color3.fromHex("E5EFFD"),
	dailyText = Color3.fromHex("1E5096"),
	weeklyBg = Color3.fromHex("EFE7FB"),
	weeklyText = Color3.fromHex("542B91"),
	warnBg = Color3.fromHex("FFF3EC"),
	warnBorder = Color3.fromHex("E79F82"),
	warnText = Color3.fromHex("7D2A0B"),
}

export type ButtonTone = "yellow" | "green" | "red" | "neutral" | "dark" | "disabled"

local TONES: { [ButtonTone]: { hi: Color3, face: Color3, base: Color3, text: Color3 } } = {
	yellow = {
		hi = Color3.fromHex("FFD466"),
		face = Color3.fromHex("F4B92A"),
		base = Color3.fromHex("C98F14"),
		text = Color3.fromHex("161920"),
	},
	green = {
		hi = Color3.fromHex("4EB378"),
		face = Color3.fromHex("2F8A56"),
		base = Color3.fromHex("1E603A"),
		text = Color3.fromHex("F5F5F0"),
	},
	red = {
		hi = Color3.fromHex("E45C5C"),
		face = Color3.fromHex("C93737"),
		base = Color3.fromHex("8E2020"),
		text = Color3.fromHex("F5F5F0"),
	},
	neutral = {
		hi = Color3.fromHex("FFFFFF"),
		face = Color3.fromHex("FAF9F6"),
		base = Color3.fromHex("C9C7BE"),
		text = Color3.fromHex("161920"),
	},
	dark = {
		hi = Color3.fromHex("505B70"),
		face = Color3.fromHex("343C4B"),
		base = Color3.fromHex("181C24"),
		text = Color3.fromHex("F5F5F0"),
	},
	disabled = {
		hi = Color3.fromHex("E6E3DA"),
		face = Color3.fromHex("D7D3C8"),
		base = Color3.fromHex("B0ABA0"),
		text = Color3.fromHex("676A72"),
	},
}

function Widgets.corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

function Widgets.stroke(parent: Instance, color: Color3, thickness: number)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = color
	s.Thickness = thickness
	s.Parent = parent
end

function Widgets.pad(parent: Instance, top: number, bottom: number, left: number, right: number)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top)
	p.PaddingBottom = UDim.new(0, bottom)
	p.PaddingLeft = UDim.new(0, left)
	p.PaddingRight = UDim.new(0, right)
	p.Parent = parent
end

function Widgets.label(parent: Instance, text: string, size: number, color: Color3, bold: boolean?): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.AutoLocalize = false
	lbl.BorderSizePixel = 0
	lbl.FontFace = Font.new(Tokens.font.family, if bold then Enum.FontWeight.ExtraBold else Enum.FontWeight.SemiBold)
	lbl.TextColor3 = color
	lbl.TextSize = size
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextYAlignment = Enum.TextYAlignment.Center
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Text = text
	lbl.Parent = parent
	return lbl
end

function Widgets.button(parent: Instance, text: string, tone: ButtonTone, height: number, onClick: () -> ()): TextButton
	local palette = TONES[tone]
	local btn = Instance.new("TextButton")
	btn.AutoLocalize = false
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.BorderSizePixel = 0
	btn.BackgroundColor3 = palette.base
	-- Không để nhãn co theo nút trong khi nút đo theo nhãn.
	local width = game:GetService("TextService")
		:GetTextSize(text, BUTTON_TEXT_SIZE, Enum.Font.BuilderSansExtraBold, Vector2.new(4096, height)).X
	btn.Size = UDim2.fromOffset(math.max(32, math.ceil(width) + 18), height)
	Widgets.corner(btn, 7)
	Widgets.stroke(btn, Widgets.Color.ink, 2)

	local hi = Instance.new("Frame")
	hi.Name = "TopHighlight"
	hi.BorderSizePixel = 0
	hi.BackgroundColor3 = palette.hi
	hi.Size = UDim2.new(1, 0, 1, -3)
	hi.Parent = btn
	Widgets.corner(hi, 5)

	local face = Instance.new("Frame")
	face.Name = "MainFace"
	face.BorderSizePixel = 0
	face.BackgroundColor3 = palette.face
	face.Position = UDim2.fromOffset(1, 2)
	face.Size = UDim2.new(1, -2, 1, -5)
	face.Parent = btn
	Widgets.corner(face, 5)
	local lbl = Widgets.label(btn, text, if text == "×" then 21 else BUTTON_TEXT_SIZE, palette.text, true)
	lbl.Name = "Title"
	lbl.ZIndex = hi.ZIndex + 1
	lbl.TextXAlignment = Enum.TextXAlignment.Center
	lbl.Size = UDim2.new(1, -8, 1, 0)
	lbl.Position = UDim2.fromOffset(4, 0)

	if tone ~= "disabled" then
		btn.Activated:Connect(onClick)
	end
	btn.Parent = parent
	return btn
end

-- Leave space inside the viewport for the outer stroke and the bottom scrollbar.
function Widgets.tabs(parent: Frame): ScrollingFrame
	local tabs = Instance.new("ScrollingFrame")
	tabs.Name = "QuestTabs"
	tabs.BackgroundTransparency = 1
	tabs.BorderSizePixel = 0
	tabs.Size = UDim2.new(1, 0, 0, 42)
	tabs.CanvasSize = UDim2.fromOffset(0, 0)
	tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
	tabs.ScrollingDirection = Enum.ScrollingDirection.X
	tabs.ScrollBarThickness = 3
	Widgets.pad(tabs, 3, 6, 4, 4)
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0, 8)
	list.Parent = tabs
	tabs.Parent = parent
	return tabs
end

function Widgets.wrap(label: TextLabel)
	label.TextWrapped = true
	label.TextTruncate = Enum.TextTruncate.None
	label.AutomaticSize = Enum.AutomaticSize.Y
end

function Widgets.pill(parent: Instance, text: string, bg: Color3, textColor: Color3, border: Color3): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = bg
	f.Size = UDim2.fromOffset(0, 20)
	f.AutomaticSize = Enum.AutomaticSize.X
	Widgets.corner(f, 4)
	Widgets.stroke(f, border, 1.5)
	Widgets.pad(f, 0, 0, 6, 6)
	local lbl = Widgets.label(f, text, 12, textColor, true)
	lbl.Size = UDim2.fromScale(0, 1)
	lbl.AutomaticSize = Enum.AutomaticSize.X
	lbl.TextXAlignment = Enum.TextXAlignment.Center
	f.Parent = parent
	return f
end

function Widgets.progressBar(parent: Instance, ratio: number, done: boolean, height: number?): Frame
	local h = height or 9
	local track = Instance.new("Frame")
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Widgets.Color.empty
	track.Size = UDim2.new(1, 0, 0, h)
	Widgets.corner(track, 4)
	Widgets.stroke(track, Widgets.Color.ink, 1.5)

	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	local tone: ButtonTone = if done then "green" else "yellow"
	fill.BackgroundColor3 = TONES[tone].face
	fill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
	Widgets.corner(fill, 3)
	fill.Parent = track

	track.Parent = parent
	return track
end

-- Khung cửa sổ chuẩn Tactical Comic-Tactile: vỏ tối + rãnh vạch vàng + khe ngăn + thân sáng.
function Widgets.window(
	parent: Instance,
	title: string,
	width: number,
	height: number,
	onClose: () -> ()
): { root: Frame, headerRight: Frame, body: Frame, titleLabel: TextLabel }
	local root = Instance.new("Frame")
	root.Name = "Window"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(width, height)
	root.BackgroundTransparency = 1
	root.Parent = parent
	U.Chassis(root, width, height + 12).Position = UDim2.fromOffset(0, -12)

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, 0, 0, 48)
	header.Parent = root
	Widgets.pad(header, 8, 6, 14, 10)

	local titleLabel = Widgets.label(header, title, 19, Widgets.Color.textLight, true)
	titleLabel.Size = UDim2.fromScale(0.55, 1)
	TopbarGap.avoid(titleLabel)

	local headerRight = Instance.new("Frame")
	headerRight.Name = "HeaderRight"
	headerRight.BackgroundTransparency = 1
	headerRight.AnchorPoint = Vector2.new(1, 0.5)
	headerRight.Position = UDim2.fromScale(1, 0.5)
	headerRight.Size = UDim2.new(0.45, 0, 0, 32)
	headerRight.Parent = header
	local hList = Instance.new("UIListLayout")
	hList.FillDirection = Enum.FillDirection.Horizontal
	hList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	hList.VerticalAlignment = Enum.VerticalAlignment.Center
	hList.Padding = UDim.new(0, 8)
	hList.Parent = headerRight

	local closeBtn = Widgets.button(headerRight, "×", "red", 32, onClose)
	closeBtn.LayoutOrder = 99
	closeBtn.AutomaticSize = Enum.AutomaticSize.None
	closeBtn.Size = UDim2.fromOffset(32, 32)

	-- Khe ngăn 2 lớp giữa Header và Body.
	local seamHi = Instance.new("Frame")
	seamHi.BorderSizePixel = 0
	seamHi.BackgroundColor3 = Widgets.Color.edgeHi
	seamHi.Position = UDim2.fromOffset(0, 48)
	seamHi.Size = UDim2.new(1, 0, 0, 2)
	seamHi.Parent = root
	local seamLo = Instance.new("Frame")
	seamLo.BorderSizePixel = 0
	seamLo.BackgroundColor3 = Widgets.Color.edgeDark
	seamLo.Position = UDim2.fromOffset(0, 50)
	seamLo.Size = UDim2.new(1, 0, 0, 2)
	seamLo.Parent = root

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundColor3 = Widgets.Color.body
	body.BorderSizePixel = 0
	body.Position = UDim2.fromOffset(8, 58)
	body.Size = UDim2.new(1, -16, 1, -66)
	Widgets.corner(body, 7)
	Widgets.stroke(body, Widgets.Color.ink, 2)
	Widgets.pad(body, 8, 8, 8, 8)
	body.Parent = root

	return {
		root = root,
		headerRight = headerRight,
		body = body,
		titleLabel = titleLabel,
	}
end

return Widgets
