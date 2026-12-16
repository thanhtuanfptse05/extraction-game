--!strict
-- Bảng trạng thái góc dưới trái (màn 1 của docs/design/ui-chang-a.png).
-- A2: thể lực và trọng lượng. A4: thanh máu ở trên cùng.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Theme = require(script.Parent.Theme)

local WIDTH = 240 -- rộng hơn bản vẽ để chừa chỗ cho chữ dịch dài; chữ dài quá thì xuống dòng

export type Values = {
	health: number,
	healthMax: number,
	stamina: number,
	staminaMax: number,
	exhausted: boolean,
	weight: number,
	capacity: number,
	tierIndex: number,
	tierKey: string,
}

export type Hud = {
	gui: ScreenGui,
	update: (Values) -> (),
}

local StatusHud = {}

-- Nhẹ xanh dương, Trung bình vàng, Nặng cam, Quá tải đỏ.
local function tierColor(index: number): Color3
	if index <= 1 then
		return Theme.blue
	elseif index == 2 then
		return Theme.stamina
	elseif index == 3 then
		return Theme.orange
	end
	return Theme.red
end

local function row(parent: Instance, order: number, height: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = `Row{order}`
	frame.LayoutOrder = order
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, height)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = parent
	return frame
end

function StatusHud.create(parent: Instance): Hud
	local gui = Instance.new("ScreenGui")
	gui.Name = "StatusHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10

	local scale = Instance.new("UIScale")
	scale.Parent = gui
	local function rescale()
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else 900
		scale.Scale = math.clamp(height / 900, 0.8, 1.5)
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	local panel = Theme.panelFrame("Status")
	panel.AnchorPoint = Vector2.new(0, 1)
	panel.Position = UDim2.new(0, 14, 1, -14)
	panel.Size = UDim2.fromOffset(WIDTH, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Parent = gui

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 9)
	padding.PaddingBottom = UDim.new(0, 9)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = panel
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 5)
	list.Parent = panel

	-- Máu: chấm đỏ, thanh đỏ, số.
	local healthRow = row(panel, 1, 14)
	local healthDot = Instance.new("Frame")
	healthDot.Name = "Dot"
	healthDot.Size = UDim2.fromOffset(8, 8)
	healthDot.Position = UDim2.new(0, 2, 0.5, -4)
	healthDot.BackgroundColor3 = Theme.red
	healthDot.BorderSizePixel = 0
	healthDot.Parent = healthRow
	local healthTrack, healthFill = Theme.bar("Bar", 8, Theme.red)
	healthTrack.AnchorPoint = Vector2.new(0, 0.5)
	healthTrack.Position = UDim2.new(0, 18, 0.5, 0)
	healthTrack.Size = UDim2.new(1, -66, 0, 8)
	healthTrack.Parent = healthRow
	local healthValue = Theme.label("Value", 12)
	healthValue.AnchorPoint = Vector2.new(1, 0.5)
	healthValue.Position = UDim2.fromScale(1, 0.5)
	healthValue.Size = UDim2.fromOffset(44, 14)
	healthValue.TextXAlignment = Enum.TextXAlignment.Right
	healthValue.TextWrapped = false
	healthValue.Parent = healthRow

	-- Thể lực: chấm màu, thanh, số.
	local staminaRow = row(panel, 2, 14)
	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.Size = UDim2.fromOffset(8, 8)
	dot.Position = UDim2.new(0, 2, 0.5, -4)
	dot.BackgroundColor3 = Theme.stamina
	dot.BorderSizePixel = 0
	dot.Parent = staminaRow
	local staminaTrack, staminaFill = Theme.bar("Bar", 8, Theme.stamina)
	staminaTrack.AnchorPoint = Vector2.new(0, 0.5)
	staminaTrack.Position = UDim2.new(0, 18, 0.5, 0)
	staminaTrack.Size = UDim2.new(1, -66, 0, 8)
	staminaTrack.Parent = staminaRow
	local staminaValue = Theme.label("Value", 12)
	staminaValue.AnchorPoint = Vector2.new(1, 0.5)
	staminaValue.Position = UDim2.fromScale(1, 0.5)
	staminaValue.Size = UDim2.fromOffset(44, 14)
	staminaValue.TextXAlignment = Enum.TextXAlignment.Right
	staminaValue.TextWrapped = false
	staminaValue.Parent = staminaRow

	-- Trọng lượng: chữ "Trọng lượng · <mức>" bên trái, "x / y kg" bên phải, thanh mảnh bên dưới.
	local weightRow = row(panel, 3, 16)
	local weightLabel = Theme.label("Label", 11, true)
	weightLabel.Size = UDim2.new(0.6, 0, 0, 14)
	weightLabel.AutomaticSize = Enum.AutomaticSize.Y
	weightLabel.Parent = weightRow
	local weightValue = Theme.label("Value", 11)
	weightValue.AnchorPoint = Vector2.new(1, 0)
	weightValue.Position = UDim2.fromScale(1, 0)
	weightValue.Size = UDim2.new(0.4, 0, 0, 14)
	weightValue.AutomaticSize = Enum.AutomaticSize.Y
	weightValue.TextXAlignment = Enum.TextXAlignment.Right
	weightValue.Parent = weightRow
	local weightTrack, weightFill = Theme.bar("WeightBar", 5, Theme.blue)
	weightTrack.LayoutOrder = 4
	weightTrack.Parent = panel

	local last: Values? = nil

	local function render(values: Values)
		healthFill.Size = UDim2.fromScale(math.clamp(values.health / math.max(1, values.healthMax), 0, 1), 1)
		healthValue.Text = Text.number(math.ceil(values.health))
		staminaFill.Size = UDim2.fromScale(math.clamp(values.stamina / values.staminaMax, 0, 1), 1)
		staminaValue.Text = Text.number(math.floor(values.stamina + 0.5))
		staminaValue.TextColor3 = if values.exhausted then Theme.red else Theme.text

		weightLabel.Text = Text.get("hud.weight_line", { tier = Text.get(values.tierKey) })
		weightLabel.TextColor3 = if values.tierIndex <= 1 then Theme.textDim else tierColor(values.tierIndex)
		weightValue.Text = Text.get("hud.weight_value", {
			current = Text.number(math.floor(values.weight * 10 + 0.5) / 10),
			capacity = Text.number(values.capacity),
		})
		weightFill.Size = UDim2.fromScale(math.clamp(values.weight / values.capacity, 0, 1), 1)
		weightFill.BackgroundColor3 = tierColor(values.tierIndex)
	end

	Text.onLanguageChanged(function()
		if last then
			render(last)
		end
	end)

	gui.Parent = parent

	return {
		gui = gui,
		update = function(values: Values)
			last = values
			render(values)
		end,
	}
end

return StatusHud
