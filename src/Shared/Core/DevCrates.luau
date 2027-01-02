--!strict
-- Bốc hòm GĐ4.0 trong Dev. Xác địch và những vật chứa khác tiếp tục qua LootRoll.

local Data = require("../Data/DevLoot")
local LootRoll = require("./LootRoll")

export type Settings = {
	collectible: number,
	cash: number,
	tagBonus: number,
}

local DevCrates = {}
DevCrates.defaults = table.freeze({
	collectible = Data.collectible,
	cash = Data.cash,
	tagBonus = Data.tagBonus,
})

type RandomInt = (number, number) -> number
type Buckets = { { string } }

local all: Buckets = table.create(7)
local material: Buckets = table.create(6)
local categories: { [string]: Buckets } = {}
local cash: { [number]: string } = {}
for rank = 1, 7 do
	all[rank] = {}
	if rank <= 6 then
		material[rank] = {}
	end
end
for _, entry in Data.list do
	local def = entry.def
	local rank = def.rank :: number
	local category = entry.category
	if def.kind == "loot" and category then
		local bucket = categories[category]
		if not bucket then
			local created: Buckets = {}
			for index = 1, 7 do
				created[index] = {}
			end
			categories[category] = created
			bucket = created
		end
		table.insert(all[rank], def.id)
		table.insert(bucket[rank], def.id)
	elseif def.kind == "material" then
		table.insert(material[rank], def.id)
	elseif def.kind == "cash" then
		cash[rank] = def.id
	end
end

function DevCrates.tier(lootId: string): number?
	if lootId == "loot_crate_basic" then
		return 1
	elseif lootId == "loot_crate_camp_big" then
		return 3
	end
	return tonumber(string.match(lootId, "^loot_crate_tier([1-7])$"))
end

local function rankOf(tier: number, random: RandomInt): number
	local pick = random(1, 10000)
	for rank, weight in Data.weights[tier] do
		pick -= weight
		if pick <= 0 then
			return rank
		end
	end
	error("Tổng trọng số của hòm phải bằng 100%")
end

function DevCrates.roll(
	tier: number,
	tag: unknown,
	area: unknown,
	random: RandomInt,
	settings: Settings
): { LootRoll.Drop }
	local function chance(percent: number): boolean
		return random(1, 10000) <= math.round(percent * 100)
	end
	local tagBuckets = if type(tag) == "string" then categories[tag] else nil
	local areaBuckets = if type(area) == "string" then categories[area] or all else all
	local mean = Data.count[tier]
	local count = math.floor(mean)
	if chance((mean - count) * 100) then
		count += 1
	end
	local drops: { LootRoll.Drop } = {}
	for index = 1, count do
		local rank = rankOf(tier, random)
		local forced = index == 1 and tagBuckets ~= nil
		if forced or chance(settings.collectible) then
			local bucket = if tagBuckets and (forced or chance(settings.tagBonus))
				then tagBuckets[rank]
				else areaBuckets[rank]
			table.insert(drops, { id = bucket[random(1, #bucket)], count = 1 })
		elseif chance(settings.cash) then
			local cashRank = if rank == 1 then 1 elseif rank <= 3 then 2 else 4
			table.insert(drops, { id = cash[cashRank], count = 1 })
		else
			-- Lượt sách/bản vẽ dùng vật liệu trong đợt thử chỉ có ba nhóm item.
			local bucket = material[math.min(rank, 6)]
			local quantity = if rank <= 2 then 2 elseif rank <= 4 then random(1, 2) else 1
			table.insert(drops, { id = bucket[random(1, #bucket)], count = quantity })
		end
	end
	return drops
end

return DevCrates
