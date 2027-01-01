--!strict
-- Một EditableImage cho cả HUD và bản sao trong trình chỉnh. Nếu thiếu bộ nhớ,
-- các hàm dựng nút vẫn còn đường vẽ bằng GuiObject.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local UIS = game:GetService("UserInputService")
local Precision = {}
local attempted = false
local content: Content? = nil
local frames: { [string]: { number } } = {}

local function decode(): Content?
	local page = require(script.Parent.PrecisionPixels)
	local size = Vector2.new(page.width, page.height)
	local image = AssetService:CreateEditableImage({ Size = size })
	if not image then
		return nil
	end
	local bytes = EncodingService:Base64Decode(buffer.fromstring(page.data))
	local pixels = EncodingService:DecompressBuffer(bytes, Enum.CompressionAlgorithm.Zstd)
	assert(buffer.len(pixels) == page.width * page.height * 4, "Precision pixel count")
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	frames = page.frames
	return Content.fromObject(image)
end

function Precision.set(label: ImageLabel, key: string)
	local tile = frames[key]
	label.ImageRectOffset = Vector2.new(tile[1], tile[2])
	label.ImageRectSize = Vector2.new(tile[3], tile[3])
end

function Precision.mount(parent: GuiObject, key: string, z: number): ImageLabel?
	if not UIS.TouchEnabled and UIS.PreferredInput ~= Enum.PreferredInput.Touch then
		return nil
	end
	if not attempted then
		attempted = true
		local ok, result = pcall(decode)
		if ok then
			content = result
		end
	end
	if not content or not frames[key] then
		return nil
	end
	local label = Instance.new("ImageLabel")
	label.Name = "Precision_" .. key
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.ZIndex = z
	label.ImageContent = content
	Precision.set(label, key)
	label.Parent = parent
	return label
end

return Precision
