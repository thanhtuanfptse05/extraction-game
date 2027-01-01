--!strict
-- Giá treo bộ đồ ở cột 3 của màn túi đồ (phiếu docs/demos/GD2.2-phong-rieng.md; bản vẽ GĐ2.6 bảng 2a, 2b, Tuán duyệt
-- 22/12; D-089). BagScreen dựng cột 3 và gọi vào đây khi vật đang mở là giá (ContainerView.rack).
--   * Sáu ô của giá: đội đầu, giáp thân, túi ngực, balo ở hàng trên; súng 1, súng 2 ở hàng dưới. Ô là chỗ "rack" của
--     MoveItem / QuickMove, khóa là tên ô: kéo vào, kéo ra, nhấp đúp như ô trang bị trên người. Ô trống ghi tên ô và
--     hình mờ.
--   * "Trong balo và túi ngực trên giá": đồ bên trong đi theo balo, túi ngực trên giá; chỉ để xem (không kéo, không
--     chọn). Ẩn khi không có món nào.
--   * Nút "Mặc bộ này": đổi cả bộ trên người với bộ trên giá (RackWear). Giá trống thì có dòng nhắc.
-- Ô, tiêu đề, cách vẽ ô mượn của BagScreen (truyền vào), để kéo thả và chọn món đi chung một đường.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Grid = require(ReplicatedStorage.Shared.Util.Grid)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local Label = require(script.Parent.Kit.Label)
local SlotGrid = require(script.Parent.SlotGrid)
local Tokens = require(script.Parent.Kit.Tokens)

export type Slot = { cell: Cell.Cell, target: { active: boolean, key: any, geo: SlotGrid.Geo? } }

export type Deps = {
	-- Ô của BagScreen (đăng ký kéo thả, bấm để chọn) ở chỗ `area`, khóa `key`.
	makeSlot: (name: string, parent: Instance, width: number?, height: number?, area: string, key: any) -> any,
	header: (parent: Instance, order: number, titleKey: string?) -> (Label.Label, Label.Label),
	frame: (name: string, order: number, parent: Instance) -> Frame,
	listLayout: (parent: Instance, gap: number, horizontal: boolean?) -> UIListLayout,
	width: number, -- bề rộng nội dung (lưới 5 ô của cột 3)
	wear: () -> (),
}

-- Vẽ một ô: (ô, món, khóa tên ô khi trống, hình mờ khi trống). BagScreen truyền vào lúc vẽ (biết món đang chọn).
export type Show = (slot: any, stack: Types.Stack?, cornerKey: string?, ghost: string?) -> ()

export type Panel = {
	render: (rack: Types.RackView?, show: Show, ghostOf: (string) -> string?) -> (),
}

local TOP_SLOTS = { "head", "armor", "rig", "backpack" }
local GUN_SLOTS = { "gun1", "gun2" }
local INSIDE_COLUMNS = Grid.BOX
local CELL = Tokens.size.cell
local GAP = Tokens.size.cellGap

local RackPanel = {}

function RackPanel.create(parent: Instance, order: number, deps: Deps): Panel
	local holder = deps.frame("Rack", order, parent)
	holder.Visible = false
	deps.listLayout(holder, 10)

	-- Sáu ô: bốn ô vuông chia đều bề rộng, hai ô súng mỗi ô nửa bề rộng (bản vẽ 2a chú thích 1).
	local slots: { [string]: Slot } = {}
	local squares = deps.frame("Slots", 1, holder)
	deps.listLayout(squares, GAP)
	local top = deps.frame("Top", 1, squares)
	deps.listLayout(top, GAP, true)
	local square = math.floor((deps.width - GAP * (#TOP_SLOTS - 1)) / #TOP_SLOTS)
	for index, slot in TOP_SLOTS do
		local made = deps.makeSlot(slot, top, square, square, "rack", slot)
		made.cell.instance.LayoutOrder = index
		slots[slot] = made
	end
	local guns = deps.frame("Guns", 2, squares)
	deps.listLayout(guns, GAP, true)
	local gunWidth = math.floor((deps.width - GAP) / 2)
	for index, slot in GUN_SLOTS do
		local made = deps.makeSlot(slot, guns, gunWidth, square, "rack", slot)
		made.cell.instance.LayoutOrder = index
		slots[slot] = made
	end

	-- Đồ bên trong balo và túi ngực trên giá: chỉ xem (bản vẽ 2a chú thích 2).
	local insideTitle, insideNote = deps.header(holder, 2, "rack.inside")
	local insideHeader = insideTitle.instance.Parent :: Frame
	local insideGrid = Instance.new("Frame")
	insideGrid.Name = "Inside"
	insideGrid.LayoutOrder = 3
	insideGrid.BackgroundTransparency = 1
	insideGrid.Parent = holder
	local inside: { Slot } = {}

	-- Nút Mặc bộ này và dòng nhắc khi giá trống (bản vẽ 2b ô 2).
	local buttonRow = deps.frame("Wear", 4, holder)
	local wear = Button.create({ name = "WearSet", variant = "primary", key = "rack.wear", parent = buttonRow })
	wear.activated:Connect(deps.wear)
	local emptyNote = Label.create({
		name = "EmptyNote",
		key = "rack.empty_note",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		wrap = true,
		parent = holder,
	})
	emptyNote.instance.LayoutOrder = 5
	emptyNote.instance.AutomaticSize = Enum.AutomaticSize.Y
	emptyNote.instance.Size = UDim2.fromScale(1, 0)

	local function render(rack: Types.RackView?, show: Show, ghostOf: (string) -> string?)
		holder.Visible = rack ~= nil
		for _, made in slots do
			made.target.active = rack ~= nil
		end
		if rack == nil then
			return
		end
		local empty = true
		for slot, made in slots do
			local stack = rack.equipment[slot]
			if stack then
				empty = false
			end
			show(made, stack, `loot.slot.{slot}`, ghostOf(slot))
		end

		local count = #rack.inside
		insideHeader.Visible = count > 0
		insideGrid.Visible = count > 0
		insideNote.setKey("loot.item_count", { count = Text.number(count) })
		local anchors, last = Grid.flow(rack.inside, Items.byId, INSIDE_COLUMNS)
		local placed: { [number]: Types.Stack } = {}
		for item, position in anchors do
			placed[position] = rack.inside[item]
		end
		local map = Grid.map(placed, Items.byId, INSIDE_COLUMNS)
		local shown = math.ceil(math.max(last, 1) / INSIDE_COLUMNS) * INSIDE_COLUMNS
		insideGrid.Size =
			UDim2.fromOffset(INSIDE_COLUMNS * CELL + (INSIDE_COLUMNS - 1) * GAP, SlotGrid.height(SlotGrid.BOX, shown))
		for index = #inside + 1, shown do
			local made = deps.makeSlot(`Inside{index}`, insideGrid, nil, nil, "rack_inside", index)
			made.target.geo = SlotGrid.BOX
			inside[index] = made
		end
		for index, made in inside do
			local stack = placed[index]
			made.cell.instance.Visible = count > 0 and index <= shown and (map[index] == nil or map[index] == index)
			SlotGrid.place(
				made.cell,
				SlotGrid.BOX,
				index,
				stack ~= nil and Grid.big(Items.byId[stack.id]),
				stack ~= nil and stack.rot
			)
			show(made, stack)
			made.target.active = false -- chỉ xem
		end
		emptyNote.instance.Visible = empty
		wear.setKey(if empty then "rack.hang" else "rack.wear")
	end

	return { render = render }
end

return RackPanel
