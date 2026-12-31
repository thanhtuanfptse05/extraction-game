--!strict
-- Bảng trạng thái theo bộ khung mẫu C và bản vẽ GĐ1.6 bản 3 (hình), bản 9 (vị trí, GĐ2.8):
--   * PC (bản vẽ 3a mục 1 đến 4, Tuán chọn lại 23/12): góc dưới trái; hàng mọc lên trên khi có thêm trạng thái xấu.
--   * Máy chỉ có cảm ứng (9b ô 9, 11): dải giữa đáy rộng Config/Hud.dock.phoneWidth trong cột UI/Dock: icon trạng
--     thái xấu, hai ô giáp nhỏ, thanh máu kèm số, thanh thể lực mảnh chỉ hiện khi đang hao. Đói, khát chỉ hiện ô nhỏ
--     cạnh nút balo khi thấp; không có dòng trọng lượng (vành nút balo của GĐ2.9 thay).
--   * Hàng icon trạng thái xấu trên thanh máu (UI/StatusIcons).
--   * Thanh máu: chảy máu thì có đoạn sáng ở đầu phần tô; vết thương nặng thì phần cuối thanh (máu tối đa đã mất)
--     gạch chéo cho tới khi chữa.
--   * Thanh thể lực, icon chờ lăn né (kim quét; gãy xương thì dấu cấm), đói và khát (A8), trọng lượng.
--   * Báo trạng thái mới (tên trạng thái và món cần để chữa) đi qua báo ngắn chung (UI/Toast).
-- Chữ đi qua khóa chuỗi; icon là hình, không có chữ.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Survival = require(ReplicatedStorage.Shared.Util.Survival)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Bar = require(script.Parent.Kit.Bar)
local Label = require(script.Parent.Kit.Label)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)
local ArmorPills = require(script.Parent.ArmorPills)
local Dock = require(script.Parent.Dock)
local InputMode = require(script.Parent.InputMode)
local StatusIcons = require(script.Parent.StatusIcons)
local Toast = require(script.Parent.Toast)

export type Values = {
	health: number,
	healthMax: number,
	healthBase: number, -- máu tối đa khi không có vết thương nặng
	stamina: number,
	staminaMax: number,
	exhausted: boolean,
	weight: number,
	capacity: number,
	tierIndex: number,
	tierKey: string,
	hunger: number,
	thirst: number,
	survivalMax: number,
	rollWait: number, -- giây còn chờ lăn né
	rollReady: number, -- 0 vừa lăn, 1 lăn lại được
	rollBlocked: boolean, -- gãy xương: không lăn được
}

export type Hud = {
	gui: ScreenGui,
	update: (Values) -> (),
	-- Trạng thái xấu từ server. `paused`: ở căn cứ, icon xám có dấu tạm dừng, không có hậu quả (bản vẽ GĐ1.6 3b ô 5).
	-- `toast`: khóa chuỗi và tham số của báo mới (nil là không báo).
	setStatuses: (ids: { string }, stunLeft: number?, paused: boolean?) -> (),
	toast: (key: string, args: { [string]: any }) -> (),
	-- Ẩn thanh thể lực (ở căn cứ chạy nhanh và lăn không tốn thể lực, Tuán 22/12). Dấu chờ lăn vẫn hiện khi chờ.
	setStaminaShown: (shown: boolean) -> (),
	-- Gỡ bảng (UI/HudSwap dựng lại khi đổi kiểu máy).
	destroy: () -> (),
}

local StatusHud = {}

-- Khung gắn hai thẻ giáp của bảng đang hiện (ArmorHudController). Bảng dựng lại khi đổi kiểu máy thì khung mới
-- báo qua onArmorSlot.
local currentArmorSlot: Frame? = nil
local armorSlotListeners: { (Frame) -> () } = {}

function StatusHud.armorSlot(): Frame?
	return currentArmorSlot
end

