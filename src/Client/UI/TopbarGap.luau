--!strict
-- Nút menu và chat của Roblox luôn vẽ đè lên game ở góc trên trái. Bảng dùng DeviceSafeInsets (điện thoại) chạm tới
-- vùng đó, nên chữ và nút ở hàng tiêu đề phải bắt đầu sau các nút này.
local Gui = game:GetService("GuiService")

local TopbarGap = {}

-- Bề rộng bị nút Roblox che, tính từ mép trái của bảng rộng `width` nằm giữa `shade`, theo đơn vị của bảng
-- (trước khi nhân `scale`). Không bị che thì trả 0.
function TopbarGap.left(shade: GuiObject, width: number, scale: number): number
	local screen = shade:FindFirstAncestorWhichIsA("ScreenGui")
	local free = Gui.TopbarInset
	if screen == nil or screen.ScreenInsets ~= Enum.ScreenInsets.DeviceSafeInsets or free.Width <= 0 or scale <= 0 then
		return 0
	end
	local edge = shade.AbsolutePosition.X + (shade.AbsoluteSize.X - width * scale) / 2
	return math.max(0, (free.Min.X - edge) / scale)
end

-- Tiêu đề của bảng vẽ bằng cách khác: dịch `label` sang phải vừa đủ để ra khỏi các nút, thu bề rộng theo. Gọi một lần
-- sau khi đặt cỡ; nhãn tự tính lại khi bảng đổi chỗ, đổi tỉ lệ hoặc nút Roblox đổi cỡ.
function TopbarGap.avoid(label: TextLabel)
	local home, full = label.Position, label.Size
	if not label.TextScaled then
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = label.TextSize
		limit.Parent = label
		label.TextScaled = true
	end
	local moved = 0
	local function update()
		local screen = label:FindFirstAncestorWhichIsA("ScreenGui")
		if screen == nil then
			return
		end
		local scale = 1
		local at: Instance? = label
		while at and at ~= screen.Parent do
			local own = at:FindFirstChildOfClass("UIScale")
			if own then
				scale *= own.Scale
			end
			at = at.Parent
		end
		local free = Gui.TopbarInset
		local want = 0
		-- Gốc tọa độ nằm ngay dưới thanh trên của Roblox, nên chỉ nhãn có y âm mới có thể bị che.
		if
			screen.ScreenInsets ~= Enum.ScreenInsets.CoreUISafeInsets
			and free.Width > 0
			and scale > 0
			and label.AbsolutePosition.Y < 0
		then
			want = math.max(0, (free.Min.X + 6 - (label.AbsolutePosition.X - moved * scale)) / scale)
		end
		if math.abs(want - moved) > 0.5 then
			moved = want
			label.Position = home + UDim2.fromOffset(moved, 0)
			label.Size = full - UDim2.fromOffset(moved, 0)
		end
	end
	local links = {
		label:GetPropertyChangedSignal("AbsolutePosition"):Connect(update),
		Gui:GetPropertyChangedSignal("TopbarInset"):Connect(update),
	}
	label.Destroying:Once(function()
		for _, link in links do
			link:Disconnect()
		end
	end)
	update()
end

return TopbarGap
