--!strict
-- Lúc chơi thì đọc qua Shared/Core/LiveGuns, vì menu chỉnh súng của bản Dev có thể đang đổi số.
-- Mọi con số là thông số TẠM, chỉnh khi chơi thử.

local GunDefs = require("./GunDefs")
local Types = require("../Contracts/Types")

local knife: Types.MeleeDef = {
	id = "wpn_knife",
	kind = "melee",
	damage = 35,
	range = 5,
	cooldown = 0.6,
	arc = 90,
	penTier = 1,
	statusTraits = { { status = "bleeding", chance = 0.4 } },
}

local hatchet: Types.MeleeDef = {
	id = "wpn_hatchet",
	kind = "melee",
	damage = 42,
	range = 5.5,
	cooldown = 0.75,
	arc = 95,
	penTier = 1,
	statusTraits = { { status = "bleeding", chance = 0.25 } },
}

local shovel: Types.MeleeDef = {
	id = "wpn_shovel",
	kind = "melee",
	damage = 38,
	range = 6.5,
	cooldown = 0.68,
	arc = 100,
	penTier = 1,
	statusTraits = { { status = "trauma", chance = 0.3 } },
}

local guns: { [string]: Types.GunDef } = {}
local order: { string } = {}
for _, gun in GunDefs do
	guns[gun.id] = gun
	table.insert(order, gun.id)
end
local melee: { [string]: Types.MeleeDef } = {
	[knife.id] = knife,
	[hatchet.id] = hatchet,
	[shovel.id] = shovel,
}

return {
	guns = guns,
	order = order, -- 20 khẩu thật, theo nhóm
	melee = melee,
}
