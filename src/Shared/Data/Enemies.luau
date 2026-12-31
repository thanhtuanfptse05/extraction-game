--!strict
-- 6 kiểu kẻ địch GĐ5.1 (CX-024: 3 Lính + 3 Quái) và khung móc chờ Trùm (thiết kế Trùm chi tiết sau).
-- LƯU Ý QUAN TRỌNG (CX-024): Chỉ chốt cơ chế & vai chiến thuật; TOÀN BỘ chỉ số (máu, tốc độ, sát thương,
-- tầm nhìn, hồi chiêu, cấp giáp/vỏ, tỷ lệ gây trạng thái) đều là TẠM để cân bằng lại sau khi nối toàn bộ item thật.

local Types = require("../Contracts/Types")

-- 1. Lính Trinh sát (TẠM): cơ động nhanh, SMG, ưu tiên vai bọc sườn 45°–75°.
local scoutSoldier: Types.EnemyDef = {
	id = "enemy_soldier_scout",
	kind = "soldier",
	role = "scout",
	nameKey = "enemy.enemy_soldier_scout.name",
	health = 90, -- TẠM
	walkSpeed = 9, -- TẠM
	runSpeed = 16, -- TẠM
	weapon = "wpn_mp5", -- TẠM
	spreadExtra = 6, -- TẠM
	fireInterval = 0.45, -- TẠM
	attackRange = 36, -- TẠM
	visionRange = 52, -- TẠM
	visionAngle = 95, -- TẠM
	darknessAffects = true, -- giữ trường cũ cho EnemySense.spec; EnemyService bỏ ban đêm theo D-117
	loot = "loot_soldier_corpse", -- TẠM
	bodyColor = { 104, 118, 130 },
	scale = 0.96,
	armor = "gear_armor_t1", -- TẠM
	helmet = "gear_helmet_t1", -- TẠM
	ammo = "ammo_smg_t1", -- TẠM
	rewardTier = "normal", -- TẠM
}

-- 2. Lính Súng trường (TẠM): nòng cốt, tìm vật nấp & gọi đồng đội.
local soldier: Types.EnemyDef = {
	id = "enemy_soldier_basic",
	kind = "soldier",
	role = "rifleman",
	nameKey = "enemy.enemy_soldier_basic.name",
	health = 100, -- TẠM
	walkSpeed = 8, -- TẠM
	runSpeed = 14, -- TẠM
	weapon = "wpn_m4a1", -- TẠM
	spreadExtra = 5, -- TẠM
	fireInterval = 0.7, -- TẠM
	attackRange = 45, -- TẠM
	visionRange = 50, -- TẠM
	visionAngle = 90, -- TẠM
	darknessAffects = true, -- giữ trường cũ cho EnemySense.spec; EnemyService bỏ ban đêm theo D-117
	loot = "loot_soldier_corpse", -- TẠM
	bodyColor = { 92, 104, 120 },
	scale = 1,
	armor = "gear_armor_t1", -- TẠM
	helmet = "gear_helmet_t1", -- TẠM
	ammo = "ammo_rifle_t2", -- TẠM
	rewardTier = "normal", -- TẠM
}

-- 3. Lính Hạng nặng tinh anh (TẠM): giáp cao, giữ vị trí áp chế hỏa lực.
local heavySoldier: Types.EnemyDef = {
	id = "enemy_soldier_heavy",
	kind = "soldier",
	role = "heavy",
	nameKey = "enemy.enemy_soldier_heavy.name",
	health = 130, -- TẠM
	walkSpeed = 7.5, -- TẠM
	runSpeed = 12.5, -- TẠM
	weapon = "wpn_m4a1", -- TẠM
	spreadExtra = 4.5, -- TẠM
	fireInterval = 0.6, -- TẠM
	attackRange = 50, -- TẠM
	visionRange = 54, -- TẠM
	visionAngle = 90, -- TẠM
	darknessAffects = true, -- giữ trường cũ cho EnemySense.spec; EnemyService bỏ ban đêm theo D-117
	loot = "loot_soldier_elite_corpse", -- TẠM
	bodyColor = { 70, 80, 96 },
	scale = 1.06,
	armor = "gear_armor_t4", -- TẠM
	helmet = "gear_helmet_t3", -- TẠM
	ammo = "ammo_rifle_t4", -- TẠM
	rewardTier = "elite", -- TẠM
}

