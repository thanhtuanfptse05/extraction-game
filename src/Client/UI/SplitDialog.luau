--!strict
-- Bảng tách chồng (GĐ1.1 đợt 2; bản vẽ GĐ1.6 bản 1b khung 3 "Tách chồng", D-026).
--   * Chồng gốc, mũi tên, phần còn lại và phần tách ra (phần tách ra có viền chọn).
--   * Chọn số bằng thanh kéo, nút - và + (giữ để chạy nhanh) hoặc gõ số. Từ 1 tới số trong chồng trừ 1.
--   * Hủy, hoặc Tách (phím Enter). Mặc định tách một nửa.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local BagView = require(ReplicatedStorage.Shared.Util.BagView)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Button = require(script.Parent.Kit.Button)
local Cell = require(script.Parent.Kit.Cell)
local KeyLabel = require(script.Parent.KeyLabel)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Tokens = require(script.Parent.Kit.Tokens)

local WIDTH = 360
local HEIGHT = 300
local REPEAT_DELAY = 0.35 -- giây giữ nút - hay + trước khi chạy nhanh
local REPEAT_STEP = 0.06
local ACTION = "GameSplitDialog"

export type Dialog = {
	open: (view: Cell.View, nameKey: string, total: number, onConfirm: (count: number) -> ()) -> (),
	close: () -> (),
	isOpen: () -> boolean,
}

local SplitDialog = {}

