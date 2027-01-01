--!strict
-- Màn hình Giao dịch Quán rượu GĐ4.6 (CX-022): bố cục đối xứng 2 bên lấy ý tưởng ảnh tham khảo,
-- dựng theo chuẩn Tactical Comic-Tactile (UI-STYLE-RULE.md, không UIStroke lên chữ, mọi chuỗi qua Text.get).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local U = require(script.Parent.UIComponents)
local TradeConfig = require(ReplicatedStorage.Shared.Config.Trade)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Grid = require(ReplicatedStorage.Shared.Util.Grid)
local Trade = require(ReplicatedStorage.Shared.Util.Trade)
local Bag = require(script.Parent.BagScreen)
local Art = require(script.Parent.DevCollectibleIcons)
local T = require(script.Parent.UITheme)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)
local ScreenDim = require(script.Parent.ScreenDim)

export type Callbacks = {
	addItem: (uid: string) -> (),
	removeItem: (index: number) -> (),
	setCash: (amount: number) -> (),
	setReady: (ready: boolean) -> (),
	cancel: () -> (),
}

export type Screen = {
	show: (view: any) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	refresh: () -> (),
}

local TradeScreen = {}

local C = {
	chassis = Color3.fromHex("2C323D"),
	edgeDark = Color3.fromHex("151E29"),
	edgeHi = Color3.fromHex("596370"),
	wallet = Color3.fromHex("1C222C"),
	body = Color3.fromHex("F2EFE7"),
	tray = Color3.fromHex("DFDCD2"),
	trayBorder = Color3.fromHex("BDB8AA"),
	empty = Color3.fromHex("CCC8BC"),
	emptyBorder = Color3.fromHex("B0ABA0"),
	card = Color3.fromHex("FFFFFF"),
	ink = Color3.fromHex("161A22"),
	textDark = Color3.fromHex("161920"),
	textSub = Color3.fromHex("5C6270"),
	textLight = Color3.fromHex("F5F5F0"),
	yelHi = Color3.fromHex("FFD466"),
	yel = Color3.fromHex("F4B92A"),
	yelBase = Color3.fromHex("C98F14"),
	grnHi = Color3.fromHex("4EB378"),
	grn = Color3.fromHex("2F8A56"),
	grnBase = Color3.fromHex("1E603A"),
	grnBg = Color3.fromHex("E4F5EB"),
	redHi = Color3.fromHex("E45C5C"),
	red = Color3.fromHex("C93737"),
	redBase = Color3.fromHex("8E2020"),
	redBg = Color3.fromHex("FDEAEA"),
	neuHi = Color3.fromHex("FFFFFF"),
	neu = Color3.fromHex("FAF9F6"),
	neuBase = Color3.fromHex("C9C7BE"),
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
	btn.Size = UDim2.new(0.5, -5, 0, height)
	btn.AutomaticSize = Enum.AutomaticSize.None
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
	pad(main, 0, 0, 10, 10)

	local lbl = label(btn, text, 13, textColor, true)
	lbl.ZIndex = topHi.ZIndex + 1
	lbl.Size = UDim2.new(1, -8, 1, 0)
	lbl.Position = UDim2.fromOffset(4, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.None
	lbl.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 17
	limit.Parent = lbl
	lbl.TextXAlignment = Enum.TextXAlignment.Center

	btn.Activated:Connect(onClick)
	btn.Parent = parent
	return btn
end

function TradeScreen.create(callbacks: Callbacks): Screen
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "TradeScreen"
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 24
	gui.Enabled = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	local kitScale = Scale.attach(gui)

	local backdrop = Instance.new("Frame")
	backdrop.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	backdrop.BackgroundTransparency = 0.35
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.Parent = gui
	ScreenDim.cover(backdrop)
	gui.Parent = player:WaitForChild("PlayerGui")

	local lastView: any = nil
	local pickerOpen = false
	local pickerList: ScrollingFrame? = nil
	local lastCompact: boolean? = nil
	local function compact()
		return InputMode.touchOnly() or gui.AbsoluteSize.X < 900
	end

	local function clear(parent: Instance)
		for _, child in parent:GetChildren() do
			child:Destroy()
		end
	end

	local function render()
		local scroll = if pickerOpen and pickerList then pickerList.CanvasPosition else Vector2.zero
		pickerList = nil
		clear(backdrop)
		local view = lastView
		if not gui.Enabled or view == nil then
			return
		end
		local touch = compact()
		lastCompact = touch
		gui.ScreenInsets = if touch then Enum.ScreenInsets.DeviceSafeInsets else Enum.ScreenInsets.CoreUISafeInsets
		local winW = if touch then 724 else 960
		local winH = if touch then 402 else 560

		local root = Instance.new("Frame")
		root.AnchorPoint = Vector2.new(0.5, 0.5)
		root.Position = UDim2.fromScale(0.5, 0.5)
		root.Size = UDim2.fromOffset(winW, winH)
		root.BackgroundTransparency = 1
		local backing = Instance.new("Frame")
		backing.Name = "Shell"
		backing.Size = UDim2.fromOffset(winW, winH + 12)
		backing.Position = UDim2.fromOffset(0, -12)
		backing.BackgroundTransparency = 1
		backing.ZIndex = 0
		backing.Parent = root
		U.Window(backing, winW, winH + 12, 41)
		local fit = Instance.new("UIScale")
		fit.Parent = root
		local function resize()
			local size = backdrop.AbsoluteSize / kitScale.Scale
			fit.Scale = math.max(0.01, math.min(1, size.X / (winW + 24), size.Y / (winH + (if touch then 26 else 40))))
		end
		local link = backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		root.Destroying:Once(function()
			link:Disconnect()
		end)
		resize()
		root.Parent = backdrop

		local header = Instance.new("Frame")
		header.BackgroundTransparency = 1
		header.Size = UDim2.new(1, 0, 0, if touch then 52 else 46)
		header.Parent = root
		pad(header, 6, 6, 14, 10)

		local title = label(
			header,
			`{Text.get("trade.title")} · {Text.get("trade.badge")}`,
			if touch then 18 else 22,
			C.textLight,
			true
		)
		title.Size = UDim2.fromScale(0.68, 1)

		local hRight = Instance.new("Frame")
		hRight.BackgroundTransparency = 1
		hRight.AnchorPoint = Vector2.new(1, 0.5)
		hRight.Position = UDim2.fromScale(1, 0.5)
		hRight.Size = UDim2.fromOffset(220, 30)
		hRight.Parent = header
		local hList = Instance.new("UIListLayout")
		hList.SortOrder = Enum.SortOrder.LayoutOrder
		hList.FillDirection = Enum.FillDirection.Horizontal
		hList.HorizontalAlignment = Enum.HorizontalAlignment.Right
		hList.VerticalAlignment = Enum.VerticalAlignment.Center
		hList.Padding = UDim.new(0, 8)
		hList.Parent = hRight

		local wBox = Instance.new("Frame")
		wBox.BackgroundColor3 = C.wallet
		wBox.BorderSizePixel = 0
		wBox.Size = UDim2.fromOffset(0, 26)
		wBox.AutomaticSize = Enum.AutomaticSize.X
		corner(wBox, 6)
		stroke(wBox, C.edgeDark, 1.5)
		pad(wBox, 0, 0, 8, 8)
		wBox.Parent = hRight
		local wLbl =
			label(wBox, Text.get("trade.wallet", { amount = Text.number(view.myWallet or 0) }), 12, C.textLight, true)
		U.Coin(wBox, 0, 5, 17)
		wLbl.Position = UDim2.fromOffset(22, 0)
		wLbl.Size = UDim2.fromScale(0, 1)
		wLbl.AutomaticSize = Enum.AutomaticSize.X

		local closeBtn = button(hRight, "×", C.redHi, C.red, C.redBase, C.textLight, 30, callbacks.cancel)
		closeBtn.LayoutOrder = 2
		closeBtn.Name = "CloseTrade"
		closeBtn.AutomaticSize = Enum.AutomaticSize.None
		closeBtn.Size = if touch then UDim2.fromOffset(46, 38) else UDim2.fromOffset(30, 30)

		local body = Instance.new("Frame")
		body.BackgroundTransparency = 1
		body.BorderSizePixel = 0
		body.Position = UDim2.fromOffset(8, 56)
		body.Size = UDim2.new(1, -16, 1, -64)

		pad(body, 8, 8, 8, 8)
		body.Parent = root

		local function buildColumn(
			isMine: boolean,
			xScale: number,
			anchorX: number,
			headText: string,
			ready: boolean,
			items: { any },
			cash: number,
			val: number,
			fee: number
		)
			local col = Instance.new("Frame")
			col.Name = if isMine then "MyOffer" else "PartnerOffer"
			col.BackgroundColor3 = C.tray
			col.BorderSizePixel = 0
			col.AnchorPoint = Vector2.new(anchorX, 0)
			col.Position = UDim2.fromScale(xScale, 0)
			col.Size = UDim2.new(0.5, -4, 1, -86)
			corner(col, 7)
			stroke(col, C.trayBorder, 2)
			pad(col, 6, 6, 8, 8)
			col.Parent = body

			local head = Instance.new("Frame")
			head.BackgroundColor3 = C.chassis
			head.BorderSizePixel = 0
			head.Size = UDim2.new(1, 0, 0, 28)
			corner(head, 5)
			stroke(head, C.edgeDark, 1.5)
			pad(head, 0, 0, 8, 8)
			head.Parent = col

			local hName = label(head, headText, 15, C.textLight, true)
			hName.Size = UDim2.fromScale(0.69, 1)
			hName.TextScaled = true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = 15
			cap.Parent = hName
			local hReady = label(
				head,
				Text.get(if ready then "trade.ready" else "trade.not_ready"),
				11,
				if ready then C.grnHi else C.yel,
				true
			)
			hReady.AnchorPoint = Vector2.new(1, 0)
			hReady.Position = UDim2.fromScale(1, 0)
			hReady.Size = UDim2.fromScale(0.31, 1)
			hReady.TextXAlignment = Enum.TextXAlignment.Right

			local gridFrame = Instance.new("Frame")
			gridFrame.BackgroundTransparency = 1
			gridFrame.Position = UDim2.fromOffset(0, 34)
			gridFrame.Size = UDim2.new(1, 0, 1, if touch then -106 else -92)
			gridFrame.Parent = col
			-- Lưới 4 × 2 (D-178): súng lớn rộng 2 ô. Ô đặt theo Trade.layout, số gửi server vẫn là thứ tự món.
			local function seat(object: GuiObject, position: number, wide: boolean)
				local column = (position - 1) % TradeConfig.columns
				local line = math.floor((position - 1) / TradeConfig.columns)
				object.Position = UDim2.new(0.25 * column, column, 0.5 * line, 3 * line)
				object.Size = if wide then UDim2.new(0.5, -4, 0.5, -3) else UDim2.new(0.25, -5, 0.5, -3)
				object.Parent = gridFrame
			end
			local orderAt: { [number]: number } = {}
			local covered: { [number]: boolean } = {}
			for order, position in Trade.layout(items) do
				orderAt[position] = order
				if Grid.big(Items.byId[items[order].id]) then
					covered[position + 1] = true
				end
			end
			local addShown = false

			for position = 1, TradeConfig.maxSlots do
				if covered[position] then
					continue
				end
				local slotIndex = orderAt[position]
				local entry = if slotIndex then items[slotIndex] else nil
				if entry then
					local big = Grid.big(Items.byId[entry.id])
					local cell = Instance.new("TextButton")
					cell.Name = "TradeSlot" .. slotIndex
					cell.AutoLocalize = false
					cell.AutoButtonColor = isMine
					cell.Text = ""
					cell.BackgroundColor3 = C.card
					cell.BorderSizePixel = 0
					corner(cell, 6)
					stroke(cell, C.ink, 2)
					seat(cell, position, big)
					local side = if touch then 35 else 84
					local width = if touch and Items.byId[entry.id].kind == "gun" then 70 elseif big then 168 else side
					local thumbnail = if big and not touch then nil else Art.forTray(entry.id, touch)
					local preview = if thumbnail then { atlasArt = thumbnail } else Bag.viewOf(entry)
					local pic = U.ItemSlot(cell, 0, 0, side, preview, 0, false, true, width)
					pic.AnchorPoint = Vector2.new(0.5, 0)
					pic.Position = UDim2.new(0.5, 0, 0, 1)
					local edge = pic:FindFirstChildOfClass("UIStroke")
					if edge then
						edge.Enabled = false
					end
					if not touch then
						local titleLabel = U.Label(
							cell,
							4,
							82,
							if big then 200 else 96,
							33,
							Text.get(Items.byId[entry.id].nameKey),
							14,
							C.textDark
						)
						titleLabel.TextWrapped = true
					end
					local amount = U.Label(cell, 0, 0, 32, 15, "×" .. Text.number(entry.count or 1), 12)
					amount.Position = UDim2.new(1, -34, 0, 1)
					amount.Visible = (entry.count or 1) > 1
					local worth = Instance.new("Frame")
					worth.BackgroundTransparency = 1
					worth.Size = UDim2.fromOffset(74, 17)
					worth.Position = UDim2.new(0.5, -37, 1, -19)
					worth.Parent = cell
					U.Money(worth, 0, 0, 74, 17, entry.value or 0, 13, C.textDark)
					if isMine then
						cell.Activated:Connect(function()
							callbacks.removeItem(slotIndex)
						end)
					end
				elseif isMine and not addShown then
					addShown = true
					local addBtn = Instance.new("TextButton")
					addBtn.Name = "AddItem"
					addBtn.AutoLocalize = false
					addBtn.BackgroundColor3 = C.card
					addBtn.BorderSizePixel = 0
					addBtn.Text = "+"
					addBtn.TextSize = 24
					addBtn.FontFace = Font.new(Tokens.font.family, Enum.FontWeight.ExtraBold)
					addBtn.TextColor3 = C.yelBase
					corner(addBtn, 6)
					stroke(addBtn, C.yelBase, 2)
					addBtn.Activated:Connect(function()
						pickerOpen = not pickerOpen
						render()
					end)
					seat(addBtn, position, false)
				else
					local empty = Instance.new("Frame")
					empty.BackgroundColor3 = C.empty
					empty.BorderSizePixel = 0
					corner(empty, 6)
					stroke(empty, C.emptyBorder, 1.5)
					seat(empty, position, false)
				end
			end

			-- Hàng tiền mặt đặt lên bàn
			local cashRow = Instance.new("Frame")
			cashRow.BackgroundColor3 = C.card
			cashRow.BorderSizePixel = 0
			cashRow.AnchorPoint = Vector2.new(0, 1)
			cashRow.Position = UDim2.new(0, 0, 1, -22)
			cashRow.Size = UDim2.new(1, 0, 0, if touch then 42 else 28)
			corner(cashRow, 5)
			stroke(cashRow, C.ink, 1.5)
			pad(cashRow, 0, 0, 8, 6)
			cashRow.Parent = col

			local cLbl = label(cashRow, `{Text.get("trade.cash_offer")}: {Text.number(cash)}`, 13, C.textDark, true)
			U.Coin(cashRow, 0, if touch then 13 else 6, 16)
			cLbl.Position = UDim2.fromOffset(20, 0)
			cLbl.Size = UDim2.new(if isMine then 0.55 else 1, -20, 1, 0)

			if isMine then
				local cBtns = Instance.new("Frame")
				cBtns.BackgroundTransparency = 1
				cBtns.AnchorPoint = Vector2.new(1, 0.5)
				cBtns.Position = UDim2.fromScale(1, 0.5)
				cBtns.Size = UDim2.new(0.45, 0, 0, if touch then 36 else 22)
				cBtns.Parent = cashRow
				local cl = Instance.new("UIListLayout")
				cl.FillDirection = Enum.FillDirection.Horizontal
				cl.HorizontalAlignment = Enum.HorizontalAlignment.Right
				cl.Padding = UDim.new(0, 4)
				cl.Parent = cBtns
				local function miniCash(lblText: string, nextVal: number)
					local b = Instance.new("TextButton")
					b.AutoLocalize = false
					b.BackgroundColor3 = C.tray
					b.BorderSizePixel = 0
					b.Size = UDim2.fromOffset(if touch then 44 else 0, if touch then 36 else 22)
					b.AutomaticSize = Enum.AutomaticSize.X
					b.TextColor3 = C.textDark
					b.TextSize = 14
					b.FontFace = Font.new(Tokens.font.family, Enum.FontWeight.ExtraBold)
					b.Text = lblText
					corner(b, 4)
					stroke(b, C.ink, 1)
					pad(b, 0, 0, 5, 5)
					b.Activated:Connect(function()
						callbacks.setCash(nextVal)
					end)
					b.Parent = cBtns
				end
				miniCash("+100", cash + 100)
				miniCash("+500", cash + 500)
				if cash > 0 then
					miniCash("0", 0)
				end
			end

			local foot = Instance.new("Frame")
			foot.BackgroundTransparency = 1
			foot.AnchorPoint = Vector2.new(0, 1)
			foot.Position = UDim2.fromScale(0, 1)
			foot.Size = UDim2.new(1, 0, 0, 18)
			foot.Parent = col
			U.Coin(foot, 0, 0, 17)
			local fVal = label(foot, Text.get("trade.value", { amount = Text.number(val) }), 13, C.textDark, true)
			fVal.Position = UDim2.fromOffset(22, 0)
			fVal.Size = UDim2.new(0.55, -22, 1, 0)
			local fFee = label(foot, Text.get("trade.fee", { amount = Text.number(fee) }), 13, C.textSub, true)
			fFee.AnchorPoint = Vector2.new(1, 0)
			fFee.Position = UDim2.fromScale(1, 0)
			fFee.Size = UDim2.fromScale(0.45, 1)
			fFee.TextXAlignment = Enum.TextXAlignment.Right
		end

		buildColumn(
			true,
			0,
			0,
			Text.get("trade.you", { name = view.myName or "" }),
			view.myReady == true,
			view.myItems or {},
			view.myCash or 0,
			view.myValue or 0,
			view.feeEach or 0
		)
		buildColumn(
			false,
			1,
			1,
			if view.partnerName
				then Text.get("trade.partner", { name = view.partnerName })
				else Text.get("trade.partner_empty"),
			view.partnerReady == true,
			view.partnerItems or {},
			view.partnerCash or 0,
			view.partnerValue or 0,
			view.feeEach or 0
		)

		-- Thanh báo % chênh lệch (tối đa 30%)
		local bannerText: string
		local isOk = view.canAccept == true
		local pct = Text.fixed(view.diffPct or 0, 2)
		-- Không báo đúng 30% khi tỷ lệ chỉ vượt ngưỡng dưới 0,005 điểm phần trăm.
		if view.reason == "diff" and (view.diffPct or 0) < 30.005 then
			pct = ">30"
		end
		if view.waiting then
			bannerText = Text.get("trade.waiting")
		elseif isOk then
			bannerText = Text.get("trade.diff_ok", { pct = pct })
		elseif view.reason == "empty" then
			bannerText = Text.get("trade.need_both")
		elseif view.reason == "diff" then
			bannerText = Text.get("trade.diff_bad", { pct = pct })
		else
			bannerText = Text.get("trade.funds_low")
		end

		local banner = Instance.new("Frame")
		banner.BackgroundColor3 = if view.waiting then C.tray elseif isOk then C.grnBg else C.redBg
		banner.BorderSizePixel = 0
		banner.AnchorPoint = Vector2.new(0, 1)
		banner.Position = UDim2.new(0, 0, 1, -48)
		banner.Size = UDim2.new(1, 0, 0, 30)
		corner(banner, 5)
		stroke(banner, if view.waiting then C.trayBorder elseif isOk then C.grn else C.red, 1.5)
		pad(banner, 0, 0, 10, 10)
		banner.Parent = body
		local bLbl = label(
			banner,
			bannerText,
			14,
			if view.waiting then C.textDark elseif isOk then C.grnBase else C.redBase,
			true
		)
		bLbl.Size = UDim2.fromScale(1, 1)

		-- Hàng nút đáy: Cancel + Accept / Countdown 5s
		local bottom = Instance.new("Frame")
		bottom.BackgroundTransparency = 1
		bottom.AnchorPoint = Vector2.new(0, 1)
		bottom.Position = UDim2.fromScale(0, 1)
		bottom.Size = UDim2.new(1, 0, 0, 42)
		bottom.Parent = body

		local overLbl = label(bottom, Text.get("trade.overflow"), 13, C.textSub, true)
		overLbl.Size = UDim2.fromScale(0.45, 1)

		local actRow = Instance.new("Frame")
		actRow.BackgroundTransparency = 1
		actRow.AnchorPoint = Vector2.new(1, 0.5)
		actRow.Position = UDim2.fromScale(1, 0.5)
		actRow.Size = UDim2.new(0.55, 0, 0, 42)
		actRow.Parent = bottom
		local aList = Instance.new("UIListLayout")
		aList.FillDirection = Enum.FillDirection.Horizontal
		aList.HorizontalAlignment = Enum.HorizontalAlignment.Right
		aList.VerticalAlignment = Enum.VerticalAlignment.Center
		aList.Padding = UDim.new(0, 8)
		aList.Parent = actRow

		button(actRow, Text.get("trade.btn.cancel"), C.redHi, C.red, C.redBase, C.textLight, 40, callbacks.cancel)

		local acceptText = if type(view.countdown) == "number"
			then Text.get("trade.btn.countdown", { sec = view.countdown })
			elseif view.myReady then Text.get("trade.btn.unready")
			else Text.get("trade.btn.accept")
		button(
			actRow,
			acceptText,
			if isOk then C.grnHi else C.neuHi,
			if isOk then C.grn else C.tray,
			if isOk then C.grnBase else C.trayBorder,
			if isOk then C.textLight else C.textSub,
			40,
			function()
				if isOk then
					callbacks.setReady(not (view.myReady == true))
				end
			end
		)

		-- Lớp chọn đồ từ Balo khi bấm "+"
		if pickerOpen then
			local shield = Instance.new("TextButton")
			shield.Name = "PickerBackdrop"
			shield.BackgroundColor3 = C.chassis
			shield.BackgroundTransparency = 0.35
			shield.Size = UDim2.fromScale(1, 1)
			shield.Text = ""
			shield.ZIndex = 10
			shield.AutoButtonColor = false
			shield.Parent = root
			local pop = Instance.new("Frame")
			pop.BackgroundTransparency = 1
			pop.Size = UDim2.fromOffset(440, 330)
			pop.AnchorPoint = Vector2.new(0.5, 0.5)
			pop.Position = UDim2.fromScale(0.5, 0.5)
			pop.ZIndex = 11
			pop.Parent = root
			local bar, contents = U.Window(pop, 440, 330, 38)
			U.Label(bar, 18, 0, 330, 36, Text.get("trade.picker.title"), 21, C.textLight).TextXAlignment =
				Enum.TextXAlignment.Left
			U.Button(bar, "ClosePicker", 380, 2, 40, 34, "×", T.Button.Danger, function()
				pickerOpen = false
				render()
			end, 24)
			local list = Instance.new("ScrollingFrame")
			list.BackgroundColor3 = C.tray
			list.BorderSizePixel = 0
			list.Position = UDim2.fromOffset(10, 10)
			list.Size = UDim2.new(1, -20, 1, -20)
			list.CanvasSize = UDim2.fromOffset(0, 0)
			list.AutomaticCanvasSize = Enum.AutomaticSize.Y
			list.ScrollBarThickness = 5
			corner(list, 6)
			pad(list, 6, 6, 6, 6)
			list.Parent = contents
			local pl = Instance.new("UIListLayout")
			pl.Padding = UDim.new(0, 5)
			pl.Parent = list

			pickerList = list
			task.defer(function()
				if pickerList == list then
					list.CanvasPosition = scroll
				end
			end)
			local bag: { any } = view.bag or {}
			if #bag == 0 then
				local emptyLbl = label(list, Text.get("trade.picker.empty"), 12, C.textSub, false)
				emptyLbl.Size = UDim2.new(1, 0, 0, 28)
			end
			for _, item in bag do
				local def = Items.byId[item.id]
				local name = if def then Text.get(def.nameKey) else item.id
				local row = U.Button(list, "OfferItem", 0, 0, 386, 58, "", T.Button.Neutral, function()
					pickerOpen = false
					callbacks.addItem(item.uid)
				end)
				local face = row:FindFirstChild("FaceButton", true) or row
				local art = U.ItemSlot(face, 6, 5, 47, Bag.viewOf(item), 0, false, true)
				local edge = art:FindFirstChildOfClass("UIStroke")
				if edge then
					edge.Enabled = false
				end
				U.Label(face, 60, 8, 215, 42, name .. " ×" .. Text.number(item.count), 15, C.textDark).TextXAlignment =
					Enum.TextXAlignment.Left
				U.Money(face, 280, 8, 97, 42, item.value or 0, 16, C.textDark, Enum.TextXAlignment.Right)
			end
		end
	end

	-- A keyboard prompt followed by a tap must not destroy the button under the finger.
	local function checkMode()
		if gui.Enabled and lastCompact ~= compact() then
			render()
		end
	end
	InputMode.onChanged(checkMode)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		task.defer(checkMode)
	end)
	return {
		show = function(view: any)
			lastView = view
			gui.Enabled = true
			render()
		end,
		hide = function()
			pickerOpen = false
			gui.Enabled = false
		end,
		isOpen = function(): boolean
			return gui.Enabled
		end,
		refresh = function()
			if gui.Enabled then
				render()
			end
		end,
	}
end

return TradeScreen
