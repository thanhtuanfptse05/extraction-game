--!strict
local U = require(script.Parent.UIComponents)
local TopbarGap = require(script.Parent.TopbarGap)
-- Giao diện Khu y tế GĐ4.5 (CX-021):
--   1. Màn hình NPC Chữa trị (Medical Clinic): tick chọn lẻ Máu / từng trạng thái xấu + nút Chọn tất cả + Xác nhận.
--   2. Thanh trạng thái nằm giường gọn phía dưới (hiện cấp giường, +HP/s, giây tới khi đầy, nút nâng cấp & đứng dậy).
-- Chuẩn Tactical Comic-Tactile (UI-STYLE-RULE.md): không gắn UIStroke lên chữ, mọi chuỗi qua Text.get.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MedicalConfig = require(ReplicatedStorage.Shared.Config.Medical)
local Medical = require(ReplicatedStorage.Shared.Systems.Medical)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local FitScreen = require(script.Parent.FitScreen)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)
local ScreenDim = require(script.Parent.ScreenDim)

export type Callbacks = {
	close: () -> (),
	treat: (selected: { string }) -> (),
	standUp: () -> (),
	upgradeBed: () -> (),
}

export type Screen = {
	show: (view: any) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	updateBed: (resting: boolean, level: number, health: number, maxHealth: number) -> (),
	refresh: () -> (),
}

local ClinicScreen = {}

-- Thanh giường đứng trên thanh dùng nhanh (máy tính) và hàng nút súng (điện thoại), px ở UIScale 1.
local BED_ABOVE_DOCK = 102
local BED_ABOVE_PADS = 64

local C = {
	chassis = Color3.fromHex("2C323D"),
	edgeDark = Color3.fromHex("151E29"),
	edgeHi = Color3.fromHex("596370"),
	wallet = Color3.fromHex("1C222C"),
	body = Color3.fromHex("F2EFE7"),
	tray = Color3.fromHex("DFDCD2"),
	trayBorder = Color3.fromHex("BDB8AA"),
	card = Color3.fromHex("FFFFFF"),
	ink = Color3.fromHex("161A22"),
	textDark = Color3.fromHex("161920"),
	textSub = Color3.fromHex("5C6270"),
	textLight = Color3.fromHex("F5F5F0"),
	selected = Color3.fromHex("F05D23"),
	yelHi = Color3.fromHex("FFD466"),
	yel = Color3.fromHex("F4B92A"),
	yelBase = Color3.fromHex("C98F14"),
	grnHi = Color3.fromHex("4EB378"),
	grn = Color3.fromHex("2F8A56"),
	grnBase = Color3.fromHex("1E603A"),
	redHi = Color3.fromHex("E45C5C"),
	red = Color3.fromHex("C93737"),
	redBase = Color3.fromHex("8E2020"),
	neuHi = Color3.fromHex("FFFFFF"),
	neu = Color3.fromHex("FAF9F6"),
	neuBase = Color3.fromHex("C9C7BE"),
	hpRed = Color3.fromHex("D94848"),
}

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, thickness: number)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = color
	s.Thickness = thickness
	s.Parent = parent
end

local function pad(parent: Instance, t: number, b: number, l: number, r: number)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, t)
	p.PaddingBottom = UDim.new(0, b)
	p.PaddingLeft = UDim.new(0, l)
	p.PaddingRight = UDim.new(0, r)
	p.Parent = parent
end

local function label(parent: Instance, text: string, size: number, color: Color3, bold: boolean?): TextLabel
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

