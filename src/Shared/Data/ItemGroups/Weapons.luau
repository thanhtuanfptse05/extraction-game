--!strict
-- Súng (sáu mã mẫu D-022 và 20 khẩu thật) và vũ khí cận chiến. Chỉ số bắn nằm ở Data/Weapons.
-- 20 khẩu thật chưa nằm trong đồ rơi, cửa hàng hay lính; chưa có giá riêng nên tạm lấy giá của mã mẫu cùng nhóm.
-- Mọi con số là thông số TẠM (GĐ1.0), chỉnh khi chơi thử; tên là khóa chuỗi trong Localization/Strings.

local GunDefs = require("../GunDefs")
local Types = require("../../Contracts/Types")

local list: { Types.ItemDef } = {
	{
		id = "wpn_pistol_sample",
		kind = "gun",
		nameKey = "item.wpn_pistol_sample.name",
		model = "wpn_pistol_sample",
		weight = 0.9,
		value = 150,
		stack = 1,
		weapon = "wpn_pistol_sample",
	},
	{
		id = "wpn_smg_sample",
		kind = "gun",
		nameKey = "item.wpn_smg_sample.name",
		model = "wpn_smg_sample",
		weight = 2.9,
		value = 250,
		stack = 1,
		weapon = "wpn_smg_sample",
	},
	{
		id = "wpn_shotgun_sample",
		kind = "gun",
		nameKey = "item.wpn_shotgun_sample.name",
		model = "wpn_shotgun_sample",
		weight = 3.4,
		value = 280,
		stack = 1,
		weapon = "wpn_shotgun_sample",
	},
	{
		id = "wpn_rifle_sample",
		kind = "gun",
		nameKey = "item.wpn_rifle_sample.name",
		model = "wpn_rifle_sample",
		weight = 3.3,
		value = 300,
		stack = 1,
		weapon = "wpn_rifle_sample",
	},
	{
		id = "wpn_sniper_sample",
		kind = "gun",
		nameKey = "item.wpn_sniper_sample.name",
		model = "wpn_sniper_sample",
		weight = 6.2,
		value = 600,
		stack = 1,
		weapon = "wpn_sniper_sample",
	},
	{
		id = "wpn_mg_sample",
		kind = "gun",
		nameKey = "item.wpn_mg_sample.name",
		model = "wpn_mg_sample",
		weight = 7.5,
		value = 700,
		stack = 1,
		weapon = "wpn_mg_sample",
	},
	{
		id = "wpn_knife",
		kind = "melee",
		nameKey = "item.wpn_knife.name",
		model = "wpn_knife",
		weight = 0.3,
		value = 30,
		stack = 1,
		rank = 1,
		weapon = "wpn_knife",
	},
}

local samples: { [string]: Types.ItemDef } = {}
for _, def in list do
	samples[def.id] = def
end
for _, gun in GunDefs do
	local sample = samples[`wpn_{gun.group}_sample`]
	table.insert(list, {
		id = gun.id,
		kind = "gun",
		nameKey = `item.{gun.id}.name`,
		model = sample.model, -- khối tạm lúc model thật (Config/Guns.byItem) chưa nạp xong
		weight = gun.weight,
		value = sample.value,
		stack = 1,
		weapon = gun.id,
	})
end

return list
