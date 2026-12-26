--!strict
-- Dấu dùng chung cho bản đồ nhỏ và bản đồ toàn màn (bản vẽ docs/design/GD3-ban-do): mũi tên xanh viền trắng là mình, chấm
-- tròn (đồng đội xanh lam, địch đỏ), điểm rút tròn xanh lá có mũi tên lên. Cỡ tính bằng px ở UIScale 1.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Label = require(script.Parent.Kit.Label)

local MapMarks = {}

local WHITE = Color3.new(1, 1, 1)
local DARK = Color3.fromHex("#0B1A10")

MapMarks.MATE = Color3.fromHex("#3B82F6")
MapMarks.FOE = Color3.fromHex("#EF3B3B")
MapMarks.EXTRACT = Color3.fromHex("#57D07A")
MapMarks.DARK = DARK

local function round(parent: Instance)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = parent
end

local function line(parent: Instance, color: Color3, thickness: number)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
end

-- Mũi tên người chơi (bản vẽ 9f: mũi tên trắng viền sẫm, đầu chỉ hướng nhìn). Vẽ bằng ký tự ▲ có viền chữ, vì
-- Roblox không có hình đa giác; ▲ hiện đúng trên mọi máy đã thử (khác ⌖, ↻). `size`: chiều cao mũi tên.
-- Có ảnh (Config/Hud.playerMark) thì dùng mũi tên kiểu dẫn đường kèm quạt sáng phía trước (Tuán 25/12). Ảnh to hơn
-- khung vì có quạt sáng; khung giữ cỡ mũi tên để nơi khác tính chỗ che. `plain`: bỏ quạt sáng (hàng chú thích), chỉ lấy
-- nửa giữa của ảnh.
function MapMarks.player(parent: Instance, size: number, zIndex: number, plain: boolean?): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Player"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundTransparency = 1
	holder.ZIndex = zIndex
	if Hud.playerMark.image ~= "" then
		local picture = Instance.new("ImageLabel")
		picture.Name = "Arrow"
		picture.BackgroundTransparency = 1
		picture.AnchorPoint = Vector2.new(0.5, 0.5)
		picture.Position = UDim2.fromScale(0.5, 0.5)
		picture.Size = UDim2.fromScale(Hud.playerMark.scale, Hud.playerMark.scale)
		picture.Image = Hud.playerMark.image
		if plain then
			local side = Hud.playerMark.pixels
			picture.ImageRectOffset = Vector2.new(side / 4, side / 4)
			picture.ImageRectSize = Vector2.new(side / 2, side / 2)
			picture.Size = UDim2.fromScale(Hud.playerMark.scale / 2, Hud.playerMark.scale / 2)
		end
		picture.ZIndex = zIndex + 1
		picture.Parent = holder
		holder.Parent = parent
		return holder
	end
	-- Hai lớp ▲: lớp sẫm to làm viền dày, lớp trắng nhỏ hơn ở trên (viền chữ của Roblox chỉ dày 1 px, chạy thử 22/12
	-- thấy mũi tên mảnh).
	for index, layer in
		{ { name = "Outline", scale = 1, color = DARK }, { name = "Arrow", scale = 0.68, color = WHITE } }
	do
		local arrow = Instance.new("TextLabel")
		arrow.Name = layer.name
		arrow.BackgroundTransparency = 1
		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
		arrow.Position = UDim2.fromScale(0.5, if index == 1 then 0.5 else 0.56)
		arrow.Size = UDim2.fromScale(layer.scale, layer.scale)
		arrow.Text = "▲" -- i18n-ignore: hình mũi tên, không phải chữ
		arrow.TextScaled = true
		arrow.FontFace = Label.font("small", true)
		arrow.TextColor3 = layer.color
		arrow.ZIndex = zIndex + index
		arrow.Parent = holder
	end
	holder.Parent = parent
	return holder
end

-- Chấm tròn viền trắng.
function MapMarks.dot(name: string, parent: Instance, size: number, color: Color3, zIndex: number): Frame
	local dot = Instance.new("Frame")
	dot.Name = name
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(size, size)
	dot.BackgroundColor3 = color
	dot.BorderSizePixel = 0
	dot.ZIndex = zIndex
	round(dot)
	line(dot, WHITE, 2)
	dot.Parent = parent
	return dot
end

-- Điểm rút: đường kính `size`, mũi tên lên vẽ bằng ba thanh.
function MapMarks.extract(parent: Instance, size: number, zIndex: number): Frame
	local disc = Instance.new("Frame")
	disc.Name = "Extract"
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.Position = UDim2.fromScale(0.5, 0.5)
	disc.Size = UDim2.fromOffset(size, size)
	disc.BackgroundColor3 = MapMarks.EXTRACT
	disc.BorderSizePixel = 0
	disc.ZIndex = zIndex
	round(disc)
	line(disc, DARK, if size < 20 then 2 else 3)
	local thick = math.max(2, size * 0.11)
	local function bar(x: number, y: number, length: number, rotation: number)
		local part = Instance.new("Frame")
		part.Name = "Bar"
		part.AnchorPoint = Vector2.new(0.5, 0.5)
		part.Position = UDim2.fromScale(x, y)
		part.Size = UDim2.fromOffset(thick, size * length)
		part.Rotation = rotation
		part.BackgroundColor3 = DARK
		part.BorderSizePixel = 0
		part.ZIndex = zIndex + 1
		round(part)
		part.Parent = disc
	end
	bar(0.5, 0.52, 0.52, 0)
	bar(0.4, 0.37, 0.32, 45)
	bar(0.6, 0.37, 0.32, -45)
	disc.Parent = parent
	return disc
end

return MapMarks
