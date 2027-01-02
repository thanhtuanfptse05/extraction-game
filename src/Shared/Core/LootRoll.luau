--!strict
-- Bốc đồ theo bảng tỉ lệ (kế hoạch A6). Thuần, test bằng Lune.
-- `randInt(a, b)` trả về số nguyên ngẫu nhiên trong [a, b]; truyền vào để test được.

local Types = require("../Contracts/Types")
local Inventory = require("./Inventory")

local LootRoll = {}

-- Kết quả bốc: id và tổng số, chưa chia ô, chưa có uid.
export type Drop = { id: string, count: number }

function LootRoll.roll(loot: Types.LootTable, randInt: (number, number) -> number): { Drop }
	local result: { Drop } = {}
	local function add(id: string, count: number)
		for _, stack in result do
			if stack.id == id then
				stack.count += count
				return
			end
		end
		table.insert(result, { id = id, count = count })
	end

	if loot.guaranteed then
		for _, entry in loot.guaranteed do
			add(entry.item, entry.count)
		end
	end

	local total = 0
	for _, entry in loot.entries do
		total += entry.weight
	end
	if total <= 0 then
		return result
	end
	local rolls = randInt(loot.rolls.min, loot.rolls.max)
	for _ = 1, rolls do
		local pick = randInt(1, total)
		for _, entry in loot.entries do
			pick -= entry.weight
			if pick <= 0 then
				add(entry.item, randInt(entry.min, entry.max))
				break
			end
		end
	end
	return result
end

-- Chia kết quả bốc thành các món (mỗi món một ô, không quá giới hạn chồng), mỗi món một uid mới.
-- Id không có trong `defs` thì bỏ qua (dữ liệu sai, test Data đã chặn).
function LootRoll.split(drops: { Drop }, defs: { [string]: Types.ItemDef }): { Types.Stack }
	local result: { Types.Stack } = {}
	for _, drop in drops do
		local def = defs[drop.id]
		if def then
			local remaining = drop.count
			while remaining > 0 do
				local count = math.min(def.stack, remaining)
				table.insert(result, Inventory.newStack(def, count))
				remaining -= count
			end
		end
	end
	return result
end

return LootRoll
