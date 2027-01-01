--!strict
-- Trang bị thử trận GĐ4. Quà nhiệm vụ và viện trợ dùng Config/Relief.
local Types = require("../Contracts/Types")

local kit: Types.Kit = {
	equipment = {
		backpack = "gear_backpack_bl5",
		gun1 = "wpn_m4a1",
		melee = "wpn_knife",
	},
	items = {
		{ item = "ammo_rifle_t1", count = 90 },
		{ item = "med_ct4", count = 2 },
		{ item = "item_da9", count = 2 },
		{ item = "item_nu2", count = 2 },
	},
}

return kit
