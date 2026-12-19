--!strict
-- Màn xem thử bộ khung UI mẫu C (phiếu GĐ0.6): bày các mảnh theo đúng bố cục của bản vẽ
-- docs/design/ui-kit/mau-C-ban-ve.png để đặt cạnh nhau so từng chỗ. Chỉ KitPreviewController gọi, chỉ trong Studio.
-- Nhãn mô tả (tên khu, tên trạng thái) chỉ cho người làm game nên viết thẳng tiếng Anh (i18n-ignore);
-- chữ của game đi qua khóa chuỗi như màn thật.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Bar = require(script.Parent.Bar)
local Button = require(script.Parent.Button)
local Cell = require(script.Parent.Cell)
local Label = require(script.Parent.Label)
local Panel = require(script.Parent.Panel)
local Style = require(script.Parent.Style)
local Tokens = require(script.Parent.Tokens)

local Preview = {}

-- Bố cục theo px của bản vẽ (sân khấu rộng 1704). Hàng nút rộng hơn bản vẽ vì thêm cột "đang nhấn".
local BOARD_WIDTH = 1704
local ROW1_Y = 22
local ROW1_HEIGHT = 468
local ROW2_Y = ROW1_Y + ROW1_HEIGHT + 22
local ROW2_HEIGHT = 330
local BOARD_HEIGHT = ROW2_Y + ROW2_HEIGHT
local MARGIN = 24

local PAGE = "#10131A"
local BOX = "#171C28"
local CHROME_DIM = "#9AA6BA"
local SCENE = "#3D5236"
local SCENE_SKY = "#5D7A66"
local SCENE_FAR = "#33472F"
local LOOT_BG = "#1B241B"

local function hex(value: string): Color3
	return Color3.fromHex(value)
end

local function tier(index: number): Color3
	return hex(Style.tierColors(index)[1])
end

local function block(parent: Instance, name: string, color: string, corner: number?): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = hex(color)
	frame.BorderSizePixel = 0
	if corner then
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, corner)
		uiCorner.Parent = frame
	end
	frame.Parent = parent
	return frame
end

local function clear(parent: Instance, name: string): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

local function list(
	parent: Instance,
	direction: Enum.FillDirection,
	gap: number,
	vertical: Enum.VerticalAlignment?
): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = direction
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	if vertical then
		layout.VerticalAlignment = vertical
	end
	layout.Parent = parent
	return layout
end

local function pad(parent: Instance, x: number, y: number)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, x)
	padding.PaddingRight = UDim.new(0, x)
	padding.PaddingTop = UDim.new(0, y)
	padding.PaddingBottom = UDim.new(0, y)
	padding.Parent = parent
end

-- Nhãn cho người làm game (không phải chữ của game).
local function caption(parent: Instance, value: string, order: number?): Label.Label
	local label = Label.create({ name = "Caption", style = "small", color = hex(CHROME_DIM), parent = parent })
	label.setValue(value)
	label.instance.LayoutOrder = order or 0
	return label
end

local function text(parent: Instance, options: Label.Options, order: number?): Label.Label
	options.parent = parent
	local label = Label.create(options)
	label.instance.LayoutOrder = order or 0
	return label
end

local function item(nameKey: string, count: number?, tierIndex: number?): Cell.View
	return {
		nameKey = nameKey,
		count = count,
		tierColor = if tierIndex then tier(tierIndex) else nil,
	}
end

local function grid(parent: Instance, columns: number, size: number, order: number): Frame
	local frame = clear(parent, "Grid")
	frame.LayoutOrder = order
	local gap = Tokens.size.cellGap
	local rows = 2
	frame.Size = UDim2.fromOffset(columns * size + (columns - 1) * gap, rows * size + (rows - 1) * gap)
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.fromOffset(size, size)
	layout.CellPadding = UDim2.fromOffset(gap, gap)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	return frame
end

