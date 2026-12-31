--!strict
-- Bảng chọn bằng ngón kéo (GĐ2.9): giữ một nút thì bảng mở, kéo ngón tới ô rồi thả; ô đang trỏ tới có viền đỏ.
-- Dùng cho quạt chọn cấp đạn quanh nút thay đạn (bản vẽ 9c "kéo chọn cấp đạn") và bảng các ngăn dùng nhanh
-- (bản vẽ 9b khung dưới bên phải). Chỉ vẽ và đo; TouchController quyết thả ra thì làm gì.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Touch)
local TouchMath = require(ReplicatedStorage.Shared.Util.TouchMath)
local Cell = require(script.Parent.Parent.Kit.Cell)
local Panel = require(script.Parent.Parent.Kit.Panel)
local Tokens = require(script.Parent.Parent.Kit.Tokens)
local Widgets = require(script.Parent.Widgets)

export type Layout = {
	points: { TouchMath.Point }, -- tâm từng ô, điểm ảnh ở tỉ lệ 1, so với `origin`
	origin: "center" | "topLeft", -- "center": so với tâm nút; "topLeft": so với góc trên trái bảng
	panel: { x: number, y: number, width: number, height: number }?, -- khung kem (so với góc trên trái nút)
}

export type Picker = {
	frame: Frame,
	show: (views: { Cell.View? }, layout: Layout, hintText: string?) -> (),
	hide: () -> (),
	isOpen: () -> boolean,
	-- Ngón ở `finger` (tọa độ màn như InputObject.Position): ô đang trỏ tới (vẽ viền đỏ), hoặc nil.
	hover: (finger: Vector3) -> number?,
}

local HoldPicker = {}

function HoldPicker.create(button: GuiObject, name: string, cellSize: number, scale: () -> number): Picker
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.ZIndex = 10
	frame.Visible = false
	frame.Parent = button

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.ZIndex = 10
	panel.Parent = frame
	Panel.decorate(panel, 14)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = Tokens.size.stroke
	stroke.Color = Color3.fromHex(Tokens.color.outline)
	stroke.Parent = panel

	local hint = Instance.new("TextLabel")
	hint.Name = "Hint"
	hint.BackgroundTransparency = 1
	hint.AnchorPoint = Vector2.new(0, 1)
	hint.Position = UDim2.fromOffset(2, -4)
	hint.Size = UDim2.fromOffset(0, 14)
	hint.TextSize = 12
	hint.Font = Enum.Font.BuilderSansBold
	hint.TextColor3 = Color3.new(1, 1, 1)
	hint.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	hint.BackgroundTransparency = 0.15
	hint.BorderSizePixel = 0
	hint.TextXAlignment = Enum.TextXAlignment.Left
	hint.ZIndex = 11
	hint.Parent = panel

	local cells: { Cell.Cell } = {}
	local centers: { TouchMath.Point } = {}
	local current: Layout? = nil
	local hovered: number? = nil

	local function cellAt(index: number): Cell.Cell
		local cell = cells[index]
		if cell == nil then
			cell = Cell.create({ name = `Pick{index}`, width = cellSize, pouch = true, parent = frame })
			cell.instance.ZIndex = 12
			cell.instance.Active = false
			cells[index] = cell
		end
		return cell
	end

	-- Lúc mở, nút chủ nổi lên trên các nút anh em (chạy thử lần 3: quạt đạn nằm dưới nút dùng nhanh bên cạnh).
	local restingZ = button.ZIndex
	local function show(views: { Cell.View? }, layout: Layout, hintText: string?)
		button.ZIndex = restingZ + 20
		current = layout
		hovered = nil
		table.clear(centers)
		local box = layout.panel
		panel.Visible = box ~= nil
		if box then
			panel.Position = UDim2.fromOffset(box.x, box.y)
			panel.Size = UDim2.fromOffset(box.width, box.height)
		end
		hint.Text = hintText or ""
		hint.Visible = hintText ~= nil
		hint.Size = UDim2.fromOffset(Widgets.textWidth(hint.Text, 12, Enum.Font.BuilderSansBold) + 4, 14)
		for index, point in layout.points do
			local cell = cellAt(index)
			local x, y = point.x, point.y
			if layout.origin == "topLeft" and box then
				x += box.x
				y += box.y
				cell.instance.Position = UDim2.fromOffset(x - cellSize / 2, y - cellSize / 2)
			else
				cell.instance.Position = UDim2.new(0.5, x - cellSize / 2, 0.5, y - cellSize / 2)
			end
			cell.instance.Visible = true
			cell.set(views[index])
			cell.setSelected(false)
			table.insert(centers, { x = x, y = y })
		end
		for index = #layout.points + 1, #cells do
			cells[index].instance.Visible = false
		end
		frame.Visible = true
	end

	local function hover(finger: Vector3): number?
		local layout = current
		if layout == nil or not frame.Visible then
			return nil
		end
		local s = scale()
		local base = button.AbsolutePosition
		local size = button.AbsoluteSize
		local points: { TouchMath.Point } = {}
		for _, center in centers do
			if layout.origin == "topLeft" then
				table.insert(points, { x = base.X + center.x * s, y = base.Y + center.y * s })
			else
				table.insert(points, { x = base.X + size.X / 2 + center.x * s, y = base.Y + size.Y / 2 + center.y * s })
			end
		end
		local index = TouchMath.pick(points, { x = finger.X, y = finger.Y }, Config.hold.pickRadius * s)
		if index ~= hovered then
			if hovered and cells[hovered] then
				cells[hovered].setSelected(false)
			end
			hovered = index
			if index then
				cells[index].setSelected(true)
			end
		end
		return index
	end

	return {
		frame = frame,
		show = show,
		hide = function()
			button.ZIndex = restingZ
			frame.Visible = false
			current = nil
			hovered = nil
		end,
		isOpen = function()
			return frame.Visible
		end,
		hover = hover,
	}
end

return HoldPicker
