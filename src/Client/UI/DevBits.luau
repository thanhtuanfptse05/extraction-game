--!strict
-- Khối dựng của menu dev (GĐ4-SÚNG phần 3, bản vẽ docs/design/GD4/): thẻ bấm (tab, bản số), công tắc, hàng ngang tự
-- xuống dòng, ô trừ / số / cộng. Chỉ vẽ, không biết đang chỉnh món gì.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Tuning = require(ReplicatedStorage.Shared.Config.GunTuning)
local Label = require(script.Parent.Kit.Label)
local Tokens = require(script.Parent.Kit.Tokens)

local DevBits = {}

local T = require(script.Parent.UITheme)
local P = T.Palette
local OUTLINE = Color3.fromHex(Tokens.color.outline)
local WHITE = Color3.fromHex(Tokens.color.white)
local INK = Color3.fromHex(Tokens.color.cellText)
DevBits.CHANGED = P.BtnSecondary -- số khác gốc (bản vẽ)

local function corner(parent: Instance, radius: number)
	local made = Instance.new("UICorner")
	made.CornerRadius = UDim.new(0, radius)
	made.Parent = parent
end

local function border(parent: Instance, thickness: number): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = OUTLINE
	stroke.Thickness = thickness
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Parent = parent
	return stroke
end

-- Hàng ngang; `wraps` thì hết chỗ là xuống dòng.
function DevBits.row(name: string, order: number, gap: number, wraps: boolean, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.LayoutOrder = order
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = parent
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, gap)
	list.Wraps = wraps
	list.Parent = frame
	return frame
end

export type Chip = {
	instance: TextButton,
	label: Label.Label,
	setOn: (boolean) -> (),
}

-- Thẻ bấm nhỏ: đang chọn thì nền tối chữ trắng.
function DevBits.chip(options: {
	name: string,
	key: string,
	args: { [string]: any }?,
	order: number,
	height: number,
	style: Tokens.TextStyleName?,
	parent: Instance,
	onPress: () -> (),
}): Chip
	local button = Instance.new("TextButton")
	button.Name = options.name
	button.Text = ""
	button.AutoButtonColor = false
	local active = false
	local hover = false
	-- Both versions supply an action name, sometimes prefixed with the menu namespace.
	local action = string.match(options.name, "[^.]+$")
	local positive = action == "apply" or action == "save_session" or action == "sim_run"
	local danger = action == "clear_confirm" or action == "disable_all" or action == "CloseMenu"
	button.BackgroundColor3 = WHITE
	button.LayoutOrder = options.order
	button.Size = UDim2.fromOffset(0, options.height)
	button.AutomaticSize = Enum.AutomaticSize.X
	button.Parent = options.parent
	corner(button, T.Radius.Button)
	local edge = border(button, 2)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 9)
	pad.PaddingRight = UDim.new(0, 9)
	pad.Parent = button
	local label = Label.create({
		name = "Label",
		style = options.style or "small",
		key = options.key,
		args = options.args,
		color = INK,
		parent = button,
	})
	label.instance.TextXAlignment = Enum.TextXAlignment.Center
	label.instance.TextYAlignment = Enum.TextYAlignment.Center
	label.instance.AutomaticSize = Enum.AutomaticSize.X
	label.instance.Size = UDim2.fromScale(0, 1)
	local function paint()
		local base = if active
			then P.BtnSecondary
			elseif positive then P.BtnConfirm
			elseif danger then P.BtnDanger
			else P.CardBg
		button.BackgroundColor3 = if hover then base:Lerp(P.BtnSecondary, 0.12) else base
		edge.Color = if hover then P.AccentSelect elseif active then P.CoinBorder else P.InkBorder
		label.setColor(if not active and (positive or danger) then P.TextLight else P.TextDark)
	end
	paint()
	button.MouseEnter:Connect(function()
		hover = true
		paint()
	end)
	button.MouseLeave:Connect(function()
		hover = false
		paint()
	end)
	button.Activated:Connect(options.onPress)
	return {
		instance = button,
		label = label,
		setOn = function(on: boolean)
			active = on
			paint()
		end,
	}
end

function DevBits.switch(order: number, parent: Instance, onPress: () -> ()): (TextButton, (boolean) -> ())
	local hit = Instance.new("TextButton")
	hit.Name = "Switch"
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.BackgroundTransparency = 1
	hit.LayoutOrder = order
	hit.Size = UDim2.fromOffset(58, 44)
	hit.Parent = parent
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.AnchorPoint = Vector2.new(0.5, 0.5)
	track.Position = UDim2.fromScale(0.5, 0.5)
	track.Size = UDim2.fromOffset(54, 28)
	track.Parent = hit
	corner(track, 14)
	border(track, 3)
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Size = UDim2.fromOffset(22, 22)
	knob.BackgroundColor3 = WHITE
	knob.Parent = track
	corner(knob, 11)
	hit.Activated:Connect(onPress)
	return hit,
		function(on: boolean)
			track.BackgroundColor3 = if on then P.BtnConfirm else P.TextMutedDark
			knob.Position = if on then UDim2.new(1, -25, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
		end
end

-- Nút bấm từng bước, giữ thì tự chạy và nhanh dần. Kéo ngón (đang cuộn danh sách) thì thôi.
local function holdable(button: TextButton, step: (count: number) -> ())
	local token = 0
	local repeated = false
	local startAt = Vector3.zero
	button.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
			return
		end
		token += 1
		repeated = false
		startAt = input.Position
		local mine = token
		task.delay(Tuning.holdDelay, function()
			local count = 0
			while mine == token and button:IsDescendantOf(game) do
				repeated = true
				count += 1
				step(if count > Tuning.holdFastAfter then 5 else 1)
				task.wait(Tuning.holdEvery)
			end
		end)
	end)
	button.InputChanged:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.Touch and (input.Position - startAt).Magnitude > 12 then
			token += 1
		end
	end)
	button.InputEnded:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if
			kind == Enum.UserInputType.MouseButton1
			or kind == Enum.UserInputType.Touch
			or kind == Enum.UserInputType.MouseMovement -- chuột rời khỏi nút
		then
			token += 1
		end
	end)
	button.Activated:Connect(function()
		if not repeated then
			step(1)
		end
		repeated = false
	end)
