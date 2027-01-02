--!strict
-- Audit the recipes and prices that the Dev server actually enables.
local Items = require("../../src/Shared/Data/Items")
local Craft = require("../../src/Shared/Systems/Crafting")
local Shop = require("../../src/Shared/Systems/Shop")
local Inventory = require("../../src/Shared/Core/Inventory")
local Config = require("../../src/Shared/Config/Crafting")
local RecipeData = require("../../src/Shared/Data/CraftRecipes")

Items.enableDevLoot()
local cheapest: { [string]: number } = {}
local sell: { [string]: number } = {}
for _, def in Items.list do
	local price = Shop.price(def)
	local purchasable = Shop.vendor(def) ~= nil and price > 0
	cheapest[def.id] = if purchasable then price else math.huge
	sell[def.id] = Shop.offer(Inventory.newStack(def, 1))
end

local function total(bundle: Craft.Cost, prices: { [string]: number }): number
	local value = 0
	for id, count in bundle do
		value += count * prices[id]
	end
	return value
end

local byStation: { [string]: { Craft.Recipe } } = {}
local craftCodes: { [string]: boolean } = {}
local salvageCodes: { [string]: boolean } = {}
for _, kind in Config.stationOrder do
	local recipes = Craft.catalog(kind)
	byStation[kind] = recipes
	local implemented = if kind == "bench_salvage" then salvageCodes else craftCodes
	for _, recipe in recipes do
		implemented[recipe.code] = true
	end
	print(kind, #recipes)
end

-- Relax single-output recipes from directly purchasable inputs. Fractional per-unit
-- costs only lower the estimate, including when recipes produce a batch.
local converged = false
for _ = 1, #Items.list do
	local changed = false
	for _, kind in Config.stationOrder do
		if kind == "bench_salvage" then
			continue
		end
		for _, recipe in byStation[kind] do
			local candidate = total(recipe.cost, cheapest) / recipe.output[recipe.id]
			if candidate + 1e-6 < cheapest[recipe.id] then
				cheapest[recipe.id] = candidate
				changed = true
			end
		end
	end
	if not changed then
		converged = true
		break
	end
end
assert(converged, "Crafting cost relaxation did not converge")

local leaks = {}
for _, kind in Config.stationOrder do
	for _, recipe in byStation[kind] do
		local cost = total(recipe.cost, cheapest)
		local proceeds = total(recipe.output, sell)
		if proceeds > cost + 1e-6 then
			table.insert(leaks, `{kind} {recipe.code}: {cost} → {proceeds}`)
		end
	end
end

local missingCraft: { string } = {}
local missingSalvage: { string } = {}
for _, row in RecipeData do
	if row.rank > 6 or row.group == "canchien" then
		continue
	end
	if row.craft and not craftCodes[row.code] then
		table.insert(missingCraft, row.code)
	end
	if row.salvage and not salvageCodes[row.code] then
		table.insert(missingSalvage, row.code)
	end
end
print(`Coverage gaps at tiers 1–6: {#missingCraft} craft, {#missingSalvage} salvage`)
if #missingCraft > 0 then
	print("Missing craft codes: " .. table.concat(missingCraft, ", "))
end
if #missingSalvage > 0 then
	print("Missing salvage codes: " .. table.concat(missingSalvage, ", "))
end
table.sort(leaks)
for _, leak in leaks do
	print(leak)
end
print(`Profitable craft/salvage sales starting with NPC purchases: {#leaks}`)
assert(#leaks == 0, "Profitable NPC crafting loop")
assert(#missingCraft == 0 and #missingSalvage == 0, "A demo recipe is missing an item definition")

-- CX-048: giá mỗi lượt chế không còn chứa bản vẽ.
local Blueprints = require("../../src/Shared/Systems/Blueprints")
local totalGuns = 0
for _, recipe in byStation.bench_weapon do
	if Blueprints.requiresBlueprint(recipe.id) then
		totalGuns += 1
		assert(next(recipe.cost) ~= nil, "Missing gun materials")
		for material in recipe.cost do
			assert(not Blueprints.isBlueprint(material), "Blueprint still consumed")
		end
	end
end
assert(totalGuns == 20, "Expected twenty blueprint recipes")
