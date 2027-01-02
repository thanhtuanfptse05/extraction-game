--!strict
-- V3 -> V4. Chỉ đổi mã trên vật phẩm. Giữ uid, khóa, số lượng và dữ liệu khác.
local meds = require("../Config/Consumables").meds
local accessories = require("../Data/ShopAttachmentCodes")
local ids: { [string]: string } = {
	gear_rig_light = "gear_rig_tn1a",
	gear_rig_standard = "gear_rig_tn3a",
	gear_rig_heavy = "gear_rig_tn5a",
	item_gold_watch = "item_gd4_mn25",
	item_gemstone = "item_gd4_mn29",
	item_gold_bar = "item_gd4_mn28",

	med_gauze = "med_ct1",
	med_splint = "med_ct2",
	med_painkillers = "med_ct3",
	med_bandage = "med_ct4",
	med_first_aid = "med_ct7",
	med_trauma_kit = "med_ct11",
	med_surgical_kit = "med_ct15",
	item_energy_drink = "item_nu6",
	item_water_bottle = "item_nu2",
	item_canned_food = "item_da9",
	gear_backpack_small = "gear_backpack_bl1",
	gear_backpack_sample = "gear_backpack_bl5",
	gear_backpack_large = "gear_backpack_bl8",
	gear_backpack_xl = "gear_backpack_bl13",
	ammo_rifle_sample = "ammo_rifle_t1",
	wpn_pistol_sample = "wpn_glock_17",
	wpn_smg_sample = "wpn_mp5",
	wpn_shotgun_sample = "wpn_remington_870",
	wpn_rifle_sample = "wpn_m4a1",
	wpn_sniper_sample = "wpn_awm",
	wpn_mg_sample = "wpn_m249",
}

local variants: { [string]: { string } } = {}
for code, id in accessories do
	ids["item_demo_" .. string.lower(code)] = id
	local family = string.match(id, "^(.-)_wpn_")
	if family then
		variants[family] = variants[family] or {}
		table.insert(variants[family], id)
	end
end
local function convert(node: any, gun: string?)
	if type(node) ~= "table" then
		return
	end
	local owner = gun
	if type(node.id) == "string" and node.uid ~= nil then
		node.id = ids[node.id] or node.id
		local choices = variants[node.id]
		if choices then
			local exact = node.id .. "_" .. (gun or "")
			if table.find(choices, exact) then
				node.id = exact
			elseif #choices == 1 then
				node.id = choices[1]
			end
			-- Phụ kiện rời nhiều biến thể không có thông tin súng được giữ nguyên cho cơ chế orphans.
		end
		if string.sub(node.id, 1, 4) == "wpn_" then
			owner = node.id
		end
		for _, field in { "magAmmo", "ammoPick" } do
			if node[field] then
				node[field] = ids[node[field]] or node[field]
			end
		end
		local med = meds[node.id]
		if med then
			node.maxDurability = med.durability
			node.durability = math.clamp(node.durability or med.durability, 0, med.durability)
		end
	end
	for _, child in node do
		if type(child) == "table" then
			convert(child, owner)
		end
	end
end
return function(data: { [string]: any })
	for _, key in { "body", "chests", "room", "racks", "pendingTrade", "pendingSale", "mailbox", "orphans" } do
		convert(data[key], nil)
	end
end
