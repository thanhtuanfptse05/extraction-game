--!strict
-- Nút có gờ trong viền. Khi nhấn chỉ mặt nút lún, vùng bấm giữ nguyên.
-- Trạng thái đọc từ GuiState nên chuột, cảm ứng và tay cầm đi chung một đường; bấm thì nối `activated`.
-- Nút rộng theo chữ đã dịch, nên chữ dài (tiếng Đức, tiếng Nga) không bị cắt.

local TextService = game:GetService("TextService")

local InputMode = require(script.Parent.Parent.InputMode)
local Label = require(script.Parent.Label)
local T = require(script.Parent.Parent.UITheme)
local Panel = require(script.Parent.Panel)
local Style = require(script.Parent.Style)
local Tokens = require(script.Parent.Tokens)

export type Options = {
	name: string,
	variant: Tokens.ButtonVariant,
	key: string,
	args: { [string]: any }?,
	-- Tên phím tắt hiện trong ô nhỏ cạnh chữ (ví dụ "F"); chỉ hiện khi máy có bàn phím.
	keyHint: string?,
	minWidth: number?,
	-- Nút nhỏ trong dòng danh sách (bản vẽ GĐ2.6 bảng 3b, `sbtn`): cao 38, đệm ngang 12, chữ 15, bo 10.
	small: boolean?,
	layoutOrder: number?,
	parent: Instance?,
}

export type Button = {
	instance: TextButton,
	activated: RBXScriptSignal,
	setEnabled: (boolean) -> (),
	setVariant: (Tokens.ButtonVariant) -> (),
	setKey: (key: string, args: { [string]: any }?) -> (),
	setKeyHint: (string?) -> (),
	-- Giữ một trạng thái cố định (màn xem thử chụp từng trạng thái); nil thì theo chuột và ngón tay.
	forceState: (Style.ButtonState?) -> (),
}

local Button = {}

