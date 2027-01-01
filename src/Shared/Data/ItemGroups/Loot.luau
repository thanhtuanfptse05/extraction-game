--!strict
local Types = require("../../Contracts/Types")

local list: { Types.ItemDef } = {
	{ id = "item_meat", kind = "loot", nameKey = "item.item_meat.name", weight = 0.8, value = 20, stack = 1, rank = 1 },
	{ id = "item_hide", kind = "loot", nameKey = "item.item_hide.name", weight = 0.6, value = 35, stack = 1, rank = 1 },
	{ id = "item_bone", kind = "loot", nameKey = "item.item_bone.name", weight = 0.4, value = 15, stack = 1, rank = 1 },
	{
		id = "item_teeth",
		kind = "loot",
		nameKey = "item.item_teeth.name",
		weight = 0.1,
		value = 25,
		stack = 1,
		rank = 1,
	},
	-- Đồ giá trị trong hòm.
	{
		id = "item_quest_beacon",
		kind = "quest",
		nameKey = "item.item_quest_beacon.name",
		weight = 0.4,
		value = 0,
		stack = 1,
		rank = 1,
	},
	{
		id = "item_xp_book_small",
		kind = "loot",
		nameKey = "item.item_xp_book_small.name",
		weight = 0.3,
		value = 100,
		stack = 1,
		rank = 1,
	},
	{
		id = "item_xp_book_medium",
		kind = "loot",
		nameKey = "item.item_xp_book_medium.name",
		weight = 0.4,
		value = 350,
		stack = 1,
		rank = 2,
	},
	{
		id = "item_xp_book_large",
		kind = "loot",
		nameKey = "item.item_xp_book_large.name",
		weight = 0.5,
		value = 900,
		stack = 1,
		rank = 3,
	},
}
return list
