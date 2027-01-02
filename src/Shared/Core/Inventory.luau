--!strict
-- Logic túi đồ thuần (kế hoạch A6), không cần engine, test bằng Lune (tests/Inventory.spec.luau).
-- Server giữ bản gốc và chỉ sửa túi đồ qua các hàm ở đây. Mọi hàm giữ đúng tổng số đồ:
-- đồ chỉ chuyển chỗ, không tự mất, không tự sinh (lỗi P0 nếu sai).
--
-- Luật (D-009, D-012, D-020 và kế hoạch A6):
--   * Mỗi món một ô, riêng súng lớn 2 ô liền nhau (D-178, Shared/Core/Grid); đồ xếp chồng tới `stack` của nó (đạn 120). Chỉ gộp chồng khi cùng id và cùng
--     mác khóa (hợp đồng v3).
--   * Số ô = ô gốc + ô của balo đang đeo. Trọng lượng không chặn nhặt (quá tải chỉ làm chậm).
--   * Trang bị: balo, 2 ô súng, cận chiến, giáp thân, 1 ô đội đầu.
--   * Ô an toàn (D-012): ngăn riêng dưới balo, không chứa món trang bị (vũ khí, giáp, balo, mũ, đèn, túi ngực).
--   * Ngăn dùng nhanh (D-084 đến D-087, hợp đồng v5): ngăn chứa đồ thật như ô balo. Số ngăn = ô cố định
--     (Config/Inventory.quickSlots) cộng ngăn của túi đeo ngực đang đeo. Tính vào trọng lượng; chết thì mất.
--     Tháo hay đổi sang túi ít ngăn hơn: đồ ở ngăn thừa sang ô balo trống, không đủ chỗ thì không cho (T7).
--     Nhặt đồ không tự vào ngăn dùng nhanh (TẠM): người chơi tự kéo vào.
--   * Mỗi món là một bản ghi có uid (hợp đồng v3). Chuyển chỗ giữ uid; tạo mới hay tách chồng lấy uid
--     mới từ `Inventory.newUid` (server đặt nguồn uid lúc khởi động, test dùng bộ đếm).

local Config = require("../Config/Inventory")
local AttachmentItems = require("../Data/ItemGroups/AttachmentItems")
local Types = require("../Contracts/Types")
local Grid = require("./Grid")

type Inventory = Types.Inventory
type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Defs = { [string]: ItemDef }

local Inventory = {}
local EMPTY_ATTACHMENTS: { [string]: Types.MountedAttachment } = {}

Inventory.EQUIP_SLOTS = table.freeze({ "backpack", "gun1", "gun2", "melee", "armor", "head", "rig" })

-- Ô trang bị của từng nhóm đồ. Nhóm không có trong bảng thì không trang bị được.
local SLOTS_BY_KIND: { [string]: { string } } = {
	backpack = { "backpack" },
	gun = { "gun1", "gun2" },
	melee = { "melee" },
	armor = { "armor" },
	helmet = { "head" },
	headgear = { "head" },
	rig = { "rig" },
}

-- Nhóm đồ không được nằm trong ô an toàn (D-012, D-020, D-037, D-087): món trang bị, đèn, túi đeo ngực.
local NOT_IN_SAFE: { [string]: boolean } = {
	gun = true,
	melee = true,
	backpack = true,
	armor = true,
	helmet = true,
	headgear = true,
	light = true,
	rig = true,
}

local uidCounter = 0
local uidSource: () -> string = function(): string
	uidCounter += 1
	return `test{uidCounter}`
end

-- Server gọi một lần lúc khởi động với nguồn uid không trùng giữa các server (ví dụ GUID).
function Inventory.setUidSource(source: () -> string)
	uidSource = source
end

function Inventory.newUid(): string
	return uidSource()
end

function Inventory.new(): Inventory
	return { equipment = {}, cells = {}, safe = {}, quick = {} }
end

function Inventory.slotsFor(kind: string): { string }
	return SLOTS_BY_KIND[kind] or {}
end

function Inventory.safeAllows(def: ItemDef, stack: Stack?): boolean
	return not NOT_IN_SAFE[def.kind] and def.kind ~= "quest" and (not stack or stack.lock ~= "quest")
end

function Inventory.gunCandidate(inv: Inventory, uid: string): Stack?
	for _, stack in inv.equipment do
		if stack.uid == uid then
			return stack
		end
	end
	for _, stack in inv.cells do
		if stack.uid == uid then
			return stack
		end
	end
	return nil