-- Bề rộng một dòng chữ ở UIScale 1 (không phụ thuộc UIScale của màn đang chứa nút).
local function textWidth(text: string, style: Tokens.TextStyleName): number
	if text == "" then
		return 0
	end
	local params = Instance.new("GetTextBoundsParams")
	params.Text = text
	params.Font = Label.font(style)
	params.Size = Label.textSize(style)
	params.Width = 100000
	local ok, bounds = pcall(function()
		return TextService:GetTextBoundsAsync(params)
	end)
	if ok then
		return bounds.X
	end
	-- Không đo được (font chưa tải xong): ước lượng rộng tay để không cắt chữ.
	return (utf8.len(text) or #text) * params.Size * 0.62
end

-- Số của nút nhỏ (bản vẽ GĐ2.6 gd2.js `sbtn`: height 38, padding 0 12, font 15; bo như .btn.sm).
local SMALL = { height = 38, paddingX = 12, corner = 10, text = "stat" :: Tokens.TextStyleName }

function Button.create(options: Options): Button
	local size = Tokens.size
	local small = options.small == true
	local height = if small then SMALL.height else size.buttonHeight
	local corner = if small then SMALL.corner else size.buttonCorner
	local textStyle: Tokens.TextStyleName = if small then SMALL.text else "button"
	-- Bề rộng theo chữ: nút nhỏ đệm ngang 12 thay vì 18.
	local function widthFor(measured: number, chipWidth: number?): number
		local base = Style.buttonWidth(measured, chipWidth, options.minWidth)
		return if small then math.max(base - (size.buttonPaddingX - SMALL.paddingX) * 2, size.touchMin) else base
	end
	local variant: Tokens.ButtonVariant = options.variant
	local enabled = true
	local forced: Style.ButtonState? = nil
	local hint = options.keyHint

	local root = Instance.new("TextButton")
	root.Name = options.name
	root.Text = ""
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Selectable = true
	root.LayoutOrder = options.layoutOrder or 0
	root.Size = UDim2.fromOffset(widthFor(0, nil), height)

	local face = Instance.new("Frame")
	face.Name = "Face"
	face.AnchorPoint = Vector2.new(0.5, 0.5)
	face.Size = UDim2.fromScale(1, 1)
	face.ZIndex = 1
	local base = Style.buttonColors(variant)
	local gradient = Panel.decorate(face, corner, base.top, base.bottom)
	face.Parent = root

	local sheen = Instance.new("Frame")
	sheen.Name = "Highlight"
	sheen.BorderSizePixel = 0
	sheen.BackgroundColor3 = T.Palette.CardBg
	sheen.BackgroundTransparency = 0.73
	sheen.Position = UDim2.fromOffset(6, 3)
	sheen.Size = UDim2.new(1, -12, 0, 2)
	sheen.Parent = face
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.Size = UDim2.fromScale(1, 1)
	row.BackgroundTransparency = 1
	row.Parent = face
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, size.buttonGap)
	list.Parent = row

	local label = Label.create({
		name = "Label",
		style = textStyle,
		key = options.key,
		args = options.args,
		outline = true,
		parent = row,
	})
	label.instance.LayoutOrder = 1

	local chip = Instance.new("Frame")
	chip.Name = "KeyHint"
	chip.LayoutOrder = 2
	chip.AutomaticSize = Enum.AutomaticSize.XY
	chip.BackgroundColor3 = Color3.fromHex(Tokens.color.keyChip)
	chip.BackgroundTransparency = Tokens.color.keyChipTransparency
	chip.BorderSizePixel = 0
	chip.Parent = row
	local chipCorner = Instance.new("UICorner")
	chipCorner.CornerRadius = UDim.new(0, size.keyChipCorner)
	chipCorner.Parent = chip
	local chipPadding = Instance.new("UIPadding")
	chipPadding.PaddingLeft = UDim.new(0, size.keyChipPaddingX)
	chipPadding.PaddingRight = UDim.new(0, size.keyChipPaddingX)
	chipPadding.PaddingTop = UDim.new(0, size.keyChipPaddingY)
	chipPadding.PaddingBottom = UDim.new(0, size.keyChipPaddingY)
	chipPadding.Parent = chip
	local chipLabel = Label.create({ name = "Key", style = "key", parent = chip })

	local function showChip(): boolean
		-- Chip phím chỉ khi đang chơi bằng bàn phím (UI/InputMode, giả lập điện thoại vẫn có KeyboardEnabled).
		return hint ~= nil and not InputMode.touchOnly()
	end

	-- Đo lại bề rộng sau khi chữ đổi (đổi ngôn ngữ, đổi khóa). Lần đo cũ về muộn thì bỏ.
	local serial = 0
	local function remeasure()
		serial += 1
		local mine = serial
		task.defer(function()
			local text = label.instance.Text
			local chipText = if showChip() then hint :: string else ""
			local width = textWidth(text, textStyle) + size.textOutline * 2
			local chipWidth: number? = nil
			if chipText ~= "" then
				chipWidth = textWidth(chipText, "key") + size.keyChipPaddingX * 2
			end
			if mine == serial then
				root.Size = UDim2.fromOffset(widthFor(width, chipWidth), height)
			end
		end)
	end

	local function currentState(): Style.ButtonState
		if forced then
			return forced
		elseif not enabled then
			return "disabled"
		end
		local state = root.GuiState
		if state == Enum.GuiState.Press then
			return "press"
		elseif state == Enum.GuiState.Hover then
			return "hover"
		end
		return "idle"
	end

	local function refresh()
		local state: Style.ButtonState = currentState()
		local look = Style.button(variant, state)
		sheen.Visible = state ~= "disabled"
		gradient.Color = T.buttonFill(
			variant,
			Color3.fromHex(look.top),
			Color3.fromHex(look.bottom),
			height,
			if look.lipVisible and state ~= "disabled" then size.buttonLip else 0,
			size.stroke
		)
		label.setColor(Color3.fromHex(look.text))

		chipLabel.setColor(Color3.fromHex(look.text))
		local inset = if InputMode.touchOnly() then (if small then 3 else 2) else 0
		face.Position = UDim2.new(0.5, 0, 0.5, look.sink / 2)
		face.Size = UDim2.new(1, 0, 1, -look.sink - inset * 2)
		chip.Visible = showChip()
	end

	local function setKeyHint(value: string?)
		hint = value
		chipLabel.setValue(value or "")
		refresh()
		remeasure()
	end

	root:GetPropertyChangedSignal("GuiState"):Connect(refresh)
	label.instance:GetPropertyChangedSignal("Text"):Connect(remeasure)
	setKeyHint(hint)

	if options.parent then
		root.Parent = options.parent
	end

	return {
		instance = root,
		activated = root.Activated,
		setEnabled = function(value: boolean)
			enabled = value
			root.Interactable = value
			refresh()
		end,
		setVariant = function(value: Tokens.ButtonVariant)
			variant = value
			refresh()
		end,
		setKey = function(key: string, args: { [string]: any }?)
			label.setKey(key, args)
		end,
		setKeyHint = setKeyHint,
		forceState = function(state: Style.ButtonState?)
			forced = state
			refresh()
		end,
	}
end

return Button
