--!strict
-- Danh mục nhiệm vụ GĐ4.2 (CX-020): chuỗi khởi đầu 4 nhiệm vụ dạy cơ chế + 5 nhiệm vụ mẫu phủ đủ 7 kiểu mục tiêu.
-- Danh sách đầy đủ nhiệm vụ 6 thương nhân sẽ bổ sung sau GĐ5 (khi chốt lính, quái và các khu trên Hồ Marlow).
-- Mọi con số thưởng là TẠM.

export type QuestCategory = "starter" | "trader" | "daily" | "weekly" | "special"
export type RepeatCycle = "none" | "daily" | "weekly"
export type ObjectiveKind = "base_action" | "extract" | "kill" | "loot_raid" | "deliver" | "visit_zone" | "quest_item"

export type ObjectiveDef = {
	id: string,
	kind: ObjectiveKind,
	descKey: string,
	target: number,
	-- Tham số lọc tùy theo `kind`:
	action: string?, -- base_action: "claim_starter" | "stash_item" | "sell_item" | "buy_item" | "craft_item"
	enemyKind: ("soldier" | "monster")?, -- kill: lọc theo nhóm địch; nil = mọi địch
	enemyId: string?, -- kill: lọc theo id địch cụ thể
	itemId: string?, -- loot_raid / deliver / quest_item: mã vật phẩm cụ thể
	itemKind: string?, -- loot_raid: lọc theo nhóm vật phẩm (vd "material")
	afterObjective: string?, -- Rút sau khi thăm dò.
	zoneId: string?, -- visit_zone / quest_item: mã khu nhiệm vụ (mặc định "quest_zone")
	mode: ("deliver_to_zone" | "find_in_raid")?, -- quest_item
	map: string?, -- lọc map cụ thể; nil = mọi map
}

export type RewardItem = {
	id: string,
	count: number,
}

export type StandingReward = {
	npc: string,
	level: number,
}

export type RewardDef = {
	money: number?,
	xp: number?,
	items: { RewardItem }?,
	standing: StandingReward?,
	unlocks: { string }?,
}

export type QuestPrereqs = {
	quests: { string }?,
	standing: { [string]: number }?,
}

export type QuestDef = {
	id: string,
	giver: string, -- "starter" | "weapons" | "gear" | "medic_trader" | "supplies" | "materials" | "misc"
	tab: string, -- tab hiển thị trên Bảng Nhiệm Vụ chung
	category: QuestCategory,
	repeatable: RepeatCycle,
	titleKey: string,
	descKey: string,
	prereqs: QuestPrereqs?,
	resetOnDeath: boolean,
	map: string?,
	questItemGrant: RewardItem?,
	objectives: { ObjectiveDef },
	rewards: RewardDef,
}

