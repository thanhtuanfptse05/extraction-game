--!strict
-- Vũ khí mẫu chặng A (kế hoạch A4). Thông số tạm, chỉnh khi chơi thử.

local Types = require("../Contracts/Types")

local rifle: Types.GunDef = {
	id = "wpn_rifle_sample",
	kind = "gun",
	damage = 25,
	rpm = 600,
	magazine = 30,
	reloadTime = 2.2,
	bulletSpeed = 600,
	range = 400,
	ammo = "ammo_rifle_sample",
	spread = { stand = 0.5, walk = 1.5, sprint = 4 },
	aimSpreadMul = 0.5,
	bloomPerShot = 0.3,
	bloomMax = 3,
	bloomRecover = 6,
	recoilPitch = 0.6,
	recoilYaw = 0.3,
}

local knife: Types.MeleeDef = {
	id = "wpn_knife",
	kind = "melee",
	damage = 35,
	range = 5,
	cooldown = 0.6,
	arc = 90,
}

local guns: { [string]: Types.GunDef } = { [rifle.id] = table.freeze(rifle) }
local melee: { [string]: Types.MeleeDef } = { [knife.id] = table.freeze(knife) }

return table.freeze({
	guns = table.freeze(guns),
	melee = table.freeze(melee),
})
