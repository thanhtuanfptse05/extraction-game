--!strict
-- Bảng tỉ lệ ra đồ. Hòm của map chỉ ra đồ giá trị, vật liệu và tiền (D-105); cấp hòm là độ hiếm của đồ bên trong.
-- Súng, đạn, giáp, đồ y tế, đồ ăn trong trận lấy từ xác kẻ địch (Config/Enemies.corpseKeep).
-- Mọi con số là TẠM, bản demo (phiếu docs/demos/GD3.9-do-trong-hom.md): `CRATES` là trọng số của cả nhóm, chia đều cho
-- các món trong nhóm.

local Types = require("../Contracts/Types")

-- Nhóm đồ của hòm: đồ giá trị theo bậc hiếm, vật liệu, tiền.
local GROUPS: { [string]: { string } } = {
	rank1 = { "item_usb_drive", "item_parts", "item_hard_drive" },
	rank2 = { "item_old_watch", "item_smartphone", "item_camera" },
	rank3 = { "item_tablet", "item_gold_ring", "item_laptop", "item_antique_vase" },
	rank4 = { "item_gd4_mn25", "item_gold_necklace", "item_gd4_mn29", "item_gd4_mn28" },
	material = {
		"item_scrap_metal",
		"item_fabric",
		"item_bolts",
		"item_duct_tape",
		"item_copper_wire",
		"item_batteries",
	},
	cash = { "item_cash_bundle" },
}

local AMOUNT: { [string]: { min: number, max: number } } = {
	material = { min = 1, max = 3 },
	cash = { min = 1, max = 2 },
}

-- Số chia hết cho mọi cỡ nhóm (1, 3, 4, 6) để trọng số từng món là số nguyên (LootRoll bốc bằng số nguyên).
local SHARE = 12

type CrateSpec = { id: string, rolls: { min: number, max: number }, groups: { [string]: number } }

local TIER1 = { rank1 = 40, rank2 = 8, material = 45, cash = 7 }
local TIER2 = { rank1 = 25, rank2 = 30, rank3 = 5, material = 30, cash = 10 }
local TIER3 = { rank2 = 35, rank3 = 40, rank4 = 5, cash = 20 }
local TIER4 = { rank2 = 10, rank3 = 40, rank4 = 30, cash = 20 }

local CRATES: { CrateSpec } = {
	{ id = "loot_crate_tier1", rolls = { min = 1, max = 2 }, groups = TIER1 },
	{ id = "loot_crate_tier2", rolls = { min = 2, max = 3 }, groups = TIER2 },
	{ id = "loot_crate_tier3", rolls = { min = 2, max = 4 }, groups = TIER3 },
	{ id = "loot_crate_tier4", rolls = { min = 3, max = 5 }, groups = TIER4 },
	-- Hòm cấp 5 đến 7 (mức Thường và Khó, Shared/Core/CrateTiers). Tỷ lệ thật của 7 cấp là bảng D-140 trong Data/DevLoot,
	-- hiện chỉ chạy ở game Dev (ContainerService.useDevLoot). Ba dòng này là bảng dự phòng TẠM cho đường còn lại,
	-- dùng nhóm đồ của cấp 4, để hòm không rỗng.
	{ id = "loot_crate_tier5", rolls = { min = 3, max = 5 }, groups = TIER4 },
	{ id = "loot_crate_tier6", rolls = { min = 3, max = 5 }, groups = TIER4 },
	{ id = "loot_crate_tier7", rolls = { min = 3, max = 5 }, groups = TIER4 },
	-- Hòm không ghi cấp (map xám): rương thường như cấp 1, rương trại lớn như cấp 3.
	{ id = "loot_crate_basic", rolls = { min = 1, max = 2 }, groups = TIER1 },
	{ id = "loot_crate_camp_big", rolls = { min = 2, max = 4 }, groups = TIER3 },
}

