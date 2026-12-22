--!strict
-- Nút tròn đỏ dấu ✕ (bản vẽ GĐ1.6-9e nút hủy, 9f và 9g nút đóng bản đồ): nền đỏ chuyển từ #FF7A6A xuống #EF4040,
-- viền 3 màu viền của bộ khung UI, bóng đổ 4. Chữ phím (nếu có) ở góc dưới phải, chỉ hiện khi chơi bằng bàn phím.
-- Dấu ✕ vẽ bằng hai thanh trắng (không dùng ký tự, font nào cũng như nhau).

local KeyChip = require(script.Parent.KeyChip)
local Tokens = require(script.Parent.Kit.Tokens)

export type RedButton = {
	instance: TextButton,
	onClick: (callback: () -> ()) -> (),
}

local OUTLINE = Color3.fromHex(Tokens.color.outline)

local RedButton = {}

-- `size`: đường kính (px ở UIScale 1). `keyName`: tên phím trong Enum.KeyCode, ví dụ "X".
function RedButton.create(name: string, size: number, keyName: string?, parent: Instance?): RedButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = ""
	button.AutoButtonColor = false
	button.Size = UDim2.fromOffset(size, size)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BorderSizePixel = 0
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = button
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(Color3.fromHex("#FF7A6A"), Color3.fromHex("#EF4040"))
	gradient.Parent = button
	local rim = Instance.new("UIStroke")
	rim.Color = OUTLINE
	rim.Thickness = 3
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Parent = button

	-- Bóng đổ: đĩa màu viền lệch xuống 4, nằm dưới nút.
	local shadow = Instance.new("Frame")
	shadow.Name = "Shadow"
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.new(0.5, 0, 0.5, 4)
	shadow.Size = UDim2.new(1, 6, 1, 6)
	shadow.BackgroundColor3 = OUTLINE
	shadow.BorderSizePixel = 0
	shadow.ZIndex = -1
	shadow.Parent = button
	local shadowRound = Instance.new("UICorner")
	shadowRound.CornerRadius = UDim.new(0.5, 0)
	shadowRound.Parent = shadow

	local arm = math.floor(size * 0.5 + 0.5)
	for index, angle in { 45, -45 } do
		local bar = Instance.new("Frame")
		bar.Name = `Cross{index}`
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Size = UDim2.fromOffset(arm, math.max(3, math.floor(size / 11)))
		bar.Rotation = angle
		bar.BackgroundColor3 = Color3.new(1, 1, 1)
		bar.BorderSizePixel = 0
		bar.ZIndex = 2
		bar.Parent = button
		local barRound = Instance.new("UICorner")
		barRound.CornerRadius = UDim.new(0.5, 0)
		barRound.Parent = bar
	end

	if keyName then
		local chip = KeyChip(keyName, button)
		chip.Position = UDim2.new(1, -12, 1, -12)
	end

	button.Parent = parent
	return {
		instance = button,
		onClick = function(callback: () -> ())
			button.Activated:Connect(callback)
		end,
	}
end

return RedButton