end

-- Hai món có gộp chung một chồng được không (chưa xét giới hạn chồng).
function Inventory.canMerge(a: Stack, b: Stack): boolean
	return a.id == b.id and a.lock == b.lock and a.quest == b.quest
end

-- Bản ghi mới, uid mới. Món có độ bền thì độ bền đầy.
function Inventory.newStack(def: ItemDef, count: number, mag: number?): Stack
	return {
		uid = Inventory.newUid(),
		id = def.id,
		count = count,
		mag = mag,
		durability = def.durability,
		maxDurability = def.durability,
	}
end

function Inventory.copyStack(stack: Stack): Stack
	local attachments: { [string]: Types.MountedAttachment }? = nil
	if type(stack.attachments) == "table" then
		local copied: { [string]: Types.MountedAttachment } = {}
		for slot, part in stack.attachments do
			if
				type(slot) == "string"
				and type(part) == "table"
				and type(part.id) == "string"
				and type(part.uid) == "string"
			then
				copied[slot] = { uid = part.uid, id = part.id }
			end
		end
		attachments = copied
	end
	return {
		uid = stack.uid,
		id = stack.id,
		count = stack.count,
		mag = stack.mag,
		magAmmo = stack.magAmmo,
		magLock = stack.magLock,
		durability = stack.durability,
		maxDurability = stack.maxDurability,
		lock = stack.lock,
		quest = stack.quest,
		ammoPick = stack.ammoPick,
		fireMode = stack.fireMode,
		rot = stack.rot,
		attachments = attachments,
		points = stack.points,
	}
end
local copyStack = Inventory.copyStack

-- Bản sao sâu, để gửi cho client hoặc thử trước khi sửa.
function Inventory.clone(inv: Inventory): Inventory
	local result = Inventory.new()
	for slot, stack in inv.equipment do
		result.equipment[slot] = copyStack(stack)
	end
	for index, stack in inv.cells do
		result.cells[index] = copyStack(stack)
	end
	for index, stack in inv.safe do
		result.safe[index] = copyStack(stack)
	end
	for index, stack in inv.quick do
		result.quick[index] = copyStack(stack)
	end
	return result
end

-- Số ngăn dùng nhanh: ô cố định cộng ngăn của túi đeo ngực đang đeo (D-086, D-087), tối đa quickMax.
function Inventory.quickCount(inv: Inventory, defs: Defs): number
	local rig = inv.equipment.rig
	local def = if rig then defs[rig.id] else nil
	return math.min(Config.quickSlots + (if def and def.pouches then def.pouches else 0), Config.quickMax)
end

-- Sau khi tháo hay đổi túi đeo ngực: đồ ở ngăn thừa (ngoài số ngăn mới) sang ô balo trống, theo thứ tự
-- (D-087 T7, không món nào rơi ra đất). Không đủ ô trống thì không đổi gì và trả về false.
function Inventory.fitQuick(inv: Inventory, defs: Defs, baseCells: number): boolean
	local count = Inventory.quickCount(inv, defs)
	local extra: { number } = {}
	for index in inv.quick do
		if index > count then
			table.insert(extra, index)
		end
	end
	if #extra == 0 then
		return true
	end
	table.sort(extra)
	-- Ngăn dùng nhanh chỉ giữ món 1 ô (D-178) nên mỗi món cần một ô trống.
	local free: { number } = {}
	local map = Grid.map(inv.cells, defs, Grid.BAG)
	for index = 1, Inventory.cellCount(inv, defs, baseCells) do
		if #free == #extra then
			break
		end
		if map[index] == nil then
			table.insert(free, index)
		end
	end
	if #free < #extra then
		return false
	end
	for order, index in extra do
		inv.cells[free[order]] = inv.quick[index]
		inv.quick[index] = nil
	end
	return true
end

-- Số ô dùng được.
function Inventory.cellCount(inv: Inventory, defs: Defs, baseCells: number): number
	local bag = inv.equipment.backpack
	local def = if bag then defs[bag.id] else nil
	return baseCells + (if def and def.cells then def.cells else 0)
end

-- Sức mang (kg).
function Inventory.capacity(inv: Inventory, defs: Defs, baseCapacity: number): number
	local bag = inv.equipment.backpack
	local def = if bag then defs[bag.id] else nil
	return baseCapacity + (if def and def.capacity then def.capacity else 0)
end