local function crateTable(spec: CrateSpec): Types.LootTable
	local entries: { Types.LootEntry } = {}
	-- Đi theo thứ tự cố định để cùng một số bốc luôn ra cùng một món.
	for _, name in { "rank1", "rank2", "rank3", "rank4", "material", "cash" } do
		local weight = spec.groups[name]
		if weight then
			local items = GROUPS[name]
			local amount = AMOUNT[name] or { min = 1, max = 1 }
			for _, item in items do
				table.insert(
					entries,
					{ item = item, weight = weight * SHARE // #items, min = amount.min, max = amount.max }
				)
			end
		end
	end
	return { id = spec.id, rolls = spec.rolls, entries = entries }
end

local list: { Types.LootTable } = {
	{
		-- Balo của xác lính: đồ để bán (D-105). Súng, đạn, giáp, đồ y tế lính đang mang thì theo tỷ lệ trong
		-- Config/Enemies.corpseKeep.
		id = "loot_soldier_corpse",
		rolls = { min = 1, max = 2 },
		entries = {
			{ item = "item_parts", weight = 3, min = 1, max = 1 },
			{ item = "item_old_watch", weight = 1, min = 1, max = 1 },
		},
	},
	-- D-009: xác quái có thịt, da, xương, răng, mỗi con hay ra một kiểu (GĐ5.6, TẠM cả năm bảng).
	{
		id = "loot_monster_wolf",
		rolls = { min = 1, max = 2 },
		entries = {
			{ item = "item_meat", weight = 3, min = 1, max = 1 },
			{ item = "item_hide", weight = 2, min = 1, max = 1 },
			{ item = "item_bone", weight = 2, min = 1, max = 1 },
		},
	},
	{
		id = "loot_monster_boar",
		rolls = { min = 2, max = 3 },
		entries = {
			{ item = "item_meat", weight = 5, min = 1, max = 1 },
			{ item = "item_hide", weight = 2, min = 1, max = 1 },
		},
	},
	{
		id = "loot_monster_lynx",
		rolls = { min = 1, max = 2 },
		entries = {
			{ item = "item_hide", weight = 1, min = 1, max = 1 },
			{ item = "item_teeth", weight = 1, min = 1, max = 1 },
		},
	},
	{
		-- Gấu: đủ cả bốn món, có khi thêm một.
		id = "loot_monster_bear",
		rolls = { min = 0, max = 1 },
		guaranteed = {
			{ item = "item_meat", count = 1 },
			{ item = "item_hide", count = 1 },
			{ item = "item_bone", count = 1 },
			{ item = "item_teeth", count = 1 },
		},
		entries = {
			{ item = "item_meat", weight = 2, min = 1, max = 1 },
			{ item = "item_hide", weight = 1, min = 1, max = 1 },
			{ item = "item_bone", weight = 1, min = 1, max = 1 },
			{ item = "item_teeth", weight = 1, min = 1, max = 1 },
		},
	},
	{
		-- Tầng tinh anh: xác lính hạng nặng (TẠM, CX-024: cân bằng lại sau khi nối đủ item thật).
		id = "loot_soldier_elite_corpse",
		rolls = { min = 2, max = 3 },
		entries = {
			{ item = "item_old_watch", weight = 3, min = 1, max = 1 },
			{ item = "item_smartphone", weight = 2, min = 1, max = 1 },
			{ item = "item_camera", weight = 2, min = 1, max = 1 },
			{ item = "item_tablet", weight = 1, min = 1, max = 1 },
			{ item = "item_cash_bundle", weight = 2, min = 1, max = 2 },
		},
	},
	{
		-- Sói đầu đàn: da, răng, hiếm khi có nhẫn vàng.
		id = "loot_monster_alpha",
		rolls = { min = 2, max = 3 },
		entries = {
			{ item = "item_hide", weight = 6, min = 1, max = 1 },
			{ item = "item_teeth", weight = 6, min = 1, max = 1 },
			{ item = "item_gold_ring", weight = 1, min = 1, max = 1 },
		},
	},
	{
		-- Khung chờ Trùm (TẠM, CX-024: thiết kế Trùm & nối bản vẽ/sách XP thật sau).
		id = "loot_boss_corpse",
		rolls = { min = 2, max = 4 },
		guaranteed = {
			{ item = "item_gold_watch", count = 1 },
		},
		entries = {
			{ item = "item_tablet", weight = 3, min = 1, max = 1 },
			{ item = "item_laptop", weight = 2, min = 1, max = 1 },
			{ item = "item_gold_necklace", weight = 2, min = 1, max = 1 },
			{ item = "item_cash_bundle", weight = 3, min = 1, max = 3 },
		},
	},
}

local byId: { [string]: Types.LootTable } = {}
for _, loot in list do
	byId[loot.id] = loot
end
for _, spec in CRATES do
	byId[spec.id] = crateTable(spec)
end

return {
	byId = byId,
}