local function button(
	parent: Instance,
	text: string,
	hi: Color3,
	face: Color3,
	base: Color3,
	textColor: Color3,
	height: number,
	onClick: () -> ()
): TextButton
	local btn = Instance.new("TextButton")
	btn.AutoLocalize = false
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.BorderSizePixel = 0
	btn.BackgroundColor3 = base
	btn.Size = UDim2.fromOffset(0, height)
	btn.AutomaticSize = Enum.AutomaticSize.None
	btn.Size = UDim2.fromOffset(
		if text == Text.get("medical.bed.stand_up") or text == Text.get("medical.bed.stand_up_touch") then 100 else 158,
		height
	)
	corner(btn, 7)
	stroke(btn, C.ink, 2)

	local topHi = Instance.new("Frame")
	topHi.BorderSizePixel = 0
	topHi.BackgroundColor3 = hi
	topHi.Size = UDim2.new(1, 0, 1, -3)
	topHi.Parent = btn
	corner(topHi, 5)

	local main = Instance.new("Frame")
	main.BorderSizePixel = 0
	main.BackgroundColor3 = face
	main.Position = UDim2.fromOffset(1, 2)
	main.Size = UDim2.new(1, -2, 1, -5)
	main.Parent = btn
	corner(main, 5)
	pad(main, 0, 0, if text == "×" then 0 else 8, if text == "×" then 0 else 8)

	local lbl = label(btn, text, 13, textColor, true)
	lbl.ZIndex = topHi.ZIndex + 1
	lbl.Position = UDim2.fromOffset(4, 0)
	lbl.Size = UDim2.new(1, -8, 1, 0)
	lbl.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = if text == "×" then 22 else 15
	limit.Parent = lbl
	lbl.AutomaticSize = Enum.AutomaticSize.None
	lbl.TextXAlignment = Enum.TextXAlignment.Center

	btn.Activated:Connect(onClick)
	btn.Parent = parent
	return btn
end