-- Hệ số thể lực tốn khi lăn và chạy nhanh của balo đang đeo (1 khi không đeo hay balo cân bằng).
function Inventory.staminaMul(inv: Inventory, defs: Defs): number
	local bag = inv.equipment.backpack
	local def = if bag then defs[bag.id] else nil
	return if def and def.staminaMul then def.staminaMul else 1
end

-- Tổng trọng lượng mang theo (cả đồ đang trang bị).
function Inventory.weight(inv: Inventory, defs: Defs): number
	local total = 0
	local function add(stack: Stack)
		local def = defs[stack.id]
		if def then
			total += def.weight * stack.count
		end
		for _, attached in stack.attachments or EMPTY_ATTACHMENTS do
			local part = defs[attached.id]
			total += if part then part.weight else 0
		end
	end
	for _, stack in inv.equipment do
		add(stack)
	end
	for _, stack in inv.cells do
		add(stack)
	end
	for _, stack in inv.safe do
		add(stack)
	end
	for _, stack in inv.quick do
		add(stack)
	end
	return total
end

-- Tổng giá trị (màn tổng kết A7).
function Inventory.value(inv: Inventory, defs: Defs): number
	local total = 0
	local lists: { { [any]: Stack } } = { inv.equipment, inv.cells, inv.safe, inv.quick }
	for _, list in lists do
		for _, stack in list do
			local def = defs[stack.id]
			if def then
				total += def.value * stack.count
			end
		end
	end
	return total
end

-- Đồ mang theo để dùng: ô balo theo thứ tự ô, rồi ngăn dùng nhanh theo thứ tự ngăn (không gồm trang bị,
-- ô an toàn). Mảng mới mỗi lần gọi. Dùng chỗ này thay cho `inv.cells` khi tìm đạn, đồ dùng, đồ sửa
-- (thiết kế mục 3: thay đạn lấy cả đạn trong ngăn dùng nhanh).
function Inventory.carried(inv: Inventory): { Stack }
	local result: { Stack } = {}
	for _, list in { inv.cells, inv.quick } do
		local keys: { number } = {}
		for index in list do
			table.insert(keys, index)
		end
		table.sort(keys)
		for _, index in keys do
			table.insert(result, list[index])
		end
	end
	return result
end

-- Số lượng một loại đồ trong ô balo và ngăn dùng nhanh (không tính trang bị, ô an toàn).
function Inventory.countOf(inv: Inventory, id: string): number
	local total = 0
	for _, list in { inv.cells, inv.quick } do
		for _, stack in list do
			if stack.id == id then
				total += stack.count
			end
		end
	end
	return total
end

-- Số đạn của một loại đạn trong ô balo và ngăn dùng nhanh (D-020: súng nạp mọi món đạn cùng loại).
function Inventory.ammoCount(inv: Inventory, defs: Defs, ammoType: string): number
	local total = 0
	for _, list in { inv.cells, inv.quick } do
		for _, stack in list do
			local def = defs[stack.id]
			if def and def.kind == "ammo" and def.ammoType == ammoType then
				total += stack.count
			end
		end
	end
	return total
end

-- Món đạn để nạp: ưu tiên `preferred` (món đang nằm trong băng) nếu còn, không thì món cùng loại
-- ở ô có số nhỏ nhất. Đổi cấp đạn (GĐ1.2) sẽ thay hàm chọn này.
function Inventory.pickAmmo(inv: Inventory, defs: Defs, ammoType: string, preferred: string?): string?
	if preferred and Inventory.countOf(inv, preferred) > 0 then
		local def = defs[preferred]
		if def and def.ammoType == ammoType then
			return preferred
		end
	end
	for _, stack in Inventory.carried(inv) do
		local def = defs[stack.id]
		if def and def.kind == "ammo" and def.ammoType == ammoType then
			return stack.id
		end
	end
	return nil
end

-- Mọi bản ghi trên người: trang bị, ô balo, ô an toàn, ngăn dùng nhanh.
function Inventory.each(inv: Inventory, callback: (Stack, string, any) -> ())
	for slot, stack in inv.equipment do
		callback(stack, "equip", slot)
	end
	for index, stack in inv.cells do
		callback(stack, "cell", index)
	end
	for index, stack in inv.safe do
		callback(stack, "safe", index)
	end
	for index, stack in inv.quick do
		callback(stack, "quick", index)
	end
end

