--!strict
-- Kéo thả trong màn túi đồ (GĐ1.1 đợt 2; bản vẽ GĐ1.6 bản 1 khung 2 "Kéo thả", bản 1c "Giữ rồi kéo").
--   * Chuột: nhấn trên một ô có đồ rồi rê quá 6 px thì bắt đầu kéo; giữ Ctrl lúc nhấn là kéo để tách chồng.
--   * Cảm ứng: giữ ngón tay trên món 0,3 giây không rê thì bắt đầu kéo; rê trước lúc đó là cuộn bảng.
--   * Bóng của món đi theo con trỏ; đi qua chỗ nào thì màn được báo (`hover`) để sáng chỗ nhận được, mờ chỗ không.
--   * Thả: màn được báo chỗ thả (`drop`). Thả ra ngoài mọi chỗ thì không làm gì (món về chỗ cũ).
-- Chỗ thả là bất kỳ GuiObject nào màn đăng ký (`register`); đi ngược từ thứ nằm trên cùng dưới con trỏ lên cha
-- để tìm chỗ gần nhất, nên ô nằm trong bảng thắng cả bảng.

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Cell = require(script.Parent.Kit.Cell)

local MOUSE_SLOP = 6 -- px rê chuột trước khi coi là kéo
local TOUCH_SLOP = 10 -- px rê ngón tay trước khi coi là cuộn
local LONG_PRESS = 0.3 -- giây giữ ngón tay để bắt đầu kéo
local CLICK_GUARD = 0.2 -- giây bỏ qua cú bấm ngay sau khi thả (nút Activated cũng bắn khi nhả)

export type Handlers = {
	-- Ô này kéo được không (có đồ) và bóng của nó trông thế nào.
	source: (target: any) -> Cell.View?,
	hover: (source: any, target: any?, split: boolean) -> (),
	drop: (source: any, target: any?, split: boolean) -> (),
	started: (() -> ())?,
	ended: (() -> ())?,
}

export type Drag = {
	register: (gui: GuiObject, target: any, draggable: boolean) -> (),
	isDragging: () -> boolean,
	-- Vừa thả xong: cú bấm kèm theo không tính là chọn món.
	clickBlocked: () -> boolean,
	cancel: () -> (),
}

type Press = { target: any, start: Vector2, input: InputObject, touch: boolean, split: boolean }
type Dragging = { target: any, input: InputObject, touch: boolean, split: boolean, ghost: Cell.Cell, over: any? }

local BagDrag = {}

function BagDrag.new(playerGui: PlayerGui, gui: ScreenGui, layer: Frame, handlers: Handlers): Drag
	local targets: { [Instance]: any } = {}
	local press: Press? = nil
	local dragging: Dragging? = nil
	local blockedUntil = 0

	-- Vị trí của InputObject (không gồm thanh trên cùng) sang vị trí tuyệt đối của khung trong ScreenGui này.
	local function absolute(position: Vector2): Vector2
		if gui.IgnoreGuiInset then
			local inset = GuiService:GetGuiInset()
			return position + inset
		end
		return position
	end

	local function hit(position: Vector2): any?
		for _, object in playerGui:GetGuiObjectsAtPosition(position.X, position.Y) do
			local node: Instance? = object
			while node ~= nil and node ~= playerGui do
				local target = targets[node]
				if target ~= nil then
					return target
				end
				node = node.Parent
			end
		end
		return nil
	end

	local function place(ghost: Cell.Cell, position: Vector2)
		local at = absolute(position)
		local origin = layer.AbsolutePosition
		local size = layer.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			return
		end
		-- Đặt theo tỉ lệ của lớp phủ nên UIScale của màn không làm lệch bóng khỏi con trỏ.
		ghost.instance.Position = UDim2.fromScale((at.X - origin.X) / size.X, (at.Y - origin.Y) / size.Y)
	end

	local function stop()
		local current = dragging
		dragging = nil
		press = nil
		if current then
			current.ghost.instance:Destroy()
			if current.over ~= nil then
				handlers.hover(current.target, nil, current.split)
			end
			blockedUntil = os.clock() + CLICK_GUARD
			if handlers.ended then
				handlers.ended()
			end
		end
	end

	local function begin(current: Press, position: Vector2)
		local view = handlers.source(current.target)
		if view == nil then
			press = nil
			return
		end
		local ghost = Cell.create({ name = "DragGhost" })
		ghost.set(view)
		ghost.instance.AnchorPoint = Vector2.new(0.5, 0.5)
		ghost.instance.Active = false
		ghost.instance.ZIndex = 50
		for _, child in ghost.instance:GetDescendants() do
			if child:IsA("GuiObject") then
				child.ZIndex += 50
			end
		end
		ghost.instance.Parent = layer
		place(ghost, position)
		press = nil
		dragging = {
			target = current.target,
			input = current.input,
			touch = current.touch,
			split = current.split,
			ghost = ghost,
			over = nil,
		}
		if handlers.started then
			handlers.started()
		end
		local over = hit(position)
		if dragging then
			dragging.over = over
		end
		handlers.hover(current.target, over, current.split)
	end

	local function moved(position: Vector2)
		local current = dragging
		if current == nil then
			return
		end
		place(current.ghost, position)
		local over = hit(position)
		if over ~= current.over then
			current.over = over
			handlers.hover(current.target, over, current.split)
		end
	end

	local function finish(position: Vector2)
		local current = dragging
		if current == nil then
			return
		end
		local over = hit(position)
		local source, split = current.target, current.split
		stop()
		handlers.drop(source, over, split)
	end

	UserInputService.InputChanged:Connect(function(input: InputObject)
		local current = dragging
		if current then
			local mouse = not current.touch and input.UserInputType == Enum.UserInputType.MouseMovement
			if mouse or input == current.input then
				moved(Vector2.new(input.Position.X, input.Position.Y))
			end
			return
		end
		local pending = press
		if pending == nil then
			return
		end
		local position = Vector2.new(input.Position.X, input.Position.Y)
		if pending.touch then
			if input == pending.input and (position - pending.start).Magnitude > TOUCH_SLOP then
				press = nil -- ngón tay rê sớm: đang cuộn bảng
			end
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			if (position - pending.start).Magnitude > MOUSE_SLOP then
				begin(pending, position)
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		local current = dragging
		if current then
			local mouse = not current.touch and input.UserInputType == Enum.UserInputType.MouseButton1
			if mouse or input == current.input then
				finish(Vector2.new(input.Position.X, input.Position.Y))
			end
			return
		end
		local pending = press
		if pending and (input == pending.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
			press = nil
		end
	end)

	local function register(object: GuiObject, target: any, draggable: boolean)
		targets[object] = target
		object.Destroying:Connect(function()
			targets[object] = nil
		end)
		if not draggable then
			return
		end
		object.InputBegan:Connect(function(input: InputObject)
			if dragging ~= nil then
				return
			end
			local touch = input.UserInputType == Enum.UserInputType.Touch
			if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			if handlers.source(target) == nil then
				return
			end
			local current: Press = {
				target = target,
				start = Vector2.new(input.Position.X, input.Position.Y),
				input = input,
				touch = touch,
				split = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
					or UserInputService:IsKeyDown(Enum.KeyCode.RightControl),
			}
			press = current
			if touch then
				task.delay(LONG_PRESS, function()
					if press == current and dragging == nil then
						begin(current, current.start)
					end
				end)
			end
		end)
	end

	return {
		register = register,
		isDragging = function(): boolean
			return dragging ~= nil
		end,
		clickBlocked = function(): boolean
			return os.clock() < blockedUntil
		end,
		cancel = stop,
	}
end

return BagDrag
