--!strict
-- Chữ của bộ khung UI mẫu C: Kanit, cỡ theo bản vẽ, chữ đi qua khóa chuỗi và tự vẽ lại khi đổi ngôn ngữ.
--   outline: viền chữ 2 màu viền và bóng đổ xuống 4 như bản vẽ (tiêu đề bảng, nút, số chồng, chữ trên
--   cảnh game); drop = false để bỏ bóng. Chữ có viền gồm 3 TextLabel: nhãn gốc (chữ ẩn, giữ kích thước
--   và vị trí), bóng, mặt chữ. Chữ thường chỉ một TextLabel. Đặt vị trí, kích thước trên `instance`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Style = require(script.Parent.Style)
local Tokens = require(script.Parent.Tokens)

export type Options = {
	name: string,
	style: Tokens.TextStyleName,
	bold: boolean?, -- đậm 800 dù kiểu chữ là chữ thường (số liệu trong dòng, như bản vẽ)
	key: string?,
	args: { [string]: any }?,
	color: Color3?,
	outline: boolean?, -- có viền chữ (đặt lúc tạo; setOutlined chỉ bật tắt được khi đã tạo có viền)
	drop: boolean?, -- mặc định có bóng khi có viền
	xAlign: Enum.TextXAlignment?,
	yAlign: Enum.TextYAlignment?,
	wrap: boolean?,
	truncate: boolean?, -- chữ quá dài thì cắt bằng dấu ba chấm (chỉ cho chỗ chật như tên món trong ô)
	parent: Instance?,
}

export type Label = {
	instance: TextLabel,
	setKey: (key: string?, args: { [string]: any }?) -> (),
	-- Chữ đã dịch sẵn hoặc số đã định dạng (Text.number), không phải chữ viết cứng.
	setValue: (value: string) -> (),
	setColor: (Color3) -> (),
	setOutlined: (outline: boolean, drop: boolean) -> (),
	setTransparency: (number) -> (),
}

local Label = {}

local WEIGHTS: { [number]: Enum.FontWeight } = {
	[500] = Enum.FontWeight.Medium,
	[600] = Enum.FontWeight.SemiBold,
	[700] = Enum.FontWeight.Bold,
	[800] = Enum.FontWeight.ExtraBold,
}

function Label.font(style: Tokens.TextStyleName, bold: boolean?): Font
	local weight = if bold then 800 else Tokens.text[style].weight
	return Font.new(Tokens.font.family, WEIGHTS[weight] or Enum.FontWeight.Bold)
end

function Label.textSize(style: Tokens.TextStyleName): number
	return Style.textSize(Tokens.text[style].size)
end

local function baseText(name: string, options: Options): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.FontFace = Label.font(options.style, options.bold)
	label.TextSize = Label.textSize(options.style)
	label.TextXAlignment = options.xAlign or Enum.TextXAlignment.Left
	label.TextYAlignment = options.yAlign or Enum.TextYAlignment.Center
	label.TextWrapped = options.wrap == true
	label.TextTruncate = if options.truncate then Enum.TextTruncate.AtEnd else Enum.TextTruncate.None
	label.Text = "" -- tránh chữ mặc định "Label" của Roblox
	return label
end

local function addStroke(label: TextLabel): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Color = Color3.fromHex(Tokens.color.outline)
	stroke.Thickness = Tokens.size.textOutline
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = label
	return stroke
end

function Label.create(options: Options): Label
	local holder = baseText(options.name, options)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Size = UDim2.fromOffset(0, 0)

	-- Chữ không viền: một TextLabel. Chữ có viền: nhãn gốc chỉ giữ chỗ (chữ ẩn), bên trong là bóng
	-- (cùng chữ, màu viền, lệch xuống, không viền như text-shadow 0 4px của bản vẽ) và mặt chữ có UIStroke.
	local face = holder
	local drop: TextLabel? = nil
	if options.outline then
		face = baseText("Face", options)
		face.Size = UDim2.fromScale(1, 1)
		face.ZIndex = 2
		face.Parent = holder
		local shadow = baseText("Drop", options)
		shadow.Size = UDim2.fromScale(1, 1)
		shadow.Position = UDim2.fromOffset(0, Tokens.size.textDrop)
		shadow.TextColor3 = Color3.fromHex(Tokens.color.outline)
		shadow.ZIndex = 1
		shadow.Parent = holder
		drop = shadow
		holder.TextTransparency = 1
	end
	local faceStroke = addStroke(face)

	local currentKey: string? = options.key
	local currentArgs = options.args
	local extraTransparency = 0

	local function setText(value: string)
		holder.Text = value
		face.Text = value
		if drop then
			drop.Text = value
		end
	end

	local function render()
		local key = currentKey
		if key then
			setText(Text.get(key, currentArgs))
		end
	end

	local function setColor(color: Color3)
		face.TextColor3 = color
	end

	local outlined, dropped = false, false
	local function applyTransparency()
		face.TextTransparency = extraTransparency
		faceStroke.Transparency = extraTransparency
		faceStroke.Enabled = outlined
		if drop then
			drop.Visible = dropped
			drop.TextTransparency = extraTransparency
		end
	end

	local function setOutlined(outline: boolean, withDrop: boolean)
		outlined = outline
		dropped = outline and withDrop
		applyTransparency()
	end

	setColor(options.color or Color3.fromHex(Tokens.color.frameText))
	setOutlined(options.outline == true, options.drop ~= false)
	render()

	local unsubscribe = Text.onLanguageChanged(render)
	holder.Destroying:Connect(unsubscribe)

	if options.parent then
		holder.Parent = options.parent
	end

	return {
		instance = holder,
		setKey = function(key: string?, args: { [string]: any }?)
			currentKey = key
			currentArgs = args
			if key == nil then
				setText("")
			end
			render()
		end,
		setValue = function(value: string)
			currentKey = nil
			setText(value)
		end,
		setColor = setColor,
		setOutlined = setOutlined,
		setTransparency = function(value: number)
			extraTransparency = value
			applyTransparency()
		end,
	}
end

return Label
