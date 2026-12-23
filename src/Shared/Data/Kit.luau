--!strict
-- Bộ đồ mẫu mỗi lần vào trận (D-010, kế hoạch A6): súng mẫu, balo mẫu, dao, 90 viên đạn,
-- 2 băng cá nhân, 2 nước tăng lực, 2 món loot. A8: thêm 2 đồ hộp, 2 chai nước (đủ đồ ăn và nước, D-010).
-- GĐ1.1 (20/12, TẠM để chơi thử): đeo sẵn túi đeo ngực nhẹ (thêm 1 ngăn dùng nhanh, D-084).
-- GĐ2 (23/12): đây cũng là gói khởi đầu; theo bản vẽ GĐ2.6 bảng 4a, 4b gói có 7 món (súng, dao, balo, đạn, băng,
-- đồ hộp, nước), nên bỏ túi đeo ngực, nước tăng lực, đồng hồ cũ, linh kiện. Đồ thật của gói làm ở vòng thiết kế map.

local Types = require("../Contracts/Types")

local kit: Types.Kit = {
	equipment = {
		backpack = "gear_backpack_sample",
		gun1 = "wpn_rifle_sample",
		melee = "wpn_knife",
	},
	items = {
		{ item = "ammo_rifle_sample", count = 90 },
		{ item = "med_bandage", count = 2 },
		{ item = "item_canned_food", count = 2 },
		{ item = "item_water_bottle", count = 2 },
	},
}

return kit
