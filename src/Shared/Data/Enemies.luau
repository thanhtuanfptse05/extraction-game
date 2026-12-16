--!strict
-- Kẻ địch mẫu chặng A (kế hoạch A5). Thông số tạm, chỉnh khi chơi thử.

local Types = require("../Contracts/Types")

local soldier: Types.EnemyDef = {
	id = "enemy_soldier_basic",
	kind = "soldier",
	nameKey = "enemy.enemy_soldier_basic.name",
	health = 100,
	walkSpeed = 8,
	runSpeed = 14,
	weapon = "wpn_rifle_sample",
	spreadExtra = 3,
	fireInterval = 0.3,
	attackRange = 45,
	visionRange = 50,
	visionAngle = 90,
	darknessAffects = true,
	loot = "loot_soldier_corpse",
	bodyColor = { 92, 104, 120 },
	scale = 1,
}

local monster: Types.EnemyDef = {
	id = "enemy_monster_basic",
	kind = "monster",
	nameKey = "enemy.enemy_monster_basic.name",
	health = 80,
	walkSpeed = 8,
	runSpeed = 16, -- nhanh hơn người chơi đi bộ (12)
	damage = 20,
	attackRange = 4,
	attackCooldown = 1,
	visionRange = 50,
	visionAngle = 90,
	darknessAffects = false,
	loot = "loot_monster_corpse",
	bodyColor = { 70, 58, 52 },
	scale = 0.85,
}

local byId: { [string]: Types.EnemyDef } = {
	[soldier.id] = table.freeze(soldier),
	[monster.id] = table.freeze(monster),
}

return table.freeze({
	byId = table.freeze(byId),
	soldier = soldier.id,
	monster = monster.id,
})