function SplitDialog.create(parent: Instance): Dialog
	local size = Tokens.size
	local total = 2
	local value = 1
	local confirm: ((number) -> ())? = nil
	local baseView: Cell.View? = nil

	-- Lớp chặn bấm xuyên xuống màn túi đồ khi bảng đang mở.
	local shade = Instance.new("TextButton")
	shade.Name = "SplitShade"
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 0.45
	shade.BorderSizePixel = 0
	shade.ZIndex = 40
	shade.Visible = false
	shade.Parent = parent

	local panel = Panel.create({
		name = "Split",
		size = UDim2.fromOffset(WIDTH, HEIGHT),
		titleKey = "bag.split.title",
		noteKey = "bag.split.title",
		parent = shade,
	})
	panel.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.instance.Position = UDim2.fromScale(0.5, 0.5)

	local content = panel.content
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 12)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Parent = content

	-- Chồng gốc → phần còn lại và phần tách ra.
	local cells = Instance.new("Frame")
	cells.Name = "Cells"
	cells.LayoutOrder = 1
	cells.BackgroundTransparency = 1
	cells.Size = UDim2.new(1, 0, 0, size.cell)
	cells.Parent = content
	local cellRow = Instance.new("UIListLayout")
	cellRow.FillDirection = Enum.FillDirection.Horizontal
	cellRow.VerticalAlignment = Enum.VerticalAlignment.Center
	cellRow.Padding = UDim.new(0, 10)
	cellRow.SortOrder = Enum.SortOrder.LayoutOrder
	cellRow.Parent = cells
	local source = Cell.create({ name = "Source", layoutOrder = 1, parent = cells })
	local arrow = Label.create({
		name = "Arrow",
		style = "heading",
		color = Color3.fromHex(Tokens.color.frameText),
		parent = cells,
	})
	arrow.setKey("bag.split.arrow")
	arrow.instance.LayoutOrder = 2
	local left = Cell.create({ name = "Left", layoutOrder = 3, parent = cells })
	local right = Cell.create({ name = "Right", layoutOrder = 4, parent = cells })
	right.setSelected(true)
	for _, cell in { source, left, right } do
		cell.instance.Active = false
		cell.instance.Interactable = false
	end

	-- Thanh kéo.
	local track = Instance.new("TextButton")
	track.Name = "Slider"
	track.Text = ""
	track.AutoButtonColor = false
	track.LayoutOrder = 2
	track.Size = UDim2.new(1, -20, 0, 28)
	track.BackgroundTransparency = 1
	track.Parent = content
	local groove = Instance.new("Frame")
	groove.Name = "Groove"
	groove.AnchorPoint = Vector2.new(0, 0.5)
	groove.Position = UDim2.fromScale(0, 0.5)
	groove.Size = UDim2.new(1, 0, 0, 10)
	groove.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	groove.BorderSizePixel = 0
	groove.Parent = track
	local grooveCorner = Instance.new("UICorner")
	grooveCorner.CornerRadius = UDim.new(0.5, 0)
	grooveCorner.Parent = groove
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0.5, 1)
	fill.BackgroundColor3 = Color3.fromHex(Tokens.button.primary.bottom)
	fill.BorderSizePixel = 0
	fill.Parent = groove
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0.5, 0)
	fillCorner.Parent = fill
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromScale(0.5, 0.5)
	knob.Size = UDim2.fromOffset(26, 26)
	knob.BackgroundColor3 = Color3.fromHex(Tokens.color.white)
	knob.BorderSizePixel = 0
	knob.ZIndex = 2
	knob.Parent = track
	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(0.5, 0)
	knobCorner.Parent = knob
	local knobStroke = Instance.new("UIStroke")
	knobStroke.Color = Color3.fromHex(Tokens.color.outline)
	knobStroke.Thickness = size.stroke
	knobStroke.Parent = knob

	-- Nút -, ô số, nút +.
	local stepper = Instance.new("Frame")
	stepper.Name = "Stepper"
	stepper.LayoutOrder = 3
	stepper.BackgroundTransparency = 1
	stepper.Size = UDim2.new(1, 0, 0, size.buttonHeight)
	stepper.Parent = content
	local stepperRow = Instance.new("UIListLayout")
	stepperRow.FillDirection = Enum.FillDirection.Horizontal
	stepperRow.HorizontalAlignment = Enum.HorizontalAlignment.Center
	stepperRow.Padding = UDim.new(0, 8)
	stepperRow.SortOrder = Enum.SortOrder.LayoutOrder
	stepperRow.Parent = stepper
	local minus = Button.create({ name = "Minus", variant = "neutral", key = "bag.split.minus", layoutOrder = 1 })
	minus.instance.Parent = stepper
	local box = Instance.new("TextBox")
	box.Name = "Count"
	box.LayoutOrder = 2
	box.Size = UDim2.fromOffset(140, size.buttonHeight)
	box.BackgroundColor3 = Color3.fromHex(Tokens.color.white)
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.FontFace = Label.font("button")
	box.TextSize = Label.textSize("button")
	box.TextColor3 = Color3.fromHex(Tokens.color.frameText)
	box.Text = "" -- số do người chơi gõ, đặt bằng Text.number
	box.Parent = stepper
	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, size.buttonCorner)
	boxCorner.Parent = box
	local boxStroke = Instance.new("UIStroke")
	boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	boxStroke.Color = Color3.fromHex(Tokens.color.outline)
	boxStroke.Thickness = size.stroke
	boxStroke.Parent = box
	local plus = Button.create({ name = "Plus", variant = "neutral", key = "bag.split.plus", layoutOrder = 3 })
	plus.instance.Parent = stepper

	-- Hủy, Tách.
	local actions = Instance.new("Frame")
	actions.Name = "Actions"
	actions.LayoutOrder = 4
	actions.BackgroundTransparency = 1
	actions.Size = UDim2.new(1, 0, 0, size.buttonHeight + size.buttonLip)
	actions.Parent = content
	local actionRow = Instance.new("UIListLayout")
	actionRow.FillDirection = Enum.FillDirection.Horizontal
	actionRow.HorizontalAlignment = Enum.HorizontalAlignment.Right
	actionRow.Padding = UDim.new(0, 8)
	actionRow.SortOrder = Enum.SortOrder.LayoutOrder
	actionRow.Parent = actions
	local cancel = Button.create({ name = "Cancel", variant = "neutral", key = "bag.split.cancel", layoutOrder = 1 })
	cancel.instance.Parent = actions
	local ok = Button.create({
		name = "Confirm",
		variant = "primary",
		key = "bag.split.confirm",
		keyHint = KeyLabel(Enum.KeyCode.Return),
		layoutOrder = 2,
	})
	ok.instance.Parent = actions

	local function withCount(view: Cell.View?, count: number): Cell.View?
		if view == nil then
			return nil
		end
		local copy = table.clone(view)
		copy.count = count
		copy.countText = nil
		return copy
	end

	local function render()
		local fraction = if total > 2 then (value - 1) / (total - 2) else 0.5
		fill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
		knob.Position = UDim2.fromScale(math.clamp(fraction, 0, 1), 0.5)
		box.Text = Text.number(value)
		source.set(withCount(baseView, total))
		left.set(withCount(baseView, total - value))
		right.set(withCount(baseView, value))
		minus.setEnabled(value > 1)
		plus.setEnabled(value < total - 1)
	end

	local function setValue(next: number)
		value = BagView.splitStep(next, 0, total)
		render()
	end

	local function close()
		shade.Visible = false
		confirm = nil
		ContextActionService:UnbindAction(ACTION)
	end

	-- Roblox giữ phím Esc để mở menu, game không nhận được phím đó: menu mở thì hộp chia coi như Hủy.
	GuiService.MenuOpened:Connect(function()
		if shade.Visible then
			close()
		end
	end)

	local function accept()
		local callback = confirm
		local count = value
		close()
		if callback then
			callback(count)
		end
	end

	-- Thanh kéo: bấm hay kéo trên rãnh.
	local sliding: InputObject? = nil
	local function slideTo(x: number)
		local width = groove.AbsoluteSize.X
		if width <= 0 then
			return
		end
		local fraction = math.clamp((x - groove.AbsolutePosition.X) / width, 0, 1)
		setValue(1 + math.floor(fraction * (total - 2) + 0.5))
	end
	track.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			sliding = input
			slideTo(track.AbsolutePosition.X + (input.Position.X - track.AbsolutePosition.X))
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if sliding == nil then
			return
		end
		if input == sliding or input.UserInputType == Enum.UserInputType.MouseMovement then
			slideTo(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input == sliding or input.UserInputType == Enum.UserInputType.MouseButton1 then
			sliding = nil
		end
	end)

	-- Nút - và +: bấm một bước, giữ thì chạy nhanh.
	local function holdRepeat(button: Button.Button, delta: number)
		local holding = 0
		button.instance.InputBegan:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
				return
			end
			holding += 1
			local token = holding
			setValue(value + delta)
			task.delay(REPEAT_DELAY, function()
				while holding == token and shade.Visible do
					setValue(value + delta)
					task.wait(REPEAT_STEP)
				end
			end)
		end)
		button.instance.InputEnded:Connect(function()
			holding += 1
		end)
	end
	holdRepeat(minus, -1)
	holdRepeat(plus, 1)

	box.FocusLost:Connect(function(enterPressed: boolean)
		local typed = tonumber((string.gsub(box.Text, "[^%d]", "")))
		setValue(typed or value)
		if enterPressed then
			accept()
		end
	end)
	cancel.activated:Connect(close)
	shade.Activated:Connect(function() end) -- nuốt cú bấm ra ngoài bảng
	ok.activated:Connect(accept)

	return {
		open = function(view: Cell.View, nameKey: string, count: number, onConfirm: (number) -> ())
			if count < 2 then
				return
			end
			baseView = view
			total = count
			confirm = onConfirm
			if panel.note then
				panel.note.setKey(nameKey)
			end
			setValue(math.floor(count / 2))
			shade.Visible = true
			ContextActionService:BindActionAtPriority(
				ACTION,
				function(_: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
					if state ~= Enum.UserInputState.Begin then
						return Enum.ContextActionResult.Pass
					end
					if input.KeyCode == Enum.KeyCode.Escape then
						close()
					else
						accept()
					end
					return Enum.ContextActionResult.Sink
				end,
				false,
				Enum.ContextActionPriority.High.Value + 10,
				Enum.KeyCode.Return,
				Enum.KeyCode.KeypadEnter,
				Enum.KeyCode.Escape
			)
		end,
		close = close,
		isOpen = function(): boolean
			return shade.Visible
		end,
	}
end

return SplitDialog
