--!strict
-- Màn lục đồ và balo (kế hoạch A6; docs/design/ui-chang-a.png màn 2 và 3, phong cách học từ Escape from Duckov).
-- Bố cục: trái là trang bị và balo, giữa là thông tin món đang chọn, phải là vật chứa (khi đang lục).
-- Khung tự giãn theo độ dài chữ; chữ đi qua Text.get.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Stamina = require(ReplicatedStorage.Shared.Util.Stamina)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)
local ItemCell = require(script.Parent.ItemCell)
local Theme = require(script.Parent.Theme)

export type Area = "equip" | "cell" | "container"
export type Selection = { area: Area, key: any }

export type ContainerView = { titleKey: string, items: { Types.Stack } }

export type Model = {
	inventory: Types.Inventory,
	cells: number,
	capacity: number,
	weight: number,
	container: ContainerView?,
	selection: Selection?,
}

-- Nút bấm: tên hành động (Controller xử lý).
export type Action =
	"take"
	| "take_all"
	| "put"
	| "equip"
	| "unequip"
	| "drop"
	| "quick1"
	| "quick2"
	| "quick3"
	| "quick4"
	| "close"

export type Screen = {
	gui: ScreenGui,
	setOpen: (boolean) -> (),
	render: (Model) -> (),
}

local CELL = 64
local COLUMNS = 5
local GAP = 6
local LEFT_WIDTH = COLUMNS * CELL + (COLUMNS - 1) * GAP + 24
local MIDDLE_WIDTH = 260
local PANEL_HEIGHT = 560
-- Kích thước cả màn (ba cột, khoảng cách, nút Đóng, lề) để thu nhỏ cho vừa màn hình.
local FULL_HEIGHT = PANEL_HEIGHT + 90
local FULL_WIDTH = LEFT_WIDTH * 2 - 66 + MIDDLE_WIDTH + 20 + 60
local EQUIP_PLACEHOLDER: { [string]: string } = {
	backpack = "loot.slot.backpack",
	gun1 = "loot.slot.gun1",
	gun2 = "loot.slot.gun2",
	melee = "loot.slot.melee",
}

local LootScreen = {}

local function column(parent: Instance, name: string, width: number, order: number): Frame
	local frame = Theme.panelFrame(name)
	frame.LayoutOrder = order
	frame.Size = UDim2.new(0, width, 1, 0)
	frame.Parent = parent
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 12)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = frame
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = frame
	return frame
end

-- Dòng tiêu đề: chữ trái, chữ phải.
local function header(parent: Instance, order: number): (TextLabel, TextLabel)
	local row = Instance.new("Frame")
	row.Name = `Header{order}`
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 18)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.Parent = parent
	local left = Theme.label("Left", 15)
	left.Size = UDim2.new(0.6, 0, 0, 18)
	left.AutomaticSize = Enum.AutomaticSize.Y
	left.Parent = row
	local right = Theme.label("Right", 13)
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(0.4, 0, 0, 18)
	right.AutomaticSize = Enum.AutomaticSize.Y
	right.TextXAlignment = Enum.TextXAlignment.Right
	right.Parent = row
	return left, right
end

local function grid(parent: Instance, name: string, order: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.LayoutOrder = order
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = parent
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(CELL, CELL)
	layout.CellPadding = UDim2.fromOffset(GAP, GAP)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	return frame
end

local function button(parent: Instance, name: string, color: Color3, order: number): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.LayoutOrder = order
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.AutoButtonColor = true
	b.FontFace = Theme.font
	b.TextSize = 13
	b.TextColor3 = Theme.panel
	b.Size = UDim2.fromOffset(0, 30)
	b.AutomaticSize = Enum.AutomaticSize.X
	b.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = b
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 14)
	padding.PaddingRight = UDim.new(0, 14)
	padding.Parent = b
	return b
end

