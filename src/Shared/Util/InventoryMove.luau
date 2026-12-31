--!strict
-- Chuyển đồ trong túi đồ đầy đủ (GĐ1.1, D-012, D-026): kéo thả giữa mọi chỗ, tách chồng, chuyển nhanh.
-- Logic thuần, không cần engine, test bằng Lune (tests/InventoryMove.spec.luau). Server gọi trong
-- TransactionService.run; mọi hàm giữ đúng tổng số đồ (đồ chỉ chuyển chỗ, lỗi P0 nếu sai).
--
-- Chỗ (khớp Remote MoveItem, SplitStack, QuickMove):
--   "cell" ô balo (key 1..số ô), "safe" ô an toàn (key 1..safeCells), "equip" ô trang bị (key EquipSlot),
--   "quick" ngăn dùng nhanh (key 1..Inventory.quickCount, hợp đồng v5: ngăn chứa đồ thật như ô balo, D-085),
--   "container" vật đang mở (key 1..#container, theo thứ tự trong ContainerView).
-- Vật đang mở có hai dạng (hợp đồng GĐ2.0):
--   * Mảng liền (vật chứa trong trận, rương đồ rơi): không có ô trống, lấy món ra thì các món sau dồn lên.
--   * Lưới ô cố định (`containerCells`, rương kho D-012): key là số ô 1..containerCells, có ô trống, món nằm
--     yên ở ô của nó như ô balo, đầy thì không cất thêm được.
--   `containerTakeOnly` (hòm nhận đồ D-018): chỉ lấy ra, không cất vào, không tách chồng bên trong.
--   "rack" giá treo bộ đồ đang mở (hợp đồng GĐ2.0, D-089, bản vẽ GĐ2.6 bản 2): key là tên ô trong RACK_SLOTS.
--   Giá là một túi đồ (`ctx.rack`): sáu ô trang bị, đồ trong balo trên giá ở `cells` (ô > baseCells) và đồ
--   trong các ngăn túi đeo ngực thêm ở `quick` (ngăn > quickSlots). Đồ bên trong chỉ để xem, không có chỗ
--   kéo riêng; balo hay túi đeo ngực còn đồ bên trong thì không lấy riêng khỏi giá được (đổi cả bộ bằng
--   RackWear). Ô giá không tách chồng.
-- Luật:
--   * Thả lên món cùng loại xếp chồng được thì gộp tới giới hạn chồng, phần thừa ở lại chỗ cũ.
--   * Thả lên món khác thì đổi chỗ hai món, chỉ khi cả hai món hợp chỗ mới của mình.
--   * Ô trang bị nhận đúng nhóm đồ; ô an toàn không nhận món trang bị và đèn (D-012, D-020, D-037).
--   * Sau khi chuyển, mọi món trong ô balo phải nằm trong số ô của balo đang đeo (đổi, tháo balo).
--   * Tháo hay đổi túi đeo ngực: đồ ở ngăn thừa sang ô balo trống, không đủ chỗ thì không chuyển (D-087 T7).
--   * Không hợp lệ thì không đổi gì và trả về false.
-- Chuyển nhanh (D-026; luật trong phiếu GĐ1.1 và bản vẽ GĐ1.6 bản 1b khung 4, bản 6 ô 3, Tuán duyệt 20/12):
--   vật đang mở -> người (vào ô trang bị nếu trống, rồi balo); người -> vật đang mở khi có vật đang mở;
--   không có vật đang mở: ô balo -> ô trang bị trống hợp món; món dùng được (usable) -> ngăn dùng nhanh trống
--   đầu tiên theo phím 4 đến 0, hết ngăn thì nằm yên và báo "bag.quick_full"; món khác -> ô an toàn;
--   ô an toàn, ngăn dùng nhanh và ô trang bị -> balo. Chuyển nhanh không bao giờ vứt đồ.

local Types = require("../Contracts/Types")
local Inventory = require("./Inventory")

type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Defs = { [string]: ItemDef }

export type Place = "cell" | "safe" | "equip" | "quick" | "container" | "rack"

export type Context = {
	inv: Types.Inventory,
	defs: Defs,
	baseCells: number,
	safeCells: number,
	container: { Stack }?, -- vật đang mở; nil nếu không mở gì
	containerCells: number?, -- có số: vật đang mở là lưới ô cố định (rương kho), bảng thưa khóa 1..containerCells
	containerTakeOnly: boolean?, -- true: chỉ lấy ra (hòm nhận đồ)
	rack: Types.Inventory?, -- giá treo đang mở (D-089); nil nếu không mở giá
}

local InventoryMove = {}

-- Ô của giá treo (bản vẽ GĐ2.6 bản 2a, Tuán duyệt 22/12): dao và ô an toàn không lên giá.
local RACK_SLOTS: { string } = { "head", "armor", "rig", "backpack", "gun1", "gun2" }
table.freeze(RACK_SLOTS)
InventoryMove.RACK_SLOTS = RACK_SLOTS

-- Món dùng được bằng phím dùng nhanh: có tác dụng dùng (đồ y tế, đồ ăn uống) hoặc là đồ sửa giáp.
-- Món dùng được (có nút Dùng): đồ y tế, ăn uống (def.use), đồ sửa giáp (def.repair), đèn pin cầm tay (kind "light",
-- Dùng là cầm lên tay; mũ có đèn là đồ đội đầu nên không tính). Đạn không tính: thay đạn lấy cả đạn trong balo.
local function usable(def: ItemDef): boolean
	return def.use ~= nil or def.repair ~= nil or def.kind == "throwable"
end
InventoryMove.usable = usable

local function isIndex(key: any): boolean
	return type(key) == "number" and key >= 1 and key == math.floor(key)
end

local function get(ctx: Context, place: string, key: any): Stack?
	if place == "cell" and isIndex(key) then
		return ctx.inv.cells[key]
	elseif place == "safe" and isIndex(key) then
		return ctx.inv.safe[key]
	elseif place == "quick" and isIndex(key) then
		return ctx.inv.quick[key]
	elseif place == "equip" and type(key) == "string" then
		return ctx.inv.equipment[key]
	elseif place == "container" and isIndex(key) and ctx.container then
		return ctx.container[key]
	elseif place == "rack" and type(key) == "string" and ctx.rack then
		return ctx.rack.equipment[key]
	end
	return nil
end

local function set(ctx: Context, place: string, key: any, stack: Stack?)
	if place == "cell" then
		ctx.inv.cells[key] = stack :: any
	elseif place == "safe" then
		ctx.inv.safe[key] = stack :: any
	elseif place == "quick" then
		ctx.inv.quick[key] = stack :: any
	elseif place == "equip" then
		ctx.inv.equipment[key] = stack :: any
	elseif place == "container" then
		local list = ctx.container :: { Stack }
		list[key] = stack :: any
	elseif place == "rack" then
		local rack = ctx.rack :: Types.Inventory
		rack.equipment[key] = stack :: any
	end
end

-- Chỗ này có nhận món `def` không (chưa xét số ô balo, xét sau khi chuyển).
local function accepts(ctx: Context, place: string, key: any, def: ItemDef, stack: Stack): boolean
	if place == "cell" then
		return isIndex(key)
	elseif place == "safe" then
		return isIndex(key) and key <= ctx.safeCells and Inventory.safeAllows(def, stack)
	elseif place == "quick" then
		return isIndex(key) and key <= Inventory.quickCount(ctx.inv, ctx.defs)
	elseif place == "equip" then
		return type(key) == "string" and table.find(Inventory.slotsFor(def.kind), key) ~= nil
	elseif place == "container" then
		-- Giá đang mở thì không có vật chứa: giá là chỗ duy nhất bên ngoài túi.
		if ctx.container == nil or ctx.rack ~= nil or ctx.containerTakeOnly or not isIndex(key) then
			return false
		end
		if ctx.containerCells then
			return key <= ctx.containerCells
		end
		return key <= #(ctx.container :: { Stack }) + 1
	elseif place == "rack" then
		return ctx.rack ~= nil
			and type(key) == "string"
			and table.find(RACK_SLOTS, key) ~= nil
			and table.find(Inventory.slotsFor(def.kind), key) ~= nil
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

-- Đồ bên trong giá vẫn nằm trong balo và túi đeo ngực đang treo trên giá (không lấy riêng món còn đồ).
local function rackFits(ctx: Context): boolean
	local rack = ctx.rack
	if rack == nil then
		return true
	end
	local cells = Inventory.cellCount(rack, ctx.defs, ctx.baseCells)
	for index in rack.cells do
		if index > cells then
			return false
		end
	end
	local quick = Inventory.quickCount(rack, ctx.defs)
	for index in rack.quick do
		if index > quick then
			return false
		end
	end
	return true
end

-- Vật chứa là mảng liền: bỏ các lỗ sau khi chuyển.
local function compact(ctx: Context, length: number)
	local list = ctx.container
	if list == nil or ctx.containerCells then
		return -- lưới ô cố định: món nằm yên ở ô của nó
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

-- Số ô và bảng ô của một chỗ trong túi: ô balo, ô an toàn hay ngăn dùng nhanh.
local function limitOf(ctx: Context, place: string): (number, { [number]: Stack })
	if place == "safe" then
		return ctx.safeCells, ctx.inv.safe
	elseif place == "quick" then
		return Inventory.quickCount(ctx.inv, ctx.defs), ctx.inv.quick
	end
	return Inventory.cellCount(ctx.inv, ctx.defs, ctx.baseCells), ctx.inv.cells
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
		local list = ctx.container
		if list == nil then
			return nil
		end
		local cells = ctx.containerCells
		if cells then
			if def.stack > 1 then
				for index = 1, cells do
					local other = list[index]
					if other and other ~= stack and Inventory.canMerge(other, stack) and other.count < def.stack then
						return index
					end
				end
			end
			for index = 1, cells do
				if list[index] == nil then
					return index
				end
			end
			return nil -- rương đầy
		end
		if def.stack > 1 then
			for index, other in list do
				if other ~= stack and Inventory.canMerge(other, stack) and other.count < def.stack then
					return index
				end
			end
		end
		return #list + 1
	end
	local limit, list = limitOf(ctx, place)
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
	if not accepts(ctx, to, toKey, def, stack) then
		return false
	end
	local length = if ctx.container and not ctx.containerCells then #(ctx.container :: { Stack }) else 0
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
		if targetDef == nil or not accepts(ctx, from, key, targetDef, target) then
			return false
		end
	end
	set(ctx, to, toKey, stack)
	set(ctx, from, key, target)
	local rigChanged = (to == "equip" and toKey == "rig") or (from == "equip" and key == "rig")
	if
		-- Túi đeo ngực kéo vào ngăn của chính nó: tháo ra thì ngăn đó không còn.
		(rigChanged and to == "quick" and toKey > Inventory.quickCount(ctx.inv, ctx.defs))
		or not cellsFit(ctx)
		or not rackFits(ctx)
		or (rigChanged and not Inventory.fitQuick(ctx.inv, ctx.defs, ctx.baseCells))
	then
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
	if def == nil or to == "equip" or to == "rack" or not accepts(ctx, to, toKey, def, stack) then
		return false
	end
	if (to == "cell" or to == "quick") and toKey > (limitOf(ctx, to)) then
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
	if to == "container" and not ctx.containerCells then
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
	if from == "equip" or from == "rack" or not isIndex(count) then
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
		if ctx.containerTakeOnly then
			return false
		end
		local cells = ctx.containerCells
		if cells then
			local grid = ctx.container :: { Stack }
			for index = 1, cells do
				if grid[index] == nil then
					stack.count -= count
					grid[index] = part
					return true
				end
			end
			return false
		end
		stack.count -= count
		table.insert(ctx.container :: { Stack }, key + 1, part)
		return true
	end
	local limit, list = limitOf(ctx, from)
	for index = 1, limit do
		if list[index] == nil then
			stack.count -= count
			list[index] = part
			return true
		end
	end
	return false
end

-- Chỗ đích của thao tác chuyển nhanh, theo luật ở đầu file: (chỗ, khóa, lý do). Chỗ nil = không có chỗ; lý do là
-- khóa chuỗi để màn báo cho người chơi (hiện chỉ có "bag.quick_full"), nil thì không báo gì.
function InventoryMove.quickTarget(ctx: Context, from: string, key: any): (string?, any, string?)
	local stack = get(ctx, from, key)
	local def = if stack then ctx.defs[stack.id] else nil
	if stack == nil or def == nil then
		return nil, nil, nil
	end
	if from == "container" or from == "rack" then
		for _, slot in Inventory.slotsFor(def.kind) do
			if ctx.inv.equipment[slot] == nil then
				return "equip", slot, nil
			end
		end
		return "cell", nil, nil
	end
	-- Giá đang mở: món hợp một ô trống của giá thì lên giá; món khác theo luật thường.
	if ctx.rack ~= nil then
		for _, slot in Inventory.slotsFor(def.kind) do
			if table.find(RACK_SLOTS, slot) and ctx.rack.equipment[slot] == nil then
				return "rack", slot, nil
			end
		end
	end
	if ctx.container ~= nil and ctx.rack == nil and not ctx.containerTakeOnly then
		return "container", nil, nil
	end
	if from == "cell" then
		for _, slot in Inventory.slotsFor(def.kind) do
			if ctx.inv.equipment[slot] == nil then
				return "equip", slot, nil
			end
		end
		-- Món dùng được vào ngăn trống đầu tiên theo phím 4 đến 0; hết ngăn thì nằm yên và báo ngăn đầy
		-- (bản vẽ GĐ1.6 bản 6 ô 3, Tuán chốt 20/12). Không tự vào ô an toàn.
		if usable(def) then
			if firstTarget(ctx, "quick", stack, def) ~= nil then
				return "quick", nil, nil
			end
			return nil, nil, "bag.quick_full"
		end
		if Inventory.safeAllows(def, stack) then
			return "safe", nil, nil
		end
		return nil, nil, nil
	end
	return "cell", nil, nil
end

-- Lấy món ở ô `key` của vật đang mở vào người như nhặt (gộp chồng, rồi ô trống). Trả về số đơn vị đã chuyển.
-- Mảng liền: món sau dồn lên. Lưới ô cố định: ô đó trống đi, các món khác nằm yên.
function InventoryMove.take(ctx: Context, key: any): number
	local list = ctx.container
	if list == nil or not isIndex(key) then
		return 0
	end
	if not ctx.containerCells then
		return Inventory.takeFrom(list, key, ctx.inv, ctx.defs, ctx.baseCells)
	end
	local stack = list[key]
	if stack == nil then
		return 0
	end
	local moved, placed = Inventory.insert(ctx.inv, ctx.defs, ctx.baseCells, stack, true)
	if placed or stack.count <= 0 then
		list[key] = nil :: any
	end
	return moved
end

-- Lấy hết những gì vừa từ vật đang mở. Trả về tổng số đơn vị đã chuyển.
function InventoryMove.takeAll(ctx: Context): number
	local list = ctx.container
	if list == nil then
		return 0
	end
	local cells = ctx.containerCells
	if not cells then
		return Inventory.takeAll(list, ctx.inv, ctx.defs, ctx.baseCells)
	end
	local total = 0
	for index = 1, cells do
		total += InventoryMove.take(ctx, index)
	end
	return total
end

-- Cất món ở (from, key) trên người vào vật đang mở: gộp chồng rồi ô trống đầu tiên.
-- Lưới ô đầy hoặc vật chỉ lấy ra thì không cất, trả về false.
function InventoryMove.put(ctx: Context, from: string, key: any): boolean
	local list = ctx.container
	if list == nil or ctx.rack ~= nil or ctx.containerTakeOnly or from == "container" then
		return false
	end
	if not ctx.containerCells then
		return Inventory.putInto(list, ctx.inv, ctx.defs, ctx.baseCells, from, key)
	end
	local moved = false
	while true do
		local stack = get(ctx, from, key)
		if stack == nil or not InventoryMove.move(ctx, from, key, "container", nil) then
			break
		end
		moved = true
		if get(ctx, from, key) ~= stack then
			break
		end
	end
	return moved
end

-- Chuyển nhanh một món. Từ vật chứa vào balo thì gộp hết những chồng gộp được (như nhặt).
-- Trả về true nếu có đồ được chuyển.
function InventoryMove.quickMove(ctx: Context, from: string, key: any): boolean
	local to, toKey = InventoryMove.quickTarget(ctx, from, key)
	if to == nil then
		return false
	end
	if from == "container" and to == "cell" then
		return InventoryMove.take(ctx, key) > 0
	end
	if to == "cell" or to == "safe" or to == "quick" then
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
