--!strict
-- Atlas ảnh Đồ vật chia sẻ giữa menu F4 và ô vật phẩm trong Studio.

local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Data = require(ReplicatedStorage.Shared.Data.DevLoot)
local Icons = require(ReplicatedStorage.Shared.Models.Icons)

local DevCollectibleIcons = {}
local PALETTE_BYTES = 256 * 4
type State = { content: Content?, attempted: boolean }
local detailed: State = { attempted = false }
local InspectData = require(script.Parent.InspectIconData)
local collectibles: State = { attempted = false }
local materials: State = { attempted = false }
local ammunition: State = { attempted = false }
local room: State = { attempted = false }
local equipment: State = { attempted = false }
local gearIcons: State = { attempted = false }
local gunIcons: State = { attempted = false }
local GearData = require(script.Parent.BagGearIconData)
local GunData = require(script.Parent.BagGunIconData)
local shop: State = { attempted = false }
local ShopData = require(script.Parent.DevShopIconData)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local byItem: { [string]: string } = {}
for _, entry in Data.list do
	byItem[entry.def.id] = entry.code
end

for _, entry in Items.shopEntries do
	if not byItem[entry.id] and not Icons.itemKey(entry.id) and ShopData.byCode[entry.code] ~= nil then
		byItem[entry.id] = entry.code
	end
end

for id in GunData.byCode do
	byItem[id] = id
end
for id in GearData.byCode do
	byItem[id] = id
end
for id, def in Items.byId do
	if def.model and GearData.byCode[def.model] then
		byItem[id] = def.model
	end
end
export type Art = { content: Content, offset: Vector2, size: Vector2 }

-- Preserve the image aspect ratio in wide weapon slots. Measure alpha only on atlas load.
local gunRows: { [number]: Vector2 } = {}
local function measureRows(pixels: buffer, tile: number, columns: number, index: number)
	local origin = math.floor(index / columns) * columns * tile * tile + (index % columns) * tile
	local function hasInk(row: number): boolean
		local start = origin + row * columns * tile
		for x = 0, tile - 1 do
			if buffer.readu8(pixels, (start + x) * 4 + 3) > 0 then
				return true
			end
		end
		return false
	end
	local top, bottom = 0, tile - 1
	while top < bottom and not hasInk(top) do
		top += 1
	end
	while bottom > top and not hasInk(bottom) do
		bottom -= 1
	end
	if top < bottom then
		local first = math.max(0, top - 5)
		gunRows[index] = Vector2.new(first, math.min(tile, bottom + 6) - first)
	end
end

local function artFor(code: string): Art?
	if not RunService:IsStudio() then
		return nil
	end
	local isMaterialOrCash = string.match(code, "^[MN]%d+$") ~= nil
	local isAmmo = string.sub(code, 1, 5) == "ammo_"
	local gear = string.match(code, "^[a-z]") ~= nil and not isAmmo
	local data = if InspectData.byCode[code] and (not detailed.attempted or detailed.content ~= nil)
		then InspectData
		elseif GunData.byCode[code] then GunData
		elseif GearData.byCode[code] then GearData
		elseif code == "ui_room_bench" then require(script.Parent.DevRoomIconData)
		elseif gear then require(script.Parent.DevEquipmentIconData)
		elseif isAmmo then require(script.Parent.DevAmmoIconData)
		elseif isMaterialOrCash then require(script.Parent.DevMaterialIconData)
		elseif ShopData.byCode[code] ~= nil then ShopData
		else require(script.Parent.DevCollectibleIconData)
	local state = if data == InspectData
		then detailed
		elseif data == GunData then gunIcons
		elseif data == GearData then gearIcons
		elseif code == "ui_room_bench" then room
		elseif gear then equipment
		elseif isAmmo then ammunition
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
			if data == GunData then
				for _, index in GunData.byCode do
					measureRows(pixels, data.tile, data.columns, index)
				end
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
		return if data == InspectData then artFor(code) else nil
	end
	local bounds = if data == GunData then gunRows[tileIndex] else nil
	return {
		content = content,
		size = Vector2.new(data.tile, if bounds then bounds.Y else data.tile),
		offset = Vector2.new(tileIndex % data.columns, math.floor(tileIndex / data.columns)) * data.tile
			+ Vector2.new(0, if bounds then bounds.X else 0),
	}
end

function DevCollectibleIcons.forItem(id: string): Art?
	local code = byItem[id] or Icons.itemKey(id)
	return if code then artFor(code) else nil
end

-- HUD view models expose the localization key rather than the item ID.
local byName: { [string]: string } = {}
for _, def in Items.list do
	if byItem[def.id] then
		byName[def.nameKey] = def.id
	end
end
function DevCollectibleIcons.equipment(label: ImageLabel, key: string?, fallback: string?): boolean
	local id = if key then byName[key] else nil
	local art = if id then DevCollectibleIcons.forItem(id) else nil
	label.Visible = art ~= nil or fallback ~= nil
	if art then
		label.ImageContent = art.content
		label.ImageRectSize = art.size
		label.ImageRectOffset = art.offset
	else
		label.ImageRectSize = Vector2.zero
		label.ImageRectOffset = Vector2.zero
		label.Image = fallback or ""
	end
	return label.Visible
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
