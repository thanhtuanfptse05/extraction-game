--!strict
-- Gói khởi đầu và mác khóa (phiếu GĐ2.4; D-012, D-015, D-051 G1, D-066, D-082). Logic thuần, test bằng
-- tests/Starter.spec.luau. Server gọi `Starter.claim` trong một giao dịch (TransactionService.run): trả về false
-- thì giao dịch hủy và mọi chỗ chứa về như cũ.
--
-- Luật thiết kế:
--   * Nhận ở NPC nhiệm vụ khởi đầu. Người mới có sẵn một lần nhận; sau đó quyền nhận là công tắc: chết thì bật,
--     nhận thì tắt, chết nhiều lần không cộng dồn (D-012, D-051 G1). Công tắc nằm trong hồ sơ (Profile.starter).
--   * Đồ trong gói mang mác khóa "starter": không bán, không trao đổi, không lục được từ xác (D-015, D-052).
--   * Mỗi người chỉ có một bộ đồ khởi đầu: nhận gói mới thì thu lại mọi món khởi đầu cũ ở mọi chỗ: trên người
--     (cả ô an toàn, ngăn dùng nhanh), rương kho, giá treo, hòm nhận đồ (D-066).
--   * Đồ vào balo; không vừa thì vào hòm nhận đồ trong phòng (bản vẽ GĐ2.6 bản 4a, Tuán duyệt 22/12). Hòm nhận đồ
--     không giới hạn ô, nên nhận gói không bao giờ thiếu chỗ.
-- Cách làm Claude theo (phiếu GĐ2.4, thiết kế không nói):
--   * Món trang bị vào đúng ô của gói nếu trống, không thì ô cùng nhóm còn trống, không nữa thì vào balo như món
--     thường. Món dùng được (đồ y tế, ăn uống) vào ngăn dùng nhanh còn trống, như bộ mẫu GĐ1.
--   * Thu lại balo hay túi đeo ngực khởi đầu mà trong đó còn đồ của người chơi: đồ đó dồn vào balo trên người
--     (sau khi đã nhận gói mới), không vừa thì vào hòm nhận đồ; không món nào mất.

local Inventory = require("./Inventory")
local InventoryMove = require("./InventoryMove")
local Profile = require("./Profile")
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

-- Bỏ mọi món khởi đầu khỏi một bảng ô (khóa số hay chuỗi).
local function keepAttachments(stack: Stack, recovered: { Stack })
	local parts = stack.attachments
	if parts then
		for _, part in parts do
			table.insert(recovered, { uid = part.uid, id = part.id, count = 1 })
		end
	end
end

local function sweep(list: { [any]: Stack }, removed: Counts, recovered: { Stack })
	local keys: { any } = {}
	for key, stack in list do
		if Starter.isStarter(stack) then
			table.insert(keys, key)
		end
	end
	for _, key in keys do
		count(removed, list[key])
		keepAttachments(list[key], recovered)
		list[key] = nil
	end
end

local function sweepInventory(inv: Inv, removed: Counts, recovered: { Stack })
	sweep(inv.equipment, removed, recovered)
	sweep(inv.cells, removed, recovered)
	sweep(inv.safe, removed, recovered)
	sweep(inv.quick, removed, recovered)
end

-- Số món khởi đầu cũ đang có ở mọi chỗ (mỗi ô một món), để bảng nhận gói báo trước sẽ thu lại bao nhiêu món
-- (bản vẽ GĐ2.6 bản 4b, ô 1).
function Starter.countOld(stores: Stores): number
	local total = 0
	local function visit(stack: Stack)
		if Starter.isStarter(stack) then
			total += 1
		end
	end
	Inventory.each(stores.body, visit)
	for _, rack in stores.racks do
		Inventory.each(rack, visit)
	end
	for _, chest in stores.chests do
		for _, stack in chest.cells do
			visit(stack)
		end
	end
	for _, stack in stores.mailbox do
		visit(stack)
	end
	return total
end

-- Thu lại mọi món khởi đầu ở mọi chỗ. Trả về số đã thu của từng loại đồ (để khai báo tx:destroy).
-- Chỉ bỏ món đi; đồ của người chơi nằm trong balo hay túi đeo ngực vừa bị thu do `Starter.claim` dồn lại.
function Starter.recall(stores: Stores): Counts
	local removed: Counts = {}
	local recovered: { Stack } = {}
	sweepInventory(stores.body, removed, recovered)
	for _, rack in stores.racks do
		sweepInventory(rack, removed, recovered)
	end
	for _, chest in stores.chests do
		sweep(chest.cells, removed, recovered)
	end
	for index = #stores.mailbox, 1, -1 do
		local stack = stores.mailbox[index]
		if Starter.isStarter(stack) then
			count(removed, stack)
			keepAttachments(stack, recovered)
			table.remove(stores.mailbox, index)
		end
	end
	for _, part in recovered do
		table.insert(stores.mailbox, part)
	end
	return removed
end

-- Lấy ra những món nằm ngoài số ô balo và số ngăn dùng nhanh hiện có (balo hay túi đeo ngực chứa chúng vừa bị
-- thu lại), theo thứ tự ô.
local function displaced(inv: Inv, defs: Defs, baseCells: number, out: { Stack })
	local function above(list: { [number]: Stack }, limit: number)
		local keys: { number } = {}
		for index in list do
			if index > limit then
				table.insert(keys, index)
			end
		end
		table.sort(keys)
		for _, index in keys do
			table.insert(out, list[index])
			list[index] = nil
		end
	end
	above(inv.cells, Inventory.cellCount(inv, defs, baseCells))
	above(inv.quick, Inventory.quickCount(inv, defs))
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
-- thể đã bị sửa dở: chỉ gọi trong giao dịch, hoặc qua `Starter.claim`.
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

	-- 2. Đồ của người chơi bị đẩy ra khỏi balo hay túi đeo ngực vừa thu: dồn vào balo, trước đồ của gói.
	local own: { Stack } = {}
	displaced(inv, defs, ctx.baseCells, own)
	for _, stack in own do
		if stow(stores, ctx, stack) then
			mailed += 1
		end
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

-- Nhận gói: thu lại bộ cũ ở mọi chỗ, dồn đồ của người chơi khỏi balo, túi ngực trên giá vừa bị thu, rồi thêm gói
-- mới vào người. Trả về (true, đã thu, đã thêm, nil, số chồng vào hòm nhận đồ) hoặc (false, đã thu, đã thêm, lý do,
-- ...); khi false phải hủy giao dịch.
function Starter.claim(stores: Stores, kit: Types.Kit, ctx: Context): (boolean, Counts, Counts, string?, number)
	local recalled = Starter.recall(stores)
	-- Đồ của người chơi trong balo hay túi đeo ngực khởi đầu đang treo trên giá: rời giá, về người. Giá chỉ có ô
	-- của balo và ngăn của túi (GearRack), nên mất balo hay túi là mọi món trong đó nằm ngoài giới hạn.
	local fromRacks: { Stack } = {}
	for _, rack in stores.racks do
		displaced(rack, ctx.defs, ctx.baseCells, fromRacks)
	end
	local ok, added, reason, mailed = Starter.give(stores, kit, ctx)
	if not ok then
		return false, recalled, added, reason, mailed
	end
	for _, stack in fromRacks do
		if stow(stores, ctx, stack) then
			mailed += 1
		end
	end
	return true, recalled, added, nil, mailed
end

return Starter