-- 4. Chó hoang (TẠM): nhanh, không vỏ, cắn gây chảy máu.
local monster: Types.EnemyDef = {
	id = "enemy_monster_basic",
	kind = "monster",
	role = "hound",
	nameKey = "enemy.enemy_monster_basic.name",
	health = 80, -- TẠM
	walkSpeed = 8, -- TẠM
	runSpeed = 16, -- TẠM
	damage = 12, -- TẠM
	attackRange = 4, -- TẠM
	attackCooldown = 1, -- TẠM
	visionRange = 50, -- TẠM
	visionAngle = 90, -- TẠM
	darknessAffects = false,
	loot = "loot_monster_corpse", -- TẠM
	bodyColor = { 70, 58, 52 },
	scale = 0.85,
	penTier = 1, -- TẠM
	shellTier = 0, -- không vỏ
	rewardTier = "normal", -- TẠM
	statusTraits = {
		{ status = "bleeding", chance = 0.3 }, -- TẠM
		{ status = "fracture", chance = 0.1 }, -- TẠM
		{ status = "trauma", chance = 0.2 }, -- TẠM
	},
}

-- 5. Heo rừng bọc giáp (TẠM): vỏ thân T2 vĩnh viễn không vỡ (đầu xuyên 100%), lao húc thẳng cự ly 12–18 stud.
local boarMonster: Types.EnemyDef = {
	id = "enemy_monster_boar",
	kind = "monster",
	role = "boar",
	nameKey = "enemy.enemy_monster_boar.name",
	health = 130, -- TẠM
	walkSpeed = 7, -- TẠM
	runSpeed = 13, -- TẠM
	damage = 18, -- TẠM
	attackRange = 4.5, -- TẠM
	attackCooldown = 1.2, -- TẠM
	visionRange = 46, -- TẠM
	visionAngle = 90, -- TẠM
	darknessAffects = false,
	loot = "loot_monster_corpse", -- TẠM
	bodyColor = { 96, 82, 68 },
	scale = 1.05,
	penTier = 2, -- TẠM
	shellTier = 2, -- TẠM: vỏ thân vĩnh viễn cấp 2 (đầu xuyên 100%, CX-024)
	chargeRange = { min = 12, max = 18 }, -- TẠM
	chargeSpeedMul = 1.6, -- TẠM
	chargeCooldown = 6, -- TẠM
	rewardTier = "normal", -- TẠM
	statusTraits = {
		{ status = "fracture", chance = 0.25 }, -- TẠM
		{ status = "trauma", chance = 0.25 }, -- TẠM
	},
}

-- 6. Thú săn đầu đàn (TẠM): vỏ thân T3 vĩnh viễn không vỡ (đầu xuyên 100%), gọi bầy quái trong 30 stud.
local alphaMonster: Types.EnemyDef = {
	id = "enemy_monster_alpha",
	kind = "monster",
	role = "alpha",
	nameKey = "enemy.enemy_monster_alpha.name",
	health = 180, -- TẠM
	walkSpeed = 8.5, -- TẠM
	runSpeed = 15.5, -- TẠM
	damage = 22, -- TẠM
	attackRange = 5, -- TẠM
	attackCooldown = 1.0, -- TẠM
	visionRange = 55, -- TẠM
	visionAngle = 100, -- TẠM
	darknessAffects = false,
	loot = "loot_monster_alpha_corpse", -- TẠM
	bodyColor = { 56, 46, 48 },
	scale = 1.15,
	penTier = 3, -- TẠM
	shellTier = 3, -- TẠM: vỏ thân vĩnh viễn cấp 3 (đầu xuyên 100%, CX-024)
	callPackRange = 30, -- TẠM: gọi bầy quái trong 30 stud
	rewardTier = "elite", -- TẠM
	statusTraits = {
		{ status = "bleeding", chance = 0.35 }, -- TẠM
		{ status = "trauma", chance = 0.3 }, -- TẠM
	},
}

local byId: { [string]: Types.EnemyDef } = {
	[scoutSoldier.id] = scoutSoldier,
	[soldier.id] = soldier,
	[heavySoldier.id] = heavySoldier,
	[monster.id] = monster,
	[boarMonster.id] = boarMonster,
	[alphaMonster.id] = alphaMonster,
}

return {
	byId = byId,
	scoutSoldier = scoutSoldier.id,
	soldier = soldier.id, -- lính trại nhỏ
	heavySoldier = heavySoldier.id, -- lính trại lớn
	monster = monster.id, -- chó hoang
	boar = boarMonster.id, -- heo rừng bọc giáp
	alpha = alphaMonster.id, -- thú săn đầu đàn
}
