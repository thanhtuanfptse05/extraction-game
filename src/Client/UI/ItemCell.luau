--!strict
-- Một ô đồ dùng chung cho balo, trang bị, vật chứa và ô dùng nhanh (docs/design/ui-chang-a.png).
-- Bản map xám chưa có icon (icon render 3D làm ở giai đoạn làm đẹp): ô hiện tên món.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Data.Items)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Theme = require(script.Parent.Theme)

export type Cell = {
	button: TextButton,
	set: (stack: Types.Stack?, placeholderKey: string?) -> (),
	setSelected: (boolean) -> (),
	setCorner: (string?) -> (), -- chữ nhỏ góc trên trái (phím ô dùng nhanh)
	setAlwaysCount: (boolean) -> (), -- luôn hiện số, kể cả 1 và 0 (ô dùng nhanh)
}

local ItemCell = {}

function ItemCell.create(parent: Instance, name: string, size: number): Cell
	local button = Instance.new("TextButton")
	button.Name = name
	button.Size = UDim2.fromOffset(size, size)
	button.BackgroundColor3 = Color3.fromRGB(22, 40, 58)
	button.BackgroundTransparency = 0.1
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Text = ""
	button.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = button
	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.line
	stroke.Transparency = 0.75
	stroke.Thickness = 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = button

	local label = Theme.label("Name", 10)
	label.Position = UDim2.fromOffset(5, 5)
	label.Size = UDim2.new(1, -10, 1, -20)
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = button

	local count = Theme.label("Count", 10)
	count.AnchorPoint = Vector2.new(1, 1)
	count.Position = UDim2.new(1, -5, 1, -3)
	count.Size = UDim2.fromOffset(40, 12)
	count.TextXAlignment = Enum.TextXAlignment.Right
	count.TextWrapped = false
	count.Parent = button

	local cornerLabel = Theme.label("Corner", 10, true)
	cornerLabel.Position = UDim2.fromOffset(5, 4)
	cornerLabel.Size = UDim2.fromOffset(20, 12)
	cornerLabel.TextWrapped = false
	cornerLabel.Visible = false
	cornerLabel.Parent = button

	local current: Types.Stack? = nil
	local placeholder: string? = nil
	local alwaysCount = false

	local function render()
		local stack = current
		if stack then
			local def = Items.byId[stack.id]
			label.Text = if def then Text.get(def.nameKey) else stack.id
			-- Hết món (ô dùng nhanh): chữ mờ, số 0 màu đỏ.
			local empty = stack.count <= 0
			label.TextColor3 = if empty then Theme.textDim else Theme.text
			count.TextColor3 = if empty then Theme.red else Theme.text
			local showCount = alwaysCount or stack.count > 1 or (def ~= nil and def.stack > 1)
			count.Text = if showCount then Text.number(stack.count) else ""
		else
			label.Text = if placeholder then Text.get(placeholder :: string) else ""
			label.TextColor3 = Theme.textDim
			count.Text = ""
		end
		if cornerLabel.Visible then
			label.Position = UDim2.fromOffset(5, 18)
			label.Size = UDim2.new(1, -10, 1, -32)
		end
	end

	Text.onLanguageChanged(render)

	return {
		button = button,
		set = function(stack: Types.Stack?, placeholderKey: string?)
			current = stack
			placeholder = placeholderKey
			render()
		end,
		setSelected = function(value: boolean)
			stroke.Color = if value then Theme.orange else Theme.line
			stroke.Transparency = if value then 0 else 0.75
			stroke.Thickness = if value then 2 else 1
		end,
		setAlwaysCount = function(value: boolean)
			alwaysCount = value
			render()
		end,
		setCorner = function(textValue: string?)
			cornerLabel.Visible = textValue ~= nil
			cornerLabel.Text = textValue or ""
			render()
		end,
	}
end

return ItemCell
