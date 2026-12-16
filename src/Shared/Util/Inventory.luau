--!strict
-- Logic túi đồ thuần (kế hoạch A6), không cần engine, test bằng Lune (tests/Inventory.spec.luau).
-- Server giữ bản gốc và chỉ sửa túi đồ qua các hàm ở đây. Mọi hàm giữ đúng tổng số đồ:
-- đồ chỉ chuyển chỗ, không tự mất, không tự sinh (lỗi P0 nếu sai).
--
-- Luật (D-009 và kế hoạch A6):
--   * Mỗi món một ô; đồ xếp chồng tới `stack` của nó (đạn 60).
--   * Số ô = ô gốc + ô của balo đang đeo. Trọng lượng không chặn nhặt (quá tải chỉ làm chậm).
--   * Trang bị: 1 ô balo, 2 ô súng, 1 ô dao.

local Types = require("../Contracts/Types")

type Inventory = Types.Inventory
type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Defs = { [string]: ItemDef }

local Inventory = {}

Inventory.EQUIP_SLOTS = table.freeze({ "backpack", "gun1", "gun2", "melee" })

function Inventory.new(): Inventory
	return { equipment = {}, cells = {}, quick = {} }
end

local function copyStack(stack: Stack): Stack
	return { id = stack.id, count = stack.count, mag = stack.mag }
end

-- Bản sao sâu, để gửi cho client hoặc thử trước khi sửa.
function Inventory.clone(inv: Inventory): Inventory
	local result = Inventory.new()
	for slot, stack in inv.equipment do
		result.equipment[slot] = copyStack(stack)
	end
	for index, stack in inv.cells do
		result.cells[index] = copyStack(stack)
	end
	for index, id in inv.quick do
		result.quick[index] = id
	end
	return result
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

-- Tổng trọng lượng mang theo (cả đồ đang trang bị).
function Inventory.weight(inv: Inventory, defs: Defs): number
	local total = 0
	local function add(stack: Stack)
		local def = defs[stack.id]
		if def then
			total += def.weight * stack.count
		end
	end
	for _, stack in inv.equipment do
		add(stack)
	end
	for _, stack in inv.cells do
		add(stack)
	end
	return total
end

-- Tổng giá trị (màn tổng kết A7).
function Inventory.value(inv: Inventory, defs: Defs): number
	local total = 0
	for _, list in { inv.equipment :: { [any]: Stack }, inv.cells :: { [any]: Stack } } do
		for _, stack in list do
			local def = defs[stack.id]
			if def then
				total += def.value * stack.count
			end
		end
	end
	return total
end

-- Số lượng một loại đồ trong các ô (không tính trang bị).
function Inventory.countOf(inv: Inventory, id: string): number
	local total = 0
	for _, stack in inv.cells do
		if stack.id == id then
			total += stack.count
		end
	end
	return total
end

-- Tổng số mỗi loại đồ, gồm cả trang bị (test dùng để kiểm không mất, không nhân đôi).
function Inventory.totals(inv: Inventory): { [string]: number }
	local result: { [string]: number } = {}
	for _, stack in inv.equipment do
		result[stack.id] = (result[stack.id] or 0) + stack.count
	end
	for _, stack in inv.cells do
		result[stack.id] = (result[stack.id] or 0) + stack.count
	end
	return result
end

local function equipSlotFor(inv: Inventory, def: ItemDef): string?
	if def.kind == "backpack" then
		return if inv.equipment.backpack == nil then "backpack" else nil
	elseif def.kind == "gun" then
		if inv.equipment.gun1 == nil then
			return "gun1"
		elseif inv.equipment.gun2 == nil then
			return "gun2"
		end
	elseif def.kind == "melee" then
		return if inv.equipment.melee == nil then "melee" else nil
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
			inv.equipment[slot] = { id = id, count = 1, mag = mag }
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
			if stack and stack.id == id and stack.count < def.stack then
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
	for index = 1, cells do
		if inv.cells[index] == nil then
			local moved = math.min(def.stack, remaining)
			inv.cells[index] = { id = id, count = moved, mag = if def.stack == 1 then mag else nil }
			remaining -= moved
			if remaining == 0 then
				return count
			end
		end
	end
	return count - remaining
end

-- Bao nhiêu đơn vị của `id` còn nhét vừa (không thử trang bị).
function Inventory.room(inv: Inventory, defs: Defs, baseCells: number, id: string): number
	local def = defs[id]
	if def == nil then
		return 0
	end
	local room = 0
	for index = 1, Inventory.cellCount(inv, defs, baseCells) do
		local stack = inv.cells[index]
		if stack == nil then
			room += def.stack
		elseif stack.id == id then
			room += def.stack - stack.count
		end
	end
	return room
