--!strict
-- Chuyển đồ trong túi đồ đầy đủ (GĐ1.1, D-012, D-026): kéo thả giữa mọi chỗ, tách chồng, chuyển nhanh.
-- Logic thuần, không cần engine, test bằng Lune (tests/InventoryMove.spec.luau). Server gọi trong
-- TransactionService.run; mọi hàm giữ đúng tổng số đồ (đồ chỉ chuyển chỗ, lỗi P0 nếu sai).
--
-- Chỗ (khớp Remote MoveItem, SplitStack, QuickMove):
--   "cell" ô balo (key 1..số ô), "safe" ô an toàn (key 1..safeCells), "equip" ô trang bị (key EquipSlot),
--   "container" vật đang mở (key 1..#container, theo thứ tự trong ContainerView).
-- Luật:
--   * Thả lên món cùng loại xếp chồng được thì gộp tới giới hạn chồng, phần thừa ở lại chỗ cũ.
--   * Thả lên món khác thì đổi chỗ hai món, chỉ khi cả hai món hợp chỗ mới của mình.
--   * Ô trang bị nhận đúng nhóm đồ; ô an toàn không nhận món trang bị và đèn (D-012, D-020, D-037).
--   * Sau khi chuyển, mọi món trong ô balo phải nằm trong số ô của balo đang đeo (đổi, tháo balo).
--   * Không hợp lệ thì không đổi gì và trả về false.
-- Chuyển nhanh (TẠM, cách Claude hiểu vì thiết kế chỉ ghi "có thêm một thao tác chuyển nhanh", D-026):
--   vật đang mở -> người (vào ô trang bị nếu trống, rồi balo); người -> vật đang mở khi có vật đang mở;
--   không có vật đang mở: ô balo -> ô trang bị trống, không được thì ô an toàn; ô an toàn và ô trang bị -> balo.

local Types = require("../Contracts/Types")
local Inventory = require("./Inventory")

type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Defs = { [string]: ItemDef }

export type Place = "cell" | "safe" | "equip" | "container"

export type Context = {
	inv: Types.Inventory,
	defs: Defs,
	baseCells: number,
	safeCells: number,
	container: { Stack }?, -- vật đang mở; nil nếu không mở gì
}

local InventoryMove = {}

local function isIndex(key: any): boolean
	return type(key) == "number" and key >= 1 and key == math.floor(key)
end

local function get(ctx: Context, place: string, key: any): Stack?
	if place == "cell" and isIndex(key) then
		return ctx.inv.cells[key]
	elseif place == "safe" and isIndex(key) then
		return ctx.inv.safe[key]
	elseif place == "equip" and type(key) == "string" then
		return ctx.inv.equipment[key]
	elseif place == "container" and isIndex(key) and ctx.container then
		return ctx.container[key]
	end
	return nil
end

local function set(ctx: Context, place: string, key: any, stack: Stack?)
	if place == "cell" then
		ctx.inv.cells[key] = stack :: any
	elseif place == "safe" then
		ctx.inv.safe[key] = stack :: any
	elseif place == "equip" then
		ctx.inv.equipment[key] = stack :: any
	elseif place == "container" then
		local list = ctx.container :: { Stack }
		list[key] = stack :: any
	end
end

-- Chỗ này có nhận món `def` không (chưa xét số ô balo, xét sau khi chuyển).
local function accepts(ctx: Context, place: string, key: any, def: ItemDef): boolean
	if place == "cell" then
		return isIndex(key)
	elseif place == "safe" then
		return isIndex(key) and key <= ctx.safeCells and Inventory.safeAllows(def)
	elseif place == "equip" then
		return type(key) == "string" and table.find(Inventory.slotsFor(def.kind), key) ~= nil
	elseif place == "container" then
		return ctx.container ~= nil and isIndex(key) and key <= #(ctx.container :: { Stack }) + 1
	end
	return false
end

-- Mọi món trong ô balo nằm trong số ô của balo đang đeo.
local function cellsFit(ctx: Context): boolean
	local count = Inventory.cellCount(ctx.inv, ctx.defs, ctx.baseCells)
	for index in ctx.inv.cells do
		if index > count then
			return false
		end
	end
	return true
end

-- Vật chứa là mảng liền: bỏ các lỗ sau khi chuyển.
local function compact(ctx: Context, length: number)
	local list = ctx.container
	if list == nil then
		return
	end
	local write = 0
	for read = 1, length do
		local stack = list[read]
		if stack ~= nil then
			write += 1
			list[write] = stack
		end
	end
	for index = write + 1, length do
		list[index] = nil :: any
	end
end

-- Ô đích đầu tiên khi người chơi thả vào một chỗ mà không chỉ ô (toKey nil): gộp được thì gộp, rồi ô trống.
local function firstTarget(ctx: Context, place: string, stack: Stack, def: ItemDef): any
	if place == "equip" then
		local slots = Inventory.slotsFor(def.kind)
		for _, slot in slots do
			if ctx.inv.equipment[slot] == nil then
				return slot
			end
		end
		return slots[1]
	elseif place == "container" then
		local list = ctx.container :: { Stack }
		if def.stack > 1 then
			for index, other in list do
				if other ~= stack and Inventory.canMerge(other, stack) and other.count < def.stack then
					return index
				end
			end
		end
		return #list + 1
	end
	local limit = if place == "safe" then ctx.safeCells else Inventory.cellCount(ctx.inv, ctx.defs, ctx.baseCells)
	local list = if place == "safe" then ctx.inv.safe else ctx.inv.cells
	if def.stack > 1 then
		for index = 1, limit do
			local other = list[index]
			if other and other ~= stack and Inventory.canMerge(other, stack) and other.count < def.stack then
				return index
			end
		end
	end
	for index = 1, limit do
		if list[index] == nil then
			return index
		end
	end
	return nil
end

-- Chuyển món ở (from, key) sang (to, toKey). toKey nil = chỗ hợp lệ đầu tiên của `to`.
-- Trả về true nếu có đồ được chuyển.
function InventoryMove.move(ctx: Context, from: string, key: any, to: string, toKey: any): boolean
	local stack = get(ctx, from, key)
	if stack == nil then
		return false
	end
	local def = ctx.defs[stack.id]
	if def == nil then
		return false
	end
	if toKey == nil then
		toKey = firstTarget(ctx, to, stack, def)
		if toKey == nil then
			return false
		end
	end
	if from == to and key == toKey then
		return false
	end
	if not accepts(ctx, to, toKey, def) then
		return false
	end
	local length = if ctx.container then #(ctx.container :: { Stack }) else 0
	local target = get(ctx, to, toKey)

	-- Gộp chồng.
	if target and def.stack > 1 and Inventory.canMerge(target, stack) then
		local moved = math.min(def.stack - target.count, stack.count)
		if moved <= 0 then
			return false
		end
		target.count += moved
		stack.count -= moved
		if stack.count == 0 then
			set(ctx, from, key, nil)
			compact(ctx, length)
		end
		return true
	end

	-- Đổi chỗ (hoặc chuyển vào chỗ trống).
	if target then
		local targetDef = ctx.defs[target.id]
		if targetDef == nil or not accepts(ctx, from, key, targetDef) then
			return false
		end
	end
	set(ctx, to, toKey, stack)
	set(ctx, from, key, target)
	if not cellsFit(ctx) then
		set(ctx, from, key, stack)
		set(ctx, to, toKey, target)
		return false
	end
	compact(ctx, math.max(length, if to == "container" then toKey else 0))
	return true
end

-- Tách thẳng vào một ô chỉ định (Ctrl + kéo, bản vẽ GĐ1.6 bản 1): ô trống thì thành chồng mới (uid mới),
-- ô có chồng cùng loại thì gộp vào (vượt giới hạn chồng thì không tách). Ô trang bị không nhận.
local function splitInto(ctx: Context, stack: Stack, count: number, to: string, toKey: any): boolean
	local def = ctx.defs[stack.id]
	if def == nil or to == "equip" or not accepts(ctx, to, toKey, def) then
		return false
	end
	if to == "cell" and toKey > Inventory.cellCount(ctx.inv, ctx.defs, ctx.baseCells) then
		return false
	end
	local target = get(ctx, to, toKey)
	if target == stack then
		return false
	end
	if target then
		if not Inventory.canMerge(target, stack) or target.count + count > def.stack then
			return false
		end
		stack.count -= count
		target.count += count
		return true
	end
	local part = Inventory.copyStack(stack)
	part.uid = Inventory.newUid()
	part.count = count
	stack.count -= count
	if to == "container" then
		-- Vật chứa là mảng liền: ô trống chỉ có thể là ô ngay sau món cuối.
		table.insert(ctx.container :: { Stack }, part)
	else
		set(ctx, to, toKey, part)
	end
	return true
end

-- Tách `count` đơn vị khỏi chồng ở (from, key) thành một chồng mới (uid mới) ở ô trống đầu tiên cùng chỗ.
-- Vật chứa: chồng mới nằm ngay sau chồng cũ. Có `to` thì tách thẳng vào (to, toKey) (splitInto).
-- Trả về true nếu tách được.
function InventoryMove.split(ctx: Context, from: string, key: any, count: any, to: string?, toKey: any): boolean
	if from == "equip" or not isIndex(count) then
		return false
	end
	local stack = get(ctx, from, key)
	if stack == nil or count >= stack.count then
		return false
	end
	if to ~= nil then
		return splitInto(ctx, stack, count, to, toKey)
	end
	local part = Inventory.copyStack(stack)
	part.uid = Inventory.newUid()
	part.count = count
	if from == "container" then
		stack.count -= count
		table.insert(ctx.container :: { Stack }, key + 1, part)
		return true
	end
	local limit = if from == "safe" then ctx.safeCells else Inventory.cellCount(ctx.inv, ctx.defs, ctx.baseCells)
	local list = if from == "safe" then ctx.inv.safe else ctx.inv.cells
	for index = 1, limit do
		if list[index] == nil then
			stack.count -= count
			list[index] = part
			return true
		end
	end
	return false
end

-- Chỗ đích của thao tác chuyển nhanh, theo luật TẠM ở đầu file. nil = không có chỗ.
function InventoryMove.quickTarget(ctx: Context, from: string, key: any): (string?, any)
	local stack = get(ctx, from, key)
	local def = if stack then ctx.defs[stack.id] else nil
	if stack == nil or def == nil then
		return nil, nil
	end
	if from == "container" then
		for _, slot in Inventory.slotsFor(def.kind) do
			if ctx.inv.equipment[slot] == nil then
				return "equip", slot
			end
		end
		return "cell", nil
	end
	if ctx.container ~= nil then
		return "container", nil
	end
	if from == "cell" then
		for _, slot in Inventory.slotsFor(def.kind) do
			if ctx.inv.equipment[slot] == nil then
				return "equip", slot
			end
		end
		if Inventory.safeAllows(def) then
			return "safe", nil
		end
		return nil, nil
	end
	return "cell", nil
end

-- Chuyển nhanh một món. Từ vật chứa vào balo thì gộp hết những chồng gộp được (như nhặt).
-- Trả về true nếu có đồ được chuyển.
function InventoryMove.quickMove(ctx: Context, from: string, key: any): boolean
	local to, toKey = InventoryMove.quickTarget(ctx, from, key)
	if to == nil then
		return false
	end
	if from == "container" and to == "cell" then
		local list = ctx.container :: { Stack }
		return Inventory.takeFrom(list, key, ctx.inv, ctx.defs, ctx.baseCells) > 0
	end
	if to == "cell" or to == "safe" then
		-- Gộp vào mọi chồng cùng loại trước, phần còn lại vào ô trống.
		local moved = false
		while true do
			local stack = get(ctx, from, key)
			if stack == nil or not InventoryMove.move(ctx, from, key, to, nil) then
				break
			end
			moved = true
			if get(ctx, from, key) ~= stack then
				break
			end
		end
		return moved
	end
	return InventoryMove.move(ctx, from, key, to, toKey)
end

return InventoryMove
