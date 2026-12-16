--!strict
-- Bảng tỉ lệ ra đồ chặng A (kế hoạch A6): rương ở trại lớn tốt hơn. Thông số tạm.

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
		},
	},
	{
		-- Câu hỏi 5: xác lính có súng mẫu và một ít đạn.
		id = "loot_soldier_corpse",
		rolls = { min = 1, max = 1 },
		entries = {
			{ item = "ammo_rifle_sample", weight = 1, min = 10, max = 25 },
		},
		guaranteed = { { item = "wpn_rifle_sample", count = 1 } },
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
