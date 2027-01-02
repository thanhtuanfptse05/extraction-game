--!strict
-- Giá treo bộ đồ trong phòng riêng (phiếu GĐ2.2; D-018, D-089: giá giữ đồ thật, bấm "Mặc" là đổi cả bộ đang
-- mặc với bộ trên giá). Logic thuần, test bằng tests/GearRack.spec.luau.
--
-- Giá là một túi đồ (Types.Inventory) chỉ chứa phần "bộ đồ":
--   * Sáu ô của giá: đội đầu, giáp thân, túi đeo ngực, balo, súng 1, súng 2. Dao và ô an toàn không lên giá (bản vẽ
--     GĐ2.6 bản 2, Tuán duyệt 22/12).
--   * Đồ trong balo đi theo balo (Tuán chọn 22/12, câu 3 A): các ô balo có số lớn hơn baseCells là ô của balo.
--   * Túi đeo ngực và đồ trong các ngăn nó thêm đi theo túi lên giá như balo (Tuán duyệt cùng bản vẽ GĐ2.6 bản 2,
--     22/12): các ngăn dùng nhanh có số lớn hơn Config/Inventory.quickSlots là ngăn của túi.
-- "Mặc" đổi chỗ toàn bộ phần đó giữa người và giá; ô balo gốc, ngăn dùng nhanh cố định, dao, ô an toàn ở lại người.
-- Đổi chỗ nguyên bản ghi (giữ uid): không món nào sinh ra hay mất đi.

local InventoryConfig = require("../Config/Inventory")
local Inventory = require("../Core/Inventory")
local Types = require("../Contracts/Types")
local Grid = require("../Core/Grid")

type Inv = Types.Inventory
type Stack = Types.Stack
type Defs = { [string]: Types.ItemDef }

local GearRack = {}

GearRack.SLOTS = table.freeze({ "gun1", "gun2", "armor", "head", "backpack", "rig" })

local function stacksOf(list: { [number]: Stack }): { Stack }
	local out: { Stack } = {}
	for _, stack in list do
		table.insert(out, stack)
	end
	return out
end

function GearRack.new(): Inv
	return Inventory.new()
end

-- Có món nào trên giá không.
function GearRack.isEmpty(rack: Inv): boolean
	return next(rack.equipment) == nil
		and next(rack.cells) == nil
		and next(rack.quick) == nil
		and next(rack.safe) == nil
end

-- Bấm "Mặc": đổi cả bộ giữa người và giá. Trả về false (không đổi gì) khi cả hai bên đều không có món nào
-- thuộc bộ đồ.
-- Súng lớn nằm vắt giữa ô gốc và ô của balo (neo ở ô gốc) ở lại người: tìm chỗ khác cho nó trong lưới mới, không còn chỗ
-- thì không đổi gì, trả về (false, "full"). Cần `defs` để biết món nào 2 ô.
function GearRack.wear(body: Inv, rack: Inv, baseCells: number, quickSlots: number?, defs: Defs?): (boolean, string?)
	local fixedQuick = quickSlots or InventoryConfig.quickSlots
	local moved = false

	for _, slot in GearRack.SLOTS do
		local worn = body.equipment[slot]
		local hung = rack.equipment[slot]
		if worn or hung then
			body.equipment[slot] = hung :: any
			rack.equipment[slot] = worn :: any
			moved = true
		end
	end

	local function swapAbove(a: { [number]: Stack }, b: { [number]: Stack }, from: number)
		local fromA: { [number]: Stack } = {}
		local fromB: { [number]: Stack } = {}
		for index, stack in a do
			if index > from then
				fromA[index] = stack
			end
		end
		for index, stack in b do
			if index > from then
				fromB[index] = stack
			end
		end
		for index in fromA do
			a[index] = nil
		end
		for index in fromB do
			b[index] = nil
		end
		for index, stack in fromB do
			a[index] = stack
			moved = true
		end
		for index, stack in fromA do
			b[index] = stack
			moved = true
		end
	end
	swapAbove(body.cells, rack.cells, baseCells)
	swapAbove(body.quick, rack.quick, fixedQuick)
	if defs == nil then
		return moved
	end
	local limit = Inventory.cellCount(body, defs, baseCells)
	if Grid.valid(body.cells, defs, Grid.BAG, limit) then
		return moved
	end
	local across: { [number]: Stack } = {}
	local turned: { [Stack]: boolean? } = {}
	for index, stack in body.cells do
		if index <= baseCells and Grid.big(defs[stack.id]) then
			local second = if stack.rot then index + Grid.BAG else index + 1
			if second > baseCells then
				across[index] = stack
				turned[stack] = stack.rot
			end
		end
	end
	for index in across do
		body.cells[index] = nil
	end
	local placed = true
	for _, stack in across do
		placed = placed and Grid.place(body.cells, defs, Grid.BAG, limit, stack)
	end
	if placed and Grid.valid(body.cells, defs, Grid.BAG, limit) then
		return moved
	end
	for index, stack in table.clone(body.cells) do
		if table.find(stacksOf(across), stack) then
			body.cells[index] = nil
		end
	end
	for index, stack in across do
		stack.rot = turned[stack]
		body.cells[index] = stack
	end
	GearRack.wear(body, rack, baseCells, quickSlots)
	return false, "full"
end

-- Kiểm giá: luật chung của túi đồ (Inventory.validate) cộng luật riêng của giá.
function GearRack.validate(rack: Inv, defs: Defs, baseCells: number, quickSlots: number?): { string }
	local fixedQuick = quickSlots or InventoryConfig.quickSlots
	local problems = Inventory.validate(rack, defs, baseCells, 0)
	for slot in rack.equipment do
		if table.find(GearRack.SLOTS, slot) == nil then
			table.insert(problems, `giá: ô {slot} không thuộc bộ đồ`)
		end
	end
	for index in rack.cells do
		if index <= baseCells then
			table.insert(problems, `giá: ô balo {index} là ô gốc của người, không thuộc balo`)
		end
	end
	for index in rack.quick do
		if index <= fixedQuick then
			table.insert(
				problems,
				`giá: ngăn {index} là ngăn cố định của người, không thuộc túi đeo ngực`
			)
		end
	end
	return problems
end

return GearRack
