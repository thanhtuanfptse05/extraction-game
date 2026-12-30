--!strict
-- Mọi vật phẩm của game, gộp từ các file nhóm trong ItemGroups/ (GĐ1.0). Code chỉ đọc qua file này:
-- `list` theo thứ tự nhóm, `byId` tra theo mã món. Thêm hay sửa món thì sửa file nhóm, không sửa file này.
-- Mỗi file nhóm có một luồng giữ (docs/OWNERSHIP.md, mục GĐ1): Weapons, Ammo, Armor, Repair do luồng giáp,
-- đạn và súng; Medical, Lights do luồng trạng thái xấu; Backpacks, Food, Loot do luồng điều phối.
-- Mọi con số là thông số TẠM, chỉnh khi chơi thử.

local Types = require("../Contracts/Types")
local Consumables = require("../Config/Consumables")
local DevLoot = require("./DevLoot")
local ShopItems = require("./ShopItems")

local groups: { { Types.ItemDef } } = {
	require("./ItemGroups/Weapons"),
	require("./ItemGroups/AttachmentItems").list,
	require("./ItemGroups/Ammo"),
	require("./ItemGroups/Armor"),
	require("./ItemGroups/Repair"),
	require("./ItemGroups/Medical"),
	require("./ItemGroups/Lights"),
	require("./ItemGroups/Backpacks"),
	require("./ItemGroups/Food"),
	require("./ItemGroups/Loot"),
	require("./ItemGroups/CatalogGD4").list,
}

local list: { Types.ItemDef } = {}
local byId: { [string]: Types.ItemDef } = {}
for _, group in groups do
	for _, original in group do
		local def = original
		local med = Consumables.meds[def.id]
		if med then
			def = table.clone(original)
			def.durability = med.durability
			def.use = {
				duration = med.duration,
				health = if med.healMax > 0 then med.healMax else nil,
				stamina = if med.stamina > 0 then med.stamina else nil,
				cures = if #med.cures > 0 then med.cures else nil,
			}
		end
		assert(byId[def.id] == nil, `trùng mã món {def.id}`)
		table.insert(list, def)
		byId[def.id] = def
	end
end

local shopEntries = ShopItems.build(byId)
local applied = false
local positions: { [string]: number } = {}
local originals: { [string]: Types.ItemDef } = {}
local function enableDevLoot()
	if applied then
		return
	end
	applied = true
	for index, def in list do
		positions[def.id] = index
	end
	for _, entry in DevLoot.list do
		local def = entry.def
		local index = positions[def.id]
		if index then
			list[index] = def
		else
			table.insert(list, def)
			positions[def.id] = #list
		end
		byId[def.id] = def
		originals[def.id] = def
	end
	for _, row in shopEntries do
		if row.def then
			assert(byId[row.id] == nil, row.id)
			byId[row.id] = row.def
			table.insert(list, row.def)
		end
	end
end

local function setDevStats(id: string, value: number?, weight: number?)
	local original = originals[id]
	local index = positions[id]
	if original and index then
		local def = original
		if value ~= nil or weight ~= nil then
			def = table.clone(original)
			def.value = value or original.value
			def.weight = weight or original.weight
		end
		byId[id] = def
		list[index] = def
	end
end

return {
	list = list,
	shopEntries = shopEntries,
	byId = byId,
	enableDevLoot = enableDevLoot,
	setDevStats = setDevStats,
}
