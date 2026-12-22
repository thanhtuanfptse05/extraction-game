--!strict
-- Bảng trạng thái góc dưới trái (màn 1 của docs/design/ui-chang-a.png).
-- A2: thể lực và trọng lượng. A4: thanh máu ở trên cùng.
-- A8: hai thanh mảnh đói và khát dưới thể lực, nhãn cảnh báo khi cạn (docs/design/A8/hud-doi-khat.png).
-- GĐ1.5: icon chờ lăn né cạnh thanh thể lực, kim quét theo thời gian chờ; gãy xương thì icon có dấu cấm
--     (docs/design/GD1/GD1.6-3a-hud-pc.png ô 4, GD1.6-3b-hud-trang-thai.png ô 5). Chỉ hiện lúc chờ hay lúc cấm.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Survival = require(ReplicatedStorage.Shared.Util.Survival)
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
	hunger: number,
	thirst: number,
	survivalMax: number,
	rollWait: number, -- giây còn chờ lăn né
	rollReady: number, -- 0 vừa lăn, 1 lăn lại được
	rollBlocked: boolean, -- gãy xương: không lăn được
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

	-- Đói và khát: icon hình khối (hộp, giọt nước), thanh mảnh, số. Cạn thì chuyển đỏ.
	local function thinRow(order: number, color: Color3, drop: boolean): (Frame, Frame, Frame, TextLabel)
		local frame = row(panel, order, 12)
		local icon = Instance.new("Frame")
		icon.Name = "Icon"
		icon.Size = if drop then UDim2.fromOffset(8, 8) else UDim2.fromOffset(8, 9)
		icon.Position = UDim2.new(0, 2, 0.5, if drop then -4 else -5)
		icon.Rotation = if drop then 45 else 0
		icon.BackgroundColor3 = color
		icon.BorderSizePixel = 0
		icon.Parent = frame
		local corner = Instance.new("UICorner")
		corner.CornerRadius = if drop then UDim.new(0.5, 0) else UDim.new(0, 2)
		corner.Parent = icon
		if drop then
			-- Giọt nước: một góc nhọn (góc trên, sau khi xoay 45 độ).
			local tip = Instance.new("Frame")
			tip.Name = "Tip"
			tip.Size = UDim2.fromScale(0.5, 0.5)
			tip.BackgroundColor3 = color
			tip.BorderSizePixel = 0
			tip.Parent = icon
		end
		local track, fill = Theme.bar("Bar", 5, color)
		track.AnchorPoint = Vector2.new(0, 0.5)
		track.Position = UDim2.new(0, 18, 0.5, 0)
		track.Size = UDim2.new(1, -66, 0, 5)
		track.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.Color = Theme.red
		stroke.Thickness = 1
		stroke.Enabled = false
		stroke.Parent = track
		local value = Theme.label("Value", 12)
		value.AnchorPoint = Vector2.new(1, 0.5)
		value.Position = UDim2.fromScale(1, 0.5)
		value.Size = UDim2.fromOffset(44, 12)
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.TextWrapped = false
		value.Parent = frame
		return icon, track, fill, value
	end
	-- Chờ lăn né: vòng tròn ngoài khung, kim quét từ đỉnh theo chiều kim đồng hồ; hết chờ thì ẩn.
	-- Gãy xương: vòng đỏ có gạch chéo (dấu cấm). Không có chữ nên không cần dịch.
	local ROLL_SIZE = 18
	local rollIcon = Instance.new("Frame")
	rollIcon.Name = "RollCooldown"
	rollIcon.AnchorPoint = Vector2.new(0, 0.5)
	rollIcon.Position = UDim2.new(1, 18, 0.5, 0)
	rollIcon.Size = UDim2.fromOffset(ROLL_SIZE, ROLL_SIZE)
	rollIcon.BackgroundColor3 = Theme.panel
	rollIcon.BackgroundTransparency = 0.2
	rollIcon.BorderSizePixel = 0
	rollIcon.Visible = false
	rollIcon.Parent = staminaRow
	local rollCorner = Instance.new("UICorner")
	rollCorner.CornerRadius = UDim.new(0.5, 0)
	rollCorner.Parent = rollIcon
	local rollStroke = Instance.new("UIStroke")
	rollStroke.Thickness = 2
	rollStroke.Color = Theme.text
	rollStroke.Parent = rollIcon
	-- Kim: thanh mảnh từ tâm lên đỉnh; xoay quanh tâm bằng một khung vuông trong suốt cùng cỡ.
	local rollPivot = Instance.new("Frame")
	rollPivot.Name = "Pivot"
	rollPivot.BackgroundTransparency = 1
	rollPivot.Size = UDim2.fromScale(1, 1)
	rollPivot.Parent = rollIcon
	local rollHand = Instance.new("Frame")
	rollHand.Name = "Hand"
	rollHand.AnchorPoint = Vector2.new(0.5, 1)
	rollHand.Position = UDim2.fromScale(0.5, 0.5)
	rollHand.Size = UDim2.new(0, 2, 0.5, -3)
	rollHand.BackgroundColor3 = Theme.text
	rollHand.BorderSizePixel = 0
	rollHand.Parent = rollPivot
	local rollSlash = Instance.new("Frame")
	rollSlash.Name = "Slash"
	rollSlash.AnchorPoint = Vector2.new(0.5, 0.5)
	rollSlash.Position = UDim2.fromScale(0.5, 0.5)
	rollSlash.Size = UDim2.new(1, -2, 0, 2)
	rollSlash.Rotation = -45
	rollSlash.BackgroundColor3 = Theme.red
	rollSlash.BorderSizePixel = 0
	rollSlash.Visible = false
	rollSlash.Parent = rollIcon

	local hungerIcon, hungerTrack, hungerFill, hungerValue = thinRow(3, Theme.food, false)
	local thirstIcon, thirstTrack, thirstFill, thirstValue = thinRow(4, Theme.water, true)

	-- Nhãn cảnh báo phía trên bảng: một thanh cạn (cam) hoặc cả hai (đỏ). Tự giãn theo chữ, xuống dòng khi dài.
	local chip = Instance.new("TextLabel")
	chip.Name = "SurvivalTag"
	chip.LayoutOrder = 0
	chip.BackgroundTransparency = 0.8
	chip.BorderSizePixel = 0
	chip.FontFace = Theme.font
	chip.TextSize = 11
	chip.TextWrapped = true
	chip.TextXAlignment = Enum.TextXAlignment.Left
	chip.Text = ""
	chip.Size = UDim2.fromScale(1, 0)
	chip.AutomaticSize = Enum.AutomaticSize.Y
	chip.Visible = false
	chip.Parent = panel
	local chipCorner = Instance.new("UICorner")
	chipCorner.CornerRadius = UDim.new(0, 4)
	chipCorner.Parent = chip
	local chipStroke = Instance.new("UIStroke")
	chipStroke.Thickness = 1
	chipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	chipStroke.Parent = chip
	local chipPadding = Instance.new("UIPadding")
	chipPadding.PaddingTop = UDim.new(0, 3)
	chipPadding.PaddingBottom = UDim.new(0, 3)
	chipPadding.PaddingLeft = UDim.new(0, 8)
	chipPadding.PaddingRight = UDim.new(0, 8)
	chipPadding.Parent = chip

	-- Trọng lượng: chữ "Trọng lượng · <mức>" bên trái, "x / y kg" bên phải, thanh mảnh bên dưới.
	local weightRow = row(panel, 5, 16)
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
	weightTrack.LayoutOrder = 6
	weightTrack.Parent = panel

	local last: Values? = nil

	local function render(values: Values)
		healthFill.Size = UDim2.fromScale(math.clamp(values.health / math.max(1, values.healthMax), 0, 1), 1)
		healthValue.Text = Text.number(math.ceil(values.health))
		staminaFill.Size = UDim2.fromScale(math.clamp(values.stamina / values.staminaMax, 0, 1), 1)
		staminaValue.Text = Text.number(math.floor(values.stamina + 0.5))
		staminaValue.TextColor3 = if values.exhausted then Theme.red else Theme.text

		local blocked = values.rollBlocked
		rollIcon.Visible = blocked or values.rollWait > 0
		rollSlash.Visible = blocked
		rollPivot.Visible = not blocked
		rollStroke.Color = if blocked then Theme.red else Theme.text
		rollPivot.Rotation = math.clamp(values.rollReady, 0, 1) * 360

		local function survivalBar(
			icon: Frame,
			track: Frame,
			fill: Frame,
			label: TextLabel,
			amount: number,
			color: Color3
		)
			local empty = amount <= 0
			fill.Size = UDim2.fromScale(math.clamp(amount / math.max(1, values.survivalMax), 0, 1), 1)
			label.Text = Text.number(math.ceil(amount))
			label.TextColor3 = if empty then Theme.red else Theme.text
			local tint = if empty then Theme.red else color
			icon.BackgroundColor3 = tint
			for _, child in icon:GetChildren() do
				if child:IsA("Frame") then
					child.BackgroundColor3 = tint
				end
			end
			local stroke = track:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Enabled = empty
			end
		end
		survivalBar(hungerIcon, hungerTrack, hungerFill, hungerValue, values.hunger, Theme.food)
		survivalBar(thirstIcon, thirstTrack, thirstFill, thirstValue, values.thirst, Theme.water)
		local status = Survival.status(values.hunger, values.thirst)
		chip.Visible = status ~= "ok"
		if status ~= "ok" then
			local tagColor = if status == "starving" then Theme.red else Theme.orange
			chip.Text = Text.get(`hud.{status}`)
			chip.TextColor3 = tagColor
			chip.BackgroundColor3 = tagColor
			chipStroke.Color = tagColor
		end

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
