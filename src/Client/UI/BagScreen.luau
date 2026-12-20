--!strict
-- Màn túi đồ và lục đồ (GĐ1.1 đợt 2). Dựng theo bản vẽ GĐ1.6 đã duyệt 19/12/2026 (docs/design/GD1/):
--   bản 1a, 1b (túi đồ, các trạng thái), 1c (điện thoại, chữ dài), 2a, 2b (lục đồ, các loại vật chứa).
-- Máy tính, 1600 × 900 ở UIScale 1: ba bảng cao 650. Trái là túi của mình (6 ô trang bị, balo, trọng lượng,
-- ô an toàn); giữa là món đang chọn; phải là vật đang lục, hoặc chỗ vứt khi không mở gì. Dưới giữa là hàng
-- ô dùng nhanh 4 đến 7 (kéo món vào để gán), dưới trái là dòng phím (chỉ khi có bàn phím), trên phải nút Đóng.
-- Điện thoại (màn hẹp hơn 1100 sau UIScale): hai bảng, thông tin món là thẻ nhỏ cạnh ô vừa chạm.
-- Màn không đổi túi đồ: mọi thao tác báo Controller (callbacks), server làm và gửi túi đồ mới về.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local BagView = require(ReplicatedStorage.Shared.Util.BagView)
local Combat = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)
local BagDrag = require(script.Parent.BagDrag)
local BagInfo = require(script.Parent.BagInfo)
local Bar = require(script.Parent.Kit.Bar)
local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Style = require(script.Parent.Kit.Style)
local SplitDialog = require(script.Parent.SplitDialog)
local Tokens = require(script.Parent.Kit.Tokens)

export type Area = BagView.Area
export type Ref = { area: Area, key: any }

export type ContainerView = {
	titleKey: string,
	items: { Types.Stack },
	target: Instance?,
	opening: boolean?, -- đang chờ mở (đổi sang vật chứa chưa lục)
}

-- Một thứ lục được ở gần (hàng thẻ trên bảng phải, bản vẽ 2a chú thích 1).
export type Tab = { target: Instance, titleKey: string }

export type Model = {
	inventory: Types.Inventory,
	cells: number,
	capacity: number,
	weight: number,
	container: ContainerView?,
	tabs: { Tab },
	selection: Ref?,
}

export type Callbacks = {
	select: (Ref?) -> (),
	action: (name: BagView.ActionName, ref: Ref) -> (),
	move: (from: Ref, to: Area, toKey: any) -> (),
	split: (from: Ref, count: number, to: Area?, toKey: any) -> (),
	quickMove: (Ref) -> (),
	drop: (Ref) -> (),
	setQuick: (slot: number, id: string?) -> (),
	takeAll: () -> (),
	openTab: (Instance) -> (),
	close: () -> (),
}

export type Screen = {
	gui: ScreenGui,
	setOpen: (boolean) -> (),
	render: (Model) -> (),
	openSplit: (Ref) -> (),
}

-- Chỗ thả của kéo thả: một ô (vị trí trong túi hay vật chứa), một ô dùng nhanh, hoặc cả một vùng.
-- kind: "cell" | "quick" | "zone"; zone: "drop" | "container" | "bag". Chuỗi trơn vì luau-lsp nới hợp
-- các chuỗi cố định trong bảng thành string.
type Target = {
	kind: string,
	area: Area?,
	key: any,
	zone: string?,
	active: boolean,
}

type Slot = { cell: Cell.Cell, target: Target }

local COLUMNS = 5
local LEFT_WIDTH = 368
local MIDDLE_WIDTH = 300
local RIGHT_WIDTH = 368
local GAP = 16
local PANEL_MAX = 650
local PANEL_MIN = 300
local TOP = 60
local BOTTOM = 110 -- chỗ cho hàng ô dùng nhanh
local COMPACT_BELOW = 1100 -- bề rộng (sau UIScale) dưới mức này thì dùng bố cục điện thoại
local DOUBLE_CLICK = 0.35
local EQUIP_TOP = { "head", "armor", "backpack", "melee" }
local EQUIP_GUNS = { "gun1", "gun2" }
local WEAR_KINDS = { armor = true, helmet = true, headgear = true, backpack = true }
-- Màu thanh trọng lượng theo bốn mức (bản vẽ 1b khung 6): trắng, vàng, cam, đỏ.
local WEIGHT_COLORS = { Tokens.bar.weight, Tokens.bar.stamina, Tokens.bar.hunger, Tokens.bar.health }

local BagScreen = {}

local function sameRef(a: Ref?, b: Ref?): boolean
	return a ~= nil and b ~= nil and a.area == b.area and a.key == b.key
end

local function tierColors(rank: number?): { Color3 }?
	if rank == nil then
		return nil
	end
	local colors: { Color3 } = {}
	for _, hex in Style.tierColors(math.clamp(math.floor(rank), 1, Tokens.tierCount)) do
		table.insert(colors, Color3.fromHex(hex))
	end
	return colors
end

local function magazineOf(def: Types.ItemDef): number?
	local gun = if def.weapon then Weapons.guns[def.weapon] else nil
	return if gun then gun.magazine else nil
end

-- Ô đồ của một chồng (BagView.cell + màu bậc).
function BagScreen.viewOf(stack: Types.Stack?): Cell.View?
	if stack == nil then
		return nil
	end
	local def = Items.byId[stack.id]
	if def == nil then
		return nil
	end
	local info = BagView.cell(def, stack, magazineOf(def))
	local ratio = info.ratio
	return {
		nameKey = info.nameKey,
		-- Ảnh món khi luồng model đã tải icon lên Roblox (Contracts/Assets iconId); chưa có thì ô hiện tên ngắn.
		image = Spawner.icon(def.model or def.id),
		count = info.count,
		countText = if ratio
			then Text.get("bag.ratio_short", { value = Text.number(ratio.value), max = Text.number(ratio.max) })
			else nil,
		tierColors = tierColors(info.rank),
		chip = info.chip,
		chipColors = tierColors(info.chip),
		tagged = info.locked,
		wear = info.wear,
	}
