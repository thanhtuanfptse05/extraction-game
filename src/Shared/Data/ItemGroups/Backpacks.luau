--!strict
-- Balo bốn cỡ (D-005, D-009): số ô thêm `cells` và sức mang thêm `capacity`.
-- Mọi con số là thông số TẠM (GĐ1.0), chỉnh khi chơi thử; tên là khóa chuỗi trong Localization/Strings.

local Types = require("../../Contracts/Types")

local list: { Types.ItemDef } = {
	{
		id = "gear_backpack_small",
		kind = "backpack",
		nameKey = "item.gear_backpack_small.name",
		model = "gear_backpack_small",
		weight = 0.6,
		value = 40,
		stack = 1,
		rank = 1,
		cells = 8,
		capacity = 8,
	},
	{
		id = "gear_backpack_sample",
		kind = "backpack",
		nameKey = "item.gear_backpack_sample.name",
		model = "gear_backpack_sample",
		weight = 1,
		value = 80,
		stack = 1,
		rank = 1,
		cells = 14,
		capacity = 15,
	},
	{
		id = "gear_backpack_large",
		kind = "backpack",
		nameKey = "item.gear_backpack_large.name",
		model = "gear_backpack_large",
		weight = 1.6,
		value = 220,
		stack = 1,
		rank = 3,
		cells = 20,
		capacity = 22,
	},
	{
		id = "gear_backpack_xl",
		kind = "backpack",
		nameKey = "item.gear_backpack_xl.name",
		model = "gear_backpack_xl",
		weight = 2.4,
		value = 480,
		stack = 1,
		rank = 4,
		cells = 26,
		capacity = 30,
	},
}

return list
