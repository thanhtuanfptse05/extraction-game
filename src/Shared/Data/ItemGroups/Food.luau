--!strict
-- Đồ ăn, nước và món hồi thể lực (D-011, A8). Chuyển nguyên từ Data/Items chặng A, chưa đổi số.
-- Mọi con số là thông số TẠM, chỉnh khi chơi thử; tên là khóa chuỗi trong Localization/Strings.

local Types = require("../../Contracts/Types")

local list: { Types.ItemDef } = {
	{
		id = "item_energy_drink",
		kind = "food",
		nameKey = "item.item_energy_drink.name",
		model = "item_energy_drink",
		weight = 0.35,
		value = 35,
		stack = 1,
		rank = 1,
		use = { stamina = 40, duration = 2 },
	},
	{
		id = "item_canned_food",
		kind = "food",
		nameKey = "item.item_canned_food.name",
		model = "item_canned_food",
		weight = 0.4,
		value = 25,
		stack = 1,
		rank = 1,
		use = { hunger = 40, thirst = 10, duration = 3 },
	},
	{
		id = "item_water_bottle",
		kind = "food",
		nameKey = "item.item_water_bottle.name",
		model = "item_water_bottle",
		weight = 0.5,
		value = 20,
		stack = 1,
		rank = 1,
		use = { thirst = 40, stamina = 20, duration = 2 },
	},
}

return list
