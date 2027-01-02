--!strict
-- 3 kiểu Lính (GĐ5.1, CX-024), 5 con Quái (GĐ5.6) và khung móc chờ Trùm (thiết kế Trùm chi tiết sau).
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

-- Năm con quái của Hồ Marlow (GĐ5.6, docs/design/GD5/quai.md): thú thật bị biến đổi, mọc vỏ sừng và gai xương.
-- Mỗi con có một cấp; vỏ thân và cấp xuyên của đòn đều đúng bằng cấp đó (D-192). Vỏ không vỡ, bắn đầu luôn xuyên.
-- Cách đánh (vòng vây, cú húc, tiếng hú, cú vồ, gầm dọa) ở Config/Monsters và Server/Services/MonsterBrain.
-- Ở đây `damage`, `attackRange`, `attackCooldown`, `statusTraits` là của đòn chính.

-- 4. Sói: đi bầy, vây quanh, thay phiên chạy ngang cắn một cái.
local wolf: Types.EnemyDef = {
	id = "enemy_monster_wolf",
	kind = "monster",
	role = "wolf",
	level = 1,
	nameKey = "enemy.enemy_monster_wolf.name",
	health = 80, -- TẠM
	walkSpeed = 8, -- TẠM
	runSpeed = 18, -- TẠM
	damage = 12, -- TẠM
	attackRange = 4, -- TẠM
	visionRange = 50, -- TẠM
	visionAngle = 90, -- TẠM
	darknessAffects = false,
	loot = "loot_monster_wolf", -- TẠM
	bodyColor = { 104, 88, 78 },
	penTier = 1,
	shellTier = 1,
	rewardTier = "normal", -- TẠM
	rewardXp = 40, -- TẠM
	statusTraits = {
		{ status = "bleeding", chance = 0.3 }, -- TẠM
	},
}

-- 5. Lợn rừng: húc thẳng, đâm vào vật cứng thì choáng; bị áp sát thì hất nanh đẩy người ra.
local boarMonster: Types.EnemyDef = {
	id = "enemy_monster_boar",
	kind = "monster",
	role = "boar",
	level = 2,
	nameKey = "enemy.enemy_monster_boar.name",
	health = 160, -- TẠM
	walkSpeed = 7, -- TẠM
	runSpeed = 13, -- TẠM
	damage = 30, -- TẠM: cú húc
	attackRange = 5, -- TẠM
	visionRange = 46, -- TẠM
	visionAngle = 90, -- TẠM
	darknessAffects = false,
	loot = "loot_monster_boar", -- TẠM
	bodyColor = { 74, 62, 54 },
	penTier = 2,
	shellTier = 2,
	chargeRange = { min = 12, max = 40 }, -- TẠM
	chargeCooldown = 5, -- TẠM
	rewardTier = "normal", -- TẠM
	rewardXp = 60, -- TẠM
	statusTraits = {
		{ status = "fracture", chance = 0.25 }, -- TẠM: chỉ cú húc
	},
}

-- 6. Sói đầu đàn: hú gọi bầy và cho bầy đánh dồn; bắn vào đầu lúc đang hú thì ngắt.
local alphaMonster: Types.EnemyDef = {
	id = "enemy_monster_alpha",
	kind = "monster",
	role = "alpha",
	level = 3,
	nameKey = "enemy.enemy_monster_alpha.name",
	health = 180, -- TẠM
	walkSpeed = 8.5, -- TẠM
	runSpeed = 17, -- TẠM
	damage = 20, -- TẠM
	attackRange = 4.5, -- TẠM
	visionRange = 55, -- TẠM
	visionAngle = 100, -- TẠM
	darknessAffects = false,
	loot = "loot_monster_alpha", -- TẠM
	bodyColor = { 62, 54, 52 },
	penTier = 3,
	shellTier = 3,
	callPackRange = 150, -- TẠM
	rewardTier = "elite", -- TẠM
	rewardXp = 90, -- TẠM
	statusTraits = {
		{ status = "bleeding", chance = 0.35 }, -- TẠM
	},
}

-- 7. Linh miêu: một mình, nấp trong bụi, vồ từ xa rồi ở lại cào.
local lynxMonster: Types.EnemyDef = {
	id = "enemy_monster_lynx",
	kind = "monster",
	role = "lynx",
	level = 1,
	nameKey = "enemy.enemy_monster_lynx.name",
	health = 70, -- TẠM
	walkSpeed = 8, -- TẠM
	runSpeed = 20, -- TẠM
	damage = 30, -- TẠM: cú vồ
	attackRange = 4.5, -- TẠM
	visionRange = 45, -- TẠM
	visionAngle = 360, -- TẠM: nấp rình nên để ý mọi phía
	darknessAffects = false,
	loot = "loot_monster_lynx", -- TẠM
	bodyColor = { 158, 126, 88 },
	penTier = 1,
	shellTier = 1,
	rewardTier = "normal", -- TẠM
	rewardXp = 60, -- TẠM
	statusTraits = {
		{ status = "bleeding", chance = 0.5 }, -- TẠM: chỉ cú vồ
	},
}

-- 8. Gấu: gầm dọa trước, lùi ra thì tha; tát rộng trước mặt, dậm đất làm choáng quanh nó.
local bearMonster: Types.EnemyDef = {
	id = "enemy_monster_bear",
	kind = "monster",
	role = "bear",
	level = 4,
	nameKey = "enemy.enemy_monster_bear.name",
	health = 600, -- TẠM
	walkSpeed = 7, -- TẠM
	runSpeed = 16, -- TẠM
	damage = 40, -- TẠM: cú tát
	attackRange = 8, -- TẠM
	attackCooldown = 1.6, -- TẠM
	visionRange = 50, -- TẠM
	visionAngle = 120, -- TẠM
	darknessAffects = false,
	loot = "loot_monster_bear", -- TẠM
	bodyColor = { 70, 50, 38 },
	penTier = 4,
	shellTier = 4,
	rewardTier = "elite", -- TẠM
	rewardXp = 150, -- TẠM
	statusTraits = {
		{ status = "fracture", chance = 0.3 }, -- TẠM: chỉ cú tát
	},
}

local byId: { [string]: Types.EnemyDef } = {
	[scoutSoldier.id] = scoutSoldier,
	[soldier.id] = soldier,
	[heavySoldier.id] = heavySoldier,
	[wolf.id] = wolf,
	[boarMonster.id] = boarMonster,
	[alphaMonster.id] = alphaMonster,
	[lynxMonster.id] = lynxMonster,
	[bearMonster.id] = bearMonster,
}

return {
	byId = byId,
	scoutSoldier = scoutSoldier.id,
	soldier = soldier.id, -- lính trại nhỏ
	heavySoldier = heavySoldier.id, -- lính trại lớn
	wolf = wolf.id,
	boar = boarMonster.id,
	alpha = alphaMonster.id,
	lynx = lynxMonster.id,
	bear = bearMonster.id,
}
