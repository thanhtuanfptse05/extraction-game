--!strict
-- Đồ y tế (D-020, D-021): hai món hồi máu (rẻ và đắt), mỗi trạng thái xấu một món chữa riêng, một món chữa hết.
-- Choáng (chấn thương mức 1) tự hết sau một lúc nên không có món chữa riêng.
-- Mọi con số là thông số TẠM (GĐ1.0), chỉnh khi chơi thử; tên là khóa chuỗi trong Localization/Strings.

local Types = require("../../Contracts/Types")

local list: { Types.ItemDef } = {
	{
		id = "med_bandage",
		kind = "med",
		nameKey = "item.med_bandage.name",
		model = "med_bandage",
		weight = 0.1,
		value = 40,
		stack = 1,
		rank = 1,
		use = { health = 30, duration = 3 },
	},
	{
		id = "med_first_aid",
		kind = "med",
		nameKey = "item.med_first_aid.name",
		model = "med_first_aid",
		weight = 0.5,
		value = 180,
		stack = 1,
		rank = 3,
		use = { health = 70, duration = 6 },
	},
	{
		id = "med_gauze",
		kind = "med",
		nameKey = "item.med_gauze.name",
		model = "med_gauze",
		weight = 0.1,
		value = 30,
		stack = 1,
		rank = 1,
		use = { duration = 3, cures = { "bleeding" } },
	},
	{
		id = "med_splint",
		kind = "med",
		nameKey = "item.med_splint.name",
		model = "med_splint",
		weight = 0.3,
		value = 70,
		stack = 1,
		rank = 2,
		use = { duration = 5, cures = { "fracture" } },
	},
	{
		id = "med_painkillers",
		kind = "med",
		nameKey = "item.med_painkillers.name",
		model = "med_painkillers",
		weight = 0.1,
		value = 60,
		stack = 1,
		rank = 2,
		use = { duration = 2, cures = { "pain" } },
	},
	{
		id = "med_trauma_kit",
		kind = "med",
		nameKey = "item.med_trauma_kit.name",
		model = "med_trauma_kit",
		weight = 0.8,
		value = 200,
		stack = 1,
		rank = 3,
		use = { health = 10, duration = 7, cures = { "heavy_wound" } },
	},
	{
		id = "med_surgical_kit",
		kind = "med",
		nameKey = "item.med_surgical_kit.name",
		model = "med_surgical_kit",
		weight = 1.2,
		value = 700,
		stack = 1,
		rank = 5,
		use = { health = 40, duration = 10, cureAll = true },
	},
}

return list
