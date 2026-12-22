--!strict
-- Bộ đồ mẫu mỗi lần vào trận (D-010, kế hoạch A6): súng mẫu, balo mẫu, dao, 90 viên đạn,
-- 2 băng cá nhân, 2 nước tăng lực, 2 món loot. A8: thêm 2 đồ hộp, 2 chai nước (đủ đồ ăn và nước, D-010).
-- GĐ1.1 (20/12, TẠM để chơi thử): đeo sẵn túi đeo ngực nhẹ (thêm 1 ngăn dùng nhanh, D-084).

local Types = require("../Contracts/Types")

local kit: Types.Kit = {
	equipment = {
		backpack = "gear_backpack_sample",
		gun1 = "wpn_rifle_sample",
		melee = "wpn_knife",
		rig = "gear_rig_light",
	},
	items = {
		{ item = "ammo_rifle_sample", count = 90 },
		{ item = "med_bandage", count = 2 },
		{ item = "item_energy_drink", count = 2 },
		{ item = "item_canned_food", count = 2 },
		{ item = "item_water_bottle", count = 2 },
		{ item = "item_old_watch", count = 1 },
		{ item = "item_parts", count = 1 },
	},
}

return kit