local function statRow(parent: Instance, order: number): (TextLabel, TextLabel)
	local row = Instance.new("Frame")
	row.Name = `Stat{order}`
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 16)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.Parent = parent
	local left = Theme.label("Left", 12, true)
	left.Size = UDim2.new(0.6, 0, 0, 16)
	left.AutomaticSize = Enum.AutomaticSize.Y
	left.Parent = row
	local right = Theme.label("Right", 12)
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.Size = UDim2.new(0.4, 0, 0, 16)
	right.TextXAlignment = Enum.TextXAlignment.Right
	right.Parent = row
	return left, right
end

local function stackAt(model: Model, selection: Selection?): Types.Stack?
	if selection == nil then
		return nil
	end
	if selection.area == "equip" then
		return model.inventory.equipment[selection.key]
	elseif selection.area == "cell" then
		return model.inventory.cells[selection.key]
	end
	local container = model.container
	return if container then container.items[selection.key] else nil
end

local function tierColor(index: number): Color3
	if index <= 1 then
		return Theme.blue
	elseif index == 2 then
		return Theme.stamina
	elseif index == 3 then
		return Theme.orange
	end
	return Theme.red
end

function LootScreen.create(parent: Instance, onSelect: (Selection) -> (), onAction: (Action) -> ()): Screen
	local gui = Instance.new("ScreenGui")
	gui.Name = "LootScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 20
	gui.Enabled = false
	Theme.freeMouse(gui)
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	-- Thu nhỏ cho vừa màn hình (cả màn thấp và hẹp), không cắt mất tiêu đề hay nút.
	local function rescale()
		local camera = workspace.CurrentCamera
		local size = if camera then camera.ViewportSize else Vector2.new(1600, 900)
		local fit = math.min(size.Y / FULL_HEIGHT, size.X / FULL_WIDTH)
		scale.Scale = math.clamp(fit, 0.35, 1.5)
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	local dim = Instance.new("Frame")
	dim.Name = "Dim"
	dim.Size = UDim2.fromScale(1, 1)
	dim.BackgroundColor3 = Color3.new(0, 0, 0)
	dim.BackgroundTransparency = 0.45
	dim.BorderSizePixel = 0
	dim.Parent = gui

	local row = Instance.new("Frame")
	row.Name = "Columns"
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.Size = UDim2.fromOffset(0, PANEL_HEIGHT)
	row.AutomaticSize = Enum.AutomaticSize.X
	row.BackgroundTransparency = 1
	row.Parent = gui
	local rowList = Instance.new("UIListLayout")
	rowList.FillDirection = Enum.FillDirection.Horizontal
	rowList.Padding = UDim.new(0, 10)
	rowList.SortOrder = Enum.SortOrder.LayoutOrder
	rowList.Parent = row

	-- Cột trái: trang bị và balo
	local left = column(row, "Inventory", LEFT_WIDTH, 1)
	local equipTitle = header(left, 1)
	local equipRow = grid(left, "Equipment", 2)
	local equipCells: { [string]: ItemCell.Cell } = {}
	for index, slot in { "backpack", "gun1", "gun2", "melee" } do
		local cell = ItemCell.create(equipRow, slot, CELL)
		cell.button.LayoutOrder = index
		cell.button.MouseButton1Click:Connect(function()
			onSelect({ area = "equip", key = slot })
		end)
		equipCells[slot] = cell
	end
	local bagTitle, bagCount = header(left, 3)
	local bagGrid = grid(left, "Backpack", 4)
	local bagCells: { ItemCell.Cell } = {}
	local weightLabel, weightValue = header(left, 5)
	weightLabel.TextSize = 12
	weightValue.TextSize = 12
	local weightTrack, weightFill = Theme.bar("Weight", 5, Theme.blue)
	weightTrack.LayoutOrder = 6
	weightTrack.Parent = left

	-- Cột giữa: thông tin món
	local middle = column(row, "Info", MIDDLE_WIDTH, 2)
	local nameLabel = Theme.label("Name", 17)
	nameLabel.LayoutOrder = 1
	nameLabel.Size = UDim2.new(1, 0, 0, 20)
	nameLabel.AutomaticSize = Enum.AutomaticSize.Y
	nameLabel.Parent = middle
	local kindLabel = Theme.label("Kind", 12, true)
	kindLabel.LayoutOrder = 2
	kindLabel.Size = UDim2.new(1, 0, 0, 14)
	kindLabel.AutomaticSize = Enum.AutomaticSize.Y
	kindLabel.Parent = middle
	-- Tác dụng khi dùng (A8): mỗi thứ món hồi một dòng, chỉ hiện dòng có giá trị.
	local EFFECTS = { "health", "stamina", "hunger", "thirst" }
	local effectRows: { [string]: { name: TextLabel, value: TextLabel } } = {}
	for index, effect in EFFECTS do
		local name, value = statRow(middle, 2 + index)
		effectRows[effect] = { name = name, value = value }
	end
	local countName, countValue = statRow(middle, 7)
	local weightName, weightStat = statRow(middle, 8)
	local valueName, valueStat = statRow(middle, 9)
	local extraName, extraStat = statRow(middle, 10)
	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.LayoutOrder = 11
	buttons.BackgroundTransparency = 1
	buttons.Size = UDim2.fromScale(1, 0)
	buttons.AutomaticSize = Enum.AutomaticSize.Y
	buttons.Parent = middle
	local buttonList = Instance.new("UIListLayout")
	buttonList.FillDirection = Enum.FillDirection.Horizontal
	buttonList.Wraps = true
	buttonList.Padding = UDim.new(0, 6)
	buttonList.SortOrder = Enum.SortOrder.LayoutOrder
	buttonList.Parent = buttons
	local takeButton = button(buttons, "Take", Theme.green, 1)
	local equipButton = button(buttons, "Equip", Theme.green, 2)
	local putButton = button(buttons, "Put", Theme.blue, 3)
	local unequipButton = button(buttons, "Unequip", Theme.blue, 4)
	local dropButton = button(buttons, "Drop", Theme.red, 5)
	local quickTitle = Theme.label("QuickTitle", 12, true)
	quickTitle.LayoutOrder = 8
	quickTitle.Size = UDim2.new(1, 0, 0, 14)
	quickTitle.AutomaticSize = Enum.AutomaticSize.Y
	quickTitle.Parent = middle
	local quickRow = Instance.new("Frame")
	quickRow.Name = "QuickRow"
	quickRow.LayoutOrder = 9
	quickRow.BackgroundTransparency = 1
	quickRow.Size = UDim2.new(1, 0, 0, 30)
	quickRow.Parent = middle
	local quickList = Instance.new("UIListLayout")
	quickList.FillDirection = Enum.FillDirection.Horizontal
	quickList.Padding = UDim.new(0, 6)
	quickList.SortOrder = Enum.SortOrder.LayoutOrder
	quickList.Parent = quickRow
	local quickButtons: { TextButton } = {}
	local quickKeys = { Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven }
	for i = 1, Config.quickSlots do
		local b = button(quickRow, `Quick{i}`, Theme.blue, i)
		b.Text = game:GetService("UserInputService"):GetStringForKeyCode(quickKeys[i])
		b.MouseButton1Click:Connect(function()
			onAction(`quick{i}` :: any)
		end)
		quickButtons[i] = b
	end
	local hint = Theme.label("Hint", 11, true)
	hint.LayoutOrder = 10
	hint.Size = UDim2.new(1, 0, 0, 14)
	hint.AutomaticSize = Enum.AutomaticSize.Y
	hint.Parent = middle

	takeButton.MouseButton1Click:Connect(function()
		onAction("take")
	end)
	equipButton.MouseButton1Click:Connect(function()
		onAction("equip")
	end)
	putButton.MouseButton1Click:Connect(function()
		onAction("put")
	end)
	unequipButton.MouseButton1Click:Connect(function()
		onAction("unequip")
	end)
	dropButton.MouseButton1Click:Connect(function()
		onAction("drop")
	end)

	-- Cột phải: vật chứa
	local right = column(row, "Container", LEFT_WIDTH - 66, 3)
	local containerTitle, containerCount = header(right, 1)
	local containerGrid = grid(right, "Items", 2)
	local containerCells: { ItemCell.Cell } = {}
	local takeAllButton = button(right, "TakeAll", Theme.blue, 3)
	takeAllButton.MouseButton1Click:Connect(function()
		onAction("take_all")
	end)

	local closeButton = button(gui, "Close", Theme.blue, 0)
	closeButton.AnchorPoint = Vector2.new(0.5, 0)
	closeButton.Position = UDim2.new(0.5, 0, 0.5, PANEL_HEIGHT / 2 + 10)
	closeButton.MouseButton1Click:Connect(function()
		onAction("close")
	end)

	local last: Model? = nil

	local function ensureCells(list: { ItemCell.Cell }, parentGrid: Frame, count: number, area: Area)
		while #list < count do
			local index = #list + 1
			local cell = ItemCell.create(parentGrid, `Cell{index}`, CELL)
			cell.button.LayoutOrder = index
			cell.button.MouseButton1Click:Connect(function()
				onSelect({ area = area, key = index })
			end)
			table.insert(list, cell)
		end
		for index, cell in list do
			cell.button.Visible = index <= count
		end
	end

	local function render(model: Model)
		last = model
		local selection = model.selection
		local function isSelected(area: Area, key: any): boolean
			return selection ~= nil and selection.area == area and selection.key == key
		end

		-- Trang bị và balo
		equipTitle.Text = Text.get("loot.equipment")
		for slot, cell in equipCells do
			cell.set(model.inventory.equipment[slot], EQUIP_PLACEHOLDER[slot])
			cell.setSelected(isSelected("equip", slot))
		end
		local used = 0
		for _ in model.inventory.cells do
			used += 1
		end
		bagTitle.Text = Text.get("loot.backpack")
		bagCount.Text = Text.get("loot.cells_used", { used = Text.number(used), total = Text.number(model.cells) })
		ensureCells(bagCells, bagGrid, model.cells, "cell")
		for index = 1, model.cells do
			bagCells[index].set(model.inventory.cells[index], nil)
			bagCells[index].setSelected(isSelected("cell", index))
		end
		local tierIndex, tier = Stamina.tierFor(model.weight, model.capacity, Movement.tiers)
		weightLabel.Text = Text.get("hud.weight_line", { tier = Text.get(tier.key) })
		weightLabel.TextColor3 = if tierIndex <= 1 then Theme.textDim else tierColor(tierIndex)
		weightValue.Text = Text.get("hud.weight_value", {
			current = Text.number(math.floor(model.weight * 10 + 0.5) / 10),
			capacity = Text.number(model.capacity),
		})
		weightFill.Size = UDim2.fromScale(math.clamp(model.weight / model.capacity, 0, 1), 1)
		weightFill.BackgroundColor3 = tierColor(tierIndex)

		-- Vật chứa
		local container = model.container
		right.Visible = container ~= nil
		if container then
			containerTitle.Text = Text.get(container.titleKey)
			containerCount.Text = Text.get("loot.item_count", { count = Text.number(#container.items) })
			local shown = math.max(#container.items, 8)
			ensureCells(containerCells, containerGrid, shown, "container")
			for index = 1, shown do
				containerCells[index].set(container.items[index], nil)
				containerCells[index].setSelected(isSelected("container", index))
			end
			takeAllButton.Text = Text.get("loot.take_all")
			takeAllButton.Visible = #container.items > 0
		end

		-- Thông tin món đang chọn
		local stack = stackAt(model, selection)
		local def = if stack then Items.byId[stack.id] else nil
		for _, child in middle:GetChildren() do
			if child:IsA("GuiObject") and child.Name ~= "Hint" then
				child.Visible = def ~= nil
			end
		end
		hint.Text = Text.get(if def then "loot.hint_selected" else "loot.hint_empty")
		closeButton.Text = Text.get("loot.close")
		if stack == nil or def == nil or selection == nil then
			return
		end
		nameLabel.Text = Text.get(def.nameKey)
		local use = def.use
		local amounts: { [string]: number? } = if use
			then { health = use.health, stamina = use.stamina, hunger = use.hunger, thirst = use.thirst }
			else {}
		for _, effect in EFFECTS do
			local rowLabels = effectRows[effect]
			local amount = amounts[effect]
			local rowFrame = rowLabels.name.Parent :: GuiObject
			rowFrame.Visible = amount ~= nil and amount > 0
			if amount and amount > 0 then
				rowLabels.name.Text = Text.get(`loot.effect_{effect}`)
				rowLabels.value.Text = Text.get("loot.effect_amount", { amount = Text.number(amount) })
			end
		end
		if use then
			kindLabel.Text = Text.get("loot.use_time", {
				kind = Text.get(`item_kind.{def.kind}`),
				seconds = Text.number(use.duration),
			})
		elseif def.stack > 1 then
			kindLabel.Text = Text.get("loot.stacks_to", {
				kind = Text.get(`item_kind.{def.kind}`),
				count = Text.number(def.stack),
			})
		else
			kindLabel.Text = Text.get(`item_kind.{def.kind}`)
		end
		countName.Text = Text.get("loot.stat_count")
		countValue.Text = Text.number(stack.count)
		weightName.Text = Text.get("loot.stat_weight")
		weightStat.Text =
			Text.get("loot.kg", { value = Text.number(math.floor(def.weight * stack.count * 100 + 0.5) / 100) })
		valueName.Text = Text.get("loot.stat_value")
		valueStat.Text = Text.number(math.floor(def.value * stack.count + 0.5))
		local gun = if def.weapon then Weapons.guns[def.weapon] else nil
		local extraRow = extraName.Parent :: GuiObject
		extraRow.Visible = gun ~= nil
		if gun then
			extraName.Text = Text.get("loot.stat_mag")
			extraStat.Text = Text.get("loot.mag_value", {
				mag = Text.number(stack.mag or 0),
				magazine = Text.number(gun.magazine),
			})
		end

		local inContainer = selection.area == "container"
		local hasContainer = container ~= nil
		local equippable = #Inventory.slotsFor(def.kind) > 0
		takeButton.Visible = inContainer
		takeButton.Text =
			Text.get("loot.take", { key = game:GetService("UserInputService"):GetStringForKeyCode(Enum.KeyCode.F) })
		equipButton.Visible = selection.area == "cell" and equippable
		equipButton.Text = Text.get("loot.equip")
		putButton.Visible = not inContainer and hasContainer
		putButton.Text = Text.get("loot.put")
		unequipButton.Visible = selection.area == "equip"
		unequipButton.Text = Text.get("loot.unequip")
		dropButton.Visible = not inContainer
		dropButton.Text = Text.get("loot.drop")
		local quick = def.use ~= nil and not inContainer
		quickTitle.Visible = quick
		quickRow.Visible = quick
		quickTitle.Text = Text.get("loot.quick_slot")
		for i, b in quickButtons do
			local assigned = model.inventory.quick[i] == def.id
			b.BackgroundColor3 = if assigned then Theme.orange else Theme.blue
		end
	end

	Text.onLanguageChanged(function()
		if last then
			render(last)
		end
	end)
	gui.Parent = parent

	return {
		gui = gui,
		setOpen = function(value: boolean)
			gui.Enabled = value
		end,
		render = render,
	}
end

return LootScreen
