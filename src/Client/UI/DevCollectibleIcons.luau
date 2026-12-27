--!strict
-- Atlas ảnh Đồ vật chia sẻ giữa menu F4 và ô vật phẩm trong Studio.

local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Data = require(ReplicatedStorage.Shared.Data.DevLoot)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local ShopData = require(script.Parent.DevShopIconData)
local Icons = require(ReplicatedStorage.Shared.Models.Icons)

local DevCollectibleIcons = {}
local PALETTE_BYTES = 256 * 4
type State = { content: Content?, attempted: boolean }
local collectibles: State = { attempted = false }
local materials: State = { attempted = false }
local ammunition: State = { attempted = false }
local byItem: { [string]: string } = {}
for _, entry in Data.list do
	byItem[entry.def.id] = entry.code
end

local shop: State = { attempted = false }
for _, entry in Items.shopEntries do
	if ShopData.byCode[entry.code] ~= nil then
		byItem[entry.id] = entry.code
	end
end

export type Art = { content: Content, offset: Vector2, size: Vector2 }

local function artFor(code: string): Art?
	if not RunService:IsStudio() then
		return nil
	end
	local isMaterialOrCash = string.match(code, "^[MN]%d+$") ~= nil
	local isAmmo = string.sub(code, 1, 5) == "ammo_"
	local data = if isAmmo
		then require(script.Parent.DevAmmoIconData)
		elseif isMaterialOrCash then require(script.Parent.DevMaterialIconData)
		elseif ShopData.byCode[code] ~= nil then ShopData
		else require(script.Parent.DevCollectibleIconData)
	local state = if isAmmo
		then ammunition
		elseif isMaterialOrCash then materials
		elseif ShopData.byCode[code] ~= nil then shop
		else collectibles
	local tileIndex = (data.byCode :: { [string]: number })[code]
	if tileIndex == nil then
		return nil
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
		return nil
	end
	return {
		content = content,
		size = Vector2.new(data.tile, data.tile),
		offset = Vector2.new(tileIndex % data.columns, math.floor(tileIndex / data.columns)) * data.tile,
	}
end

function DevCollectibleIcons.forItem(id: string): Art?
	local code = if string.sub(id, 1, 5) == "ammo_" then Icons.keyOf(id) else byItem[id]
	return if code then artFor(code) else nil
end

function DevCollectibleIcons.apply(label: ImageLabel, code: string): boolean
	local art = artFor(code)
	if not art then
		return false
	end
	label.ImageRectSize = art.size
	label.ImageRectOffset = art.offset
	label.ImageContent = art.content
	return true
end

return DevCollectibleIcons
