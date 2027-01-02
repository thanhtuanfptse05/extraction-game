--!strict
-- Điều kiện vào trận (phiếu GĐ3.4; D-013, D-014, D-020, D-048, D-067, D-087, luật Tuán chốt 23/12/2026). Logic thuần,
-- test bằng tests/EntryRules.spec.luau. Bảng điều khiển dùng để hiện điều kiện và ai thiếu gì; server gọi lại lúc
-- đưa cả tổ đội vào trận (không tin kết quả client).
--
-- Luật thiết kế:
--   * Giới hạn trên về cấp: mọi giáp, giáp đầu, đạn, đồ sửa giáp mang theo, cả trong ô an toàn (D-014, D-067).
--     Súng không có cấp nên không bị xét; đạn nằm trong băng súng có cấp nên bị xét.
--   * Giới hạn dưới về cấp: chỉ xét giáp thân đang mặc; không mặc giáp là không đạt. Mũ, đạn, đồ sửa giáp cấp thấp
--     vẫn mang được (Tuán 23/12).
--   * Giá trị trang bị tính bằng giá NPC mua lại, trên nhóm món: súng, giáp, vật đội đầu, balo, túi đeo ngực, đèn.
--     Vũ khí cận chiến, đạn, đồ sửa giáp, đồ y tế không tính (D-020, D-048, D-087).
--   * Sàn giá trị chỉ tính đồ đang mặc và cầm (ô trang bị). Trần tính mọi món của nhóm mang theo: ô trang bị, ô
--     balo, ngăn dùng nhanh (D-048, D-087). Ô an toàn không chứa được món của nhóm này (D-012).
--   * Món mòn tính giá theo độ bền còn lại (D-020, Tuán 23/12); công thức và số ở Config/Squad.entry (TẠM).
--   * Trần và sàn tính riêng từng người. Một người thiếu thì cả tổ đội không vào được (D-013, Tuán 23/12).
--   * Map dễ chỉ có trần (D-014): luật nào không có trong Config/RaidMaps thì không xét.

local Inventory = require("../Core/Inventory")
local RaidPick = require("./RaidPick")
local Types = require("../Contracts/Types")

type Inventory = Types.Inventory
type Stack = Types.Stack
type Defs = { [string]: Types.ItemDef }

local EntryRules = {}

export type Tuning = {
	wornMinFraction: number,
}

export type Kind = Types.EntryFailKind

-- Một điều không đạt (hợp đồng GĐ3.0). `limit` là số của luật (cấp tối đa, cấp tối thiểu, trần, sàn); `item`, `tier`
-- là món gây ra (tier, armor_min khi có mặc giáp); `value` là giá trị trang bị của người đó (cap, floor); `safe`: món
-- nằm trong ô an toàn.
export type Failure = Types.EntryFail

-- Nhóm có cấp (D-014, D-054).
EntryRules.TIER_KINDS =
	table.freeze({ armor = true, helmet = true, ammo = true, repair = true } :: { [string]: boolean })
-- Nhóm tính giá trị trang bị (D-020, D-048, D-087).
EntryRules.VALUE_KINDS = table.freeze({
	gun = true,
	armor = true,
	helmet = true,
	headgear = true,
	backpack = true,
	rig = true,
	light = true,
} :: { [string]: boolean })

-- Mọi bản ghi theo thứ tự cố định (để bảng và test ra cùng một thứ tự): ô trang bị theo Inventory.EQUIP_SLOTS,
-- rồi ô balo, ngăn dùng nhanh, ô an toàn theo số ô.
local function ordered(inv: Inventory): { { stack: Stack, place: string } }
	local result: { { stack: Stack, place: string } } = {}
	for _, slot in Inventory.EQUIP_SLOTS do
		local stack = inv.equipment[slot]
		if stack then
			table.insert(result, { stack = stack, place = "equip" })
		end
	end
	local function addList(list: { [number]: Stack }, place: string)
		local keys: { number } = {}
		for index in list do
			table.insert(keys, index)
		end
		table.sort(keys)
		for _, index in keys do
			table.insert(result, { stack = list[index], place = place })
		end
	end
	addList(inv.cells, "cell")
	addList(inv.quick, "quick")
	addList(inv.safe, "safe")
	return result
end

-- Giá của một bản ghi theo độ bền còn lại (món không có độ bền thì đủ giá).
function EntryRules.stackValue(stack: Stack, defs: Defs, tuning: Tuning): number
	local def = defs[stack.id]
	if def == nil then
		return 0
	end
	local price = def.value * stack.count
	local full = def.durability
	local left = stack.durability
	if full and full > 0 and left then
		local fraction = math.clamp(left / full, 0, 1)
		price *= tuning.wornMinFraction + (1 - tuning.wornMinFraction) * fraction
	end
	return math.floor(price + 0.5)
