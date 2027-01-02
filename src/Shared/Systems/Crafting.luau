--!strict
-- Pure crafting: costs draw from backpack cells and the owner's packed chest cells.
local Blueprints = require("./Blueprints")
local Config = require("../Config/Crafting")
local BagConfig = require("../Config/Inventory")
local Inventory = require("../Core/Inventory")
local Items = require("../Data/Items")
local ShopItems = require("../Data/ShopItems")
local RecipeData = require("../Data/CraftRecipes")
local Trade = require("../Data/DevLoot").trade
local Types = require("../Contracts/Types")
local Transaction = require("../Core/Transaction")
local Crafting = {}
export type Cost = { [string]: number }
export type Cells = { [any]: Types.Stack }
export type Recipe = { id: string, code: string, level: number, blueprintLocked: boolean?, cost: Cost, output: Cost }
local stations =
	{ chetao = "bench_basic", vukhi = "bench_weapon", trangbi = "bench_gear", yte = "bench_med", bep = "bench_food" }

local function idFor(code: string): string
	if code == "Q2" then
		return "item_bone"
	end
	if code == "Q1" then
		return "item_meat"
	end
	if code == "Q3" then
		return "item_hide"
	end
	return assert(ShopItems.idByCode[code], "Missing GĐ4 item " .. code)
end

local function costs(parts: { { code: string, count: number } }): Cost?
	local result = {}
	for _, part in parts do
		local id = idFor(part.code)
		if not Items.byId[id] then
			return nil
		end
		result[id] = (result[id] or 0) + part.count
	end
	return result
end

-- Bậc phòng riêng cần có để nâng một bàn lên cấp `benchLevel` (D-145). Dựng bàn mới (cấp 1) không đòi bậc phòng.
function Crafting.roomNeeded(benchLevel: number): number
	return Config.roomLevel[benchLevel] or 1
end

function Crafting.roomReady(roomLevel: number, benchLevel: number): boolean
	return roomLevel >= Crafting.roomNeeded(benchLevel)
end

function Crafting.requirements(kind: string, target: number): Cost
	local parts: { { code: string, count: number } } = {}
	if target == 1 then
		for code, count in Config.build do
			table.insert(parts, { code = code, count = count })
		end
	else
		for code, count in Config.common[target] do
			table.insert(parts, { code = code, count = count })
		end
		for code, count in Config.extras[kind][target - 1] do
			table.insert(parts, { code = code, count = count })
		end
	end
	return costs(parts) or {}
end

function Crafting.catalog(kind: string): { Recipe }
	local recipes = {}
	for _, row in RecipeData do
		local id = idFor(row.code)
		local rule = Trade[row.code]
		local def = Items.byId[id]
		if def and rule and row.rank <= 6 and row.group ~= "canchien" then
			local needed: Cost?, output: Cost?
			if kind == "bench_salvage" and rule.salvage then
				needed = { [id] = 1 }
				output = costs(rule.salvage)
			elseif stations[row.bench] == kind and rule.recipe then
				needed = costs(rule.recipe)
				if needed then
					for material in needed do
						if Blueprints.recipeOf(material) == id then
							needed[material] = nil
						end
					end
				end
				output = { [id] = rule.yield or 1 }
			end
			if needed and output then
				table.insert(
					recipes,
					{ id = id, code = row.code, level = math.ceil(row.rank / 2), cost = needed, output = output }
				)
			end
		end
	end
	return recipes
end

local function available(stack: Types.Stack, id: string): boolean
	return stack.id == id
		and not stack.lock
		and not stack.quest
		and (stack.mag or 0) == 0
		and not (stack.attachments and next(stack.attachments))
end

function Crafting.count(cells: Cells, id: string): number
	local count = 0
	for _, stack in cells do
		if available(stack, id) then
			count += stack.count
		end
	end
	return count
end

function Crafting.max(cost: Cost, sources: { Cells }): number
	local limit = Config.batchLimit
	for id, count in cost do
		local total = 0
		for _, cells in sources do
			total += Crafting.count(cells, id)
		end
		limit = math.min(limit, math.floor(total / count))
	end
	return limit
end

function Crafting.consume(tx: Transaction.Tx, cost: Cost, sources: { Cells }, batches: number): boolean
	if next(cost) == nil or batches > Crafting.max(cost, sources) then
		return false
	end
	for id, count in cost do
		local remaining = count * batches
		for _, cells in sources do
			for key, stack in cells do
				if remaining > 0 and available(stack, id) then
					local taken = math.min(remaining, stack.count)
					stack.count -= taken
					remaining -= taken
					if stack.count == 0 then
						cells[key] = nil
					end
				end
			end
		end
		tx:destroy(id, count * batches, "craft")
	end
	return true
end

function Crafting.deliver(
	tx: Transaction.Tx,
	output: Cost,
	bag: Types.Inventory,
	mail: { Types.Stack },
	batches: number
): number
	local mailed = 0
	for id, count in output do
		local def = Items.byId[id]
		local total = count * batches
		local mag = if def.kind == "gun" then 0 else nil
		local remainder = total - Inventory.add(bag, Items.byId, BagConfig.baseCells, id, total, mag, false)
		mailed += remainder
		while remainder > 0 do
			local size = math.min(remainder, def.stack)
			table.insert(mail, Inventory.newStack(def, size, mag))
			remainder -= size
		end
		tx:create(id, total, "craft")
	end
	return mailed
end

return Crafting