end

-- Lấy bớt `count` đơn vị `id` từ các ô (ô cuối trước). Trả về số đã lấy.
function Inventory.consume(inv: Inventory, id: string, count: number): number
	local taken = 0
	local indices: { number } = {}
	for index, stack in inv.cells do
		if stack.id == id then
			table.insert(indices, index)
		end
	end
	table.sort(indices, function(a: number, b: number): boolean
		return a > b
	end)
	for _, index in indices do
		if taken >= count then
			break
		end
		local stack = inv.cells[index]
		local moved = math.min(stack.count, count - taken)
		stack.count -= moved
		taken += moved
		if stack.count <= 0 then
			inv.cells[index] = nil
		end
	end
	return taken
end

-- Lấy hẳn một ô hay một ô trang bị ra khỏi túi. Trả về chồng đồ đã lấy, hoặc nil.
-- Không được lấy balo khi các ô của balo còn đồ.
function Inventory.removeAt(inv: Inventory, _defs: Defs, baseCells: number, from: string, key: any): Stack?
	if from == "cell" then
		if type(key) ~= "number" then
			return nil
		end
		local stack = inv.cells[key]
		inv.cells[key] = nil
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
			for index in inv.cells do
				if index > baseCells then
					return nil
				end
			end
		end
		inv.equipment[key] = nil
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
	local moved = Inventory.add(inv, defs, baseCells, stack.id, stack.count, stack.mag, true)
	stack.count -= moved
	if stack.count <= 0 then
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
	local slot: string? = nil
	if def.kind == "backpack" then
		slot = "backpack"
	elseif def.kind == "melee" then
		slot = "melee"
	elseif def.kind == "gun" then
		slot = if inv.equipment.gun1 == nil then "gun1" elseif inv.equipment.gun2 == nil then "gun2" else "gun1"
	end
	if slot == nil then
		return false
	end
	local old = inv.equipment[slot]
	if slot == "backpack" and old then
		-- Đổi balo: số ô sau khi đổi phải chứa hết đồ đang có.
		local newCells = baseCells + (def.cells or 0)
		for index in inv.cells do
			if index > newCells then
				return false
			end
		end
	end
	inv.equipment[slot] = stack
	inv.cells[cell] = old
	return true
end

-- Tháo trang bị vào một ô trống. Trả về true nếu tháo được.
function Inventory.unequip(inv: Inventory, defs: Defs, baseCells: number, slot: string): boolean
	local stack = inv.equipment[slot]
	if stack == nil then
		return false
	end
	local free: number? = nil
	local limit = if slot == "backpack" then baseCells else Inventory.cellCount(inv, defs, baseCells)
	for index = 1, limit do
		if inv.cells[index] == nil then
			free = index
			break
		end
	end
	if free == nil then
		return false
	end
	local removed = Inventory.removeAt(inv, defs, baseCells, "equip", slot)
	if removed == nil then
		return false
	end
	inv.cells[free] = removed
	return true
end

-- Dựng túi đồ từ bộ đồ mẫu.
function Inventory.fromKit(kit: Types.Kit, defs: Defs, baseCells: number, magFor: (string) -> number?): Inventory
	local inv = Inventory.new()
	for slot, id in kit.equipment do
		inv.equipment[slot] = { id = id, count = 1, mag = magFor(id) }
	end
	for _, entry in kit.items do
		Inventory.add(inv, defs, baseCells, entry.item, entry.count)
	end
	return inv
end

-- Kiểm túi đồ hợp lệ: id có thật, số lượng nguyên dương và không quá chồng, không có ô ngoài giới hạn.
function Inventory.validate(inv: Inventory, defs: Defs, baseCells: number): { string }
	local problems: { string } = {}
	local cells = Inventory.cellCount(inv, defs, baseCells)
	for index, stack in inv.cells do
		local def = defs[stack.id]
		if def == nil then
			table.insert(problems, `ô {index}: id lạ {stack.id}`)
		elseif stack.count < 1 or stack.count > def.stack or stack.count ~= math.floor(stack.count) then
			table.insert(problems, `ô {index}: số lượng sai {stack.count}`)
		end
		if index < 1 or index > cells or index ~= math.floor(index) then
			table.insert(problems, `ô {index}: ngoài giới hạn {cells}`)
		end
	end
	for slot, stack in inv.equipment do
		if table.find(Inventory.EQUIP_SLOTS, slot) == nil then
			table.insert(problems, `ô trang bị lạ {slot}`)
		end
		if defs[stack.id] == nil or stack.count ~= 1 then
			table.insert(problems, `ô trang bị {slot} sai`)
		end
	end
	return problems
end

return Inventory
