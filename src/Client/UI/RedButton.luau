--!strict
-- Shared close button with a single rounded edge and an inset bevel.
local KeyChip = require(script.Parent.KeyChip)
local Tokens = require(script.Parent.Kit.Tokens)

export type RedButton = {
	instance: Frame, -- khung ngoài: đặt Position, AnchorPoint, LayoutOrder, Visible ở đây
	button: TextButton,
	onClick: (callback: () -> ()) -> (),
}

local T = require(script.Parent.UITheme)
local OUTLINE = Color3.fromHex(Tokens.color.outline)

local RedButton = {}

-- `size`: đường kính (px ở UIScale 1). `keyName`: tên phím trong Enum.KeyCode, ví dụ "X".
function RedButton.create(name: string, size: number, keyName: string?, parent: Instance?): RedButton
	local holder = Instance.new("Frame")
	holder.Name = name
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(size, size)

	local button = Instance.new("TextButton")
	button.Name = "Button"
	button.Text = ""
	button.AutoButtonColor = false
	button.Size = UDim2.fromScale(1, 1)
	button.ZIndex = 2
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BorderSizePixel = 0
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, T.Radius.Button)
	round.Parent = button
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color =
		T.buttonFill("danger", T.Button.Danger.highlight, T.Button.Danger.face, size, T.Depth.SmallButton, T.Stroke.Ink)
	gradient.Parent = button
	local rim = Instance.new("UIStroke")
	rim.Color = OUTLINE
	rim.Thickness = T.Stroke.Ink
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Parent = button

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
		barRound.CornerRadius = UDim.new(0, T.Radius.Button)
		barRound.Parent = bar
	end

	if keyName then
		local chip = KeyChip(keyName, holder)
		chip.Position = UDim2.new(1, -12, 1, -12)
		chip.ZIndex = 3
	end

	button.Parent = holder
	holder.Parent = parent
	return {
		instance = holder,
		button = button,
		onClick = function(callback: () -> ())
			button.Activated:Connect(callback)
		end,
	}
end

return RedButton
