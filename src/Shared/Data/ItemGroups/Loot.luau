--!strict
-- Đồ bán (loot) mẫu và đồ từ xác quái: thịt, da, xương, răng (D-009). Chuyển nguyên từ Data/Items chặng A.
-- Bậc ở đây là TẠM, đặt theo giá. Tên là khóa chuỗi trong Localization/Strings.

local Types = require("../../Contracts/Types")

local list: { Types.ItemDef } = {
	{
		id = "item_old_watch",
		kind = "loot",
		nameKey = "item.item_old_watch.name",
		weight = 0.1,
		value = 120,
		stack = 1,
		rank = 2,
	},
	{
		id = "item_parts",
		kind = "loot",
		nameKey = "item.item_parts.name",
		weight = 0.5,
		value = 60,
		stack = 1,
		rank = 1,
	},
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
}

return list
