--!strict
-- Thanh của bộ khung UI mẫu C (máu, thể lực, đói, khát, trọng lượng): cao 20, viền 3, bo 9,
-- rãnh màu viền, phần tô bo tròn nằm trong viền. Rộng theo khung cha trừ khi màn gọi đặt `width`.

local Tokens = require(script.Parent.Tokens)

export type Options = {
	name: string,
	color: Color3,
	width: number?,
	height: number?,
	layoutOrder: number?,
	parent: Instance?,
}

export type Bar = {
	instance: Frame,
	set: (fraction: number) -> (),
	setColor: (Color3) -> (),
}

local Bar = {}

function Bar.create(options: Options): Bar
	local size = Tokens.size
	local height = options.height or size.barHeight
	local outline = Color3.fromHex(Tokens.color.outline)

	local track = Instance.new("Frame")
	track.Name = options.name
	track.Size = if options.width then UDim2.fromOffset(options.width, height) else UDim2.new(1, 0, 0, height)
	track.BackgroundColor3 = outline
	track.BorderSizePixel = 0
	track.LayoutOrder = options.layoutOrder or 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, size.barCorner)
	corner.Parent = track

	-- Phần tô nằm trong viền 3 (viền cùng màu rãnh nên không cần UIStroke).
	local inner = Instance.new("Frame")
	inner.Name = "Inner"
	inner.Position = UDim2.fromOffset(size.stroke, size.stroke)
	inner.Size = UDim2.new(1, -size.stroke * 2, 1, -size.stroke * 2)
	inner.BackgroundTransparency = 1
	inner.Parent = track

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = options.color
	fill.BorderSizePixel = 0
	local fillCorner = Instance.new("UICorner")
	-- Bản vẽ bo 9 trên phần tô cao 14: trình duyệt thu về nửa chiều cao, nên bo tròn hai đầu.
	fillCorner.CornerRadius = UDim.new(0, math.min(size.barCorner, (height - size.stroke * 2) / 2))
	fillCorner.Parent = fill
	fill.Parent = inner

	if options.parent then
		track.Parent = options.parent
	end

	return {
		instance = track,
		set = function(fraction: number)
			local value = math.clamp(fraction, 0, 1)
			fill.Size = UDim2.fromScale(value, 1)
			fill.Visible = value > 0
		end,
		setColor = function(color: Color3)
			fill.BackgroundColor3 = color
		end,
	}
end

return Bar
