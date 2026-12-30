--!strict
-- Chỉ số vũ khí: 20 khẩu súng (Data/GunDefs, sinh từ tools/gun-balance), sáu mã súng mẫu cũ, và dao.
-- Mã súng mẫu còn nằm trong hồ sơ đã lưu, đồ rơi, gói khởi đầu và lính. Trong game nó đã mang model của khẩu thật
-- (Config/Guns.byItem), nên lấy luôn số của khẩu đó: `alias` là bảng mã mẫu -> khẩu thật.
-- Lúc chơi thì đọc qua Util/LiveGuns, vì menu chỉnh súng của bản Dev có thể đang đổi số.
-- Mọi con số là thông số TẠM, chỉnh khi chơi thử.

local GunDefs = require("./GunDefs")
local Types = require("../Contracts/Types")

local alias: { [string]: string } = {
	wpn_pistol_sample = "wpn_glock_17",
	wpn_smg_sample = "wpn_mp5",
	wpn_shotgun_sample = "wpn_remington_870",
	wpn_rifle_sample = "wpn_m4a1",
	wpn_sniper_sample = "wpn_awm",
	wpn_mg_sample = "wpn_m249",
}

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
for sample, real in alias do
	local copy = table.clone(guns[real])
	copy.id = sample
	guns[sample] = copy
end
local melee: { [string]: Types.MeleeDef } = {
	[knife.id] = knife,
	[hatchet.id] = hatchet,
	[shovel.id] = shovel,
}

return {
	guns = guns,
	order = order, -- 20 khẩu thật, theo nhóm
	alias = alias,
	melee = melee,
}