-- Một nhóm ô bấm chọn được: bấm ô nào thì viền màu nhấn chuyển sang ô đó (chuột và ngón tay).
local function selectable(cells: { Cell.Cell }, start: number?)
	local function choose(index: number)
		for i, cell in cells do
			cell.setSelected(i == index)
		end
	end
	for i, cell in cells do
		cell.activated:Connect(function()
			choose(i)
		end)
	end
	if start then
		choose(start)
	end
end

local function statusRow(
	parent: Instance,
	color: string,
	fraction: number,
	value: number?,
	width: number,
	order: number
)
	local size = Tokens.size
	local row = clear(parent, "Status")
	row.LayoutOrder = order
	row.Size = UDim2.fromOffset(width, size.barHeight)
	list(row, Enum.FillDirection.Horizontal, 8, Enum.VerticalAlignment.Center)
	local icon = block(row, "Icon", color, 4)
	icon.Size = UDim2.fromOffset(18, 18)
	icon.LayoutOrder = 1
	local numberWidth = if value then 28 + 8 else 0
	local bar = Bar.create({
		name = "Bar",
		color = hex(color),
		width = width - 18 - 8 - numberWidth,
		layoutOrder = 2,
		parent = row,
	})
	bar.set(fraction)
	if value then
		local number = text(row, {
			name = "Value",
			style = "stat",
			color = hex(Tokens.color.white),
			outline = true,
			xAlign = Enum.TextXAlignment.Right,
		}, 3)
		number.instance.AutomaticSize = Enum.AutomaticSize.None
		number.instance.Size = UDim2.fromOffset(28, size.barHeight)
		number.setValue(Text.number(value))
	end
	return row
end

