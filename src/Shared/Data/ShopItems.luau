--!strict
-- GĐ4.1: connect economy codes to playable items.
local Types = require("../Contracts/Types")
local Stock = require("./ShopStock")
local Guns = require("./GunDefs")
local Loot = require("./DevLoot")
local CatalogGD4 = require("./ItemGroups/CatalogGD4")
local Room = require("./RoomObjects")

local ShopItems = {}
local codes: { [string]: string } = {
	CC1 = "wpn_knife",
}
for code, id in CatalogGD4.codeToId do
	codes[code] = id
end
for _, entry in Loot.list do
	codes[entry.code] = entry.def.id
end
for i, gun in Guns do
	codes["S" .. i] = gun.id
end
local accessoryCodes = require("./ShopAttachmentCodes")
for code, id in accessoryCodes do
	codes[code] = id
end

export type Entry = { code: string, vendor: string?, id: string, def: Types.ItemDef? }
function ShopItems.itemId(code: string): string
	return assert(codes[code], "Missing GĐ4 item " .. code)
end

local byId: { [string]: string } = {}
for code, id in codes do
	assert(not byId[id], id)
	byId[id] = code
end
ShopItems.codeById = table.freeze(byId)
-- Mã kinh tế -> mã món (chiều ngược của `codeById`).
ShopItems.idByCode = table.freeze(codes)

function ShopItems.build(): { Entry }
	local entries: { Entry } = {}
	for _, row in Stock do
		table.insert(entries, { code = row.code, id = ShopItems.itemId(row.code), vendor = row.vendor })
	end
	-- TẠM: các kiện đồ có mẫu trên lưới phòng. Giá dựa trên bậc đồ tiện ích hiện có.
	for _, row in { { id = "bed_basic", weight = 4, value = 100 }, { id = "rack_basic", weight = 3, value = 60 } } do
		local id = "item_room_" .. row.id
		local def: Types.ItemDef = {
			id = id,
			kind = "loot",
			rank = 1,
			nameKey = Room.byId[row.id].nameKey,
			stack = 1,
			value = row.value,
			weight = row.weight,
		}
		table.insert(entries, { code = row.id, vendor = "misc", id = id, def = def })
	end
	return entries
end

return ShopItems