-- Tổng số mỗi loại đồ, gồm cả trang bị và ô an toàn (kiểm không mất, không nhân đôi).
function Inventory.totals(inv: Inventory): { [string]: number }
	local result: { [string]: number } = {}
	Inventory.each(inv, function(stack: Stack)
		result[stack.id] = (result[stack.id] or 0) + stack.count
		for _, attached in stack.attachments or EMPTY_ATTACHMENTS do
			result[attached.id] = (result[attached.id] or 0) + 1
		end
	end)
	return result
end

local function equipSlotFor(inv: Inventory, def: ItemDef): string?
	for _, slot in Inventory.slotsFor(def.kind) do
		if inv.equipment[slot] == nil then
			return slot
		end
	end
	return nil
end

-- Thêm đồ vào túi. Trả về số đã thêm được (có thể ít hơn `count` khi hết ô).
-- `autoEquip`: súng, dao, balo vào thẳng ô trang bị nếu ô đó trống.
function Inventory.add(
	inv: Inventory,
	defs: Defs,
	baseCells: number,
	id: string,
	count: number,
	mag: number?,
	autoEquip: boolean?
): number
	local def = defs[id]
	if def == nil or count <= 0 or count ~= math.floor(count) then
		return 0
	end
	local remaining = count

	if autoEquip and def.stack == 1 then
		local slot = equipSlotFor(inv, def)
		if slot then
			inv.equipment[slot] = Inventory.newStack(def, 1, mag)
			remaining -= 1
			if remaining == 0 then
				return count
			end
		end
	end

	local cells = Inventory.cellCount(inv, defs, baseCells)
	if def.stack > 1 then
		for index = 1, cells do
			local stack = inv.cells[index]
			if stack and stack.id == id and stack.lock == nil and stack.quest == nil and stack.count < def.stack then
				local room = def.stack - stack.count
				local moved = math.min(room, remaining)
				stack.count += moved
				remaining -= moved
				if remaining == 0 then
					return count
				end
			end
		end
	end
	while remaining > 0 do
		local index, rot = Grid.find(inv.cells, defs, Grid.BAG, cells, def)
		if index == nil then
			break
		end
		local moved = math.min(def.stack, remaining)
		local stack = Inventory.newStack(def, moved, if def.stack == 1 then mag else nil)
		stack.rot = rot
		inv.cells[index] = stack
		remaining -= moved
	end
	return count - remaining
end

-- Đưa một bản ghi có sẵn (từ vật chứa, đất...) vào túi, giữ uid của nó.
-- Gộp vào chồng cùng loại trước, phần còn lại đặt nguyên bản ghi vào một ô trống.
-- Trả về (số đã chuyển, bản ghi có được đặt vào túi không). Sau khi gọi, `stack.count` là phần còn lại
-- nếu bản ghi không được đặt vào túi; bản ghi đã đặt vào túi thì nằm trong túi.
function Inventory.insert(
	inv: Inventory,
	defs: Defs,
	baseCells: number,
	stack: Stack,
	autoEquip: boolean?
): (number, boolean)
	local def = defs[stack.id]
	if def == nil or stack.count <= 0 or stack.count ~= math.floor(stack.count) or stack.count > def.stack then
		return 0, false
	end
	local total = stack.count
	if autoEquip and def.stack == 1 then
		local slot = equipSlotFor(inv, def)
		if slot then
			stack.rot = nil
			inv.equipment[slot] = stack
			return total, true
		end
	end
	local cells = Inventory.cellCount(inv, defs, baseCells)
	if def.stack > 1 then
		for index = 1, cells do
			local target = inv.cells[index]
			if target and target ~= stack and Inventory.canMerge(target, stack) and target.count < def.stack then
				local moved = math.min(def.stack - target.count, stack.count)
				target.count += moved
				stack.count -= moved
				if stack.count == 0 then
					return total, false
				end
			end
		end
	end
	if Grid.place(inv.cells, defs, Grid.BAG, cells, stack) then
		return total, true
	end
	return total - stack.count, false
end

-- Bao nhiêu đơn vị của `id` còn nhét vừa (không thử trang bị).
function Inventory.room(inv: Inventory, defs: Defs, baseCells: number, id: string): number
	local def = defs[id]
	if def == nil then
		return 0
	end
	local room = 0
	local cells = Inventory.cellCount(inv, defs, baseCells)
	if Grid.big(def) then
		local probe = table.clone(inv.cells)
		while Grid.place(probe, defs, Grid.BAG, cells, { uid = "", id = id, count = 1 }) do
			room += 1
		end
		return room
	end
	local map = Grid.map(inv.cells, defs, Grid.BAG)
	for index = 1, cells do
		local stack = inv.cells[index]
		if map[index] == nil then
			room += def.stack
		elseif stack and stack.id == id and stack.lock == nil and stack.quest == nil then
			room += def.stack - stack.count
		end
	end
	return room