function StatusHud.onArmorSlot(callback: (Frame) -> ())
	table.insert(armorSlotListeners, callback)
end

local C = Tokens.color
local OUTLINE = Color3.fromHex(C.outline)
local WHITE = Color3.fromHex(C.white)
local RED = Color3.fromHex(Tokens.bar.health)
local STAMINA = Color3.fromHex(Tokens.bar.stamina)
local HUNGER = Color3.fromHex(Tokens.bar.hunger)
local THIRST = Color3.fromHex(Tokens.bar.thirst)
local BLEED_GLOW = Color3.fromRGB(242, 196, 196)
local ORANGE = Color3.fromRGB(255, 154, 60)

local ICON = 20 -- cạnh icon nhỏ đầu mỗi thanh
local HEALTH_WIDTH = 230
local STAMINA_WIDTH = 190
local HALF_WIDTH = 110
local VALUE_WIDTH = 44
local PHONE_VALUE_WIDTH = 28
local PHONE_HEALTH_HEIGHT = 15
local PHONE_STAMINA_HEIGHT = 5
local PHONE_SURVIVAL = 28 -- ô đói, khát cạnh nút balo

-- Mức trọng lượng: Nhẹ trắng, Trung bình vàng, Nặng cam, Quá tải đỏ.
local function tierColor(index: number): Color3
	if index <= 1 then
		return WHITE
	elseif index == 2 then
		return STAMINA
	elseif index == 3 then
		return ORANGE
	end
	return RED
end

