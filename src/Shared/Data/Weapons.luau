--!strict
-- Chỉ số vũ khí (GĐ1.0): sáu nhóm súng, mỗi nhóm một khẩu mẫu (D-022), và dao. Mỗi khẩu là một khung:
-- đổi số ở đây, đổi model ở danh mục model, không sửa code.
-- Mọi con số là thông số TẠM, chỉnh khi chơi thử (Tuán chốt 19/12: số thiết kế chưa có giá trị đặt tạm trong
-- Config hay Data). Khẩu súng trường giữ nguyên số chặng A. Luồng giáp, đạn và súng giữ file này.
-- Tỉ lệ gây trạng thái xấu (statusTraits) theo bảng phiếu GĐ1.4 (luồng trạng thái xấu, 19/12), cũng TẠM.

local Types = require("../Contracts/Types")

local pistol: Types.GunDef = {
	id = "wpn_pistol_sample",
	kind = "gun",
	group = "pistol",
	damage = 20,
	rpm = 400,
	magazine = 15,
	reloadTime = 1.5,
	bulletSpeed = 450,
	range = 250,
	ammoType = "pistol",
	spread = { stand = 0.8, walk = 1.8, sprint = 4 },
	aimSpreadMul = 0.6,
	bloomPerShot = 0.4,
	bloomMax = 3,
	bloomRecover = 8,
	recoilPitch = 0.8,
	recoilYaw = 0.3,
	falloff = { start = 25, stop = 70, minMul = 0.5 },
	noise = 60,
	drawTime = 0.3,
	fireModes = { "semi" },
	statusTraits = { { status = "bleeding", chance = 0.1 }, { status = "trauma", chance = 0.2 } },
}

local smg: Types.GunDef = {
	id = "wpn_smg_sample",
	kind = "gun",
	group = "smg",
	damage = 16,
	rpm = 800,
	magazine = 30,
	reloadTime = 2,
	bulletSpeed = 500,
	range = 250,
	ammoType = "smg",
	spread = { stand = 0.9, walk = 1.6, sprint = 3.5 },
	aimSpreadMul = 0.6,
	bloomPerShot = 0.25,
	bloomMax = 3.5,
	bloomRecover = 7,
	recoilPitch = 0.45,
	recoilYaw = 0.35,
	falloff = { start = 20, stop = 60, minMul = 0.45 },
	noise = 70,
	drawTime = 0.45,
	fireModes = { "auto", "semi" },
	statusTraits = { { status = "bleeding", chance = 0.1 }, { status = "trauma", chance = 0.2 } },
}

local shotgun: Types.GunDef = {
	id = "wpn_shotgun_sample",
	kind = "gun",
	group = "shotgun",
	damage = 12, -- mỗi viên
	rpm = 70,
	magazine = 6,
	reloadTime = 3.5,
	bulletSpeed = 400,
	range = 120,
	ammoType = "shotgun",
	spread = { stand = 1, walk = 1.8, sprint = 3 },
	aimSpreadMul = 0.8,
	bloomPerShot = 1,
	bloomMax = 3,
	bloomRecover = 4,
	recoilPitch = 2,
	recoilYaw = 0.6,
	falloff = { start = 8, stop = 30, minMul = 0.2 },
	noise = 110,
	drawTime = 0.6,
	fireModes = { "semi" },
	pellets = 8,
	pelletSpread = 4,
	statusTraits = {
		{ status = "bleeding", chance = 0.25 },
		{ status = "fracture", chance = 0.1 },
		{ status = "trauma", chance = 0.3 },
	},
}

local rifle: Types.GunDef = {
	id = "wpn_rifle_sample",
	kind = "gun",
	group = "rifle",
	damage = 25,
	rpm = 600,
	magazine = 30,
	reloadTime = 2.2,
	bulletSpeed = 600,
	range = 400,
	ammoType = "rifle", -- đạn súng trường (D-020)
	spread = { stand = 0.5, walk = 1.5, sprint = 4 },
	aimSpreadMul = 0.5,
	bloomPerShot = 0.3,
	bloomMax = 3,
	bloomRecover = 6,
	recoilPitch = 0.6,
	recoilYaw = 0.3,
	falloff = { start = 50, stop = 150, minMul = 0.6 },
	noise = 120,
	drawTime = 0.6,
	fireModes = { "auto", "burst", "semi" },
	burstCount = 3,
	statusTraits = { { status = "bleeding", chance = 0.15 }, { status = "trauma", chance = 0.25 } },
}

local sniper: Types.GunDef = {
	id = "wpn_sniper_sample",
	kind = "gun",
	group = "sniper",
	damage = 75,
	rpm = 45,
	magazine = 5,
	reloadTime = 3,
	bulletSpeed = 900,
	range = 600,
	ammoType = "sniper",
	spread = { stand = 1.5, walk = 3, sprint = 6 },
	aimSpreadMul = 0.1,
	bloomPerShot = 1.5,
	bloomMax = 3,
	bloomRecover = 3,
	recoilPitch = 3,
	recoilYaw = 0.5,
	falloff = { start = 150, stop = 400, minMul = 0.8 },
	noise = 180,
	drawTime = 0.9,
	fireModes = { "semi" },
	pierce = 1,
	statusTraits = { { status = "fracture", chance = 0.2 }, { status = "trauma", chance = 0.3 } },
}

local mg: Types.GunDef = {
	id = "wpn_mg_sample",
	kind = "gun",
	group = "mg",
	damage = 24,
	rpm = 700,
	magazine = 100,
	reloadTime = 5,
	bulletSpeed = 650,
	range = 450,
	ammoType = "mg",
	spread = { stand = 0.9, walk = 2.2, sprint = 5 },
	aimSpreadMul = 0.55,
	bloomPerShot = 0.3,
	bloomMax = 4,
	bloomRecover = 5,
	recoilPitch = 0.7,
	recoilYaw = 0.45,
	falloff = { start = 50, stop = 160, minMul = 0.6 },
	noise = 150,
	drawTime = 1.1,
	fireModes = { "auto" },
	statusTraits = { { status = "bleeding", chance = 0.15 }, { status = "trauma", chance = 0.25 } },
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

local guns: { [string]: Types.GunDef } = {}
for _, gun in { pistol, smg, shotgun, rifle, sniper, mg } do
	guns[gun.id] = gun
end
local melee: { [string]: Types.MeleeDef } = { [knife.id] = knife }

return {
	guns = guns,
	melee = melee,
}