end

-- Lấy bớt `count` đơn vị `id`: ô balo trước (ô cuối trước), rồi ngăn dùng nhanh (ngăn cuối trước).
-- Trả về số đã lấy. Thứ tự balo trước ngăn là TẠM: thiết kế chỉ nói thay đạn lấy được từ cả hai.
-- CX-049 · Mỗi lần nạp chỉ lấy một nguồn. Khi còn đạn phải giữ nguyên mác.
function Inventory.loadRounds(
	inv: Inventory,
	gun: Stack,
	id: string,
	count: number,
	unload: number
): (number, Types.ItemLock?)
	local lock: Types.ItemLock? = gun.magLock
	if (gun.mag or 0) == unload then
		lock = nil
		for _, list in { inv.cells, inv.quick } do
			for _, s in list do
				if s.id == id and s.lock == "starter" then
					lock = "starter"
				end
			end
		end
	end
	return Inventory.consume(inv, id, count, true, lock), lock
end

function Inventory.returnRounds(
	inv: Inventory,
	defs: Defs,
	baseCells: number,
	id: string,
	count: number,
	lock: Types.ItemLock?
): number
	local def = defs[id]
	if not def then
		return 0
	end
	local total = 0
	while total < count do
		local part = Inventory.newStack(def, math.min(count - total, def.stack))
		part.lock = lock
		local n = Inventory.insert(inv, defs, baseCells, part)
		if n <= 0 then
			break
		end
		total += n
	end
	return total
end

function Inventory.consume(inv: Inventory, id: string, count: number, filter: boolean?, lock: Types.ItemLock?): number
	local taken = 0
	for _, list in { inv.cells, inv.quick } do
		local indices: { number } = {}
		for index, stack in list do
			if stack.id == id and (not filter or (stack.lock == lock and not stack.quest)) then
				table.insert(indices, index)
			end
		end
		table.sort(indices, function(a: number, b: number): boolean
			return a > b
		end)
		for _, index in indices do
			if taken >= count then
				return taken
			end
			local stack = list[index]
			local moved = math.min(stack.count, count - taken)
			stack.count -= moved
			taken += moved
			if stack.count <= 0 then
				list[index] = nil
			end
		end
	end
	return taken
end

-- Lấy bớt `count` đơn vị từ đúng một ô balo hay một ngăn dùng nhanh (phím dùng nhanh dùng món trong ngăn
-- của phím đó). Trả về số đã lấy; hết thì ô trống.
function Inventory.consumeAt(inv: Inventory, place: string, key: number, count: number): number
	local list: { [number]: Stack }? = if place == "cell" then inv.cells elseif place == "quick" then inv.quick else nil
	local stack = if list then list[key] else nil
	if list == nil or stack == nil or count <= 0 then
		return 0
	end
	local moved = math.min(stack.count, count)
	stack.count -= moved
	if stack.count <= 0 then
		list[key] = nil
	end
	return moved
end

-- Lấy 1 món `id` khi dùng xong: đúng chỗ người chơi bấm dùng (`place`, `key`) nếu chỗ đó vẫn còn món `id`; chỗ đó
-- đã đổi (món bị dời trong lúc dùng) hay không có chỗ thì lấy theo id như Inventory.consume. Trả về số đã lấy (0 hay 1).
function Inventory.consumeUsed(inv: Inventory, id: string, place: string?, key: number?): number
	if place and key then
		local list: { [number]: Stack }? = if place == "cell"
			then inv.cells
			elseif place == "quick" then inv.quick
			else nil
		local stack = if list then list[key] else nil
		if stack and stack.id == id then
			return Inventory.consumeAt(inv, place, key, 1)
		end
	end
	return Inventory.consume(inv, id, 1)
end

-- Chuyển chồng đầu tiên của `id` trong ô balo sang ngăn dùng nhanh trống đầu tiên (bộ đồ mẫu đặt sẵn đồ
-- dùng được vào ngăn). Loại đồ đã có ở một ngăn thì thôi. Trả về true nếu có chuyển.
function Inventory.toQuick(inv: Inventory, defs: Defs, id: string): boolean
	for _, stack in inv.quick do
		if stack.id == id then
			return false
		end
	end
	local from: number? = nil
	for index, stack in inv.cells do
		if stack.id == id and (from == nil or index < from) then
			from = index
		end
	end
	if from == nil then
		return false
	end
	for slot = 1, Inventory.quickCount(inv, defs) do
		if inv.quick[slot] == nil then
			inv.quick[slot] = inv.cells[from]
			inv.cells[from] = nil
			return true
		end
	end
	return false
