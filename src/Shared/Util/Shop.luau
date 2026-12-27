--!strict
-- Pure catalog and transaction operations for the base merchants.
local Items = require("../Data/Items")
local Loot = require("../Data/DevLoot")
local Guns = require("../Data/GunDefs")
local Inventory = require("./Inventory")
local Config = require("../Config/Inventory")
local Types = require("../Contracts/Types")
local Transaction = require("./Transaction")
local Economy = require("./DevEconomy")

local Shop = {}
local vendors: { [string]: string } = {
	gun = "weapons",
	attachment = "weapons",
	ammo = "weapons",
	armor = "gear",
	helmet = "gear",
	headgear = "gear",
	backpack = "gear",
	rig = "gear",
	repair = "gear",
	food = "supplies",
	med = "medic_trader",
	light = "misc",
	material = "materials",
}
local codes: { [string]: string } = {
	item_water_bottle = "NU2",
	item_energy_drink = "NU6",
	med_gauze = "CT1",
	med_splint = "CT2",
	med_painkillers = "CT3",
	med_first_aid = "CT7",
}
for _, entry in Loot.list do
	codes[entry.def.id] = entry.code
end
for i, gun in Guns do
	codes[gun.id] = "S" .. i
end
local armorCodes = { 1, 2, 3, 5, 7, 9, 11 }
local ammo = { pistol = 1, smg = 2, shotgun = 3, rifle = 4, sniper = 5, mg = 6 }
-- TẠM: representative price per mount for prototype attachments without a design ID.
local mount = { sight = "KN1", muzzle = "DN1", stock = "BA1", barrel = "NO1", magazine = "BD1" }
for _, def in Items.list do
	if def.kind == "ammo" then
		codes[def.id] = "D" .. ammo[def.ammoType] .. "-" .. def.rank
	elseif def.kind == "attachment" then
		codes[def.id] = mount[string.match(def.id, "^item_att_(%a+)_")]
	elseif (def.kind == "armor" or def.kind == "helmet") and def.rank and armorCodes[def.rank] then
		codes[def.id] = (if def.kind == "armor" then "GT" else "MU") .. armorCodes[def.rank]
	elseif def.kind == "repair" then
		codes[def.id] = (if string.find(def.id, "helmet") then "SM" else "SG") .. def.rank
	end
end

local stockVendors: { [string]: string } = {}
for _, entry in Items.shopEntries do
	codes[entry.id] = entry.code
	stockVendors[entry.id] = entry.vendor
end

function Shop.vendor(def: Types.ItemDef): string?
	if (def.rank or 1) > 5 then
		return nil
	end
	if def.kind == "gun" and string.match(def.id, "_sample$") and def.id ~= "wpn_pistol_sample" then
		return nil
	end
	local rule = Loot.trade[codes[def.id]]
	if rule and not rule.market then
		return nil
	end
	return stockVendors[def.id] or vendors[def.kind]
end

function Shop.required(id: string): number
	return if id == "wpn_pistol_sample" then 2 else 1
end

local function value(def: Types.ItemDef): number
	local code = codes[def.id]
	local rule = Loot.trade[code]
	if not rule then
		return math.round(def.value)
	end
	if not rule.sellable then
		return 0
	end
	local draft = Economy.get()
	local edit = draft.rieng[code]
	return if def.kind == "material"
			or def.kind == "loot"
			or def.kind == "cash"
		then def.value
		else (edit and edit.v) or rule.value
end

function Shop.price(def: Types.ItemDef): number
	return math.round(value(def) * (Economy.get().nhan or Loot.npcMultiplier))
end

function Shop.offer(stack: Types.Stack): number
	local def = Items.byId[stack.id]
	if
		not def
		or stack.lock
		or stack.quest
		or def.kind == "melee"
		or (stack.attachments and next(stack.attachments))
		or (stack.mag or 0) > 0
	then
		return 0
	end
	local fraction = 1
	if def.durability and stack.durability then
		fraction = math.clamp(stack.durability / def.durability, 0, 1)
	end
	if def.repair and stack.points then
		fraction = math.clamp(stack.points / def.repair.points, 0, 1)
	end
	return math.floor(value(def) * stack.count * fraction)
end

function Shop.restore(inv: Types.Inventory, pending: { Types.Stack }, mailbox: { Types.Stack }, index: number?)
	for i = index or #pending, index or 1, -1 do
		local stack = table.remove(pending, i)
		local _, placed = Inventory.insert(inv, Items.byId, Config.baseCells, stack, false)
		if not placed and stack.count > 0 then
			table.insert(mailbox, stack)
		end
	end
end

export type Line = { id: string, count: number, price: number }
function Shop.checkout(
	tx: Transaction.Tx,
	inv: Types.Inventory,
	wallet: Transaction.Wallet,
	vendor: string,
	level: number,
	cart: { Line }
): (boolean, string?)
	if #cart == 0 then
		return false, "empty"
	end
	local total = 0
	for _, line in cart do
		local def = Items.byId[line.id]
		if
			not def
			or Shop.vendor(def) ~= vendor
			or Shop.required(line.id) > level
			or line.price <= 0
			or Shop.price(def) ~= line.price
		then
			return false, "changed"
		end
		total += line.price * line.count
	end
	if wallet.money < total then
		return false, "funds"
	end
	for _, line in cart do
		local mag = if Items.byId[line.id].kind == "gun" then 0 else nil
		if Inventory.add(inv, Items.byId, Config.baseCells, line.id, line.count, mag, false) ~= line.count then
			return false, "space"
		end
		tx:create(line.id, line.count, "shop")
	end
	wallet.money -= total
	tx:money(-total, "shop")
	return true, nil
end

function Shop.sell(
	tx: Transaction.Tx,
	wallet: Transaction.Wallet,
	pending: { Types.Stack },
	quoted: number
): (boolean, string?)
	local total = 0
	for _, stack in pending do
		local price = Shop.offer(stack)
		if price <= 0 then
			return false, "changed"
		end
		total += price
	end
	if total <= 0 or total ~= quoted then
		return false, "changed"
	end
	for _, stack in pending do
		tx:destroy(stack.id, stack.count, "shop")
	end
	table.clear(pending)
	wallet.money += total
	tx:money(total, "shop")
	return true, nil
end
return Shop