end

local function frame(name: string, order: number, parent: Instance): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.LayoutOrder = order
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(1, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.Parent = parent
	return f
end

local function listLayout(parent: Instance, gap: number, horizontal: boolean?): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	layout.Parent = parent
	return layout
end

-- Dòng tiêu đề của một phần: tiêu đề trắng có viền chữ bên trái, chữ phụ bên phải (xuống dòng khi chữ dài).
local function header(parent: Instance, order: number, titleKey: string?): (Label.Label, Label.Label)
	local row = frame(`Header{order}`, order, parent)
	local layout = listLayout(row, 6, true)
	layout.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Wraps = true
	local title = Label.create({
		name = "Title",
		style = "heading",
		key = titleKey,
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
		parent = row,
	})
	title.instance.LayoutOrder = 1
	local note = Label.create({
		name = "Note",
		style = "note",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		xAlign = Enum.TextXAlignment.Right,
		parent = row,
	})
	note.instance.LayoutOrder = 2
	return title, note
end

-- Bảng có nội dung cuộn dọc; thanh cuộn nằm trong lề phải của bảng nên không che ô.
local function scrollingPanel(name: string, width: number, parent: Instance): (Panel.Panel, ScrollingFrame)
	local panel = Panel.create({ name = name, size = UDim2.fromOffset(width, PANEL_MAX), parent = parent })
	panel.content.AutomaticSize = Enum.AutomaticSize.None
	panel.content.Size = UDim2.fromScale(1, 1)
	local scroller = Instance.new("ScrollingFrame")
	scroller.Name = "Scroll"
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.Size = UDim2.new(1, Tokens.size.panelPadding - 2, 1, 0)
	scroller.CanvasSize = UDim2.new()
	scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroller.ScrollingDirection = Enum.ScrollingDirection.Y
	scroller.ScrollBarThickness = 6
	scroller.ScrollBarImageColor3 = Color3.fromHex(Tokens.color.outline)
	scroller.VerticalScrollBarInset = Enum.ScrollBarInset.None
	scroller.Parent = panel.content
	local inner = Instance.new("UIPadding")
	inner.PaddingRight = UDim.new(0, Tokens.size.panelPadding - 2)
	inner.PaddingBottom = UDim.new(0, 8)
	inner.Parent = scroller
	listLayout(scroller, Tokens.size.panelHeaderGap)
	return panel, scroller
end

function BagScreen.create(playerGui: PlayerGui, callbacks: Callbacks): Screen
	local size = Tokens.size
	local model: Model? = nil
	local compact = false
	local lastClick: { ref: Ref, at: number }? = nil

	local gui = Instance.new("ScreenGui")
	gui.Name = "BagScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 20
	gui.Enabled = false
	gui.Parent = playerGui
	local uiScale = Scale.attach(gui)

	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BackgroundTransparency = 0.5
	backdrop.BorderSizePixel = 0
	backdrop.Active = true
	backdrop.Parent = gui

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Parent = gui

	-- Ba bảng nằm giữa màn.
	local row = Instance.new("Frame")
	row.Name = "Panels"
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.new(0.5, 0, 0, TOP)
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Size = UDim2.fromOffset(0, 0)
	row.Parent = root
	listLayout(row, GAP, true)

	local leftPanel, leftScroll = scrollingPanel("Bag", LEFT_WIDTH, row)
	leftPanel.instance.LayoutOrder = 1
	local middlePanel, middleScroll = scrollingPanel("Item", MIDDLE_WIDTH, row)
	middlePanel.instance.LayoutOrder = 2
	local rightPanel, rightScroll = scrollingPanel("Other", RIGHT_WIDTH, row)
	rightPanel.instance.LayoutOrder = 3
	local contentWidth = LEFT_WIDTH - (size.stroke + size.panelPadding) * 2

	-- Lớp trên cùng: bóng món đang kéo, thẻ nhỏ của điện thoại, bảng tách.
	local layer = Instance.new("Frame")
	layer.Name = "Layer"
	layer.Size = UDim2.fromScale(1, 1)
	layer.BackgroundTransparency = 1
	layer.ZIndex = 30
	layer.Parent = root

	local targetsOf: { [Target]: Cell.Cell } = {}
	local hovered: Target? = nil
	local splitDialog = SplitDialog.create(layer)

	local function stackAt(area: Area, key: any): Types.Stack?
		local current = model
		if current == nil then
			return nil
		end
		if area == "cell" then
			return current.inventory.cells[key]
		elseif area == "safe" then
			return current.inventory.safe[key]
		elseif area == "equip" then
			return current.inventory.equipment[key]
		elseif current.container then
			return current.container.items[key]
		end
		return nil
	end

	local function context(): any
		local current = model :: Model
		return {
			inv = current.inventory,
			defs = Items.byId,
			baseCells = Config.baseCells,
			safeCells = Config.safeCells,
			container = if current.container and not current.container.opening then current.container.items else nil,
		}
	end

	-- Kéo thả.
	local zones: { [string]: { frame: GuiObject, stroke: UIStroke?, target: Target } } = {}

	local function setZoneLit(target: Target?, accept: boolean?)
		for _, zone in zones do
			local stroke = zone.stroke
			if stroke then
				local lit = target == zone.target and accept == true
				stroke.Color = Color3.fromHex(if lit then "#3FC23F" else Tokens.color.frameTextDim)
				stroke.Thickness = if lit then 4 else 2
			end
		end
	end

	local function accepts(source: Target, target: Target, split: boolean): boolean
		if source.area == nil or not target.active then
			return false
		end
		local from: Ref = { area = source.area :: Area, key = source.key }
		local stack = stackAt(from.area, from.key)
		local def = if stack then Items.byId[stack.id] else nil
		if stack == nil or def == nil then
			return false
		end
		local ctx = context()
		if target.kind == "quick" then
			return BagView.usable(def) and (from.area == "cell" or from.area == "safe")
		elseif target.kind == "zone" then
			if target.zone == "drop" then
				return from.area ~= "container"
			elseif target.zone == "container" then
				return BagView.canMove(ctx, from.area, from.key, "container", nil)
			end
			return from.area == "container" and BagView.canMove(ctx, from.area, from.key, "cell", nil)
		end
		local to = target.area :: Area
		if to == from.area and target.key == from.key then
			return false
		end
		if split then
			return stack.count > 1 and BagView.canSplit(ctx, from.area, from.key, 1, to, target.key)
		end
		return BagView.canMove(ctx, from.area, from.key, to, target.key)
	end

	local drag = BagDrag.new(playerGui, gui, layer, {
		source = function(target: any): Cell.View?
			local t = target :: Target
			if t.kind ~= "cell" or not t.active or t.area == nil then
				return nil
			end
			if model and model.container and model.container.opening and t.area == "container" then
				return nil
			end
			return BagScreen.viewOf(stackAt(t.area :: Area, t.key))
		end,
		hover = function(source: any, target: any?, split: boolean)
			local previous = hovered
			if previous and targetsOf[previous] then
				targetsOf[previous].setDropState(nil)
			end
			hovered = target
			local t = target :: Target?
			if t == nil then
				setZoneLit(nil)
				return
			end
			local ok = accepts(source :: Target, t, split)
			if t.kind == "zone" then
				setZoneLit(t, ok)
			else
				setZoneLit(nil)
				local cell = targetsOf[t]
				if cell and not (t.area == (source :: Target).area and t.key == (source :: Target).key) then
					cell.setDropState(if ok then "accept" else "reject")
				end
			end
		end,
		drop = function(source: any, target: any?, split: boolean)
			local s = source :: Target
			local t = target :: Target?
			if t == nil or s.area == nil or not accepts(s, t, split) then
				return
			end
			local from: Ref = { area = s.area :: Area, key = s.key }
			local stack = stackAt(from.area, from.key)
			if stack == nil then
				return
			end
			if t.kind == "quick" then
				callbacks.setQuick(t.key, stack.id)
			elseif t.kind == "zone" then
				if t.zone == "drop" then
					callbacks.drop(from)
				elseif t.zone == "container" then
					callbacks.move(from, "container", nil)
				else
					callbacks.move(from, "cell", nil)
				end
			elseif split then
				local view = BagScreen.viewOf(stack)
				local def = Items.byId[stack.id]
				if view and def then
					local to, toKey = t.area, t.key
					splitDialog.open(view, def.nameKey, stack.count, function(count: number)
						callbacks.split(from, count, to, toKey)
					end)
				end
			else
				callbacks.move(from, t.area :: Area, t.key)
			end
		end,
		started = function()
			leftScroll.ScrollingEnabled = false
			rightScroll.ScrollingEnabled = false
		end,
		ended = function()
			leftScroll.ScrollingEnabled = true
			rightScroll.ScrollingEnabled = true
		end,
	})

	-- Bấm một ô: chọn; bấm hai lần liền: chuyển nhanh (bản vẽ 1b khung 4).
	local function onCellClicked(target: Target)
		if drag.clickBlocked() or not target.active or target.area == nil then
			return
		end
		local ref: Ref = { area = target.area :: Area, key = target.key }
		if stackAt(ref.area, ref.key) == nil then
			callbacks.select(nil)
			lastClick = nil
			return
		end
		local now = os.clock()
		local last = lastClick
		if last and sameRef(last.ref, ref) and now - last.at <= DOUBLE_CLICK then
			lastClick = nil
			callbacks.quickMove(ref)
			return
		end
		lastClick = { ref = ref, at = now }
		callbacks.select(ref)
	end

	local function makeSlot(name: string, parent: Instance, width: number?, height: number?, area: Area, key: any): Slot
		local cell = Cell.create({ name = name, width = width, height = height, parent = parent })
		local target: Target = { kind = "cell", area = area, key = key, active = true }
		targetsOf[target] = cell
		drag.register(cell.instance, target, true)
		cell.activated:Connect(function()
			onCellClicked(target)
		end)
		return { cell = cell, target = target }
	end

	-- Hàng ô trang bị (của mình hay của xác): 4 ô trên, 2 ô súng dưới.
	local function equipRows(parent: Instance, order: number, area: Area): ({ [string]: Slot }, Frame)
		local holder = frame("Equipment", order, parent)
		listLayout(holder, size.cellGap)
		local slots: { [string]: Slot } = {}
		local top = frame("Top", 1, holder)
		listLayout(top, size.cellGap, true)
		for index, slot in EQUIP_TOP do
			local made = makeSlot(slot, top, size.cellEquipWidth, size.cell, area, slot)
			made.cell.instance.LayoutOrder = index
			slots[slot] = made
		end
		local guns = frame("Guns", 2, holder)
		listLayout(guns, size.cellGap, true)
		local gunWidth = (contentWidth - size.cellGap) / 2
		for index, slot in EQUIP_GUNS do
			local made = makeSlot(slot, guns, gunWidth, size.cell, area, slot)
			made.cell.instance.LayoutOrder = index
			slots[slot] = made
		end
		return slots, holder
	end

	local function grid(parent: Instance, order: number): Frame
		local holder = frame("Grid", order, parent)
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.fromOffset(size.cell, size.cell)
		layout.CellPadding = UDim2.fromOffset(size.cellGap, size.cellGap)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = holder
		return holder
	end

	-- Bảo đảm `pool` có ít nhất `count` ô trong `holder`; ô thừa ẩn đi.
	local function ensure(pool: { Slot }, count: number, holder: Instance, area: Area, prefix: string)
		for index = #pool + 1, count do
			local made = makeSlot(`{prefix}{index}`, holder, nil, nil, area, index)
			made.cell.instance.LayoutOrder = index
			pool[index] = made
		end
		for index, slot in pool do
			local shown = index <= count
			slot.cell.instance.Visible = shown
			slot.target.active = shown
		end
	end

	-- Bảng trái: túi của mình.
	header(leftScroll, 1, "loot.equipment")
	local ownEquip = equipRows(leftScroll, 2, "equip")
	local _, bagNote = header(leftScroll, 3, "loot.backpack")
	local bagGrid = grid(leftScroll, 4)
	local bagSlots: { Slot } = {}
	-- Trọng lượng và ô an toàn nằm cố định ở đáy bảng trái, chỉ phần trang bị và lưới balo cuộn
	-- (chơi thử 20/12: balo to thì phải cuộn mới thấy hai phần này; bản vẽ 1a luôn thấy cả hai).
	local leftFooter = Instance.new("Frame")
	leftFooter.Name = "Footer"
	leftFooter.AnchorPoint = Vector2.new(0, 1)
	leftFooter.Position = UDim2.fromScale(0, 1)
	leftFooter.Size = UDim2.fromScale(1, 0)
	leftFooter.AutomaticSize = Enum.AutomaticSize.Y
	leftFooter.BackgroundTransparency = 1
	leftFooter.Parent = leftPanel.content
	listLayout(leftFooter, size.panelHeaderGap)
	local weightBlock = frame("Weight", 5, leftFooter)
	listLayout(weightBlock, 6)
	local weightRow = frame("Line", 1, weightBlock)
	local weightLeft = Label.create({
		name = "Level",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = weightRow,
	})
	local weightRight = Label.create({
		name = "Value",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		xAlign = Enum.TextXAlignment.Right,
		parent = weightRow,
	})
	weightRight.instance.AnchorPoint = Vector2.new(1, 0)
	weightRight.instance.Position = UDim2.fromScale(1, 0)
	local weightBar = Bar.create({ name = "Bar", color = Color3.fromHex(Tokens.bar.weight), layoutOrder = 2 })
	weightBar.instance.Parent = weightBlock
	local _, safeNote = header(leftFooter, 6, "bag.safe")
	safeNote.setKey("bag.safe_note")
	local safeRow = frame("Safe", 7, leftFooter)
	listLayout(safeRow, size.cellGap, true)
	local safeSlots: { Slot } = {}
	for index = 1, Config.safeCells do
		local made = makeSlot(`Safe{index}`, safeRow, nil, nil, "safe", index)
		made.cell.instance.LayoutOrder = index
		safeSlots[index] = made
	end
	local function fitLeft()
		local scale = math.max(uiScale.Scale, 0.01)
		local footer = leftFooter.AbsoluteSize.Y / scale
		leftScroll.Size = UDim2.new(1, size.panelPadding - 2, 1, -(footer + size.panelHeaderGap))
	end
	leftFooter:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitLeft)
	fitLeft()
	local bagZone: Target = { kind = "zone", zone = "bag", active = true }
	zones.bag = { frame = leftPanel.instance, target = bagZone }
	drag.register(leftPanel.instance, bagZone, false)

	-- Bảng giữa: món đang chọn.
	local openSplit: (Ref) -> ()
	local function onAction(name: BagView.ActionName)
		local current = model
		local selection = if current then current.selection else nil
		if selection == nil then
			return
		end
		if name == "split" then
			openSplit(selection)
			return
		end
		callbacks.action(name, selection)
	end
	local function onAssign(slot: number)
		local current = model
		local selection = if current then current.selection else nil
		local stack = if selection then stackAt(selection.area, selection.key) else nil
		if current == nil or stack == nil then
			return
		end
		-- Bấm lại phím đang gán thì bỏ gán.
		callbacks.setQuick(slot, if current.inventory.quick[slot] == stack.id then nil else stack.id)
	end
	local middleInfo = BagInfo.create(middleScroll, MIDDLE_WIDTH - (size.stroke + size.panelPadding) * 2, false, {
		action = onAction,
		assign = onAssign,
	})
	local middleHint = Label.create({
		name = "Hint",
		key = "loot.hint_empty",
		style = "body",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = middleScroll,
	})
	middleHint.instance.AutomaticSize = Enum.AutomaticSize.Y
	middleHint.instance.Size = UDim2.fromScale(1, 0)

	-- Thẻ nhỏ của điện thoại.
	local card = Panel.create({ name = "Card", size = UDim2.fromOffset(300, 10), parent = layer })
	card.instance.Visible = false
	card.instance.ZIndex = 35
	card.content.AutomaticSize = Enum.AutomaticSize.Y
	card.instance.AutomaticSize = Enum.AutomaticSize.Y
	card.body.AutomaticSize = Enum.AutomaticSize.Y
	card.body.Size = UDim2.fromScale(1, 0)
	local cardInfo = BagInfo.create(card.content, 300 - (size.stroke + size.panelPadding) * 2, true, {
		action = onAction,
		assign = onAssign,
	})

	-- Bảng phải: vật đang lục, hoặc chỗ vứt.
	local banner = Instance.new("Frame")
	banner.Name = "Banner"
	banner.LayoutOrder = 0
	banner.BackgroundColor3 = Color3.fromHex(Tokens.color.frameTop)
	banner.BorderSizePixel = 0
	banner.AutomaticSize = Enum.AutomaticSize.XY
	banner.Size = UDim2.fromOffset(0, 0)
	banner.Visible = false
	banner.Parent = rightScroll
	local bannerCorner = Instance.new("UICorner")
	bannerCorner.CornerRadius = UDim.new(0.5, 0)
	bannerCorner.Parent = banner
	local bannerStroke = Instance.new("UIStroke")
	bannerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bannerStroke.Color = Color3.fromHex(Tokens.color.outline)
	bannerStroke.Thickness = 2
	bannerStroke.Parent = banner
	local bannerPad = Instance.new("UIPadding")
	bannerPad.PaddingLeft = UDim.new(0, 12)
	bannerPad.PaddingRight = UDim.new(0, 12)
	bannerPad.PaddingTop = UDim.new(0, 4)
	bannerPad.PaddingBottom = UDim.new(0, 4)
	bannerPad.Parent = banner
	local bannerText = Label.create({
		name = "Text",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.accent),
		parent = banner,
	})

	local tabsRow = frame("Tabs", 1, rightScroll)
	local tabsLayout = listLayout(tabsRow, 6, true)
	tabsLayout.Wraps = true
	local tabButtons: { TextButton } = {}
	local tabTargets: { Instance } = {}

	local containerTitle, containerNote = header(rightScroll, 2, nil)
	local bodyEquip, bodyEquipFrame = equipRows(rightScroll, 3, "container")
	local bodyBagTitle = header(rightScroll, 4, "loot.backpack")
	local bodyBagTitleRow = bodyBagTitle.instance.Parent :: Frame
	local containerGrid = grid(rightScroll, 5)
	local containerSlots: { Slot } = {}
	local containerHint = Label.create({
		name = "Hint",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = rightScroll,
	})
	containerHint.instance.LayoutOrder = 6
	containerHint.instance.AutomaticSize = Enum.AutomaticSize.Y
	containerHint.instance.Size = UDim2.fromScale(1, 0)
	local takeAllRow = frame("TakeAll", 7, rightScroll)
	local takeAll =
		Button.create({ name = "TakeAll", variant = "secondary", key = "loot.take_all", parent = takeAllRow })
	takeAll.activated:Connect(callbacks.takeAll)
	local containerZone: Target = { kind = "zone", zone = "container", active = false }
	zones.container = { frame = rightPanel.instance, target = containerZone }

	-- Chỗ vứt (không mở gì): khung viền đứt, hộp có mũi tên, chữ hướng dẫn (bản vẽ 1a chú thích 8).
	local dropZone = Instance.new("Frame")
	dropZone.Name = "DropZone"
	dropZone.LayoutOrder = 8
	dropZone.BackgroundTransparency = 1
	dropZone.Size = UDim2.new(1, 0, 0, 480)
	dropZone.Parent = rightScroll
	local dropCorner = Instance.new("UICorner")
	dropCorner.CornerRadius = UDim.new(0, size.cellCorner)
	dropCorner.Parent = dropZone
	local dropStroke = Instance.new("UIStroke")
	dropStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	dropStroke.Color = Color3.fromHex(Tokens.color.frameTextDim)
	dropStroke.Thickness = 2
	dropStroke.Transparency = 0.2
	dropStroke.Parent = dropZone
	local dropInner = Instance.new("Frame")
	dropInner.Name = "Inner"
	dropInner.AnchorPoint = Vector2.new(0.5, 0.5)
	dropInner.Position = UDim2.fromScale(0.5, 0.5)
	dropInner.BackgroundTransparency = 1
	dropInner.Size = UDim2.new(1, -40, 0, 0)
	dropInner.AutomaticSize = Enum.AutomaticSize.Y
	dropInner.Parent = dropZone
	local dropList = listLayout(dropInner, 10)
	dropList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local box = Instance.new("Frame")
	box.Name = "Box"
	box.LayoutOrder = 1
	box.Size = UDim2.fromOffset(56, 40)
	box.BackgroundColor3 = Color3.fromRGB(176, 128, 72)
	box.BorderSizePixel = 0
	box.Parent = dropInner
	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 6)
	boxCorner.Parent = box
	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromHex(Tokens.color.outline)
	boxStroke.Thickness = 3
	boxStroke.Parent = box
	local boxSlot = Instance.new("Frame")
	boxSlot.Name = "Slot"
	boxSlot.AnchorPoint = Vector2.new(0.5, 0.5)
	boxSlot.Position = UDim2.fromScale(0.5, 0.55)
	boxSlot.Size = UDim2.fromOffset(16, 6)
	boxSlot.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	boxSlot.BorderSizePixel = 0
	boxSlot.Parent = box
	local dropTitle = Label.create({
		name = "Title",
		key = "bag.drop_zone_title",
		style = "body",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		xAlign = Enum.TextXAlignment.Center,
		wrap = true,
		parent = dropInner,
	})
	dropTitle.instance.LayoutOrder = 2
	dropTitle.instance.AutomaticSize = Enum.AutomaticSize.Y
	dropTitle.instance.Size = UDim2.fromScale(1, 0)
	local dropNote = Label.create({
		name = "Note",
		key = "bag.drop_zone_note",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		xAlign = Enum.TextXAlignment.Center,
		wrap = true,
		parent = dropInner,
	})
	dropNote.instance.LayoutOrder = 3
	dropNote.instance.AutomaticSize = Enum.AutomaticSize.Y
	dropNote.instance.Size = UDim2.fromScale(1, 0)
	local dropTarget: Target = { kind = "zone", zone = "drop", active = true }
	zones.drop = { frame = dropZone, stroke = dropStroke, target = dropTarget }
	drag.register(rightPanel.instance, dropTarget, false)

	-- Hàng ô dùng nhanh 4 đến 7 dưới giữa màn (bản vẽ 1a chú thích 9): kéo món vào để gán phím.
	local quickBlock = Instance.new("Frame")
	quickBlock.Name = "Quick"
	quickBlock.AnchorPoint = Vector2.new(0.5, 1)
	quickBlock.Position = UDim2.new(0.5, 0, 1, -24)
	quickBlock.BackgroundTransparency = 1
	quickBlock.AutomaticSize = Enum.AutomaticSize.XY
	quickBlock.Size = UDim2.fromOffset(0, 0)
	quickBlock.Parent = root
	local quickList = listLayout(quickBlock, 6)
	quickList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local quickTitle = Label.create({
		name = "Title",
		key = "loot.quick_slot",
		style = "small",
		bold = true,
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
		drop = false,
		parent = quickBlock,
	})
	quickTitle.instance.LayoutOrder = 1
	local quickRow = Instance.new("Frame")
	quickRow.Name = "Row"
	quickRow.LayoutOrder = 2
	quickRow.BackgroundTransparency = 1
	quickRow.AutomaticSize = Enum.AutomaticSize.XY
	quickRow.Size = UDim2.fromOffset(0, 0)
	quickRow.Parent = quickBlock
	listLayout(quickRow, size.cellGap, true)
	local quickCells: { Cell.Cell } = {}
	for slot = 1, Config.quickSlots do
		local cell =
			Cell.create({ name = `Quick{slot}`, width = size.cellQuick, layoutOrder = slot, parent = quickRow })
		cell.setCornerValue(Text.number(slot + 3))
		local target: Target = { kind = "quick", key = slot, active = true }
		targetsOf[target] = cell
		drag.register(cell.instance, target, false)
		quickCells[slot] = cell
	end

	-- Nút Đóng (Tab) trên phải; dòng phím dưới trái chỉ khi có bàn phím (bản vẽ 1a chú thích 10).
	local close = Button.create({
		name = "Close",
		variant = "neutral",
		key = "loot.close",
		keyHint = UserInputService:GetStringForKeyCode(Enum.KeyCode.Tab),
		parent = root,
	})
	close.instance.AnchorPoint = Vector2.new(1, 0)
	close.instance.Position = UDim2.new(1, -24, 0, 24)
	close.activated:Connect(callbacks.close)

	local hints = Instance.new("Frame")
	hints.Name = "Hints"
	hints.AnchorPoint = Vector2.new(0, 1)
	hints.Position = UDim2.new(0, 24, 1, -24)
	hints.BackgroundTransparency = 1
	hints.AutomaticSize = Enum.AutomaticSize.XY
	hints.Size = UDim2.fromOffset(0, 0)
	hints.Parent = root
	listLayout(hints, 8)
	local function keyChip(parent: Instance, key: string, order: number)
		local chip = Instance.new("Frame")
		chip.Name = "Key"
		chip.LayoutOrder = order
		chip.BackgroundColor3 = Color3.fromHex(Tokens.color.white)
		chip.BorderSizePixel = 0
		chip.AutomaticSize = Enum.AutomaticSize.XY
		chip.Size = UDim2.fromOffset(0, 0)
		chip.Parent = parent
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, size.keyChipCorner)
		corner.Parent = chip
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, size.keyChipPaddingX)
		pad.PaddingRight = UDim.new(0, size.keyChipPaddingX)
		pad.PaddingTop = UDim.new(0, size.keyChipPaddingY)
		pad.PaddingBottom = UDim.new(0, size.keyChipPaddingY)
		pad.Parent = chip
		Label.create({
			name = "Text",
			style = "key",
			key = key,
			color = Color3.fromHex(Tokens.color.frameText),
			parent = chip,
		})
	end
	local function hintRow(order: number, keys: { string }, textKey: string)
		local line = Instance.new("Frame")
		line.Name = `Hint{order}`
		line.LayoutOrder = order
		line.BackgroundTransparency = 1
		line.AutomaticSize = Enum.AutomaticSize.XY
		line.Size = UDim2.fromOffset(0, 0)
		line.Parent = hints
		local layout = listLayout(line, 6, true)
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		for index, key in keys do
			keyChip(line, key, index)
		end
		local text = Label.create({
			name = "Text",
			style = "small",
			bold = true,
			key = textKey,
			color = Color3.fromHex(Tokens.color.white),
			outline = true,
			drop = false,
			parent = line,
		})
		text.instance.LayoutOrder = #keys + 1
	end
	hintRow(1, { "bag.key.drag" }, "bag.hint.move")
	hintRow(2, { "bag.key.double_click" }, "bag.hint.quick_move")
	hintRow(3, { "bag.key.ctrl", "bag.key.drag" }, "bag.hint.split")

	-- Bố cục theo bề rộng và chiều cao màn sau UIScale.
	local function layout()
		local scale = math.max(uiScale.Scale, 0.01)
		local width = root.AbsoluteSize.X / scale
		local height = root.AbsoluteSize.Y / scale
		compact = width < COMPACT_BELOW
		local top = if compact then 56 else TOP
		local bottom = if compact then 12 else BOTTOM
		local panelHeight = math.clamp(height - top - bottom, PANEL_MIN, PANEL_MAX)
		for _, panel in { leftPanel, middlePanel, rightPanel } do
			panel.instance.Size = UDim2.fromOffset(panel.instance.Size.X.Offset, panelHeight)
		end
		middlePanel.instance.Visible = not compact
		row.Position = UDim2.new(0.5, 0, 0, top)
		quickBlock.Visible = not compact
		hints.Visible = not compact and UserInputService.KeyboardEnabled
		close.instance.Position = UDim2.new(1, if compact then -12 else -24, 0, if compact then 8 else 24)
		dropZone.Size = UDim2.new(1, 0, 0, math.max(160, panelHeight - 110))
		fitLeft()
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	uiScale:GetPropertyChangedSignal("Scale"):Connect(layout)

	local function placeCard(selection: Ref?)
		if not compact or selection == nil then
			card.instance.Visible = false
			return
		end
		-- Đặt thẻ cạnh ô vừa chạm, không tràn khỏi màn.
		local anchor: GuiObject? = nil
		for target, cell in targetsOf do
			if
				target.kind == "cell"
				and target.active
				and target.area == selection.area
				and target.key == selection.key
			then
				anchor = cell.instance
				break
			end
		end
		if anchor == nil then
			card.instance.Visible = false
			return
		end
		local scale = math.max(uiScale.Scale, 0.01)
		local origin = layer.AbsolutePosition
		local x = (anchor.AbsolutePosition.X + anchor.AbsoluteSize.X - origin.X) / scale + 8
		local y = (anchor.AbsolutePosition.Y - origin.Y) / scale
		local maxX = layer.AbsoluteSize.X / scale - 300 - 8
		local maxY = layer.AbsoluteSize.Y / scale - card.instance.AbsoluteSize.Y / scale - 8
		if x > maxX then
			x = (anchor.AbsolutePosition.X - origin.X) / scale - 300 - 8
		end
		card.instance.Position = UDim2.fromOffset(math.max(8, x), math.clamp(y, 8, math.max(8, maxY)))
		card.instance.Visible = true
	end

	local function infoFor(current: Model, selection: Ref?): BagInfo.Info?
		if selection == nil then
			return nil
		end
		local stack = stackAt(selection.area, selection.key)
		local def = if stack then Items.byId[stack.id] else nil
		local view = BagScreen.viewOf(stack)
		if stack == nil or def == nil or view == nil then
			return nil
		end
		local quick: number? = nil
		for slot = 1, Config.quickSlots do
			if current.inventory.quick[slot] == stack.id then
				quick = slot
			end
		end
		local container = current.container
		local actions = BagView.actions(context(), selection.area, selection.key)
		local repair =
			BagView.repairPreview(current.inventory, stack, def, Items.byId, Combat.armor, selection.area == "cell")
		if repair then
			-- Nút Dùng của đồ sửa giáp: server chỉ dùng đồ sửa trong balo, và không dùng khi không sửa được.
			local reasonKey: string? = nil
			if selection.area ~= "cell" then
				reasonKey = "bag.repair.reason.move_to_bag"
			elseif repair.reason == "no_piece" then
				reasonKey = `hud.notice.repair_no_{repair.target}`
			elseif repair.reason == "tier_low" then
				reasonKey = "bag.repair.reason.tier_low"
			elseif repair.reason == "full" then
				reasonKey = "hud.notice.repair_full"
			elseif repair.reason then
				reasonKey = "hud.notice.repair_no_gain"
			end
			for _, action in actions do
				if action.name == "use" and reasonKey then
					action.enabled = false
					action.reasonKey = reasonKey
					action.reasonArgs = { count = Text.number(Combat.armor.kitMaxGap) }
				end
			end
		end
		return {
			view = view,
			nameKey = def.nameKey,
			kindKey = if def.repair then `bag.repair.kind_{def.repair.target}` else `item_kind.{def.kind}`,
			placeKey = if selection.area == "container" and container then container.titleKey else nil,
			rows = BagView.rows(def, stack, magazineOf(def)),
			repair = repair,
			actions = actions,
			wear = WEAR_KINDS[def.kind] == true,
			tagged = stack.lock ~= nil,
			quick = quick,
			assignable = BagView.usable(def) and selection.area ~= "container",
			rankColors = tierColors(def.rank),
		}
	end

	local function render(current: Model)
		model = current
		local inventory = current.inventory
		local selection = current.selection

		local function show(slot: Slot, stack: Types.Stack?, cornerKey: string?)
			slot.cell.set(BagScreen.viewOf(stack))
			slot.cell.setCornerKey(if stack == nil then cornerKey else nil)
			slot.cell.setSelected(sameRef(selection, { area = slot.target.area :: Area, key = slot.target.key }))
		end

		-- Túi của mình.
		for slot, made in ownEquip do
			show(made, inventory.equipment[slot], `loot.slot.{slot}`)
		end
		local used = 0
		for index in inventory.cells do
			if index <= current.cells then
				used += 1
			end
		end
		bagNote.setKey("loot.cells_used", { used = Text.number(used), total = Text.number(current.cells) })
		ensure(bagSlots, current.cells, bagGrid, "cell", "Cell")
		for index = 1, current.cells do
			show(bagSlots[index], inventory.cells[index])
		end
		for index, made in safeSlots do
			show(made, inventory.safe[index])
		end
		local weight = BagView.weight(current.weight, current.capacity, Movement.tiers)
		weightLeft.setKey("hud.weight_line", { tier = Text.get(weight.key) })
		weightRight.setKey(
			"hud.weight_value",
			{ current = Text.fixed(current.weight, 1), capacity = Text.fixed(current.capacity, 1) }
		)
		weightBar.set(weight.fraction)
		weightBar.setColor(Color3.fromHex(WEIGHT_COLORS[weight.level] or Tokens.bar.weight))

		-- Vật đang lục hoặc chỗ vứt.
		local container = current.container
		local opening = container ~= nil and container.opening == true
		local open = container ~= nil and not opening
		containerZone.active = open
		dropTarget.active = container == nil
		dropZone.Visible = container == nil
		drag.register(rightPanel.instance, if container == nil then dropTarget else containerZone, false)
		containerTitle.setKey(if container then container.titleKey else "container.drop_chest")
		local items = if open and container then container.items else {}
		-- Không mở gì thì dòng này ẩn; không tra khóa rỗng (chơi thử 20/12: cảnh báo "Thiếu khóa chuỗi").
		containerNote.setKey(
			if opening then "bag.opening" elseif container then "loot.item_count" else nil,
			{ count = Text.number(#items) }
		)
		containerNote.instance.Visible = container ~= nil
		local target = if container then container.target else nil
		local isDropChest = target ~= nil and CollectionService:HasTag(target, "DropChest")
		local isBody = open and container ~= nil and container.titleKey == "container.soldier_body"
		bodyEquipFrame.Visible = isBody
		bodyBagTitleRow.Visible = isBody
		local rest: { number } = {}
		if isBody then
			local bodyLayout = BagView.bodyLayout(items, Items.byId)
			for slot, made in bodyEquip do
				local index = bodyLayout.equipment[slot]
				made.target.key = index or (#items + 1)
				made.target.active = true
				show(made, if index then items[index] else nil, `loot.slot.{slot}`)
			end
			rest = bodyLayout.rest
		else
			for _, made in bodyEquip do
				made.target.active = false
			end
			for index = 1, #items do
				table.insert(rest, index)
			end
		end
		local shownCells = if open then BagView.containerCells(#rest, COLUMNS) else 0
		ensure(containerSlots, shownCells, containerGrid, "container", "Item")
		for position = 1, shownCells do
			local made = containerSlots[position]
			local index = rest[position]
			-- Ô trống của vật chứa là chỗ thả "sau món cuối".
			made.target.key = index or (#items + 1)
			show(made, if index then items[index] else nil)
		end
		containerGrid.Visible = open
		local left = if open then BagView.leftOver(context()) else 0
		banner.Visible = left > 0
		bannerText.setKey("bag.full_banner", { count = Text.number(left) })
		if open and #items == 0 then
			containerHint.setKey(if isDropChest then "bag.drop_chest_note" else "bag.looted_note")
		elseif open and isDropChest then
			containerHint.setKey("bag.drop_chest_note")
		else
			containerHint.setKey(nil)
		end
		containerHint.instance.Visible = open and (isDropChest or #items == 0)
		takeAllRow.Visible = open and #items > 0

		-- Hàng thẻ: chỉ khi có từ hai thứ lục được trở lên.
		local tabs = current.tabs
		tabsRow.Visible = #tabs >= 2
		for index, tab in tabs do
			local button: TextButton? = tabButtons[index]
			if button == nil then
				local made = Instance.new("TextButton")
				made.Name = `Tab{index}`
				made.LayoutOrder = index
				made.AutoButtonColor = true
				made.Text = ""
				made.AutomaticSize = Enum.AutomaticSize.X
				made.Size = UDim2.fromOffset(0, size.touchMin)
				made.BorderSizePixel = 0
				made.Parent = tabsRow
				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0, 10)
				corner.Parent = made
				local stroke = Instance.new("UIStroke")
				stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				stroke.Color = Color3.fromHex(Tokens.color.outline)
				stroke.Thickness = size.stroke
				stroke.Parent = made
				local pad = Instance.new("UIPadding")
				pad.PaddingLeft = UDim.new(0, 12)
				pad.PaddingRight = UDim.new(0, 12)
				pad.Parent = made
				local text = Label.create({
					name = "Text",
					style = "small",
					bold = true,
					color = Color3.fromHex(Tokens.color.frameText),
					parent = made,
				})
				text.instance.AnchorPoint = Vector2.new(0, 0.5)
				text.instance.Position = UDim2.fromScale(0, 0.5)
				made:SetAttribute("Index", index)
				made.Activated:Connect(function()
					local chosen = tabTargets[index]
					if chosen then
						callbacks.openTab(chosen)
					end
				end)
				tabButtons[index] = made
				button = made
			end
			tabTargets[index] = tab.target
			assert(button, "tab button")
			button.Visible = true
			local active = target == tab.target
			button.BackgroundColor3 = Color3.fromHex(if active then Tokens.color.white else Tokens.color.frameBottom)
			local text = button:FindFirstChild("Text")
			if text and text:IsA("TextLabel") then
				text.Text = Text.get(tab.titleKey)
			end
		end
		for index = #tabs + 1, #tabButtons do
			tabButtons[index].Visible = false
			tabTargets[index] = nil
		end

		-- Ô dùng nhanh.
		for slot, cell in quickCells do
			local id = inventory.quick[slot]
			local def = if id then Items.byId[id] else nil
			if id and def then
				cell.set({
					nameKey = def.shortKey or def.nameKey,
					count = Inventory.countOf(inventory, id),
					tierColors = tierColors(def.rank),
				})
			else
				cell.set(nil)
			end
		end

		-- Món đang chọn.
		local info = infoFor(current, selection)
		middleInfo.set(info)
		middleHint.instance.Visible = info == nil
		cardInfo.set(info)
		placeCard(if info then selection else nil)
	end

	openSplit = function(selection: Ref)
		local stack = stackAt(selection.area, selection.key)
		local def = if stack then Items.byId[stack.id] else nil
		local view = BagScreen.viewOf(stack)
		if stack == nil or def == nil or view == nil then
			return
		end
		splitDialog.open(view, def.nameKey, stack.count, function(count: number)
			callbacks.split(selection, count, nil, nil)
		end)
	end

	Text.onLanguageChanged(function()
		if model and gui.Enabled then
			render(model)
		end
	end)
	layout()

	return {
		gui = gui,
		setOpen = function(value: boolean)
			gui.Enabled = value
			if not value then
				drag.cancel()
				splitDialog.close()
				card.instance.Visible = false
				lastClick = nil
			else
				layout()
			end
		end,
		render = render,
		openSplit = function(ref: Ref)
			openSplit(ref)
		end,
	}
end

return BagScreen
