--!strict
-- CX-049 · Quà một lần, không thu đồ đã có.
local Inventory = require("../Core/Inventory")
local InventoryMove = require("../Core/InventoryMove")
local Profile = require("../Core/Profile")
local Types = require("../Contracts/Types")

type Inv = Types.Inventory
type Stack = Types.Stack
type Defs = { [string]: Types.ItemDef }

export type Stores = {
	body: Inv,
	chests: { [string]: Profile.Chest },
	racks: { [string]: Inv },
	mailbox: { Stack },
}

export type Context = {
	defs: Defs,
	baseCells: number,
	magFor: Inventory.MagFor,
}

export type Counts = { [string]: number }

local Starter = {}

local LOCK: Types.ItemLock = "starter"
Starter.LOCK = LOCK

-- Thứ tự đặt món trang bị của gói: balo, túi đeo ngực trước (quyết định số ô, số ngăn), rồi theo tên ô.
local FIRST: { [string]: number } = { backpack = 1, rig = 2 }

function Starter.isStarter(stack: Stack): boolean
	return stack.lock == LOCK
end

local function count(into: Counts, stack: Stack)
	into[stack.id] = (into[stack.id] or 0) + stack.count
end

local function lockedStack(def: Types.ItemDef, amount: number, mag: number?): Stack
	local stack = Inventory.newStack(def, amount, mag)
	stack.lock = LOCK
	return stack
end

-- Món dùng được của gói vào ngăn dùng nhanh trống đầu tiên (mỗi loại một chồng; loại đã có ở một ngăn thì thôi).
local function toQuick(inv: Inv, defs: Defs, id: string)
	for _, stack in inv.quick do
		if stack.id == id then
			return
		end
	end
	local from: number? = nil
	for index, stack in inv.cells do
		if stack.id == id and Starter.isStarter(stack) and (from == nil or index < from) then
			from = index
		end
	end
	if from == nil then
		return
	end
	for slot = 1, Inventory.quickCount(inv, defs) do
		if inv.quick[slot] == nil then
			inv.quick[slot] = inv.cells[from]
			inv.cells[from] = nil
			return
		end
	end
end

-- Đưa một món vào balo trên người; phần không vừa vào cuối hòm nhận đồ. Trả về true nếu có phần vào hòm.
local function stow(stores: Stores, ctx: Context, stack: Stack): boolean
	local _, placed = Inventory.insert(stores.body, ctx.defs, ctx.baseCells, stack, false)
	if not placed and stack.count > 0 then
		table.insert(stores.mailbox, stack)
		return true
	end
	return false
end

-- Thêm gói vào người (không thu bộ cũ); không vừa thì vào hòm nhận đồ. Trả về (true, số đã thêm của từng loại,
-- nil, số chồng vào hòm) hoặc (false, ..., lý do) khi gói hỏng ("starter.bad_kit"); khi false, các chỗ chứa có
-- thể đã bị sửa dở: chỉ gọi trong giao dịch.
function Starter.give(stores: Stores, kit: Types.Kit, ctx: Context): (boolean, Counts, string?, number)
	local inv = stores.body
	local defs = ctx.defs
	local added: Counts = {}
	local leftovers: { Stack } = {}
	local mailed = 0

	-- 1. Món trang bị: balo và túi đeo ngực vào trước để số ô, số ngăn đúng cho các bước sau.
	local order: { string } = {}
	for slot in kit.equipment do
		table.insert(order, slot)
	end
	table.sort(order, function(a: string, b: string): boolean
		local ra, rb = FIRST[a] or 3, FIRST[b] or 3
		if ra ~= rb then
			return ra < rb
		end
		return a < b
	end)
	for _, slot in order do
		local def = defs[kit.equipment[slot]]
		if def == nil then
			return false, added, "starter.bad_kit", mailed -- i18n-ignore: lý do lỗi nội bộ, chỉ ghi log
		end
		local mag, ammo = ctx.magFor(def.id)
		local stack = lockedStack(def, 1, mag)
		if mag and mag > 0 and ammo then
			stack.magAmmo = ammo
			stack.magLock = LOCK
		end
		local target: string? = nil
		if inv.equipment[slot] == nil and table.find(Inventory.slotsFor(def.kind), slot) then
			target = slot
		else
			for _, other in Inventory.slotsFor(def.kind) do
				if inv.equipment[other] == nil then
					target = other
					break
				end
			end
		end
		if target then
			inv.equipment[target] = stack
		else
			table.insert(leftovers, stack)
		end
		count(added, stack)
	end

	-- 3. Món trang bị không có ô trống, rồi đồ của gói, vào balo như nhặt (chỉ gộp với món khởi đầu cùng loại);
	-- không vừa thì vào hòm nhận đồ.
	for _, stack in leftovers do
		if stow(stores, ctx, stack) then
			mailed += 1
		end
	end
	for _, entry in kit.items do
		local def = defs[entry.item]
		if def == nil or entry.count <= 0 or entry.count ~= math.floor(entry.count) then
			return false, added, "starter.bad_kit", mailed -- i18n-ignore: lý do lỗi nội bộ, chỉ ghi log
		end
		local remaining = entry.count
		while remaining > 0 do
			local amount = math.min(def.stack, remaining)
			if stow(stores, ctx, lockedStack(def, amount, nil)) then
				mailed += 1
			end
			remaining -= amount
			added[def.id] = (added[def.id] or 0) + amount
		end
	end

	-- 4. Món dùng được vào ngăn dùng nhanh còn trống.
	for _, entry in kit.items do
		local def = defs[entry.item]
		if def and InventoryMove.usable(def) then
			toQuick(inv, defs, entry.item)
		end
	end
	return true, added, nil, mailed
end

return Starter
