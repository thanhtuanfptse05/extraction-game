--!strict
-- Bốc đồ theo bảng tỉ lệ (kế hoạch A6). Thuần, test bằng Lune.
-- `randInt(a, b)` trả về số nguyên ngẫu nhiên trong [a, b]; truyền vào để test được.

local Types = require("../Contracts/Types")

local LootRoll = {}

function LootRoll.roll(loot: Types.LootTable, randInt: (number, number) -> number): { Types.Stack }
	local result: { Types.Stack } = {}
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

-- Tách chồng đồ vượt giới hạn xếp chồng thành nhiều món (mỗi món một ô).
function LootRoll.split(stacks: { Types.Stack }, defs: { [string]: Types.ItemDef }): { Types.Stack }
	local result: { Types.Stack } = {}
	for _, stack in stacks do
		local def = defs[stack.id]
		local limit = if def then def.stack else 1
		local remaining = stack.count
		while remaining > 0 do
			local count = math.min(limit, remaining)
			table.insert(result, { id = stack.id, count = count, mag = stack.mag })
			remaining -= count
		end
	end
	return result
end

return LootRoll
