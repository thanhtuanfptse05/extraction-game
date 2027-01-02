--!strict
-- Chỗ đặt ô đồ trên lưới có món 2 ô (D-178; bản vẽ docs/design/GD4/GD4-1-sung-2-o.png bảng A, C): vị trí, cỡ ô của
-- súng lớn nằm ngang hay xoay dọc, và khung xanh đỏ khi kéo (bảng B). Luật xếp nằm ở Shared/Core/Grid.
local Grid = require(game:GetService("ReplicatedStorage").Shared.Core.Grid)
local Cell = require(script.Parent.Kit.Cell)
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local Tokens = require(script.Parent.Kit.Tokens)

-- x, y: góc ô số 1; cell: cạnh ô; px, py: bước cột, bước hàng; cols: số cột.
export type Geo = { x: number, y: number, cell: number, px: number, py: number, cols: number }

local BOX_CELL = Tokens.size.cell
local BOX_STEP = Tokens.size.cell + Tokens.size.cellGap

local SlotGrid = {}

-- Thuộc tính của khung chỗ thả: khung nằm trên ô nên BagDrag phải nhìn xuyên qua nó để thấy ô bên dưới.
SlotGrid.SEE_THROUGH = "DragSeeThrough"

SlotGrid.BAG = { x = 116, y = 9, cell = 56, px = 67, py = 65, cols = Grid.BAG } :: Geo
SlotGrid.BOX = { x = 0, y = 0, cell = BOX_CELL, px = BOX_STEP, py = BOX_STEP, cols = Grid.BOX } :: Geo

function SlotGrid.size(geo: Geo, big: boolean, rot: boolean?): (number, number)
	return if big and not rot then geo.cell + geo.px else geo.cell, if big and rot then geo.cell + geo.py else geo.cell
end

function SlotGrid.position(geo: Geo, index: number): UDim2
	return UDim2.fromOffset(
		geo.x + (index - 1) % geo.cols * geo.px,
		geo.y + math.floor((index - 1) / geo.cols) * geo.py
	)
end

-- Đặt ô vào ô neo `index`; ô chỉ vẽ lại khi đổi cỡ.
function SlotGrid.place(cell: Cell.Cell, geo: Geo, index: number, big: boolean, rot: boolean?)
	local w, h = SlotGrid.size(geo, big, rot)
	cell.instance.Position = SlotGrid.position(geo, index)
	if cell.instance.Size ~= UDim2.fromOffset(w, h) then
		cell.setSize(w, h)
	end
end

-- Chiều cao của lưới có `count` ô.
function SlotGrid.height(geo: Geo, count: number): number
	return math.max(0, math.ceil(count / geo.cols) * geo.py - (geo.py - geo.cell))
end

-- Con trỏ đang ở đâu trên lưới, tính bằng ô kể từ góc ô số 1 (`slot` là một ô bất kỳ của lưới nằm dưới con trỏ).
function SlotGrid.cursor(geo: Geo, slot: GuiObject, position: Vector2): (number, number)
	local scale = math.max(0.01, slot.AbsoluteSize.X / math.max(1, slot.Size.X.Offset))
	local at = (position - slot.AbsolutePosition) / scale
	return (at.X + slot.Position.X.Offset - geo.x + (geo.px - geo.cell) / 2) / geo.px,
		(at.Y + slot.Position.Y.Offset - geo.y + (geo.py - geo.cell) / 2) / geo.py
end

export type Marks = {
	show: (holder: Instance, geo: Geo, index: number, rot: boolean?, limit: number, ok: boolean) -> (),
	hide: () -> (),
}

-- Khung chỗ thả của súng lớn: thả được thì một khung xanh ôm cả 2 ô, không thì mỗi ô một khung đỏ.
function SlotGrid.marks(parent: Instance): Marks
	local frames: { Frame } = {}
	for index = 1, 2 do
		local f = U.Frame(parent, `DropMark{index}`, 0, 0, 10, 10, T.Palette.BtnConfirm, T.Radius.Slot)
		f.BackgroundTransparency = 0.72
		f.ZIndex = 8
		f.Active = false
		f:SetAttribute(SlotGrid.SEE_THROUGH, true)
		f.Visible = false
		local line = Instance.new("UIStroke")
		line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		line.Thickness = T.Stroke.Selected
		line.Parent = f
		frames[index] = f
	end
	local function put(f: Frame, holder: Instance, geo: Geo, index: number, big: boolean, rot: boolean?, color: Color3)
		local w, h = SlotGrid.size(geo, big, rot)
		f.Parent = holder
		f.Position = SlotGrid.position(geo, index)
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundColor3 = color
		local line = f:FindFirstChildOfClass("UIStroke")
		if line then
			line.Color = color
		end
		f.Visible = true
	end
	local function hide()
		for _, f in frames do
			f.Visible = false
		end
	end
	return {
		hide = hide,
		show = function(holder, geo, index, rot, limit, ok)
			hide()
			local a, b = Grid.cover(index, true, rot, geo.cols, limit)
			if ok and a then
				put(frames[1], holder, geo, a, true, rot, T.Palette.BtnConfirm)
				return
			end
			put(frames[1], holder, geo, a or index, false, nil, T.Palette.BtnDanger)
			if b then
				put(frames[2], holder, geo, b, false, nil, T.Palette.BtnDanger)
			end
		end,
	}
end

return SlotGrid
