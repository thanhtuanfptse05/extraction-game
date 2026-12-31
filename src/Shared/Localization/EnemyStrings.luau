--!strict
-- Chuỗi đa ngôn ngữ en/vi cho các kiểu kẻ địch GĐ5.1 (CX-024) và khung hiển thị tối giản trên đầu.

export type Entry = {
	en: string,
	vi: string,
	context: string?,
}

local EnemyStrings: { [string]: Entry } = {
	["enemy.enemy_monster_alpha.name"] = {
		en = "Alpha Stalker",
		vi = "Thú săn đầu đàn",
		context = "GĐ5.1 beast archetype (pack leader with permanent T3 body shell)",
	},
	["enemy.enemy_monster_boar.name"] = {
		en = "Armored Boar",
		vi = "Heo rừng bọc giáp",
		context = "GĐ5.1 beast archetype (charging beast with permanent T2 body shell)",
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
