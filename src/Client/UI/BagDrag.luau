--!strict
-- Kéo thả trong màn túi đồ (GĐ1.1 đợt 2; bản vẽ GĐ1.6 bản 1 khung 2 "Kéo thả", bản 1c "Giữ rồi kéo").
--   * Chuột: nhấn trên một ô có đồ rồi rê quá 6 px thì bắt đầu kéo; giữ Ctrl lúc nhấn là kéo để tách chồng.
--   * Cảm ứng: giữ ngón tay trên món 0,3 giây không rê thì bắt đầu kéo; rê trước lúc đó là cuộn bảng.
--   * Bóng của món đi theo con trỏ; đi qua chỗ nào thì màn được báo (`hover`) để sáng chỗ nhận được, mờ chỗ không.
--   * Món 2 ô (súng lớn, D-178): bóng đúng cỡ 2 ô, bấm R khi đang kéo thì xoay; màn được báo hướng và chỗ con trỏ.
--   * Thả: màn được báo chỗ thả (`drop`). Thả ra ngoài mọi chỗ thì không làm gì (món về chỗ cũ).
-- Chỗ thả là bất kỳ GuiObject nào màn đăng ký (`register`); đi ngược từ thứ nằm trên cùng dưới con trỏ lên cha
-- để tìm chỗ gần nhất, nên ô nằm trong bảng thắng cả bảng.

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local BagView = require(ReplicatedStorage.Shared.View.BagView)
local BagCell = require(script.Parent.BagCell)
local Cell = require(script.Parent.Kit.Cell)
local SlotGrid = require(script.Parent.SlotGrid)

local MOUSE_SLOP = 6 -- px rê chuột trước khi coi là kéo
local TOUCH_SLOP = 10 -- px rê ngón tay trước khi coi là cuộn
local LONG_PRESS = 0.3 -- giây giữ ngón tay để bắt đầu kéo
local TURN_ACTION = "GameBagTurn"
local TURN_PRIORITY = Enum.ContextActionPriority.High.Value + 20 -- R không thành nạp đạn khi đang kéo
local GAP_REACH = 7 -- px (chưa nhân tỉ lệ lưới): hơn nửa khe giữa hai ô
local GAP_STEPS = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
local CLICK_GUARD = 0.2 -- giây bỏ qua cú bấm ngay sau khi thả (nút Activated cũng bắn khi nhả)

export type Handlers = {
	-- Ô này kéo được không (có đồ) và bóng của nó trông thế nào.
	source: (target: any) -> Cell.View?,
	-- `turn`: món 2 ô đang cầm dọc; nil với món 1 ô. `position`: con trỏ. Báo mỗi lần con trỏ dời hay món xoay.
	hover: (source: any, target: any?, split: boolean, turn: boolean?, position: Vector2?) -> (),
	drop: (source: any, target: any?, split: boolean, turn: boolean?, position: Vector2?) -> (),
	-- Chỗ này chỉ là nền quanh lưới ô: con trỏ ở khe giữa hai ô thì món 2 ô tính theo ô sát đó.
	gap: ((target: any) -> boolean)?,
	ghostScale: (() -> number)?, -- tỉ lệ của lưới ô so với lớp phủ, để bóng món 2 ô khớp cỡ ô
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
type Dragging = {
	target: any,
	input: InputObject,
	touch: boolean,
	split: boolean,
	ghost: Cell.Cell,
	over: any?,
	view: Cell.View,
	turn: boolean?,
	position: Vector2,
}

local BagDrag = {}

function BagDrag.new(playerGui: PlayerGui, _gui: ScreenGui, layer: Frame, handlers: Handlers): Drag
	local targets: { [Instance]: any } = {}
	local press: Press? = nil
	local dragging: Dragging? = nil
	local blockedUntil = 0

	local function hit(position: Vector2): any?
		for _, object in playerGui:GetGuiObjectsAtPosition(position.X, position.Y) do
			if object:GetAttribute(SlotGrid.SEE_THROUGH) then
				continue
			end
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

	local function aimed(position: Vector2, big: boolean): any?
		local over = hit(position)
		local gap = handlers.gap
		if not big or over == nil or gap == nil or not gap(over) then
			return over
		end
		local reach = GAP_REACH * (if handlers.ghostScale then handlers.ghostScale() else 1)
		for _, step in GAP_STEPS do
			local near = hit(position + Vector2.new(step[1], step[2]) * reach)
			if near ~= nil and not gap(near) then
				return near
			end
		end
		return over
	end

	local function place(ghost: Cell.Cell, position: Vector2)
		local origin = layer.AbsolutePosition
		local size = layer.AbsoluteSize
		local at = BagView.ghostScale(
			{ x = position.X, y = position.Y },
			{ x = origin.X, y = origin.Y },
			{ x = size.X, y = size.Y }
		)
		if at then
			ghost.instance.Position = UDim2.fromScale(at.x, at.y)
		end
	end

	-- Bóng của món 2 ô theo hướng đang cầm.
	local function shape(ghost: Cell.Cell, view: Cell.View, turn: boolean)
		local turned = table.clone(view)
		turned.turn = turn
		local w, h = SlotGrid.size(SlotGrid.BAG, true, turn)
		ghost.set(turned)
		ghost.setSize(w, h)
	end

	local function stop()
		local current = dragging
		dragging = nil
		press = nil
		if current then
			ContextActionService:UnbindAction(TURN_ACTION)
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
		local big = view.big == true
		local ghost: Cell.Cell = if big
			then BagCell.create({ name = "DragGhost" })
			else Cell.create({ name = "DragGhost" })
		if big then
			shape(ghost, view, view.turn == true)
			local fit = Instance.new("UIScale")
			fit.Name = "Fit"
			fit.Scale = if handlers.ghostScale then handlers.ghostScale() else 1
			fit.Parent = ghost.instance
		else
			ghost.set(view)
		end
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
			view = view,
			turn = if big then view.turn == true else nil,
			position = position,
		}
		if big then
			ContextActionService:BindActionAtPriority(
				TURN_ACTION,
				function(_: string, state: Enum.UserInputState): Enum.ContextActionResult
					local now = dragging
					if state == Enum.UserInputState.Begin and now then
						now.turn = not now.turn
						shape(now.ghost, now.view, now.turn == true)
						handlers.hover(now.target, now.over, now.split, now.turn, now.position)
					end
					return Enum.ContextActionResult.Sink
				end,
				false,
				TURN_PRIORITY,
				Enum.KeyCode.R
			)
		end
		if handlers.started then
			handlers.started()
		end
		local over = aimed(position, big)
		local now = dragging
		if now then
			now.over = over
			handlers.hover(now.target, over, now.split, now.turn, position)
		end
	end

	local function moved(position: Vector2)
		local current = dragging
		if current == nil then
			return
		end
		place(current.ghost, position)
		local over = aimed(position, current.turn ~= nil)
		current.position = position
		if over ~= current.over or current.turn ~= nil then
			current.over = over
			handlers.hover(current.target, over, current.split, current.turn, position)
		end
	end

	local function finish(position: Vector2)
		local current = dragging
		if current == nil then
			return
		end
		local over = aimed(position, current.turn ~= nil)
		local source, split, turn = current.target, current.split, current.turn
		stop()
		handlers.drop(source, over, split, turn, position)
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
		if targets[object] ~= nil then
			targets[object] = target
			return
		end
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
