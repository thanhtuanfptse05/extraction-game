--!strict
-- Nền tối phủ kín màn cho các bảng nằm trong vùng an toàn (CoreUISafeInsets, DeviceSafeInsets).
-- Vùng an toàn bắt đầu dưới thanh trên của Roblox, nên nền tối cỡ (1, 1) để hở một dải ở mép trên (Tuán báo
-- 01/01/2027, màn cửa hàng). Lớp nền vẽ ở đây tràn ra ngoài vùng an toàn như MapScreen; `shade` giữ nguyên cỡ vì các
-- màn đo AbsoluteSize của nó để xếp bảng. Lớp nền là anh em của `shade`: nhiều màn xóa hết con của `shade` khi vẽ lại.

local OVERFLOW = 1000 -- điểm ảnh tràn ra mỗi phía, lớn hơn mọi thanh trên và tai thỏ

local ScreenDim = {}

-- Gọi sau khi `shade` (con trực tiếp của ScreenGui) đã có màu, độ trong và cha.
function ScreenDim.cover(shade: GuiObject): Frame
	local gui = shade.Parent :: ScreenGui
	gui.ClipToDeviceSafeArea = false
	local dim = Instance.new("Frame")
	dim.Name = "ScreenDim"
	dim.BackgroundColor3 = shade.BackgroundColor3
	dim.BackgroundTransparency = shade.BackgroundTransparency
	dim.BorderSizePixel = 0
	dim.Position = UDim2.fromOffset(-OVERFLOW, -OVERFLOW)
	dim.Size = UDim2.new(1, OVERFLOW * 2, 1, OVERFLOW * 2)
	dim.ZIndex = shade.ZIndex - 1
	dim.Visible = shade.Visible
	dim.Parent = gui
	shade.BackgroundTransparency = 1
	shade:GetPropertyChangedSignal("Visible"):Connect(function()
		dim.Visible = shade.Visible
	end)
	return dim
end

return ScreenDim