-- Dòng hai đầu: chữ bên trái, số đậm bên phải (trọng lượng, dòng thông tin món).
local function pairRow(
	parent: Instance,
	width: number,
	leftKey: string,
	leftArgs: { [string]: any }?,
	rightKey: string?,
	rightArgs: { [string]: any }?,
	rightValue: string?,
	onScene: boolean,
	style: Tokens.TextStyleName,
	order: number
): Frame
	local row = clear(parent, "Pair")
	row.LayoutOrder = order
	row.Size = UDim2.fromOffset(width, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	local layout = list(row, Enum.FillDirection.Horizontal, 8, Enum.VerticalAlignment.Center)
	layout.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
	local textColor = if onScene then hex(Tokens.color.white) else hex(Tokens.color.frameText)
	local dimColor = if onScene then hex(Tokens.color.white) else hex(Tokens.color.frameTextDim)
	text(row, { name = "Left", style = style, key = leftKey, args = leftArgs, color = dimColor, outline = onScene }, 1)
	local right = text(row, {
		name = "Right",
		style = style,
		bold = true,
		key = rightKey,
		args = rightArgs,
		color = textColor,
		outline = onScene,
		xAlign = Enum.TextXAlignment.Right,
	}, 2)
	if rightValue then
		right.setValue(rightValue)
	end
	return row
end

-- Hàng 1, trái: HUD trong trận trên một cảnh game giả (trời, rừng xa, đất).
local function buildHud(board: Frame)
	local size = Tokens.size
	caption(board, "IN RAID · HUD OVER A GAME SCENE").instance.Position = UDim2.fromOffset(0, 0) -- i18n-ignore: nhãn xem thử

	local scene = block(board, "Scene", SCENE, 10)
	scene.Position = UDim2.fromOffset(0, ROW1_Y)
	scene.Size = UDim2.fromOffset(830, ROW1_HEIGHT)
	scene.ClipsDescendants = true
	local sky = block(scene, "Sky", SCENE_SKY)
	sky.Size = UDim2.new(1, 0, 0, 150)
	local far = block(scene, "Far", SCENE_FAR)
	far.Position = UDim2.fromOffset(0, 150)
	far.Size = UDim2.new(1, 0, 0, 40)

	-- Đồng hồ rút giữa trên.
	local timer = Instance.new("Frame")
	timer.Name = "Timer"
	timer.AnchorPoint = Vector2.new(0.5, 0)
	timer.Position = UDim2.new(0.5, 0, 0, 16)
	timer.AutomaticSize = Enum.AutomaticSize.XY
	Panel.decorate(timer, size.panelCorner)
	pad(timer, 18 + size.stroke, 8 + size.stroke)
	local timerList = list(timer, Enum.FillDirection.Vertical, 3)
	timerList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	timer.Parent = scene
	text(timer, {
		name = "Label",
		style = "small",
		key = "raid.extracting",
		color = hex(Tokens.color.frameTextDim),
		xAlign = Enum.TextXAlignment.Center,
	}, 1)
	local clock = text(timer, {
		name = "Clock",
		style = "timer",
		color = hex(Tokens.color.white),
		outline = true,
		xAlign = Enum.TextXAlignment.Center,
	}, 2)
	clock.setValue(Text.fixed(6.4, 1))

	-- Bảng trạng thái góc dưới trái: máu, thể lực, đói và khát, trọng lượng.
	local status = clear(scene, "Status")
	status.AnchorPoint = Vector2.new(0, 1)
	status.Position = UDim2.new(0, 16, 1, -16)
	status.Size = UDim2.fromOffset(258, 0)
	status.AutomaticSize = Enum.AutomaticSize.Y
	list(status, Enum.FillDirection.Vertical, 7)
	statusRow(status, Tokens.bar.health, 0.72, 72, 258, 1)
	statusRow(status, Tokens.bar.stamina, 0.55, 55, 258, 2)
	local two = clear(status, "HungerThirst")
	two.LayoutOrder = 3
	two.Size = UDim2.fromOffset(258, size.barHeight)
	list(two, Enum.FillDirection.Horizontal, 10)
	statusRow(two, Tokens.bar.hunger, 0.64, nil, 124, 1)
	statusRow(two, Tokens.bar.thirst, 0.22, nil, 124, 2)
	pairRow(
		status,
		258,
		"hud.weight_line",
		{ tier = Text.get("hud.weight_tier.light") },
		"hud.weight_value",
		{ current = Text.fixed(12.5, 1), capacity = Text.number(45) },
		nil,
		true,
		"small",
		4
	)
	local weight = Bar.create({
		name = "Weight",
		color = hex(Tokens.bar.weight),
		height = 12,
		layoutOrder = 5,
		parent = status,
	})
	weight.set(0.28)

	-- Ô dùng nhanh giữa dưới: 4 đến 7, ô 5 đang chọn, ô 7 trống.
	local quick = clear(scene, "Quick")
	quick.AnchorPoint = Vector2.new(0.5, 1)
	quick.Position = UDim2.new(0.5, 0, 1, -16)
	quick.Size = UDim2.fromOffset(4 * size.cellQuick + 3 * size.cellGap, size.cellQuick)
	list(quick, Enum.FillDirection.Horizontal, size.cellGap)
	local quickItems: { Cell.View? } = {
		item("item.med_bandage.name", 2),
		item("item.item_energy_drink.name", 2),
		item("item.item_canned_food.name", 1),
	}
	local quickCells: { Cell.Cell } = {}
	for i = 1, 4 do
		local cell = Cell.create({ name = `Quick{i + 3}`, width = size.cellQuick, layoutOrder = i, parent = quick })
		cell.setCornerValue(tostring(i + 3))
		cell.set(quickItems[i])
		table.insert(quickCells, cell)
	end
	selectable(quickCells, 2)

	-- Số đạn góc dưới phải.
	local ammo = clear(scene, "Ammo")
	ammo.AnchorPoint = Vector2.new(1, 1)
	ammo.Position = UDim2.new(1, -16, 1, -16)
	ammo.AutomaticSize = Enum.AutomaticSize.XY
	local ammoList = list(ammo, Enum.FillDirection.Vertical, 4)
	ammoList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	text(ammo, {
		name = "Gun",
		style = "note",
		key = "item.wpn_rifle_sample.name",
		color = hex(Tokens.color.white),
		outline = true,
		xAlign = Enum.TextXAlignment.Right,
	}, 1)
	local count = clear(ammo, "Count")
	count.LayoutOrder = 2
	count.AutomaticSize = Enum.AutomaticSize.XY
	list(count, Enum.FillDirection.Horizontal, 6, Enum.VerticalAlignment.Bottom)
	local mag = text(count, { name = "Mag", style = "number", color = hex(Tokens.color.white), outline = true }, 1)
	mag.setValue(Text.number(24))
	text(count, {
		name = "Reserve",
		style = "title",
		key = "hud.ammo_reserve",
		args = { count = Text.number(60) },
		color = hex("#E3E9F5"),
		outline = true,
	}, 2)
end

-- Hàng 1, phải: màn lục đồ với ba bảng (trang bị và balo, thông tin món, vật chứa).
local function buildLoot(board: Frame)
	local size = Tokens.size
	local x = 830 + 22
	local captionLabel = caption(board, "LOOT · BACKPACK LEFT, ITEM INFO MIDDLE, CONTAINER RIGHT") -- i18n-ignore: nhãn xem thử
	captionLabel.instance.Position = UDim2.fromOffset(x, 0)

	local loot = block(board, "Loot", LOOT_BG, 10)
	loot.Position = UDim2.fromOffset(x, ROW1_Y)
	loot.Size = UDim2.fromOffset(BOARD_WIDTH - x, ROW1_HEIGHT)
	local inner = ROW1_HEIGHT - 28

	-- Bảng 1: trang bị và balo.
	local gear = Panel.create({
		name = "Gear",
		size = UDim2.fromOffset(366, inner),
		titleKey = "loot.equipment",
		parent = loot,
	})
	gear.instance.Position = UDim2.fromOffset(14, 14)
	list(gear.content, Enum.FillDirection.Vertical, 10)
	local equip = clear(gear.content, "Equip")
	equip.LayoutOrder = 1
	equip.Size = UDim2.fromOffset(4 * size.cellEquipWidth + 3 * size.cellGap, size.cell + 2)
	list(equip, Enum.FillDirection.Horizontal, size.cellGap)
	local slots: { { key: string, view: Cell.View? } } = {
		{ key = "loot.slot.backpack", view = item("item.gear_backpack_sample.name") },
		{ key = "loot.slot.gun1", view = item("item.wpn_rifle_sample.name") },
		{ key = "loot.slot.gun2", view = nil },
		{ key = "loot.slot.melee", view = item("item.wpn_knife.name") },
	}
	for i, slot in slots do
		local cell = Cell.create({
			name = `Equip{i}`,
			width = size.cellEquipWidth,
			height = size.cell,
			layoutOrder = i,
			parent = equip,
		})
		cell.setCornerKey(slot.key)
		cell.set(slot.view)
	end
	local header = clear(gear.content, "BackpackHeader")
	header.LayoutOrder = 2
	header.Size = UDim2.fromScale(1, 0)
	header.AutomaticSize = Enum.AutomaticSize.Y
	local headerList = list(header, Enum.FillDirection.Horizontal, 8, Enum.VerticalAlignment.Center)
	headerList.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
	text(header, {
		name = "Title",
		style = "heading",
		key = "loot.backpack",
		color = hex(Tokens.color.white),
		outline = true,
	}, 1)
	text(header, {
		name = "Note",
		style = "note",
		key = "loot.cells_used",
		args = { used = Text.number(9), total = Text.number(20) },
		color = hex(Tokens.color.frameTextDim),
		xAlign = Enum.TextXAlignment.Right,
	}, 2)
	local bag = grid(gear.content, 5, size.cell, 3)
	local bagItems: { Cell.View? } = {
		item("item.ammo_rifle_sample.name", 120, 2),
		item("item.ammo_rifle_sample.name", 30, 2),
		item("item.med_bandage.name", 2, 1),
		item("item.item_energy_drink.name", 2, 1),
		item("item.item_parts.name", nil, 3),
		item("item.item_meat.name", nil, 1),
		item("item.item_canned_food.name", nil, 1),
		item("item.item_water_bottle.name", nil, 1),
		item("item.item_old_watch.name", nil, 4),
	}
	local bagCells: { Cell.Cell } = {}
	for i = 1, 10 do
		local cell = Cell.create({ name = `Bag{i}`, layoutOrder = i, parent = bag })
		cell.set(bagItems[i])
		table.insert(bagCells, cell)
	end
	selectable(bagCells)
	pairRow(
		gear.content,
		366 - 2 * (size.stroke + size.panelPadding),
		"hud.weight_line",
		{ tier = Text.get("hud.weight_tier.light") },
		"hud.weight_value",
		{ current = Text.fixed(12.5, 1), capacity = Text.number(45) },
		nil,
		false,
		"small",
		4
	)
	local weight =
		Bar.create({ name = "Weight", color = hex(Tokens.bar.weight), layoutOrder = 5, parent = gear.content })
	weight.set(0.28)
	-- Hai ô an toàn (không mất khi chết) và chú thích bên phải, như bản vẽ.
	local safe = clear(gear.content, "Safe")
	safe.LayoutOrder = 6
	safe.Size = UDim2.fromOffset(366 - 2 * (size.stroke + size.panelPadding), size.cell)
	list(safe, Enum.FillDirection.Horizontal, size.cellGap, Enum.VerticalAlignment.Center)
	local safeViews: { Cell.View? } = { item("item.ammo_rifle_sample.name", 60, 2), nil }
	for i = 1, 2 do
		local cell = Cell.create({ name = `Safe{i}`, layoutOrder = i, parent = safe })
		cell.set(safeViews[i])
	end
	local safeHint = text(safe, {
		name = "Hint",
		style = "small",
		key = "loot.safe_hint",
		color = hex(Tokens.color.frameTextDim),
		wrap = true,
	}, 3)
	safeHint.instance.AutomaticSize = Enum.AutomaticSize.Y
	safeHint.instance.Size = UDim2.new(1, -(2 * size.cell + 2 * size.cellGap + 4), 0, 0)

	-- Bảng 2: thông tin món đang chọn.
	local cardWidth = BOARD_WIDTH - x - 28 - 366 - 230 - 24
	local card = Panel.create({ name = "Card", size = UDim2.fromOffset(cardWidth, inner), parent = loot })
	card.instance.Position = UDim2.fromOffset(14 + 366 + 12, 14)
	list(card.content, Enum.FillDirection.Vertical, 0)
	local pic =
		Cell.create({ name = "Picture", width = cardWidth - 2 * (size.stroke + size.panelPadding), height = 120 })
	pic.instance.LayoutOrder = 1
	pic.instance.Interactable = false
	pic.set(item("item.med_bandage.name"))
	pic.instance.Parent = card.content
	local gapAfterPic = clear(card.content, "Gap")
	gapAfterPic.LayoutOrder = 2
	gapAfterPic.Size = UDim2.fromOffset(1, 12)
	local name = text(card.content, {
		name = "Name",
		style = "title",
		key = "item.med_bandage.name",
		color = hex(Tokens.color.white),
		outline = true,
		wrap = true,
	}, 3)
	name.instance.AutomaticSize = Enum.AutomaticSize.Y
	name.instance.Size = UDim2.fromScale(1, 0)
	local sub = text(card.content, {
		name = "Sub",
		style = "note",
		key = "loot.use_time",
		args = { kind = Text.get("item_kind.med"), seconds = Text.number(3) },
		color = hex(Tokens.color.frameTextDim),
		wrap = true,
	}, 4)
	sub.instance.AutomaticSize = Enum.AutomaticSize.Y
	sub.instance.Size = UDim2.fromScale(1, 0)
	local stats = {
		{ "loot.stat_count", Text.number(1) },
		{ "loot.stat_weight", Text.get("loot.kg", { value = Text.fixed(0.2, 1) }) },
		{ "loot.stat_value", Text.number(45) },
	}
	for i, stat in stats do
		local line = block(card.content, "Line", Tokens.color.frameLine)
		line.BackgroundTransparency = Tokens.color.frameLineTransparency
		line.Size = UDim2.new(1, 0, 0, 1)
		line.LayoutOrder = 4 + i * 2
		local row = pairRow(
			card.content,
			cardWidth - 2 * (size.stroke + size.panelPadding),
			stat[1],
			nil,
			nil,
			nil,
			stat[2],
			false,
			"body",
			5 + i * 2
		)
		local rowPad = Instance.new("UIPadding")
		rowPad.PaddingTop = UDim.new(0, 7)
		rowPad.PaddingBottom = UDim.new(0, 7)
		rowPad.Parent = row
	end
	local gapBeforeButton = clear(card.content, "Gap")
	gapBeforeButton.LayoutOrder = 20
	gapBeforeButton.Size = UDim2.fromOffset(1, 14)
	Button.create({
		name = "Take",
		variant = "primary",
		key = "common.take",
		keyHint = "F",
		layoutOrder = 21,
		parent = card.content,
	})

	-- Bảng 3: vật chứa (xác lính).
	local container = Panel.create({
		name = "Container",
		size = UDim2.fromOffset(230, inner),
		titleKey = "container.soldier_body",
		noteKey = "loot.item_count",
		noteArgs = { count = Text.number(3) },
		parent = loot,
	})
	container.instance.Position = UDim2.fromOffset(14 + 366 + 12 + cardWidth + 12, 14)
	list(container.content, Enum.FillDirection.Vertical, 14)
	local box = grid(container.content, 3, size.cell, 1)
	local boxItems: { Cell.View? } = {
		item("item.wpn_rifle_sample.name", nil, 3),
		item("item.ammo_rifle_sample.name", 22, 2),
		item("item.med_bandage.name", 1, 1),
	}
	local boxCells: { Cell.Cell } = {}
	for i = 1, 6 do
		local cell = Cell.create({ name = `Box{i}`, layoutOrder = i, parent = box })
		cell.set(boxItems[i])
		table.insert(boxCells, cell)
	end
	selectable(boxCells, 3)
	Button.create({
		name = "TakeAll",
		variant = "secondary",
		key = "loot.take_all",
		layoutOrder = 2,
		parent = container.content,
	})
end

local function chromeBox(board: Frame, name: string, x: number, width: number, title: string): Frame
	local frame = block(board, name, BOX, 10)
	frame.Position = UDim2.fromOffset(x, ROW2_Y)
	frame.Size = UDim2.fromOffset(width, ROW2_HEIGHT)
	pad(frame, 18, 16)
	list(frame, Enum.FillDirection.Vertical, 10)
	caption(frame, title, 0)
	return frame
end

-- Hàng 2, trái: bốn loại nút × bốn trạng thái. Cột đầu là nút thật (rê chuột, nhấn, chạm được).
local function buildButtons(board: Frame): number
	local width = 600
	local frame = chromeBox(board, "Buttons", 0, width, "BUTTONS · LIVE, HOVER, PRESS, DISABLED") -- i18n-ignore: nhãn xem thử
	local rows: { { variant: Tokens.ButtonVariant, key: string, hint: string?, name: string } } = {
		{ variant = "primary", key = "common.take", hint = "F", name = "primary" },
		{ variant = "secondary", key = "loot.take_all", name = "secondary" },
		{ variant = "danger", key = "loot.drop", name = "danger" },
		{ variant = "neutral", key = "common.cancel", name = "neutral" },
	}
	-- Cột 1 là nút thật (theo chuột và ngón tay); các cột sau giữ cố định một trạng thái.
	local states: { Style.ButtonState } = { "idle", "hover", "press", "disabled" }
	for i, spec in rows do
		local row = clear(frame, spec.name)
		row.LayoutOrder = i
		row.Size = UDim2.new(1, 0, 0, Tokens.size.buttonHeight + Tokens.size.buttonLip)
		list(row, Enum.FillDirection.Horizontal, 10)
		for j = 1, 4 do
			local button = Button.create({
				name = `State{j}`,
				variant = spec.variant,
				key = spec.key,
				keyHint = if j == 1 then spec.hint else nil,
				minWidth = 118,
				layoutOrder = j,
				parent = row,
			})
			local state: Style.ButtonState = states[j]
			if state == "disabled" then
				button.setEnabled(false)
			elseif state ~= "idle" then
				button.forceState(state :: Style.ButtonState)
			end
		end
		caption(row, spec.name, 5)
	end
	local long = clear(frame, "Long")
	long.LayoutOrder = 10
	long.Size = UDim2.new(1, 0, 0, Tokens.size.buttonHeight + Tokens.size.buttonLip)
	Button.create({ name = "LongText", variant = "primary", key = "loot.hint_empty", parent = long })
	return width
end

-- Hàng 2, giữa: các trạng thái của ô đồ, và một hàng ô bấm chọn được.
local function buildCells(board: Frame, x: number): number
	local size = Tokens.size
	local width = 520
	local frame = chromeBox(board, "Cells", x, width, "ITEM CELLS · STATES") -- i18n-ignore: nhãn xem thử
	local row = clear(frame, "States")
	row.LayoutOrder = 1
	row.Size = UDim2.new(1, 0, 0, size.cell + 30)
	list(row, Enum.FillDirection.Horizontal, 10)
	local specs: { { name: string, view: Cell.View?, hover: boolean?, selected: boolean?, locked: boolean? } } = {
		{ name = "empty" },
		{ name = "filled", view = item("item.item_canned_food.name", nil, 1) },
		{ name = "stacked", view = item("item.ammo_rifle_sample.name", 120, 2) },
		{ name = "hover", view = item("item.item_water_bottle.name", nil, 1), hover = true },
		{ name = "selected", view = item("item.item_old_watch.name", nil, 4), selected = true },
		{ name = "locked", locked = true },
	}
	for i, spec in specs do
		local column = clear(row, spec.name)
		column.LayoutOrder = i
		column.Size = UDim2.fromOffset(70, size.cell + 30)
		local columnList = list(column, Enum.FillDirection.Vertical, 6)
		columnList.HorizontalAlignment = Enum.HorizontalAlignment.Center
		local cell = Cell.create({ name = "Cell", layoutOrder = 1, parent = column })
		cell.set(spec.view)
		if spec.hover then
			cell.forceHover(true)
		end
		cell.setSelected(spec.selected == true)
		cell.setLocked(spec.locked == true)
		caption(column, spec.name, 2)
	end
	caption(frame, "Tier strips use the 7 tier colours chosen on 19/12 (tier 7 is a rainbow gradient).", 2) -- i18n-ignore: nhãn xem thử
	caption(frame, "Tap or click a cell: the red frame moves to it.", 3) -- i18n-ignore: nhãn xem thử
	local live = clear(frame, "Live")
	live.LayoutOrder = 4
	live.Size = UDim2.new(1, 0, 0, size.cell + 8)
	list(live, Enum.FillDirection.Horizontal, size.cellGap)
	local liveCells: { Cell.Cell } = {}
	for i = 1, 6 do
		local cell = Cell.create({ name = `Live{i}`, layoutOrder = i, parent = live })
		cell.set(if i <= 5 then item("item.med_bandage.name", i, i) else nil)
		table.insert(liveCells, cell)
	end
	selectable(liveCells, 1)
	return width
end

-- Hàng 2, phải: màu và các cỡ chữ.
local function buildType(board: Frame, x: number)
	local width = BOARD_WIDTH - x
	local frame = chromeBox(board, "Type", x, width, "COLOURS AND TEXT · " .. Tokens.combo) -- i18n-ignore: nhãn xem thử
	local swatches = clear(frame, "Swatches")
	swatches.LayoutOrder = 1
	swatches.Size = UDim2.new(1, 0, 0, 28)
	list(swatches, Enum.FillDirection.Horizontal, 8)
	local colors = {
		Tokens.color.frameTop,
		Tokens.color.frameBottom,
		Tokens.color.cell,
		Tokens.color.outline,
		Tokens.color.accent,
		Tokens.button.primary.bottom,
		Tokens.button.secondary.bottom,
		Tokens.button.danger.bottom,
		Tokens.button.neutral.bottom,
		Tokens.bar.health,
		Tokens.bar.stamina,
		Tokens.bar.hunger,
		Tokens.bar.thirst,
	}
	for i, value in colors do
		local swatch = block(swatches, `Swatch{i}`, value, 6)
		swatch.LayoutOrder = i
		swatch.Size = UDim2.fromOffset(28, 28)
		local stroke = Instance.new("UIStroke")
		stroke.Color = hex("#FFFFFF")
		stroke.Transparency = 0.72
		stroke.Thickness = 1
		stroke.Parent = swatch
	end
	text(frame, {
		name = "Display",
		style = "display",
		key = "raid.extracted_title",
		color = hex(Tokens.color.white),
		outline = true,
	}, 2)
	text(frame, { name = "Heading", style = "heading", key = "loot.backpack", color = hex(Tokens.color.white) }, 3)
	local body = text(frame, {
		name = "Body",
		style = "body",
		key = "data.load_failed",
		color = hex(Tokens.color.white),
		wrap = true,
	}, 4)
	body.instance.AutomaticSize = Enum.AutomaticSize.Y
	body.instance.Size = UDim2.fromScale(1, 0)
	text(frame, {
		name = "Small",
		style = "small",
		key = "loot.use_time",
		args = { kind = Text.get("item_kind.med"), seconds = Text.number(3) },
		color = hex(CHROME_DIM),
	}, 5)
end

-- Dựng cả màn xem thử. Trả về ScreenGui (chưa gắn vào PlayerGui).
function Preview.create(onClose: () -> ()): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = "KitPreview"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 500

	local page = block(gui, "Page", PAGE)
	page.Size = UDim2.fromScale(1, 1)
	page.Active = true

	-- Bảng xem thử giữ kích thước bản vẽ, thu nhỏ cho vừa màn hình (không phóng to quá 1).
	local board = clear(page, "Board")
	board.AnchorPoint = Vector2.new(0.5, 0.5)
	board.Position = UDim2.fromScale(0.5, 0.5)
	board.Size = UDim2.fromOffset(BOARD_WIDTH, BOARD_HEIGHT)
	local fit = Instance.new("UIScale")
	fit.Parent = board
	local function refit()
		local camera = workspace.CurrentCamera
		local viewport = if camera then camera.ViewportSize else Vector2.new(1920, 1080)
		fit.Scale = math.min(
			1,
			(viewport.X - MARGIN * 2) / BOARD_WIDTH,
			(viewport.Y - MARGIN * 2 - Tokens.size.buttonHeight) / BOARD_HEIGHT
		)
	end
	refit()
	local camera = workspace.CurrentCamera
	if camera then
		local connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(refit)
		gui.Destroying:Connect(function()
			connection:Disconnect()
		end)
	end

	buildHud(board)
	buildLoot(board)
	local buttonsWidth = buildButtons(board)
	local cellsX = buttonsWidth + 22
	local cellsWidth = buildCells(board, cellsX)
	buildType(board, cellsX + cellsWidth + 22)

	local close = Button.create({ name = "Close", variant = "neutral", key = "loot.close", parent = page })
	close.instance.AnchorPoint = Vector2.new(1, 0)
	close.instance.Position = UDim2.new(1, -MARGIN, 0, 12)
	close.activated:Connect(onClose)

	return gui
end

return Preview
