--!strict
-- Màu và kiểu chung của UI (bản vẽ docs/design/ui-chang-a.png, Tuán duyệt 16/12).
-- Bảng xanh đen hơi trong suốt, viền mảnh xanh nhạt, chữ trắng đậm.
-- Màu có nghĩa: xanh lá = đồng ý, cam = đang chọn hoặc cảnh báo, đỏ = máu hoặc nguy hiểm, xanh dương = nút phụ.

local Theme = {
	panel = Color3.fromRGB(16, 30, 44),
	panelTransparency = 0.18,
	line = Color3.fromRGB(140, 190, 230),
	lineTransparency = 0.65,
	corner = 6,
	text = Color3.fromRGB(255, 255, 255),
	textDim = Color3.fromRGB(159, 179, 196),
	track = Color3.fromRGB(255, 255, 255),
	trackTransparency = 0.88,

	green = Color3.fromRGB(95, 210, 122),
	orange = Color3.fromRGB(255, 154, 60),
	red = Color3.fromRGB(229, 72, 77),
	blue = Color3.fromRGB(79, 179, 255),
	stamina = Color3.fromRGB(242, 209, 75),
	food = Color3.fromRGB(224, 164, 88), -- thanh đói (A8)
	water = Color3.fromRGB(79, 209, 197), -- thanh khát (A8)

	font = Font.fromName("Montserrat", Enum.FontWeight.Bold),
	fontRegular = Font.fromName("Montserrat", Enum.FontWeight.Medium),
}

function Theme.panelFrame(name: string): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = Theme.panel
	frame.BackgroundTransparency = Theme.panelTransparency
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.corner)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.line
	stroke.Transparency = Theme.lineTransparency
	stroke.Thickness = 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = frame
	return frame
end

function Theme.label(name: string, size: number, dim: boolean?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.FontFace = if dim then Theme.fontRegular else Theme.font
	label.TextSize = size
	label.TextColor3 = if dim then Theme.textDim else Theme.text
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.Text = "" -- tránh chữ mặc định "Label" của Roblox khi chưa đặt chữ
	return label
end

-- Nút vô hình Modal = true: Roblox nhả chuột ngay khi màn chứa nó hiện lên
-- (đặt MouseBehavior từng khung hình đôi khi phải bấm chuột một cái mới nhả).
function Theme.freeMouse(parent: Instance)
	local button = Instance.new("TextButton")
	button.Name = "FreeMouse"
	button.Modal = true
	button.Text = ""
	button.BackgroundTransparency = 1
	-- 1x1 px: nút 0x0 có thể bị Roblox coi là không hiện nên Modal không có tác dụng.
	button.Size = UDim2.fromOffset(1, 1)
	button.ZIndex = 0
	button.Selectable = false
	button.Parent = parent
end

-- Thanh tiến trình: trả về khung nền và phần tô (đặt Size.X.Scale của phần tô).
function Theme.bar(name: string, height: number, color: Color3): (Frame, Frame)
	local track = Instance.new("Frame")
	track.Name = name
	track.Size = UDim2.new(1, 0, 0, height)
	track.BackgroundColor3 = Theme.track
	track.BackgroundTransparency = Theme.trackTransparency
	track.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 2)
	corner.Parent = track
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 2)
	fillCorner.Parent = fill
	return track, fill
end

return Theme
