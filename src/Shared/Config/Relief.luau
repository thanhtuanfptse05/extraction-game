--!strict
-- CX-049 · TẠM cho playtest. Số đạn rời đã trừ 17 viên trong súng.
local Types = require("../Contracts/Types")
local kit: Types.Kit = {
	equipment = {
		gun1 = "wpn_glock_17",
		backpack = "gear_backpack_small",
		armor = "gear_armor_t1",
		head = "gear_helmet_t1",
	},
	items = { { item = "ammo_pistol_t1", count = 43 }, { item = "med_bandage", count = 2 } },
}
return {
	kit = kit,
	loaded = 17,
	reserve = 100,
	cost = 312,
	useful = 100,
	window = 5,
	priorityWins = 3,
	priorityRaids = 20,
	early = 120,
	late = 300,
	new = { matches = 2, score = 6, seconds = 1200 },
	normal = { matches = 4, score = 10, seconds = 3600 },
	aid = {
		{ item = "wpn_glock_17", count = 1 },
		{ item = "ammo_pistol_t1", count = 23 },
		{
			item = "med_bandage",
			count = 1,
		},
	},
}