end

-- Lấy hẳn một ô, một ngăn dùng nhanh hay một ô trang bị ra khỏi túi. Trả về chồng đồ đã lấy, hoặc nil.
-- Không được lấy balo khi các ô của balo còn đồ. Lấy túi đeo ngực thì đồ ở ngăn thừa sang ô balo trống
-- (Inventory.fitQuick), không đủ chỗ thì không lấy.
function Inventory.removeAt(inv: Inventory, defs: Defs, baseCells: number, from: string, key: any): Stack?
	if from == "cell" or from == "safe" or from == "quick" then
		if type(key) ~= "number" then
			return nil
		end
		local list: { [number]: Stack? } = if from == "cell"
			then inv.cells
			elseif from == "safe" then inv.safe
			else inv.quick
		local stack = list[key]
		list[key] = nil
		return stack
	elseif from == "equip" then
		if type(key) ~= "string" then
			return nil
		end
		local stack = inv.equipment[key]
		if stack == nil then
			return nil
		end
		if key == "backpack" then
			if not Grid.valid(inv.cells, defs, Grid.BAG, baseCells) then
				return nil
			end
		end
		inv.equipment[key] = nil
		if key == "rig" and not Inventory.fitQuick(inv, defs, baseCells) then
			inv.equipment[key] = stack
			return nil
		end
		return stack
	end
	return nil
end

-- Lấy món thứ `index` của vật chứa vào túi. Món không vừa hết thì phần còn lại ở lại vật chứa.
-- Trả về số đơn vị đã chuyển.
function Inventory.takeFrom(container: { Stack }, index: number, inv: Inventory, defs: Defs, baseCells: number): number
	local stack = container[index]
	if stack == nil then
		return 0
	end
	local moved, placed = Inventory.insert(inv, defs, baseCells, stack, true)
	if placed or stack.count <= 0 then
		table.remove(container, index)
	end
	return moved
end

-- Lấy hết những gì vừa. Trả về tổng số đơn vị đã chuyển.
function Inventory.takeAll(container: { Stack }, inv: Inventory, defs: Defs, baseCells: number): number
	local total = 0
	local index = 1
	while index <= #container do
		local before = #container
		total += Inventory.takeFrom(container, index, inv, defs, baseCells)
		if #container == before then
			index += 1
		end
	end
	return total
end

-- Bỏ một ô hay một món trang bị vào vật chứa (vật chứa không giới hạn). Trả về true nếu chuyển được.
function Inventory.putInto(
	container: { Stack },
	inv: Inventory,
	defs: Defs,
	baseCells: number,
	from: string,
	key: any
): boolean
	local stack = Inventory.removeAt(inv, defs, baseCells, from, key)
	if stack == nil then
		return false
	end
	table.insert(container, stack)
	return true
end

-- Trang bị món ở ô `cell`. Món đang ở ô trang bị đó (nếu có) đổi chỗ vào ô `cell`.
function Inventory.equipFromCell(inv: Inventory, defs: Defs, baseCells: number, cell: number): boolean
	local stack = inv.cells[cell]
	if stack == nil then
		return false
	end
	local def = defs[stack.id]
	if def == nil then
		return false
	end
	local slots = Inventory.slotsFor(def.kind)
	if #slots == 0 then
		return false
	end
	-- Ô trống đầu tiên; đầy hết thì đổi chỗ với ô đầu (hai ô súng như nhau, D-022).
	local slot = slots[1]
	for _, candidate in slots do
		if inv.equipment[candidate] == nil then
			slot = candidate
			break
		end
	end
	local old = inv.equipment[slot]
	local rot = stack.rot
	inv.equipment[slot] = stack
	inv.cells[cell] = nil
	stack.rot = nil
	local cells = Inventory.cellCount(inv, defs, baseCells)
	local put: number? = nil
	if old then
		-- Món cởi ra vào đúng ô vừa trống (giữ hướng của món kia); không vừa (súng lớn đổi với súng lục) thì chỗ trống đầu tiên.
		local oldDef = defs[old.id]
		if oldDef and Grid.fits(inv.cells, defs, Grid.BAG, cells, cell, oldDef, rot) then
			put = cell
			old.rot = if Grid.big(oldDef) then rot else nil
		elseif oldDef then
			put, old.rot = Grid.find(inv.cells, defs, Grid.BAG, cells, oldDef, rot)
		end
		if put then
			inv.cells[put] = old
		end
	end
	if
		(old and not put)
		-- Đổi balo: số ô sau khi đổi phải chứa hết đồ đang có.
		or (slot == "backpack" and not Grid.valid(inv.cells, defs, Grid.BAG, cells))
		-- Đổi sang túi ít ngăn hơn mà đồ ở ngăn thừa không có chỗ (D-087 T7).
		or (slot == "rig" and not Inventory.fitQuick(inv, defs, baseCells))
	then
		if put then
			inv.cells[put] = nil
		end
		if old then
			old.rot = nil
		end
		inv.equipment[slot] = old :: any
		inv.cells[cell] = stack
		stack.rot = rot
		return false
	end
	return true
