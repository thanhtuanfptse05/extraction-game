--!strict
-- Bản chỉnh GĐ4.0. Các khóa JSON dùng chung với trang Mạng lưới đồ vật.

local Data = require("../Data/DevLoot")
local Items = require("../Data/Items")
local DevCrates = require("./DevCrates")

local DevEconomy = {}
local entries: { [string]: Data.Entry } = {}
for _, entry in Data.list do
	entries[entry.code] = entry
end

export type Draft = {
	phanST: number?,
	phanTien: number?,
	phanTheoThe: number?,
	nhan: number?,
	rieng: { [string]: { v: number?, kg: number?, che: { number }?, thao: { number }? } },
}
export type Part = Data.Part

DevEconomy.byCode = table.freeze(entries)
DevEconomy.maxValue = 1000000
DevEconomy.maxWeight = 100
DevEconomy.maxJson = 24000
DevEconomy.baseMultiplier = Data.npcMultiplier

local current: Draft = { rieng = {} }
local enabled = true
local trade = Data.trade

local function numberInRange(value: unknown, maximum: number): number?
	if type(value) == "number" and value >= 0 and value <= maximum then
		return value
	end
	return nil
end

local function trimParts(raw: any, base: { Data.Part }?): ({ number }?, boolean)
	if raw == nil then
		return nil, true
	end
	if not base or type(raw) ~= "table" or #raw ~= #base then
		return nil, false
	end
	local changed = false
	local amounts: { number } = {}
	for index, value in raw do
		if type(index) ~= "number" or index % 1 ~= 0 or index < 1 or index > #base then
			return nil, false
		end
		local count = numberInRange(value, 100)
		if not count or count % 1 ~= 0 then
			return nil, false
		end
		amounts[index] = count
		changed = changed or count ~= base[index].count
	end
	for index = 1, #base do
		if amounts[index] == nil then
			return nil, false
		end
	end
	return if changed then amounts else nil, true
end

function DevEconomy.clean(raw: any): Draft?
	if type(raw) ~= "table" or (raw.rieng ~= nil and type(raw.rieng) ~= "table") then
		return nil
	end
	local clean: Draft = { rieng = {} }
	for key, value in raw do
		if key == "phanST" or key == "phanTien" or key == "phanTheoThe" then
			local checked = numberInRange(value, 100)
			if not checked then
				return nil
			end
			clean[key] = checked
		elseif key == "nhan" then
			local checked = numberInRange(value, 5)
			if not checked or checked < 0.1 then
				return nil
			end
			clean.nhan = checked
		elseif key ~= "rieng" then
			return nil
		end
	end
	for code, edit in raw.rieng or {} do
		local entry = entries[code]
		if not entry or type(edit) ~= "table" then
			return nil
		end
		for key in edit do
			if key ~= "v" and key ~= "kg" and key ~= "che" and key ~= "thao" then
				return nil
			end
		end
		local value = numberInRange(edit.v, DevEconomy.maxValue)
		local weight = numberInRange(edit.kg, DevEconomy.maxWeight)
		local craft, craftOk = trimParts(edit.che, trade[code].recipe)
		local salvage, salvageOk = trimParts(edit.thao, trade[code].salvage)
		if not craftOk or not salvageOk then
			return nil
		end
		if (edit.v ~= nil and value == nil) or (edit.kg ~= nil and weight == nil) then
			return nil
		end
		if value == entry.def.value then
			value = nil
		end
		if weight == entry.def.weight then
			weight = nil
		end
		if value ~= nil or weight ~= nil or craft or salvage then
			clean.rieng[code] = { v = value, kg = weight, che = craft, thao = salvage }
		end
	end
	return clean
end

function DevEconomy.get(): Draft
	return current
end

function DevEconomy.apply(draft: Draft, on: boolean?)
	if on ~= nil then
		enabled = on
	end
	for code in current.rieng do
		if not enabled or not draft.rieng[code] then
			Items.setDevStats(entries[code].def.id, nil, nil)
		end
	end
	if enabled then
		for code, entry in draft.rieng do
			Items.setDevStats(entries[code].def.id, entry.v, entry.kg)
		end
	end
	current = draft
end

function DevEconomy.tradeFor(code: string): Data.Rule?
	return trade[code]
end

local function cost(parts: { Data.Part }, prices: { [string]: number }, counts: { number }?): number
	local total = 0
	for index, part in parts do
		local count = if counts then counts[index] else part.count
		if count > 0 then
			total += count * prices[part.code]
		end
	end
	return total
end

-- Ước tính trên công thức demo đã xuất hiện tại, trước khi hệ mua và chế được nối vào game.
function DevEconomy.priceLeaks(draft: Draft): (number, { string })
	local prices: { [string]: number } = {}
	local cheapest: { [string]: number } = {}
	for code, rule in trade do
		local edit = draft.rieng[code]
		local value = if edit and edit.v ~= nil then edit.v else rule.value
		prices[code] = math.round(value * (draft.nhan or Data.npcMultiplier))
		cheapest[code] = if rule.market then prices[code] else math.huge
	end
	for _ = 1, 12 do
		local changed = false
		for code, rule in trade do
			if rule.recipe then
				local edit = draft.rieng[code]
				local price = cost(rule.recipe, cheapest, if edit then edit.che else nil) / (rule.yield or 1)
				if price < cheapest[code] then
					cheapest[code] = price
					changed = true
				end
			end
		end
		if not changed then
			break
		end
	end
	local leaks: { string } = {}
	for code, rule in trade do
		local edit = draft.rieng[code]
		local value = if edit and edit.v ~= nil then edit.v else rule.value
		if
			rule.sellable
			and (
				value > cheapest[code] + 1e-6
				or (
					rule.salvage
					and cost(rule.salvage, prices, if edit then edit.thao else nil) > cheapest[code] + 1e-6
				)
			)
		then
			table.insert(leaks, code)
		end
	end
	table.sort(leaks)
	return #leaks, leaks
end

function DevEconomy.overridesEnabled(): boolean
	return enabled
end

function DevEconomy.lootSettings(): DevCrates.Settings
	if not enabled then
		return DevCrates.defaults
	end
	return {
		collectible = current.phanST or DevCrates.defaults.collectible,
		cash = current.phanTien or DevCrates.defaults.cash,
		tagBonus = current.phanTheoThe or DevCrates.defaults.tagBonus,
	}
end

return DevEconomy