local function row(parent: Instance, name: string, order: number, height: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.LayoutOrder = order
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(0, height)
	frame.AutomaticSize = Enum.AutomaticSize.X
	frame.Parent = parent
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = frame
	return frame
end

-- Icon nhỏ đầu thanh: emoji tạm (không phải chữ cần dịch).
local function glyph(parent: Instance, order: number, text: string): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Icon"
	label.LayoutOrder = order
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromOffset(ICON, ICON)
	label.TextScaled = true
	label.Font = Enum.Font.SourceSans
	label.Text = text -- i18n-ignore: icon emoji, không phải chữ
	label.Parent = parent
	return label
end

-- Dấu cộng đỏ của thanh máu (hai thanh chéo nhau, có viền).
local function cross(parent: Instance, order: number)
	local holder = Instance.new("Frame")
	holder.Name = "Icon"
	holder.LayoutOrder = order
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(ICON, ICON)
	holder.Parent = parent
	for i, size in { UDim2.new(1, -2, 0.32, 0), UDim2.new(0.32, 0, 1, -2) } do
		local bar = Instance.new("Frame")
		bar.Name = `Arm{i}`
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Size = size
		bar.BackgroundColor3 = RED
		bar.BorderSizePixel = 0
		bar.Parent = holder
	end
end

local function value(parent: Instance, order: number): Label.Label
	local label = Label.create({
		name = "Value",
		style = "stat",
		color = WHITE,
		outline = true,
		drop = false,
		xAlign = Enum.TextXAlignment.Right,
		parent = parent,
	})
	label.instance.LayoutOrder = order
	label.instance.AutomaticSize = Enum.AutomaticSize.Y
	label.instance.Size = UDim2.fromOffset(VALUE_WIDTH, 0)
	return label
end

function StatusHud.create(parent: Instance): Hud
	local touch = InputMode.touchOnly()

	local gui = Instance.new("ScreenGui")
	gui.Name = "StatusHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- dưới các nút của Roblox; đặt sau IgnoreGuiInset
	Scale.attach(gui)

	local panel = Instance.new("Frame")
	panel.Name = "Status"
	local palette = require(script.Parent.UITheme).Palette
	panel.BackgroundColor3 = palette.ChassisBg
	panel.BackgroundTransparency = 0.14
	panel.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = panel
	local edge = Instance.new("UIStroke")
	edge.Color = palette.ChassisBorder
	edge.Thickness = 2
	edge.Parent = panel
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, if touch then 3 else 8)
	pad.PaddingRight = pad.PaddingLeft
	pad.PaddingTop = UDim.new(0, 5)
	pad.PaddingBottom = pad.PaddingTop
	pad.Parent = panel
	panel.AutomaticSize = Enum.AutomaticSize.XY
	panel.Size = UDim2.fromOffset(0, 0)
	if touch then
		panel.AutomaticSize = Enum.AutomaticSize.Y
		panel.Size = UDim2.fromOffset(Hud.dock.phoneWidth, 0)
		panel.Parent = Dock.slot(Dock.order.status, "Status")
	else
		panel.AnchorPoint = Vector2.new(0, 1)
		panel.Position = UDim2.new(0, Hud.status.left, 1, -Hud.status.bottom)
		panel.Parent = gui
	end
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, if touch then 4 else 8)
	list.VerticalAlignment = Enum.VerticalAlignment.Top
	list.Parent = panel

	-- Nhãn đói khát (A8) trên cùng: một thanh cạn (cam) hoặc cả hai (đỏ).
	local chip = Label.create({ name = "SurvivalTag", style = "small", color = ORANGE, outline = true, drop = false })
	chip.instance.LayoutOrder = 0
	chip.instance.Visible = false
	chip.instance.Parent = panel

	local icons = StatusIcons.create(panel, if touch then 26 else 40, nil)
	icons.instance.LayoutOrder = 1

	-- Điện thoại: hàng chính gồm hai ô giáp nhỏ, cột thanh máu và thanh thể lực mảnh, số máu.
	local mainRow: Frame? = nil
	local barColumn: Frame? = nil
	local phoneBarWidth = Hud.dock.phoneWidth - ArmorPills.MINI_WIDTH - PHONE_VALUE_WIDTH - 2 * 5
	if touch then
		local made = Instance.new("Frame")
		made.Name = "Main"
		made.LayoutOrder = 3
		made.BackgroundTransparency = 1
		made.Size = UDim2.fromOffset(Hud.dock.phoneWidth, ArmorPills.MINI_HEIGHT)
		made.Parent = panel
		local mainList = Instance.new("UIListLayout")
		mainList.FillDirection = Enum.FillDirection.Horizontal
		mainList.VerticalAlignment = Enum.VerticalAlignment.Top
		mainList.SortOrder = Enum.SortOrder.LayoutOrder
		mainList.Padding = UDim.new(0, 5)
		mainList.Parent = made
		local column = Instance.new("Frame")
		column.Name = "Bars"
		column.LayoutOrder = 2
		column.BackgroundTransparency = 1
		column.Size = UDim2.fromOffset(phoneBarWidth, ArmorPills.MINI_HEIGHT)
		column.Parent = made
		local columnList = Instance.new("UIListLayout")
		columnList.SortOrder = Enum.SortOrder.LayoutOrder
		columnList.Padding = UDim.new(0, 3)
		columnList.Parent = column
		local columnPadding = Instance.new("UIPadding")
		columnPadding.PaddingTop = UDim.new(0, 2)
		columnPadding.Parent = column
		mainRow = made
		barColumn = column
	end

	-- Chỗ cho hàng hai thẻ giáp (bản vẽ GĐ1.6-8a): nằm giữa hàng icon trạng thái và dòng máu, rộng bằng dòng máu.
	-- Luồng giáp gắn thẻ vào đây (PlayerGui.StatusHud.Status.ArmorSlot); khung tự cao theo thẻ.
	local armorSlot = Instance.new("Frame")
	armorSlot.Name = "ArmorSlot"
	armorSlot.LayoutOrder = 2
	armorSlot.BackgroundTransparency = 1
	armorSlot.Size = UDim2.fromOffset(ICON + 8 + HEALTH_WIDTH, 0)
	armorSlot.AutomaticSize = Enum.AutomaticSize.Y
	armorSlot.Parent = panel
	if mainRow then
		armorSlot.LayoutOrder = 1
		armorSlot.Size = UDim2.fromOffset(ArmorPills.MINI_WIDTH, ArmorPills.MINI_HEIGHT)
		armorSlot.AutomaticSize = Enum.AutomaticSize.None
		armorSlot.Parent = mainRow
	end
	-- Thẻ giáp (ArmorHudController) tìm khung này qua StatusHud.ArmorSlotRef, vì trên điện thoại khung nằm trong cột
	-- giữa đáy chứ không trong ScreenGui này.
	local armorRef = Instance.new("ObjectValue")
	armorRef.Name = "ArmorSlotRef"
	armorRef.Value = armorSlot
	armorRef.Parent = gui
	currentArmorSlot = armorSlot
	for _, callback in armorSlotListeners do
		task.spawn(callback, armorSlot)
	end

	-- Máu.
	local healthRow = row(panel, "Health", 3, Tokens.size.barHeight)
	cross(healthRow, 1)
	local health = Bar.create({ name = "Bar", color = RED, width = HEALTH_WIDTH, layoutOrder = 2 })
	health.instance.Parent = healthRow
	if barColumn then
		healthRow:Destroy()
		health = Bar.create({
			name = "Bar",
			color = RED,
			width = phoneBarWidth,
			height = PHONE_HEALTH_HEIGHT,
			layoutOrder = 1,
		})
		health.instance.Parent = barColumn
	end
	local healthInner = health.instance:FindFirstChild("Inner") :: Frame
	healthInner.ClipsDescendants = true
	local bleed = Instance.new("Frame")
	bleed.Name = "Bleed"
	bleed.AnchorPoint = Vector2.new(1, 0)
	bleed.Size = UDim2.new(0, 10, 1, 0)
	bleed.BackgroundColor3 = BLEED_GLOW
	bleed.BorderSizePixel = 0
	bleed.Visible = false
	bleed.ZIndex = 2
	bleed.Parent = healthInner
	-- Phần máu tối đa đã mất vì vết thương nặng: nền tối, gạch chéo trắng, vạch trắng ở mốc.
	local lost = Instance.new("Frame")
	lost.Name = "Lost"
	lost.AnchorPoint = Vector2.new(1, 0)
	lost.Position = UDim2.fromScale(1, 0)
	lost.BackgroundColor3 = OUTLINE
	lost.BorderSizePixel = 0
	lost.ClipsDescendants = true
	lost.Visible = false
	lost.ZIndex = 3
	lost.Parent = healthInner
	for i = 0, 9 do
		local stripe = Instance.new("Frame")
		stripe.Name = `Stripe{i}`
		stripe.AnchorPoint = Vector2.new(0.5, 0.5)
		stripe.Position = UDim2.new(0, i * 9, 0.5, 0)
		stripe.Size = UDim2.new(0, 3, 2, 0)
		stripe.Rotation = 35
		stripe.BackgroundColor3 = WHITE
		stripe.BackgroundTransparency = 0.6
		stripe.BorderSizePixel = 0
		stripe.ZIndex = 4
		stripe.Parent = lost
	end
	local mark = Instance.new("Frame")
	mark.Name = "Mark"
	mark.Size = UDim2.new(0, 2, 1, 0)
	mark.BackgroundColor3 = WHITE
	mark.BorderSizePixel = 0
	mark.ZIndex = 5
	mark.Parent = lost
	local healthValue = value(if mainRow then mainRow else healthRow, 3)
	if mainRow then
		healthValue.instance.Size = UDim2.fromOffset(PHONE_VALUE_WIDTH, 0)
	end

	-- Điện thoại: thanh thể lực mảnh dưới thanh máu, chỉ hiện khi đang hao (bản vẽ 9b ô 9).
	local thinStamina: Bar.Bar? = nil
	if barColumn then
		local made = Bar.create({
			name = "Stamina",
			color = STAMINA,
			width = phoneBarWidth,
			height = PHONE_STAMINA_HEIGHT,
			layoutOrder = 2,
		})
		made.instance.Parent = barColumn
		thinStamina = made
	end

	-- Thể lực và chờ lăn né.
	local staminaRow = row(panel, "Stamina", 4, Tokens.size.barHeight)
	local staminaIcon = glyph(staminaRow, 1, "⚡")
	local stamina = Bar.create({ name = "Bar", color = STAMINA, width = STAMINA_WIDTH, layoutOrder = 2 })
	stamina.instance.Parent = staminaRow
	local staminaValue = value(staminaRow, 3)
	local ROLL = 28
	local rollIcon = Instance.new("Frame")
	rollIcon.Name = "RollCooldown"
	rollIcon.LayoutOrder = 4
	rollIcon.Size = UDim2.fromOffset(ROLL, ROLL)
	rollIcon.BackgroundColor3 = WHITE
	rollIcon.BorderSizePixel = 0
	rollIcon.Visible = false
	rollIcon.Parent = staminaRow
	local rollCorner = Instance.new("UICorner")
	rollCorner.CornerRadius = UDim.new(0.5, 0)
	rollCorner.Parent = rollIcon
	local rollStroke = Instance.new("UIStroke")
	rollStroke.Thickness = Tokens.size.stroke
	rollStroke.Color = OUTLINE
	rollStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rollStroke.Parent = rollIcon
	local rollPivot = Instance.new("Frame")
	rollPivot.Name = "Pivot"
	rollPivot.BackgroundTransparency = 1
	rollPivot.Size = UDim2.fromScale(1, 1)
	rollPivot.Parent = rollIcon
	local rollHand = Instance.new("Frame")
	rollHand.Name = "Hand"
	rollHand.AnchorPoint = Vector2.new(0.5, 1)
	rollHand.Position = UDim2.fromScale(0.5, 0.5)
	rollHand.Size = UDim2.new(0, 3, 0.5, -4)
	rollHand.BackgroundColor3 = OUTLINE
	rollHand.BorderSizePixel = 0
	rollHand.Parent = rollPivot
	local rollSlash = Instance.new("Frame")
	rollSlash.Name = "Slash"
	rollSlash.AnchorPoint = Vector2.new(0.5, 0.5)
	rollSlash.Position = UDim2.fromScale(0.5, 0.5)
	rollSlash.Size = UDim2.new(1, -4, 0, 3)
	rollSlash.Rotation = -45
	rollSlash.BackgroundColor3 = RED
	rollSlash.BorderSizePixel = 0
	rollSlash.Visible = false
	rollSlash.Parent = rollIcon

	-- Đói và khát: hai nửa thanh cạnh nhau.
	local survivalRow = row(panel, "Survival", 5, 16)
	glyph(survivalRow, 1, "🍗")
	local hunger = Bar.create({ name = "Hunger", color = HUNGER, width = HALF_WIDTH, height = 16, layoutOrder = 2 })
	hunger.instance.Parent = survivalRow
	glyph(survivalRow, 3, "💧")
	local thirst = Bar.create({ name = "Thirst", color = THIRST, width = HALF_WIDTH, height = 16, layoutOrder = 4 })
	thirst.instance.Parent = survivalRow

	-- Trọng lượng: "Trọng lượng · <mức>" trái, "x / y kg" phải, thanh mảnh dưới.
	local weightBox = Instance.new("Frame")
	weightBox.Name = "Weight"
	weightBox.LayoutOrder = 6
	weightBox.BackgroundTransparency = 1
	weightBox.Size = UDim2.fromOffset(ICON + 8 + HEALTH_WIDTH, 0)
	weightBox.AutomaticSize = Enum.AutomaticSize.Y
	weightBox.Parent = panel
	local weightList = Instance.new("UIListLayout")
	weightList.SortOrder = Enum.SortOrder.LayoutOrder
	weightList.Padding = UDim.new(0, 4)
	weightList.Parent = weightBox
	local weightTop = Instance.new("Frame")
	weightTop.Name = "Top"
	weightTop.LayoutOrder = 1
	weightTop.BackgroundTransparency = 1
	weightTop.Size = UDim2.fromScale(1, 0)
	weightTop.AutomaticSize = Enum.AutomaticSize.Y
	weightTop.Parent = weightBox
	local weightLabel =
		Label.create({ name = "Label", style = "small", color = WHITE, outline = true, drop = false, wrap = true })
	weightLabel.instance.AutomaticSize = Enum.AutomaticSize.Y
	weightLabel.instance.Size = UDim2.fromScale(0.62, 0)
	weightLabel.instance.Parent = weightTop
	local weightValue = Label.create({
		name = "Value",
		style = "small",
		bold = true,
		color = WHITE,
		outline = true,
		drop = false,
		xAlign = Enum.TextXAlignment.Right,
	})
	weightValue.instance.AnchorPoint = Vector2.new(1, 0)
	weightValue.instance.Position = UDim2.fromScale(1, 0)
	weightValue.instance.AutomaticSize = Enum.AutomaticSize.Y
	weightValue.instance.Size = UDim2.fromScale(0.38, 0)
	weightValue.instance.Parent = weightTop
	local weight = Bar.create({ name = "WeightBar", color = WHITE, height = 12, layoutOrder = 2 })
	weight.instance.Parent = weightBox

	-- Điện thoại: không có dòng thể lực, đói khát, trọng lượng; đói, khát thành ô nhỏ cạnh nút balo khi thấp.
	local survivalCells: { hunger: Frame, thirst: Frame }? = nil
	if touch then
		staminaRow.Visible = false
		survivalRow.Visible = false
		weightBox.Visible = false
		chip.instance.Parent = nil
		local holder = Instance.new("Frame")
		holder.Name = "Survival"
		holder.BackgroundTransparency = 1
		holder.Position = UDim2.fromOffset(Hud.status.phoneSurvivalLeft, Hud.status.phoneSurvivalTop)
		holder.Size = UDim2.fromOffset(0, PHONE_SURVIVAL)
		holder.AutomaticSize = Enum.AutomaticSize.X
		holder.Parent = gui
		local holderList = Instance.new("UIListLayout")
		holderList.FillDirection = Enum.FillDirection.Horizontal
		holderList.SortOrder = Enum.SortOrder.LayoutOrder
		holderList.Padding = UDim.new(0, 5)
		holderList.Parent = holder
		local function cell(name: string, order: number, text: string): Frame
			local box = Instance.new("Frame")
			box.Name = name
			box.LayoutOrder = order
			box.Size = UDim2.fromOffset(PHONE_SURVIVAL, PHONE_SURVIVAL)
			box.BackgroundColor3 = WHITE
			box.BorderSizePixel = 0
			box.Visible = false
			box.Parent = holder
			local boxCorner = Instance.new("UICorner")
			boxCorner.CornerRadius = UDim.new(0, 9)
			boxCorner.Parent = box
			local boxStroke = Instance.new("UIStroke")
			boxStroke.Thickness = 2
			boxStroke.Color = OUTLINE
			boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			boxStroke.Parent = box
			local icon = glyph(box, 1, text)
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
			icon.Size = UDim2.fromOffset(PHONE_SURVIVAL - 8, PHONE_SURVIVAL - 8)
			return box
		end
		survivalCells = { hunger = cell("Hunger", 1, "🍗"), thirst = cell("Thirst", 2, "💧") }
	end

	local last: Values? = nil
	local bleeding = false
	local staminaShown = true

	local function render(values: Values)
		local base = math.max(1, values.healthBase)
		local fraction = math.clamp(values.health / base, 0, 1)
		health.set(fraction)
		local maxFraction = math.clamp(values.healthMax / base, 0, 1)
		lost.Visible = maxFraction < 1
		lost.Size = UDim2.fromScale(1 - maxFraction, 1)
		bleed.Visible = bleeding and fraction > 0
		bleed.Position = UDim2.fromScale(fraction, 0)
		healthValue.setValue(Text.number(math.ceil(values.health)))

		stamina.set(values.stamina / math.max(1, values.staminaMax))
		if thinStamina then
			thinStamina.set(values.stamina / math.max(1, values.staminaMax))
			thinStamina.setColor(if values.exhausted then RED else STAMINA)
			thinStamina.instance.Visible = staminaShown and values.stamina < values.staminaMax - 0.5
		end
		staminaValue.setValue(Text.number(math.floor(values.stamina + 0.5)))
		staminaValue.setColor(if values.exhausted then RED else WHITE)

		local blocked = values.rollBlocked
		rollIcon.Visible = blocked or values.rollWait > 0
		staminaRow.Visible = not touch and (staminaShown or rollIcon.Visible)
		rollSlash.Visible = blocked
		rollPivot.Visible = not blocked
		rollStroke.Color = if blocked then RED else OUTLINE
		rollPivot.Rotation = math.clamp(values.rollReady, 0, 1) * 360

		local survivalMax = math.max(1, values.survivalMax)
		hunger.set(values.hunger / survivalMax)
		hunger.setColor(if values.hunger <= 0 then RED else HUNGER)
		thirst.set(values.thirst / survivalMax)
		thirst.setColor(if values.thirst <= 0 then RED else THIRST)
		local cells = survivalCells
		if cells then
			local low = Hud.status.lowSurvival
			cells.hunger.Visible = values.hunger / survivalMax <= low
			cells.thirst.Visible = values.thirst / survivalMax <= low
		end
		local status = Survival.status(values.hunger, values.thirst)
		chip.instance.Visible = status ~= "ok"
		if status ~= "ok" then
			chip.setKey(`hud.{status}`)
			chip.setColor(if status == "starving" then RED else ORANGE)
		end

		weightLabel.setKey("hud.weight_line", { tier = Text.get(values.tierKey) })
		weightLabel.setColor(tierColor(values.tierIndex))
		weightValue.setKey("hud.weight_value", {
			current = Text.number(math.floor(values.weight * 10 + 0.5) / 10),
			capacity = Text.number(values.capacity),
		})
		weight.set(values.weight / math.max(1, values.capacity))
		weight.setColor(tierColor(values.tierIndex))
	end

	local stopLanguage = Text.onLanguageChanged(function()
		if last then
			render(last)
		end
	end)

	gui.Parent = parent

	return {
		gui = gui,
		update = function(values: Values)
			last = values
			render(values)
		end,
		setStaminaShown = function(shown: boolean)
			staminaShown = shown
			staminaIcon.Visible = shown
			stamina.instance.Visible = shown
			staminaValue.instance.Visible = shown
			staminaRow.Visible = not touch and (shown or rollIcon.Visible)
			if thinStamina then
				thinStamina.instance.Visible = false
			end
		end,
		setStatuses = function(ids: { string }, stunLeft: number?, paused: boolean?)
			-- Tạm dừng thì chảy máu không làm thanh máu nhấp nháy.
			bleeding = not paused and table.find(ids, "bleeding") ~= nil
			icons.set(ids, stunLeft, paused == true)
			if last then
				render(last)
			end
		end,
		toast = function(key: string, args: { [string]: any })
			Toast.show(key, args)
		end,
		destroy = function()
			stopLanguage()
			if touch then
				local holder = panel.Parent
				if holder and holder ~= gui then
					holder:Destroy()
				end
			end
			panel:Destroy()
			gui:Destroy()
		end,
	}
end

return StatusHud
