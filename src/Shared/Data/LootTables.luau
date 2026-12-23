--!strict
-- Bảng tỉ lệ ra đồ chặng A (kế hoạch A6): rương ở trại lớn tốt hơn. Thông số tạm.
-- GĐ1.0: thêm đồ của bộ món GĐ1 (đạn các cấp, giáp, đồ sửa, đồ y tế, balo, đèn, súng) để chơi thử tìm được.
-- Rương thường ra đồ cấp thấp, rương trại lớn ra đồ cấp cao hơn. TẠM, bảng thật ở vòng thiết kế map.
-- 20/12: túi đeo ngực (D-084) vào rương khi màn balo đã có ô túi ngực: túi nhẹ ở rương thường, túi vừa
-- và túi nặng ở rương trại lớn.

local Types = require("../Contracts/Types")

local list: { Types.LootTable } = {
	{
		id = "loot_crate_basic",
		rolls = { min = 1, max = 3 },
		entries = {
			{ item = "ammo_rifle_sample", weight = 3, min = 10, max = 30 },
			{ item = "med_bandage", weight = 2, min = 1, max = 1 },
			{ item = "item_energy_drink", weight = 2, min = 1, max = 1 },
			{ item = "item_canned_food", weight = 2, min = 1, max = 1 },
			{ item = "item_water_bottle", weight = 2, min = 1, max = 1 },
			{ item = "item_parts", weight = 3, min = 1, max = 1 },
			{ item = "item_old_watch", weight = 1, min = 1, max = 1 },
			{ item = "ammo_pistol_t1", weight = 2, min = 10, max = 30 },
			{ item = "ammo_smg_t1", weight = 2, min = 15, max = 40 },
			{ item = "ammo_shotgun_t1", weight = 2, min = 6, max = 16 },
			{ item = "ammo_rifle_t2", weight = 2, min = 10, max = 30 },
			{ item = "med_gauze", weight = 2, min = 1, max = 1 },
			{ item = "med_splint", weight = 1, min = 1, max = 1 },
			{ item = "med_painkillers", weight = 1, min = 1, max = 1 },
			{ item = "gear_armor_t1", weight = 1, min = 1, max = 1 },
			{ item = "gear_helmet_t1", weight = 1, min = 1, max = 1 },
			{ item = "gear_repair_armor_t1", weight = 1, min = 1, max = 1 },
			{ item = "gear_repair_helmet_t1", weight = 1, min = 1, max = 1 },
			{ item = "gear_backpack_small", weight = 1, min = 1, max = 1 },
			{ item = "gear_rig_light", weight = 1, min = 1, max = 1 },
			{ item = "gear_flashlight", weight = 1, min = 1, max = 1 },
			{ item = "wpn_pistol_sample", weight = 1, min = 1, max = 1 },
		},
	},
	{
		id = "loot_crate_camp_big",
		rolls = { min = 3, max = 5 },
		entries = {
			{ item = "ammo_rifle_sample", weight = 4, min = 20, max = 40 },
			{ item = "med_bandage", weight = 3, min = 1, max = 1 },
			{ item = "item_energy_drink", weight = 2, min = 1, max = 1 },
			{ item = "item_canned_food", weight = 2, min = 1, max = 1 },
			{ item = "item_water_bottle", weight = 2, min = 1, max = 1 },
			{ item = "item_parts", weight = 3, min = 1, max = 1 },
			{ item = "item_old_watch", weight = 3, min = 1, max = 1 },
			{ item = "ammo_rifle_t3", weight = 3, min = 10, max = 30 },
			{ item = "ammo_rifle_t4", weight = 2, min = 10, max = 30 },
			{ item = "ammo_rifle_t5", weight = 1, min = 10, max = 20 },
			{ item = "ammo_rifle_t6", weight = 1, min = 5, max = 15 },
			{ item = "ammo_rifle_t7", weight = 1, min = 5, max = 10 },
			{ item = "ammo_pistol_t3", weight = 2, min = 10, max = 30 },
			{ item = "ammo_smg_t3", weight = 2, min = 15, max = 40 },
			{ item = "ammo_shotgun_t3", weight = 2, min = 6, max = 16 },
			{ item = "ammo_sniper_t1", weight = 2, min = 5, max = 15 },
			{ item = "ammo_sniper_t3", weight = 1, min = 5, max = 10 },
			{ item = "ammo_mg_t1", weight = 2, min = 30, max = 80 },
			{ item = "ammo_mg_t3", weight = 1, min = 20, max = 60 },
			{ item = "med_first_aid", weight = 2, min = 1, max = 1 },
			{ item = "med_trauma_kit", weight = 1, min = 1, max = 1 },
			{ item = "med_surgical_kit", weight = 1, min = 1, max = 1 },
			{ item = "gear_armor_t3", weight = 2, min = 1, max = 1 },
			{ item = "gear_armor_t4", weight = 1, min = 1, max = 1 },
			{ item = "gear_armor_t5", weight = 1, min = 1, max = 1 },
			{ item = "gear_helmet_t3", weight = 2, min = 1, max = 1 },
			{ item = "gear_helmet_t4", weight = 1, min = 1, max = 1 },
			{ item = "gear_repair_armor_t3", weight = 1, min = 1, max = 1 },
			{ item = "gear_repair_helmet_t3", weight = 1, min = 1, max = 1 },
			{ item = "gear_backpack_large", weight = 1, min = 1, max = 1 },
			{ item = "gear_rig_standard", weight = 1, min = 1, max = 1 },
			{ item = "gear_rig_heavy", weight = 1, min = 1, max = 1 },
			{ item = "gear_headlamp", weight = 1, min = 1, max = 1 },
			{ item = "wpn_smg_sample", weight = 1, min = 1, max = 1 },
			{ item = "wpn_shotgun_sample", weight = 1, min = 1, max = 1 },
			{ item = "wpn_sniper_sample", weight = 1, min = 1, max = 1 },
			{ item = "wpn_mg_sample", weight = 1, min = 1, max = 1 },
		},
	},
	{
		-- Balo của xác lính: đồ để bán (D-105). Súng, đạn, giáp, đồ y tế lính đang mang thì theo tỷ lệ trong
		-- Config/Enemies.corpseKeep.
		id = "loot_soldier_corpse",
		rolls = { min = 1, max = 2 },
		entries = {
			{ item = "item_parts", weight = 3, min = 1, max = 1 },
			{ item = "item_old_watch", weight = 1, min = 1, max = 1 },
		},
	},
	{
		-- D-009: xác quái có thịt, da, xương, răng.
		id = "loot_monster_corpse",
		rolls = { min = 1, max = 2 },
		entries = {
			{ item = "item_meat", weight = 3, min = 1, max = 1 },
			{ item = "item_hide", weight = 2, min = 1, max = 1 },
			{ item = "item_bone", weight = 2, min = 1, max = 1 },
			{ item = "item_teeth", weight = 1, min = 1, max = 1 },
		},
	},
}

local byId: { [string]: Types.LootTable } = {}
for _, loot in list do
	byId[loot.id] = loot
end

return {
	byId = byId,
}
