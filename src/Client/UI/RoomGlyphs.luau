--!strict
-- Local room item symbols for cells without uploaded art. Coordinates use a 100-unit square.
local P = require(script.Parent.UITheme).Palette
local function symbol(host: GuiObject)
	local root = Instance.new("Frame")
	root.Name = "RoomSymbol"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = root
	root.Parent = host
	return function(x: number, y: number, w: number, h: number, fill: string)
		local face = Instance.new("Frame")
		face.BorderSizePixel = 0
		face.Position = UDim2.fromScale(x / 100, y / 100)
		face.Size = UDim2.fromScale(w / 100, h / 100)
		face.BackgroundColor3 = Color3.fromHex(fill)
		local radius = Instance.new("UICorner")
		radius.CornerRadius = UDim.new(0.15, 0)
		radius.Parent = face
		local edge = Instance.new("UIStroke")
		edge.Thickness = 1.5
		edge.Color = P.InkBorder
		edge.Parent = face
		face.Parent = root
	end
end
local wood = "AA724A"
local steel = "65748A"
local glyphs: { [string]: (GuiObject) -> () } = {}
function glyphs.item_room_bed_basic(host: GuiObject)
	local rect = symbol(host)
	rect(9, 26, 7, 51, wood)
	rect(16, 47, 70, 16, "E0D9C7")
	rect(18, 40, 23, 11, "FFF9E7")
	rect(41, 40, 45, 22, "649BB4")
	rect(41, 40, 8, 22, "9DCCDB")
	rect(15, 62, 72, 7, wood)
	rect(85, 42, 7, 35, wood)
end
function glyphs.item_room_rack_basic(host: GuiObject)
	local rect = symbol(host)
	rect(14, 16, 7, 66, steel)
	rect(79, 16, 7, 66, steel)
	rect(10, 17, 80, 7, wood)
	rect(10, 44, 80, 7, wood)
	rect(10, 73, 80, 7, wood)
	rect(27, 27, 27, 17, "C08B55")
	rect(37, 27, 7, 9, "F5DA94")
	rect(43, 55, 30, 18, "8B9963")
	rect(51, 60, 14, 5, "E4E1CD")
end
return glyphs