end

-- Tháo trang bị vào một ô trống. Trả về true nếu tháo được.
function Inventory.unequip(inv: Inventory, defs: Defs, baseCells: number, slot: string): boolean
	local stack = inv.equipment[slot]
	if stack == nil then
		return false
	end
	local def = defs[stack.id]
	if def == nil then
		return false
	end
	local limit = if slot == "backpack" then baseCells else Inventory.cellCount(inv, defs, baseCells)
	local free, rot = Grid.find(inv.cells, defs, Grid.BAG, limit, def)
	if free == nil then
		return false
	end
	stack.rot = rot
	-- Giữ ô trước, để đồ ở ngăn thừa của túi đeo ngực (nếu tháo túi) không lấy mất ô này.
	inv.cells[free] = stack
	if Inventory.removeAt(inv, defs, baseCells, "equip", slot) == nil then
		inv.cells[free] = nil
		stack.rot = nil
		return false
	end
	return true
end

-- Món đạn cấp thấp nhất của một loại đạn (cùng cấp thì theo mã). nil nếu loại đạn không có món nào.
function Inventory.lowestAmmo(defs: Defs, ammoType: string): string?
	local best: ItemDef? = nil
	for _, def in defs do
		if def.kind == "ammo" and def.ammoType == ammoType then
			local current = best
			if
				current == nil
				or (def.rank or 0) < (current.rank or 0)
				or ((def.rank or 0) == (current.rank or 0) and def.id < current.id)
			then
				best = def
			end
		end
	end
	return if best then best.id else nil
end

-- Băng nạp sẵn cho súng của bộ đồ mẫu: (số viên, mã món đạn trong băng), hoặc nil.
export type MagFor = (id: string) -> (number?, string?)

-- Thêm bộ đồ mẫu vào túi đồ đang có. Món trang bị chỉ vào đúng ô của bộ đồ khi ô đó trống; ô đã có
-- đồ (ví dụ dao giữ lại sau khi chết) thì bỏ qua món đó, không nhét thêm vào balo. Món khác thêm như
-- nhặt, hết chỗ thì phần thừa không được phát. Súng có băng nạp sẵn thì ghi luôn đạn trong băng
-- (`magAmmo`). Trả về số đã thêm của từng loại đồ.
function Inventory.addKit(
	inv: Inventory,
	kit: Types.Kit,
	defs: Defs,
	baseCells: number,
	magFor: MagFor
): { [string]: number }
	local added: { [string]: number } = {}
	for slot, id in kit.equipment do
		local def = defs[id]
		if def and inv.equipment[slot] == nil then
			local mag, ammo = magFor(id)
			local stack = Inventory.newStack(def, 1, mag)
			if mag and mag > 0 and ammo then
				stack.magAmmo = ammo
			end
			inv.equipment[slot] = stack
			added[id] = (added[id] or 0) + 1
		end
	end
	for _, entry in kit.items do
		local count = Inventory.add(inv, defs, baseCells, entry.item, entry.count)
		if count > 0 then
			added[entry.item] = (added[entry.item] or 0) + count
		end
	end
	return added
end

-- Dựng túi đồ từ bộ đồ mẫu.
function Inventory.fromKit(kit: Types.Kit, defs: Defs, baseCells: number, magFor: MagFor): Inventory
	local inv = Inventory.new()
	Inventory.addKit(inv, kit, defs, baseCells, magFor)
	return inv
end