end

local function sideButton(name: string, key: string, order: number, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = ""
	button.AutoButtonColor = true
	button.LayoutOrder = order
	button.Size = UDim2.fromOffset(44, 44)
	button.BackgroundColor3 = Color3.fromHex(Tokens.button.neutral.bottom)
	button.Parent = parent
	corner(button, T.Radius.Button)
	border(button, 2)
	local label = Label.create({ name = "Label", style = "button", key = key, color = OUTLINE, parent = button })
	label.instance.Size = UDim2.fromOffset(20, 30)
	label.instance.TextXAlignment = Enum.TextXAlignment.Center
	label.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	label.instance.Position = UDim2.fromScale(0.5, 0.5)
	return button
end

export type Stepper = {
	instance: Frame,
	set: (text: string, changed: boolean) -> (),
}

-- Ô trừ, số, cộng. `onType` nhận chữ người dùng gõ; trả về false thì ô hiện lại số cũ.
function DevBits.stepper(
	order: number,
	width: number,
	parent: Instance,
	onStep: (steps: number) -> (),
	onType: (text: string) -> ()
): Stepper
	local frame = DevBits.row("Stepper", order, 4, false, parent)
	frame.AutomaticSize = Enum.AutomaticSize.None
	frame.Size = UDim2.fromOffset(width, 44)
	local minus = sideButton("Minus", "bag.split.minus", 1, frame)
	local box = Instance.new("TextBox")
	box.Name = "Value"
	box.LayoutOrder = 2
	box.Size = UDim2.fromOffset(width - 96, 44)
	box.BackgroundColor3 = WHITE
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = true
	box.FontFace = Label.font("count")
	box.TextSize = Label.textSize("count")
	box.TextColor3 = INK
	box.Text = "" -- số, đặt ở `set`
	box.Parent = frame
	corner(box, 8)
	border(box, 2)
	local plus = sideButton("Plus", "bag.split.plus", 3, frame)

	local shown = ""
	holdable(minus, function(count: number)
		onStep(-count)
	end)
	holdable(plus, onStep)
	box.FocusLost:Connect(function()
		local typed = box.Text
		box.Text = shown
		if typed ~= "" and typed ~= shown then
			onType(typed)
		end
	end)
	return {
		instance = frame,
		set = function(text: string, changed: boolean)
			shown = text
			if not box:IsFocused() then
				box.Text = shown
			end
			box.BackgroundColor3 = if changed then DevBits.CHANGED else WHITE
		end,
	}
end

-- Nút đổi qua lại ‹ chữ › (điện thoại).
function DevBits.cycler(
	name: string,
	order: number,
	width: number,
	parent: Instance,
	onStep: (direction: number) -> ()
): Label.Label
	width = math.max(width, 154)
	local frame = DevBits.row(name, order, 2, false, parent)
	frame.AutomaticSize = Enum.AutomaticSize.None
	frame.Size = UDim2.fromOffset(width, 44)
	local back = sideButton("Back", "tune.back", 1, frame)
	local label = Label.create({
		name = "Label",
		style = "small",
		bold = true,
		color = INK,
		xAlign = Enum.TextXAlignment.Center,
		truncate = true,
		parent = frame,
	})
	label.instance.LayoutOrder = 2
	label.instance.AutomaticSize = Enum.AutomaticSize.None
	label.instance.Size = UDim2.fromOffset(width - 92, 44)
	local forward = sideButton("Forward", "tune.forward", 3, frame)
	back.Activated:Connect(function()
		onStep(-1)
	end)
	forward.Activated:Connect(function()
		onStep(1)
	end)
	return label
end

-- Dấu thập phân của ngôn ngữ đang dùng. Menu không chia nhóm hàng nghìn, để số gõ lại đọc được.
local function decimal(): string
	return string.match(Text.fixed(0.5, 1), "0(.-)5") or "."
end

function DevBits.format(value: number, places: number): string
	local text = string.format(`%.{places}f`, value)
	if places > 0 then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	if text == "-0" then
		text = "0"
	end
	return (text:gsub("%.", decimal()))
end

function DevBits.parse(text: string): number?
	local clean = text:gsub(",", "."):gsub("−", "-")
	return tonumber(string.match(clean, "%-?%d*%.?%d+") or "")
end

return DevBits
