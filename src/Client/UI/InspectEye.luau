--!strict
-- Dùng khối UI để biểu tượng vẫn rõ khi đổi tỉ lệ và không phụ thuộc atlas.
return function(parent: GuiObject, color: Color3, x: UDim)
	local eye = Instance.new("Frame")
	eye.Name = "Eye"
	eye.AnchorPoint = Vector2.new(0.5, 0.5)
	eye.Position = UDim2.new(x, UDim.new(0.5, 0))
	eye.Size = UDim2.fromOffset(16, 16)
	eye.BackgroundTransparency = 1
	eye.Rotation = 45
	eye.ZIndex = parent.ZIndex + 1
	eye.Parent = parent
	local edge = Instance.new("UIStroke")
	edge.Color = color
	edge.Thickness = 2
	edge.Parent = eye
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 5)
	corner.Parent = eye
	local pupil = Instance.new("Frame")
	pupil.Size = UDim2.fromOffset(8, 8)
	pupil.Position = UDim2.fromOffset(4, 4)
	pupil.BackgroundColor3 = color
	pupil.BorderSizePixel = 0
	pupil.ZIndex = eye.ZIndex
	pupil.Parent = eye
	Instance.new("UICorner", pupil).CornerRadius = UDim.new(0.5, 0)
end
