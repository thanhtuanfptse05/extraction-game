--!strict
-- Mỗi nhóm ảnh xem trước trong Studio dùng chung một EditableImage cho tab Đồ vật.

local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local RunService = game:GetService("RunService")

local DevCollectibleIcons = {}
local PALETTE_BYTES = 256 * 4
type State = { content: Content?, attempted: boolean }
local collectibles: State = { attempted = false }
local materials: State = { attempted = false }

function DevCollectibleIcons.apply(label: ImageLabel, code: string): boolean
	if not RunService:IsStudio() then
		return false
	end
	local isMaterialOrCash = string.match(code, "^[MN]%d+$") ~= nil
	local data = if isMaterialOrCash
		then require(script.Parent.DevMaterialIconData)
		else require(script.Parent.DevCollectibleIconData)
	local state = if isMaterialOrCash then materials else collectibles
	local tileIndex = (data.byCode :: { [string]: number })[code]
	if tileIndex == nil then
		return false
	end
	if not state.attempted then
		state.attempted = true
		local ok, content = pcall(function(): Content?
			local size = Vector2.new(data.columns * data.tile, data.rows * data.tile)
			local image = AssetService:CreateEditableImage({ Size = size })
			if not image then
				return nil
			end
			local packed = EncodingService:Base64Decode(buffer.fromstring(table.concat(data.pixels)))
			local indexed = EncodingService:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
			local pixelCount = size.X * size.Y
			local pixels = buffer.create(pixelCount * 4)
			for index = 0, pixelCount - 1 do
				local color = buffer.readu8(indexed, PALETTE_BYTES + index) * 4
				buffer.writeu32(pixels, index * 4, buffer.readu32(indexed, color))
			end
			image:WritePixelsBuffer(Vector2.zero, size, pixels)
			return Content.fromObject(image)
		end)
		if ok then
			state.content = content
		end
	end
	local content = state.content
	if not content then
		return false
	end
	label.ImageRectSize = Vector2.new(data.tile, data.tile)
	label.ImageRectOffset = Vector2.new(tileIndex % data.columns, math.floor(tileIndex / data.columns)) * data.tile
	label.ImageContent = content
	return true
end

return DevCollectibleIcons
