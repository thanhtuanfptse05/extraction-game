--!strict
-- GĐ4.1: connect economy codes to playable items and create the missing demo variants.
local Types = require("../Contracts/Types")
local Stock = require("./ShopStock")
local Guns = require("./GunDefs")
local Loot = require("./DevLoot")
local CatalogGD4 = require("./ItemGroups/CatalogGD4")
local Room = require("./RoomObjects")

local ShopItems = {}
local codes: { [string]: string } = {
	NU2 = "item_water_bottle",
	NU6 = "item_energy_drink",
	DA9 = "item_canned_food",
	CT1 = "med_gauze",
	CT2 = "med_splint",
	CT3 = "med_painkillers",
	CT4 = "med_bandage",
	CT7 = "med_first_aid",
	CT11 = "med_trauma_kit",
	CT15 = "med_surgical_kit",
	BL1 = "gear_backpack_small",
	BL5 = "gear_backpack_sample",
	BL8 = "gear_backpack_large",
	BL13 = "gear_backpack_xl",
	TN1A = "gear_rig_light",
	TN3A = "gear_rig_standard",
	TN5A = "gear_rig_heavy",
	CC1 = "wpn_knife",
	GT9 = "gear_armor_t6",
	GT11 = "gear_armor_t7",
	MU9 = "gear_helmet_t6",
	MU11 = "gear_helmet_t7",
	SG6 = "gear_repair_armor_t6",
	SG7 = "gear_repair_armor_t7",
	SM6 = "gear_repair_helmet_t6",
	SM7 = "gear_repair_helmet_t7",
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
local armor = { 1, 2, 3, 5, 7, 9 }
for rank, code in armor do
	codes["GT" .. code] = "gear_armor_t" .. rank
	codes["MU" .. code] = "gear_helmet_t" .. rank
	codes["SG" .. rank] = "gear_repair_armor_t" .. rank
	codes["SM" .. rank] = "gear_repair_helmet_t" .. rank
end
local ammo = { "pistol", "smg", "shotgun", "rifle", "sniper", "mg" }
for i, family in ammo do
	for _, rank in { 1, 3, 5 } do
		codes["D" .. i .. "-" .. rank] = "ammo_" .. family .. "_t" .. rank
	end
end

codes["D4-1"] = "ammo_rifle_sample"
codes["D4-2"] = "ammo_rifle_t2"
codes["D4-4"] = "ammo_rifle_t4"
codes["D4-6"] = "ammo_rifle_t6"
codes["D4-7"] = "ammo_rifle_t7"

local accessoryCodes = require("./ShopAttachmentCodes")
for code, id in accessoryCodes do
	codes[code] = id
end

export type Entry = { code: string, vendor: string?, id: string, def: Types.ItemDef? }
function ShopItems.itemId(code: string): string
	local id = codes[code]
	if id then
		return id
	end
	local family, rank = code:match("^D([1-6])%-([1-6])$")
	if family and rank then
		return "ammo_" .. ammo[tonumber(family) :: number] .. "_t" .. rank
	end
	return "item_demo_" .. string.lower(code)
end

local function buildEntry(row: typeof(Stock[1]), defs: { [string]: Types.ItemDef }): Entry
	local existing = codes[row.code]
	if existing then
		return { code = row.code, id = existing, vendor = row.vendor }
	end
	local id = ShopItems.itemId(row.code)
	local def: Types.ItemDef = {
		id = id,
		kind = "loot",
		rank = math.max(1, row.rank),
		nameKey = "item." .. id .. ".name",
		stack = 1,
		value = row.value,
		weight = row.weight,
	}
	if row.group == "giap" or row.group == "mu" then
		local kind = if row.group == "giap" then "armor" else "helmet"
		local template = defs["gear_" .. kind .. "_t" .. row.rank]
		def.kind = kind
		def.durability = template.durability
		def.model = template.model
	elseif row.group == "balo" then
		local sizes = { "small", "sample", "large", "xl", "xl", "xl" }
		local template = defs["gear_backpack_" .. sizes[row.rank]]
		def.kind = "backpack"
		def.cells = template.cells
		def.capacity = template.capacity
		def.model = template.model
	elseif row.group == "tuinguc" then
		def.kind = "rig"
		def.pouches = math.ceil(row.rank / 2)
	elseif row.group == "dan" then
		local family = ammo[tonumber(string.sub(row.code, 2, 2)) :: number]
		local template = defs["ammo_" .. family .. "_t" .. (row.rank - 1)]
		def.kind = "ammo"
		def.ammoType = family
		def.stack = template.stack
	elseif row.group == "anuong" then
		def.kind = "food"
		local amount = 20 + 10 * row.rank
		def.use = if string.sub(row.code, 1, 2) == "NU"
			then { thirst = amount, duration = 2 }
			else { hunger = amount, duration = 3 }
	elseif row.group == "yte" then
		def.kind = "med"
		local template = if row.code == "TS6" then defs.med_gauze elseif row.code == "CT8" then defs.med_splint else nil
		def.use = if template then template.use else { health = 15 * row.rank, duration = 3 }
	end
	return { code = row.code, id = id, def = def, vendor = row.vendor }
end

function ShopItems.build(defs: { [string]: Types.ItemDef }): { Entry }
	local entries = {}
	for _, row in Stock do
		table.insert(entries, buildEntry(row, defs))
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
