--!strict
-- Chuỗi đa ngôn ngữ en/vi cho các kiểu kẻ địch GĐ5.1 (CX-024) và khung hiển thị tối giản trên đầu.

export type Entry = {
	en: string,
	vi: string,
	context: string?,
}

local EnemyStrings: { [string]: Entry } = {
	["enemy.enemy_monster_alpha.name"] = {
		en = "Alpha Wolf",
		vi = "Sói đầu đàn",
		context = "Monster name: pack leader, howls to call wolves",
	},
	["enemy.enemy_monster_bear.name"] = {
		en = "Bear",
		vi = "Gấu",
		context = "Monster name: rare and strongest, warns before attacking",
	},
	["enemy.enemy_monster_boar.name"] = {
		en = "Wild Boar",
		vi = "Lợn rừng",
		context = "Monster name: charges in a straight line",
	},
	["enemy.enemy_monster_lynx.name"] = {
		en = "Lynx",
		vi = "Linh miêu",
		context = "Monster name: hides in a bush and pounces",
	},
	["enemy.enemy_monster_wolf.name"] = {
		en = "Wolf",
		vi = "Sói",
		context = "Monster name: hunts in a pack",
	},
	["enemy.enemy_soldier_scout.name"] = {
		en = "Scout Soldier",
		vi = "Lính Trinh sát",
		context = "GĐ5.1 agile flanking soldier archetype",
	},
	["enemy.hud.armor_tier"] = {
		en = "T{tier}",
		vi = "G{tier}",
		context = "Compact armor tier tag next to enemy health bar",
	},
	["enemy.hud.shell_tier"] = {
		en = "Shell {tier}",
		vi = "Vỏ {tier}",
		context = "Compact permanent body shell tier tag on armored beasts",
	},
}

return table.freeze(EnemyStrings)
