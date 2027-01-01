--!strict
-- Flat Builder Sans text on contrasting surfaces.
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
	outline: boolean?, -- Compatibility with earlier HUD callers. Text stays flat.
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
	-- Match the 13 px caption strip on compact item cards.
	if style == "tiny" then
		return 13
	end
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

function Label.create(options: Options): Label
	local holder = baseText(options.name, options)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Size = UDim2.fromOffset(0, 0)

	local currentKey: string? = options.key
	local currentArgs = options.args

	local function setText(value: string)
		holder.Text = value
	end

	local function render()
		local key = currentKey
		if key then
			setText(Text.get(key, currentArgs))
		end
	end

	local function setColor(color: Color3)
		holder.TextColor3 = color
	end

	local inHeader = options.parent and options.parent:FindFirstAncestor("Header")
	setColor(options.color or Color3.fromHex(if inHeader then Tokens.color.white else Tokens.color.frameText))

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

		setTransparency = function(value: number)
			holder.TextTransparency = value
		end,
	}
end

return Label