-- Kiểm túi đồ hợp lệ: id có thật, số lượng nguyên dương và không quá chồng, không có ô ngoài giới hạn,
-- uid có và không trùng, độ bền trong giới hạn, ô an toàn đúng luật. `safeCells` mặc định 2 (D-012).
function Inventory.validate(inv: Inventory, defs: Defs, baseCells: number, safeCells: number?): { string }
	local problems: { string } = {}
	local cells = Inventory.cellCount(inv, defs, baseCells)
	local safeLimit = safeCells or 2
	local seen: { [string]: boolean } = {}

	local function check(stack: Stack, where: string)
		local def = defs[stack.id]
		if type(stack.uid) ~= "string" or stack.uid == "" then
			table.insert(problems, `{where}: thiếu uid`)
		elseif seen[stack.uid] then
			table.insert(problems, `{where}: uid trùng {stack.uid}`)
		else
			seen[stack.uid] = true
		end
		if def == nil then
			table.insert(problems, `{where}: id lạ {stack.id}`)
			return
		end
		if stack.count < 1 or stack.count > def.stack or stack.count ~= math.floor(stack.count) then
			table.insert(problems, `{where}: số lượng sai {stack.count}`)
		end
		if def.durability then
			local max = stack.maxDurability
			local now = stack.durability
			if max == nil or now == nil or max > def.durability or max < 0 or now < 0 or now > max then
				table.insert(problems, `{where}: độ bền sai`)
			end
		elseif stack.durability ~= nil or stack.maxDurability ~= nil then
			table.insert(problems, `{where}: món không có độ bền`)
		end
		local points = stack.points
		if points ~= nil then
			local spec = def.repair
			if spec == nil then
				table.insert(problems, `{where}: món không có điểm sửa`)
			elseif points <= 0 or points > spec.points then
				table.insert(problems, `{where}: điểm sửa sai {points}`)
			end
		end
		if stack.lock == "quest" and stack.quest == nil then
			table.insert(problems, `{where}: đồ nhiệm vụ thiếu id nhiệm vụ`)
		end
		for slot, attached in stack.attachments or EMPTY_ATTACHMENTS do
			local part = if def.weapon then AttachmentItems.definition(def.weapon, attached.id) else nil
			if def.kind ~= "gun" or not part or part.slot ~= slot then
				table.insert(problems, `{where}: phụ kiện không tương thích {attached.id}`)
			end
			if attached.uid == "" or seen[attached.uid] then
				table.insert(problems, `{where}: uid phụ kiện không hợp lệ {attached.uid}`)
			end
			seen[attached.uid] = true
		end
	end

	for index, stack in inv.cells do
		check(stack, `ô {index}`)
		if index < 1 or index > cells or index ~= math.floor(index) then
			table.insert(problems, `ô {index}: ngoài giới hạn {cells}`)
		end
	end
	if #problems == 0 and not Grid.valid(inv.cells, defs, Grid.BAG, cells) then
		table.insert(problems, "ô balo: có món đè lên nhau hoặc tràn ra ngoài")
	end
	for index, stack in inv.safe do
		check(stack, `ô an toàn {index}`)
		if index < 1 or index > safeLimit or index ~= math.floor(index) then
			table.insert(problems, `ô an toàn {index}: ngoài giới hạn {safeLimit}`)
		end
		local def = defs[stack.id]
		if def and not Inventory.safeAllows(def, stack) then
			table.insert(problems, `ô an toàn {index}: không được chứa {def.kind}`)
		end
	end
	local quickLimit = Inventory.quickCount(inv, defs)
	for index, stack in inv.quick do
		check(stack, `ngăn dùng nhanh {index}`)
		if index < 1 or index > quickLimit or index ~= math.floor(index) then
			table.insert(problems, `ngăn dùng nhanh {index}: ngoài giới hạn {quickLimit}`)
		end
		if Grid.big(defs[stack.id]) then
			table.insert(problems, `ngăn dùng nhanh {index}: không chứa súng lớn`)
		end
	end
	for slot, stack in inv.equipment do
		check(stack, `ô trang bị {slot}`)
		local def = defs[stack.id]
		if table.find(Inventory.EQUIP_SLOTS, slot) == nil then
			table.insert(problems, `ô trang bị lạ {slot}`)
		elseif def and table.find(Inventory.slotsFor(def.kind), slot) == nil then
			table.insert(problems, `ô trang bị {slot}: không hợp với {def.kind}`)
		end
		if stack.count ~= 1 then
			table.insert(problems, `ô trang bị {slot} sai số lượng`)
		end
	end
	return problems
end

return Inventory
