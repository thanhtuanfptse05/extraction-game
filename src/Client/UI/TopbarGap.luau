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

return TopbarGap
