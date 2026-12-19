--!strict
-- Đèn (D-014, D-020, D-083): đèn pin cầm tay và mũ có đèn. Độ bền tối đa là `durability`, bật đèn thì hao
-- `light.drain` mỗi giây. Mọi con số là thông số TẠM (GĐ1.0), chỉnh khi chơi thử.

local Types = require("../../Contracts/Types")

local list: { Types.ItemDef } = {
	{
		id = "gear_flashlight",
		kind = "light",
		nameKey = "item.gear_flashlight.name",
		weight = 0.3,
		value = 50,
		stack = 1,
		rank = 1,
		durability = 300,
		light = { range = 40, brightness = 2, angle = 45, drain = 1 },
	},
	{
		id = "gear_headlamp",
		kind = "headgear",
		nameKey = "item.gear_headlamp.name",
		weight = 0.5,
		value = 120,
		stack = 1,
		rank = 2,
		durability = 400,
		light = { range = 30, brightness = 1.6, angle = 60, drain = 1 },
	},
}

return list