local list: { QuestDef } = {
	-- Chuỗi khởi đầu (4 nhiệm vụ, NPC Khởi đầu)
	{
		id = "q_start_01",
		giver = "starter",
		tab = "starter",
		category = "starter",
		repeatable = "none",
		titleKey = "quest.q_start_01.title",
		descKey = "quest.q_start_01.desc",
		resetOnDeath = false,
		objectives = {
			{
				id = "claim_starter",
				kind = "base_action",
				action = "claim_starter",
				descKey = "quest.q_start_01.obj1",
				target = 1,
			},
		},
		rewards = {
			money = 150,
			xp = 50,
		},
	},
	{
		id = "q_start_02",
		giver = "starter",
		tab = "starter",
		category = "starter",
		repeatable = "none",
		titleKey = "quest.q_start_02.title",
		descKey = "quest.q_start_02.desc",
		prereqs = { quests = { "q_start_01" } },
		resetOnDeath = false,
		objectives = {
			{
				id = "extract_once",
				kind = "extract",
				descKey = "quest.q_start_02.obj1",
				target = 1,
			},
		},
		rewards = {
			money = 300,
			xp = 100,
			items = { { id = "med_ct4", count = 1 } },
		},
	},
	{
		id = "q_start_03",
		giver = "starter",
		tab = "starter",
		category = "starter",
		repeatable = "none",
		titleKey = "quest.q_start_03.title",
		descKey = "quest.q_start_03.desc",
		prereqs = { quests = { "q_start_02" } },
		resetOnDeath = false,
		objectives = {
			{
				id = "loot_materials",
				kind = "loot_raid",
				itemKind = "material",
				descKey = "quest.q_start_03.obj1",
				target = 2,
			},
			{
				id = "stash_once",
				kind = "base_action",
				action = "stash_item",
				descKey = "quest.q_start_03.obj2",
				target = 1,
			},
		},
		rewards = {
			money = 400,
			xp = 120,
		},
	},
	{
		id = "q_start_04",
		giver = "starter",
		tab = "starter",
		category = "starter",
		repeatable = "none",
		titleKey = "quest.q_start_04.title",
		descKey = "quest.q_start_04.desc",
		prereqs = { quests = { "q_start_03" } },
		resetOnDeath = false,
		objectives = {
			{
				id = "sell_once",
				kind = "base_action",
				action = "sell_item",
				descKey = "quest.q_start_04.obj1",
				target = 1,
			},
			{
				id = "deliver_scrap",
				kind = "deliver",
				itemId = "item_scrap_metal",
				descKey = "quest.q_start_04.obj2",
				target = 2,
			},
		},
		rewards = {
			money = 500,
			xp = 150,
			unlocks = { "traders_and_repeatables" },
		},
	},

	-- 5 nhiệm vụ mẫu phủ đủ mọi kiểu mục tiêu, quan hệ NPC, đồ nhiệm vụ D-074 và chu kỳ Ngày/Tuần
	{
		id = "q_sample_weapons_rep",
		giver = "weapons",
		tab = "weapons",
		category = "trader",
		repeatable = "none",
		titleKey = "quest.q_sample_weapons_rep.title",
		descKey = "quest.q_sample_weapons_rep.desc",
		prereqs = { quests = { "q_start_04" } },
		resetOnDeath = false,
		objectives = {
			{
				id = "kill_any",
				kind = "kill",
				descKey = "quest.q_sample_weapons_rep.obj1",
				target = 3,
			},
		},
		rewards = {
			money = 600,
			xp = 180,
			items = { { id = "med_ct4", count = 1 } },
			standing = { npc = "weapons", level = 2 },
		},
	},
	{
		id = "q_sample_zone",
		giver = "gear",
		tab = "gear",
		category = "trader",
		repeatable = "none",
		titleKey = "quest.q_sample_zone.title",
		descKey = "quest.q_sample_zone.desc",
		prereqs = { quests = { "q_start_04" } },
		resetOnDeath = true,
		objectives = {
			{
				id = "visit_quest_zone",
				kind = "visit_zone",
				zoneId = "quest_zone",
				descKey = "quest.q_sample_zone.obj1",
				target = 1,
			},
			{
				id = "extract_after_zone",
				afterObjective = "visit_quest_zone",
				kind = "extract",
				descKey = "quest.q_sample_zone.obj2",
				target = 1,
			},
		},
		rewards = {
			money = 450,
			xp = 150,
		},
	},
	{
		id = "q_sample_qitem",
		giver = "materials",
		tab = "materials",
		category = "trader",
		repeatable = "none",
		titleKey = "quest.q_sample_qitem.title",
		descKey = "quest.q_sample_qitem.desc",
		prereqs = { quests = { "q_start_04" } },
		resetOnDeath = false,
		questItemGrant = { id = "item_quest_beacon", count = 1 },
		objectives = {
			{
				id = "deliver_beacon_zone",
				kind = "quest_item",
				mode = "deliver_to_zone",
				itemId = "item_quest_beacon",
				zoneId = "quest_zone",
				descKey = "quest.q_sample_qitem.obj1",
				target = 1,
			},
		},
		rewards = {
			money = 550,
			xp = 160,
			items = { { id = "item_scrap_metal", count = 2 } },
		},
	},
	{
		id = "q_daily_loot",
		giver = "misc",
		tab = "daily",
		category = "daily",
		repeatable = "daily",
		titleKey = "quest.q_daily_loot.title",
		descKey = "quest.q_daily_loot.desc",
		prereqs = { quests = { "q_start_04" } },
		resetOnDeath = false,
		objectives = {
			{
				id = "daily_loot_mat",
				kind = "loot_raid",
				itemKind = "material",
				descKey = "quest.q_daily_loot.obj1",
				target = 3,
			},
		},
		rewards = {
			money = 400,
			xp = 100,
		},
	},
	{
		id = "q_weekly_combat",
		giver = "weapons",
		tab = "daily",
		category = "weekly",
		repeatable = "weekly",
		titleKey = "quest.q_weekly_combat.title",
		descKey = "quest.q_weekly_combat.desc",
		prereqs = { quests = { "q_start_04" } },
		resetOnDeath = false,
		objectives = {
			{
				id = "weekly_kills",
				kind = "kill",
				descKey = "quest.q_weekly_combat.obj1",
				target = 10,
			},
			{
				id = "weekly_extracts",
				kind = "extract",
				descKey = "quest.q_weekly_combat.obj2",
				target = 2,
			},
		},
		rewards = {
			money = 1200,
			xp = 400,
			items = { { id = "med_ct4", count = 2 } },
		},
	},
}

local byId: { [string]: QuestDef } = {}
for _, def in list do
	byId[def.id] = def
end

local QuestsData = {
	list = list,
	byId = byId,
}

return table.freeze(QuestsData)
