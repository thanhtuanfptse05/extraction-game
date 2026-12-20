--!strict
-- Kẻ địch mẫu chặng A (kế hoạch A5). Thông số tạm, chỉnh khi chơi thử.
-- GĐ1.2 (D-019, D-051 G3): lính mặc giáp và dùng đạn có cấp. Lính trại nhỏ và lính trại lớn khác nhau ở giáp
-- và đạn (phiếu docs/demos/GD1.2-giap-dan.md mục 6, số TẠM).

local Types = require("../Contracts/Types")

local soldier: Types.EnemyDef = {
	id = "enemy_soldier_basic",
	kind = "soldier",
	nameKey = "enemy.enemy_soldier_basic.name",
	health = 100,
	walkSpeed = 8,
	runSpeed = 14,
	weapon = "wpn_rifle_sample",
	spreadExtra = 5,
	fireInterval = 0.7,
	attackRange = 45,
	visionRange = 50,
	visionAngle = 90,
	darknessAffects = true,
	loot = "loot_soldier_corpse",
	bodyColor = { 92, 104, 120 },
	scale = 1,
	-- TẠM (GĐ1): lính trại nhỏ giáp thân 1, giáp đầu 1, đạn cấp 2.
	armor = "gear_armor_t1",
	helmet = "gear_helmet_t1",
	ammo = "ammo_rifle_t2",
}

local heavySoldier: Types.EnemyDef = {
	id = "enemy_soldier_heavy",
	kind = "soldier",
	nameKey = "enemy.enemy_soldier_heavy.name",
	health = 100,
	walkSpeed = 8,
	runSpeed = 14,
	weapon = "wpn_rifle_sample",
	spreadExtra = 5,
	fireInterval = 0.7,
	attackRange = 45,
	visionRange = 50,
	visionAngle = 90,
	darknessAffects = true,
	loot = "loot_soldier_corpse",
	bodyColor = { 70, 80, 96 },
	scale = 1,
	-- TẠM (GĐ1): lính trại lớn giáp thân 4, giáp đầu 3, đạn cấp 4.
	armor = "gear_armor_t4",
	helmet = "gear_helmet_t3",
	ammo = "ammo_rifle_t4",
}

local monster: Types.EnemyDef = {
	id = "enemy_monster_basic",
	kind = "monster",
	nameKey = "enemy.enemy_monster_basic.name",
	health = 80,
	walkSpeed = 8,
	runSpeed = 16, -- nhanh hơn người chơi đi bộ (12)
	damage = 12,
	attackRange = 4,
	attackCooldown = 1,
	visionRange = 50,
	visionAngle = 90,
	darknessAffects = false,
	loot = "loot_monster_corpse",
	bodyColor = { 70, 58, 52 },
	scale = 0.85,
	-- TẠM (GĐ1): đòn cắn cấp xuyên 1, chưa có lớp da (D-019 cho phép từng loại quái có da hay vỏ có cấp).
	penTier = 1,
	-- TẠM (GĐ1.4): tỉ lệ gây trạng thái của đòn cắn theo phiếu GĐ1.4 (luồng trạng thái xấu).
	statusTraits = {
		{ status = "bleeding", chance = 0.25 },
		{ status = "fracture", chance = 0.1 },
		{ status = "trauma", chance = 0.25 },
	},
}

local byId: { [string]: Types.EnemyDef } = {
	[soldier.id] = soldier,
	[heavySoldier.id] = heavySoldier,
	[monster.id] = monster,
}

return {
	byId = byId,
	soldier = soldier.id, -- lính trại nhỏ
	heavySoldier = heavySoldier.id, -- lính trại lớn
	monster = monster.id,
}
