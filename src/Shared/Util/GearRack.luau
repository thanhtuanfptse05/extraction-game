--!strict
-- Giá treo bộ đồ trong phòng riêng (phiếu GĐ2.2; D-018, D-089: giá giữ đồ thật, bấm "Mặc" là đổi cả bộ đang
-- mặc với bộ trên giá). Logic thuần, test bằng tests/GearRack.spec.luau.
--
-- Giá là một túi đồ (Types.Inventory) chỉ chứa phần "bộ đồ":
--   * Ô trang bị của bộ: hai súng, giáp thân, đội đầu, balo, túi đeo ngực. Không có ô cận chiến, không có ô an toàn
--     (phiếu giai đoạn GĐ2, cách làm Claude theo).
--   * Đồ trong balo đi theo balo (Tuán chọn 22/12, câu 3 A): các ô balo có số lớn hơn baseCells là ô của balo.
--   * Đồ trong túi đeo ngực đi theo túi: các ngăn dùng nhanh có số lớn hơn Config/Inventory.quickSlots là ngăn của
--     túi. Đây là cách Claude hiểu theo luật balo, thiết kế chưa nói riêng (ghi trong phiếu GĐ2.2).
-- "Mặc" đổi chỗ toàn bộ phần đó giữa người và giá; ô balo gốc, ngăn dùng nhanh cố định, dao, ô an toàn ở lại người.
-- Đổi chỗ nguyên bản ghi (giữ uid): không món nào sinh ra hay mất đi.

local InventoryConfig = require("../Config/Inventory")
local Inventory = require("./Inventory")
local Types = require("../Contracts/Types")

type Inv = Types.Inventory
type Stack = Types.Stack
type Defs = { [string]: Types.ItemDef }

local GearRack = {}

GearRack.SLOTS = table.freeze({ "gun1", "gun2", "armor", "head", "backpack", "rig" })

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
function GearRack.wear(body: Inv, rack: Inv, baseCells: number, quickSlots: number?): boolean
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
	return moved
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