function ClinicScreen.create(callbacks: Callbacks): Screen
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "ClinicScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 23
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	Scale.attach(gui)

	local modal = Instance.new("Frame")
	modal.Name = "ClinicModal"
	modal.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	modal.BackgroundTransparency = 0.35
	modal.BorderSizePixel = 0
	modal.Size = UDim2.fromScale(1, 1)
	modal.Visible = false
	modal.Parent = gui
	ScreenDim.cover(modal)

	local bedHolder = Instance.new("Frame")
	bedHolder.Name = "BedHud"
	bedHolder.BackgroundTransparency = 1
	bedHolder.AnchorPoint = Vector2.new(0.5, 1)
	bedHolder.Position = UDim2.new(0.5, 0, 1, -BED_ABOVE_DOCK)
	bedHolder.Size = UDim2.fromOffset(0, 0)
	bedHolder.AutomaticSize = Enum.AutomaticSize.XY
	bedHolder.Visible = false
	bedHolder.Parent = gui

	gui.Parent = player:WaitForChild("PlayerGui")

	local lastView: any = nil
	local selected: { [string]: boolean } = {}
	local bedState = { resting = false, level = 1, health = 100, maxHealth = 100 }

	local function clear(parent: Instance)
		for _, child in parent:GetChildren() do
			child:Destroy()
		end
	end

	local bedTitle: TextLabel? = nil
	local bedFill: Frame? = nil
	local function renderBed()
		clear(bedHolder)
		bedHolder.Visible = bedState.resting and not modal.Visible
		if not bedHolder.Visible then
			return
		end
		local touch = InputMode.touchOnly()
		bedHolder.Position = UDim2.new(0.5, 0, 1, -(if touch then BED_ABOVE_PADS else BED_ABOVE_DOCK))
		local tier = Medical.bedStats(bedState.level)
		local sec = Medical.secondsToFull(bedState.health, bedState.maxHealth, bedState.level)
		local name = Text.get(tier.nameKey)

		local bar = Instance.new("Frame")
		bar.BackgroundColor3 = C.chassis
		bar.BackgroundTransparency = 0.06
		bar.BorderSizePixel = 0
		bar.Size = UDim2.fromOffset(if touch then 460 else 560, 56)
		corner(bar, 8)
		stroke(bar, C.edgeDark, 2)
		pad(bar, 6, 6, 12, 10)
		bar.Parent = bedHolder

		local info = Instance.new("Frame")
		info.BackgroundTransparency = 1
		info.Size = UDim2.new(1, -270, 1, 0)
		info.Parent = bar

		local textKey = if sec > 0 then "medical.bed.resting" else "medical.bed.resting_full"
		local title = label(
			info,
			Text.get(textKey, { name = name, rate = tier.healthPerSecond, sec = sec }),
			if touch then 11 else 12,
			C.textLight,
			true
		)
		bedTitle = title
		title.Size = UDim2.new(1, 0, 0, 23)
		title.TextScaled = true

		local track = Instance.new("Frame")
		track.BackgroundColor3 = C.wallet
		track.BorderSizePixel = 0
		track.Position = UDim2.fromOffset(0, 26)
		track.Size = UDim2.new(1, 0, 0, 10)
		corner(track, 4)
		stroke(track, C.edgeHi, 1.5)
		track.Parent = info

		local fill = Instance.new("Frame")
		fill.BackgroundColor3 = C.grnHi
		fill.BorderSizePixel = 0
		fill.Size = UDim2.fromScale(math.clamp(bedState.health / math.max(1, bedState.maxHealth), 0, 1), 1)
		corner(fill, 3)
		fill.Parent = track
		bedFill = fill

		local btns = Instance.new("Frame")
		btns.BackgroundTransparency = 1
		btns.AnchorPoint = Vector2.new(1, 0.5)
		btns.Position = UDim2.fromScale(1, 0.5)
		btns.Size = UDim2.fromOffset(264, 34)
		btns.Parent = bar
		local list = Instance.new("UIListLayout")
		list.FillDirection = Enum.FillDirection.Horizontal
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		list.Padding = UDim.new(0, 6)
		list.Parent = btns

		if bedState.level < MedicalConfig.bedMaxLevel then
			button(
				btns,
				Text.get("medical.bed.upgrade", { level = bedState.level + 1 }),
				C.yelHi,
				C.yel,
				C.yelBase,
				C.textDark,
				32,
				callbacks.upgradeBed
			)
		end
		button(
			btns,
			Text.get(if touch then "medical.bed.stand_up_touch" else "medical.bed.stand_up"),
			C.neuHi,
			C.neu,
			C.neuBase,
			C.textDark,
			32,
			callbacks.standUp
		)
	end

	local function renderClinic()
		clear(modal)
		if not modal.Visible or lastView == nil then
			return
		end
		local view = lastView
		local touch = InputMode.touchOnly() or gui.AbsoluteSize.X < 900
		gui.ScreenInsets = if touch then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.CoreUISafeInsets
		local winW = if touch then 760 else 860
		local winH = if touch then 348 else 480

		local root = Instance.new("Frame")
		root.AnchorPoint = Vector2.new(0.5, 0.5)
		root.Position = UDim2.fromScale(0.5, 0.5)
		root.Size = UDim2.fromOffset(winW, winH)
		root.BackgroundTransparency = 1
		U.Chassis(root, winW, winH + 12).Position = UDim2.fromOffset(0, -12)
		root.Parent = modal
		FitScreen.window(root, gui)

		local header = Instance.new("Frame")
		header.BackgroundTransparency = 1
		header.Size = UDim2.new(1, 0, 0, 48)
		header.Parent = root
		pad(header, 8, 6, 14, 10)

		local title = label(
			header,
			`{Text.get("medical.clinic.title")} · {Text.get("medical.clinic.discount")}`,
			if touch then 16 else 18,
			C.textLight,
			true
		)
		title.Size = UDim2.fromScale(0.65, 1)
		TopbarGap.avoid(title)

		local hRight = Instance.new("Frame")
		hRight.BackgroundTransparency = 1
		hRight.AnchorPoint = Vector2.new(1, 0.5)
		hRight.Position = UDim2.fromScale(1, 0.5)
		hRight.Size = UDim2.fromOffset(200, 32)
		hRight.Parent = header
		local hList = Instance.new("UIListLayout")
		hList.FillDirection = Enum.FillDirection.Horizontal
		hList.HorizontalAlignment = Enum.HorizontalAlignment.Right
		hList.VerticalAlignment = Enum.VerticalAlignment.Center
		hList.Padding = UDim.new(0, 8)
		hList.Parent = hRight

		local wallet = Instance.new("Frame")
		wallet.BackgroundColor3 = C.wallet
		wallet.BorderSizePixel = 0
		wallet.Size = UDim2.fromOffset(0, 28)
		wallet.AutomaticSize = Enum.AutomaticSize.X
		corner(wallet, 6)
		stroke(wallet, C.edgeDark, 1.5)
		pad(wallet, 0, 0, 10, 10)
		wallet.Parent = hRight
		local wLbl = label(wallet, Text.number(view.money or 0), 13, C.textLight, true)
		U.Coin(wallet, 0, 5, 17)
		wLbl.Position = UDim2.fromOffset(22, 0)
		wLbl.Size = UDim2.fromScale(0, 1)
		wLbl.AutomaticSize = Enum.AutomaticSize.X

		local closeBtn = button(hRight, "×", C.redHi, C.red, C.redBase, C.textLight, 32, callbacks.close)
		closeBtn.AutomaticSize = Enum.AutomaticSize.None
		closeBtn.Size = UDim2.fromOffset(32, 32)

		local seamHi = Instance.new("Frame")
		seamHi.BorderSizePixel = 0
		seamHi.BackgroundColor3 = C.edgeHi
		seamHi.Position = UDim2.fromOffset(0, 48)
		seamHi.Size = UDim2.new(1, 0, 0, 2)
		seamHi.Parent = root
		local seamLo = Instance.new("Frame")
		seamLo.BorderSizePixel = 0
		seamLo.BackgroundColor3 = C.edgeDark
		seamLo.Position = UDim2.fromOffset(0, 50)
		seamLo.Size = UDim2.new(1, 0, 0, 2)
		seamLo.Parent = root

		local body = Instance.new("Frame")
		body.BackgroundColor3 = C.body
		body.BorderSizePixel = 0
		body.Position = UDim2.fromOffset(8, 58)
		body.Size = UDim2.new(1, -16, 1, -66)
		corner(body, 7)
		stroke(body, C.ink, 2)
		pad(body, 8, 8, 8, 8)
		body.Parent = root

		-- Thanh thông tin máu
		local hpCard = Instance.new("Frame")
		hpCard.BackgroundColor3 = C.card
		hpCard.BorderSizePixel = 0
		hpCard.Size = UDim2.new(1, 0, 0, 46)
		corner(hpCard, 6)
		stroke(hpCard, C.ink, 2)
		pad(hpCard, 6, 6, 10, 10)
		hpCard.Parent = body

		local hpText = label(
			hpCard,
			Text.get("medical.clinic.health_now", { cur = view.health or 0, max = view.maxHealth or 100 }),
			13,
			C.textDark,
			true
		)
		hpText.Size = UDim2.new(0.45, 0, 0, 16)

		local noHunger = label(hpCard, Text.get("medical.clinic.no_hunger"), 11, C.textSub, false)
		noHunger.AnchorPoint = Vector2.new(1, 0)
		noHunger.Position = UDim2.fromScale(1, 0)
		noHunger.Size = UDim2.new(0.55, 0, 0, 16)
		noHunger.TextXAlignment = Enum.TextXAlignment.Right

		local hpTrack = Instance.new("Frame")
		hpTrack.BackgroundColor3 = C.wallet
		hpTrack.BorderSizePixel = 0
		hpTrack.Position = UDim2.fromOffset(0, 22)
		hpTrack.Size = UDim2.new(1, 0, 0, 12)
		corner(hpTrack, 4)
		stroke(hpTrack, C.ink, 1.5)
		hpTrack.Parent = hpCard

		local hpRatio = math.clamp((view.health or 0) / math.max(1, view.maxHealth or 100), 0, 1)
		local hpFill = Instance.new("Frame")
		hpFill.BackgroundColor3 = C.hpRed
		hpFill.BorderSizePixel = 0
		hpFill.Size = UDim2.fromScale(hpRatio, 1)
		corner(hpFill, 3)
		hpFill.Parent = hpTrack

		local lines: { any } = view.lines or {}
		local content = Instance.new("Frame")
		content.BackgroundTransparency = 1
		content.Position = UDim2.fromOffset(0, 54)
		content.Size = UDim2.new(1, 0, 1, -54)
		content.Parent = body

		-- Cột trái: danh sách tick chọn lẻ
		local left = Instance.new("ScrollingFrame")
		left.BackgroundColor3 = C.tray
		left.BorderSizePixel = 0
		left.Size = UDim2.new(0.58, -4, 1, 0)
		left.CanvasSize = UDim2.fromOffset(0, 0)
		left.AutomaticCanvasSize = Enum.AutomaticSize.Y
		left.ScrollBarThickness = 5
		corner(left, 7)
		stroke(left, C.trayBorder, 2)
		pad(left, 8, 8, 8, 8)
		left.Parent = content
		local lList = Instance.new("UIListLayout")
		lList.Padding = UDim.new(0, 6)
		lList.Parent = left

		local leftTop = Instance.new("Frame")
		leftTop.BackgroundTransparency = 1
		leftTop.Size = UDim2.new(1, 0, 0, 28)
		leftTop.Parent = left
		local ltTitle = label(leftTop, Text.get("medical.clinic.select_title"), 11, C.textDark, true)
		ltTitle.Size = UDim2.fromScale(0.55, 1)
		if #lines > 0 then
			local selAll = button(
				leftTop,
				Text.get("medical.clinic.select_all"),
				C.yelHi,
				C.yel,
				C.yelBase,
				C.textDark,
				26,
				function()
					for _, line in lines do
						selected[line.id] = true
					end
					renderClinic()
				end
			)
			selAll.AutomaticSize = Enum.AutomaticSize.None
			selAll.Size = UDim2.new(0.43, 0, 0, 26)
			selAll.AnchorPoint = Vector2.new(1, 0.5)
			selAll.Position = UDim2.fromScale(1, 0.5)
		end

		if #lines == 0 then
			local healthy = label(left, Text.get("medical.clinic.healthy"), 13, C.grnBase, true)
			healthy.Size = UDim2.new(1, 0, 0, 36)
			healthy.TextWrapped = true
		end

		local totalCost = 0
		local pickedIds: { string } = {}
		for _, line in lines do
			local on = selected[line.id] == true
			if on then
				totalCost += line.cost
				table.insert(pickedIds, line.id)
			end
			local row = Instance.new("TextButton")
			row.AutoLocalize = false
			row.AutoButtonColor = false
			row.Text = ""
			row.BackgroundColor3 = C.card
			row.BorderSizePixel = 0
			row.Size = UDim2.new(1, 0, 0, 44)
			corner(row, 6)
			stroke(row, if on then C.selected else C.ink, if on then 2.5 else 2)
			pad(row, 0, 0, 10, 10)
			row.Activated:Connect(function()
				selected[line.id] = not on
				renderClinic()
			end)
			row.Parent = left

			local lineText = if line.id == "health"
				then Text.get("medical.line.health", { hp = line.missingHp or 0 })
				else Text.get(`medical.line.{line.id}`)
			local rLbl = label(row, `{if on then "☑ " else "☐ "}{lineText}`, 13, C.textDark, true)
			rLbl.Size = UDim2.new(1, -70, 1, 0)

			local costLbl = label(row, Text.number(line.cost), 13, C.textDark, true)
			costLbl.AnchorPoint = Vector2.new(1, 0)
			costLbl.Position = UDim2.fromScale(1, 0)
			costLbl.Size = UDim2.new(0, 64, 1, 0)
			costLbl.TextXAlignment = Enum.TextXAlignment.Right
			local icon = U.Coin(row, 0, 0, 15)
			icon.AnchorPoint = Vector2.new(1, 0.5)
			icon.Position = UDim2.new(1, -48, 0.5, 0)
		end

		-- Cột phải: tổng kết & xác nhận
		local right = Instance.new("Frame")
		right.BackgroundColor3 = C.card
		right.BorderSizePixel = 0
		right.AnchorPoint = Vector2.new(1, 0)
		right.Position = UDim2.fromScale(1, 0)
		right.Size = UDim2.new(0.42, -4, 1, 0)
		corner(right, 7)
		stroke(right, C.ink, 2)
		pad(right, if touch then 6 else 10, if touch then 6 else 10, 12, 12)
		right.Parent = content
		local rLayout = Instance.new("UIListLayout")
		rLayout.Padding = UDim.new(0, if touch then 7 else 8)
		rLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rLayout.Parent = right

		local rTitle = label(right, Text.get("medical.clinic.summary"), 12, C.textDark, true)
		rTitle.Size = UDim2.new(1, 0, 0, 18)

		local totalLbl =
			label(right, `{Text.get("medical.clinic.total")}: {Text.number(totalCost)}`, 16, C.textDark, true)
		totalLbl.Size = UDim2.new(1, 0, 0, 24)

		if view.notice == "funds" or totalCost > (view.money or 0) then
			local err = label(right, Text.get("medical.clinic.funds"), 12, C.redBase, true)
			err.Size = UDim2.new(1, 0, 0, 22)
			err.TextWrapped = true
		elseif view.notice == "done" then
			local okLbl = label(right, Text.get("medical.clinic.done"), 12, C.grnBase, true)
			okLbl.Size = UDim2.new(1, 0, 0, 22)
		end

		local bed = Medical.bedStats(view.bedLevel or 1)
		local eta = Medical.secondsToFull(view.health, view.maxHealth, bed.level)
		local comparison = label(
			right,
			Text.get("medical.bed.compare", { level = bed.level, rate = bed.healthPerSecond, sec = eta }),
			12,
			C.textSub,
			true
		)
		comparison.Size = UDim2.new(1, 0, 0, if touch then 20 else 40)
		comparison.TextWrapped = true
		local canPay = #pickedIds > 0 and (view.money or 0) >= totalCost
		local confirm = button(
			right,
			Text.get("medical.clinic.confirm", { cost = Text.number(totalCost) }),
			if canPay then C.grnHi else C.neuHi,
			if canPay then C.grn else C.tray,
			if canPay then C.grnBase else C.trayBorder,
			if canPay then C.textLight else C.textSub,
			44,
			function()
				if canPay then
					callbacks.treat(pickedIds)
				end
			end
		)
		confirm.LayoutOrder = 10
		confirm.AutomaticSize = Enum.AutomaticSize.None
		confirm.Size = UDim2.new(1, 0, 0, 44)

		local clearBtn = button(
			right,
			Text.get("medical.clinic.clear"),
			C.neuHi,
			C.neu,
			C.neuBase,
			C.textDark,
			36,
			function()
				table.clear(selected)
				renderClinic()
			end
		)
		clearBtn.LayoutOrder = 11
		clearBtn.AutomaticSize = Enum.AutomaticSize.None
		clearBtn.Size = UDim2.new(1, 0, 0, 36)
	end

	return {
		show = function(view: any)
			local firstOpen = not modal.Visible
			lastView = view
			if firstOpen then
				table.clear(selected)
				for _, line in view.lines or {} do
					selected[line.id] = true
				end
			end
			modal.Visible = true
			renderClinic()
			renderBed()
		end,
		hide = function()
			modal.Visible = false
			renderBed()
		end,
		isOpen = function(): boolean
			return modal.Visible
		end,
		updateBed = function(resting: boolean, level: number, health: number, maxHealth: number)
			if bedState.resting == resting and bedState.level == level then
				if not resting or (bedState.health == health and bedState.maxHealth == maxHealth) then
					return
				end
				bedState.health = health
				bedState.maxHealth = maxHealth
				if bedHolder.Visible and bedTitle and bedFill then
					local tier = Medical.bedStats(level)
					local sec = Medical.secondsToFull(health, maxHealth, level)
					bedTitle.Text = Text.get(
						if sec > 0 then "medical.bed.resting" else "medical.bed.resting_full",
						{ name = Text.get(tier.nameKey), rate = tier.healthPerSecond, sec = sec }
					)
					bedFill.Size = UDim2.fromScale(math.clamp(health / math.max(1, maxHealth), 0, 1), 1)
				end
				return
			end
			bedState.resting = resting
			bedState.level = level
			bedState.health = health
			bedState.maxHealth = maxHealth
			renderBed()
		end,
		refresh = function()
			renderClinic()
			renderBed()
		end,
	}
end

return ClinicScreen
