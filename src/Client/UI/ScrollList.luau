--!strict
-- Vùng cuộn dọc có thanh kéo bên phải, thay cho nút sang trang (D-179; docs/design/GD4/GD4-2-thanh-keo.png).
--   * Lăn chuột, vuốt tay, kéo thanh hoặc bấm vào rãnh. Thanh của Roblox không kéo được bằng ngón tay nên vẽ thanh riêng.
--   * Nội dung vừa khung thì thanh ẩn.
--   * `memory.y` giữ chỗ đang cuộn: màn cửa hàng dựng lại mỗi lần chọn món mà không nhảy về đầu.
--   * `rows`: chỉ dựng các hàng đang thấy, vì cửa hàng có thể có vài trăm món.
local Input = game:GetService("UserInputService")
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local P = T.Palette

export type Memory = { y: number }

local ScrollList = {}
local TOUCH_WIDTH = 34 -- bề rộng chạm được của thanh trên điện thoại

-- CanvasPosition tính bằng px màn hình; mọi số ở đây (và `memory.y`) là px trước UIScale.
local function scaleOf(list: ScrollingFrame, height: number): number
	return if list.AbsoluteSize.Y > 0 then list.AbsoluteSize.Y / height else 1
end

function ScrollList.create(
	parent: GuiObject,
	x: number,
	y: number,
	w: number,
	h: number,
	bar: number,
	content: number,
	memory: Memory
): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Name = "ScrollList"
	list.Position = UDim2.fromOffset(x, y)
	list.Size = UDim2.fromOffset(w, h)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 0
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	list.CanvasSize = UDim2.fromOffset(0, content)
	list.Parent = parent
	local span = content - h
	if span <= 0 then
		memory.y = 0
		return list
	end
	memory.y = math.clamp(memory.y, 0, span)
	list.CanvasPosition = Vector2.new(0, memory.y * scaleOf(list, h))

	local trackHeight = h - 8
	local track = U.Frame(
		parent,
		"ScrollTrack",
		x + w - bar - 3,
		y + 4,
		bar,
		trackHeight,
		P.EmptySlotBg,
		math.floor(bar / 2),
		P.EmptySlotBorder,
		T.Stroke.Thin
	)
	track.ZIndex = 5
	local size = math.max(36, math.floor(trackHeight * h / content))
	local thumb = U.Frame(track, "Thumb", 2, 0, bar - 4, size, P.InkBorder, math.floor((bar - 4) / 2))
	local travel = trackHeight - size
	local function place()
		memory.y = math.clamp(list.CanvasPosition.Y / scaleOf(list, h), 0, span)
		thumb.Position = UDim2.fromOffset(2, math.floor(memory.y / span * travel))
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(place)
	place()

	local hit = Instance.new("TextButton")
	hit.Name = "ScrollHit"
	hit.Text = ""
	hit.BackgroundTransparency = 1
	hit.AutoButtonColor = false
	hit.AnchorPoint = Vector2.new(0.5, 0)
	hit.Position = UDim2.fromScale(0.5, 0)
	hit.Size = UDim2.new(0, if Input.TouchEnabled then TOUCH_WIDTH else bar + 8, 1, 0)
	hit.ZIndex = 6
	hit.Parent = track
	local moving: RBXScriptConnection? = nil
	local ending: RBXScriptConnection? = nil
	local function stop()
		if moving then
			moving:Disconnect()
			moving = nil
		end
		if ending then
			ending:Disconnect()
			ending = nil
		end
	end
	hit.InputBegan:Connect(function(input: InputObject)
		local touch = input.UserInputType == Enum.UserInputType.Touch
		if not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		stop()
		local top = input.Position.Y - thumb.AbsolutePosition.Y
		-- Bấm vào rãnh, ngoài tay kéo: tay kéo nhảy tới con trỏ.
		local grab = if top >= 0 and top <= thumb.AbsoluteSize.Y then top else thumb.AbsoluteSize.Y / 2
		local function drag(at: number)
			local reach = track.AbsoluteSize.Y - thumb.AbsoluteSize.Y
			if reach > 0 then
				local part = math.clamp((at - grab - track.AbsolutePosition.Y) / reach, 0, 1)
				list.CanvasPosition = Vector2.new(0, part * span * scaleOf(list, h))
			end
		end
		drag(input.Position.Y)
		moving = Input.InputChanged:Connect(function(change: InputObject)
			if change == input or (not touch and change.UserInputType == Enum.UserInputType.MouseMovement) then
				drag(change.Position.Y)
			end
		end)
		ending = Input.InputEnded:Connect(function(change: InputObject)
			if change == input or (not touch and change.UserInputType == Enum.UserInputType.MouseButton1) then
				stop()
			end
		end)
	end)
	list.Destroying:Connect(stop)
	return list
end

-- Dựng hàng 1..count (mỗi hàng cao `stride`, hàng đầu ở `top`) khi cuộn tới, bỏ khi ra khỏi khung.
function ScrollList.rows(
	list: ScrollingFrame,
	count: number,
	top: number,
	stride: number,
	height: number,
	draw: (Frame, number) -> ()
)
	local shown: { [number]: Frame } = {}
	local function refresh()
		local from = list.CanvasPosition.Y / scaleOf(list, height)
		local first = math.max(1, math.floor((from - top) / stride))
		local last = math.min(count, math.ceil((from + height - top) / stride) + 1)
		for row, holder in shown do
			if row < first or row > last then
				holder:Destroy()
				shown[row] = nil
			end
		end
		for row = first, last do
			if not shown[row] then
				local holder = Instance.new("Frame")
				holder.Name = `Row{row}`
				holder.BackgroundTransparency = 1
				holder.Position = UDim2.fromOffset(0, top + (row - 1) * stride)
				holder.Size = UDim2.new(1, 0, 0, stride)
				holder.Parent = list
				shown[row] = holder
				draw(holder, row)
			end
		end
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(refresh)
	refresh()
end

-- Thanh chỉ chỗ đang cuộn cho danh sách co giãn theo màn: máy cảm ứng tự giấu thanh của Roblox khi không vuốt.
-- `holder` là khung ngoài cùng cỡ với `list`; nội dung vừa khung thì thanh ẩn.
function ScrollList.mark(holder: GuiObject, list: ScrollingFrame, width: number)
	list.ScrollBarThickness = 0
	local thumb = U.Frame(holder, "ScrollMark", 0, 0, width, 1, P.InkBorder, math.floor(width / 2))
	thumb.AnchorPoint = Vector2.new(1, 0)
	thumb.ZIndex = 5
	local function place()
		local window, canvas = list.AbsoluteWindowSize.Y, list.AbsoluteCanvasSize.Y
		thumb.Visible = window > 0 and canvas > window + 1
		if thumb.Visible then
			thumb.Size = UDim2.new(0, width, window / canvas, 0)
			thumb.Position = UDim2.fromScale(1, math.clamp(list.CanvasPosition.Y / canvas, 0, 1 - window / canvas))
		end
	end
	for _, name in { "CanvasPosition", "AbsoluteWindowSize", "AbsoluteCanvasSize" } do
		list:GetPropertyChangedSignal(name):Connect(place)
	end
	place()
end

return ScrollList