end

-- Giá trị trang bị: `worn` (đang mặc và cầm, dùng cho sàn) và `carried` (mọi món của nhóm mang theo, dùng cho trần).
function EntryRules.gearValue(inv: Inventory, defs: Defs, tuning: Tuning): (number, number)
	local worn, carried = 0, 0
	for _, entry in ordered(inv) do
		local def = defs[entry.stack.id]
		if def and EntryRules.VALUE_KINDS[def.kind] then
			local value = EntryRules.stackValue(entry.stack, defs, tuning)
			carried += value
			if entry.place == "equip" then
				worn += value
			end
		end
	end
	return worn, carried
end

-- Cấp cao nhất trong các món có cấp mang theo (cả ô an toàn và đạn trong băng súng); 0 khi không có món nào.
-- Bảng điều khiển hiện "Bạn: cấp N".
function EntryRules.maxTier(inv: Inventory, defs: Defs): number
	local best = 0
	for _, entry in ordered(inv) do
		local def = defs[entry.stack.id]
		if def and EntryRules.TIER_KINDS[def.kind] and def.rank then
			best = math.max(best, def.rank)
		end
		local magAmmo = entry.stack.magAmmo
		local magDef = magAmmo and defs[magAmmo]
		if magDef and (entry.stack.mag or 0) > 0 and magDef.rank then
			best = math.max(best, magDef.rank)
		end
	end
	return best
end

-- Cấp giáp thân đang mặc (luật cấp tối thiểu chỉ xét món này); 0 khi không mặc. Bảng điều khiển hiện "Bạn: cấp N".
function EntryRules.armorTier(inv: Inventory, defs: Defs): number
	local armor = inv.equipment.armor
	local def = armor and defs[armor.id]
	return if def and def.kind == "armor" then def.rank or 0 else 0
end

-- Mọi điều không đạt của một người với luật `rules`. Rỗng là đạt.
function EntryRules.check(
	userId: number,
	inv: Inventory,
	defs: Defs,
	rules: RaidPick.LevelRules,
	tuning: Tuning
): { Failure }
	local failures: { Failure } = {}
	local tierMax = rules.tierMax
	if tierMax then
		for _, entry in ordered(inv) do
			local stack = entry.stack
			local def = defs[stack.id]
			if def and EntryRules.TIER_KINDS[def.kind] and def.rank and def.rank > tierMax then
				table.insert(failures, {
					userId = userId,
					kind = "tier",
					item = stack.id,
					tier = def.rank,
					limit = tierMax,
					safe = entry.place == "safe",
				})
			end
			local magAmmo = stack.magAmmo
			local magDef = magAmmo and defs[magAmmo]
			if magAmmo and magDef and (stack.mag or 0) > 0 and magDef.rank and magDef.rank > tierMax then
				table.insert(failures, {
					userId = userId,
					kind = "tier",
					item = magAmmo,
					tier = magDef.rank,
					limit = tierMax,
					safe = false,
				})
			end
		end
	end
	local tierMin = rules.tierMin
	if tierMin then
		local armor = inv.equipment.armor
		local def = armor and defs[armor.id]
		local tier = EntryRules.armorTier(inv, defs)
		if tier < tierMin then
			table.insert(failures, {
				userId = userId,
				kind = "armor_min",
				item = if def and def.kind == "armor" then armor.id else nil,
				tier = if tier > 0 then tier else nil,
				limit = tierMin,
			})
		end
	end
	local cap, floor = rules.valueCap, rules.valueFloor
	if cap or floor then
		local worn, carried = EntryRules.gearValue(inv, defs, tuning)
		if cap and carried > cap then
			table.insert(failures, { userId = userId, kind = "cap", limit = cap, value = carried })
		end
		if floor and worn < floor then
			table.insert(failures, { userId = userId, kind = "floor", limit = floor, value = worn })
		end
	end
	return failures
end

export type Member = {
	userId: number,
	inv: Inventory,
}

-- Xét cả tổ đội: trả về mọi điều không đạt (theo thứ tự thành viên) và true khi cả tổ đội đạt.
function EntryRules.checkSquad(
	members: { Member },
	defs: Defs,
	rules: RaidPick.LevelRules,
	tuning: Tuning
): ({ Failure }, boolean)
	local all: { Failure } = {}
	for _, member in members do
		for _, failure in EntryRules.check(member.userId, member.inv, defs, rules, tuning) do
			table.insert(all, failure)
		end
	end
	return all, #all == 0
end

return EntryRules
