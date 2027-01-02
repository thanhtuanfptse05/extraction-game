--!strict
-- Logic thuần sửa giáp thân & mũ trực tiếp tại Bàn trang bị bằng Tiền (D-018, D-019, CX-028 A3). Test bằng Lune.
-- Luật: tụt độ bền tối đa giảm 1/2 (maxLossMul = 0.5, TẠM) so với tự sửa ngoài trận bằng bộ sửa cùng cấp;
-- để giáp hỏng về 0 rồi mới sửa vẫn chịu brokenRepairMul (x2) theo D-019.

local Armor = require("../Core/Armor")

export type BenchTuning = {
	maxLossMul: number,
	costPerPoint: number,
}

export type Quote = {
	restored: number,
	maxLoss: number,
	durability: number,
	maxDurability: number,
	cost: number,
}

-- Một dòng của thẻ Sửa ở Bàn trang bị: món giáp hoặc mũ bị hỏng và báo giá của nó.
-- `from`, `key` đúng như tham số của Remote BenchRepair ("equip" + "armor" | "head", hoặc "cell" + số ô balo).
export type Row = {
	from: string,
	key: string | number,
	id: string,
	tier: number,
	durability: number,
	maxDurability: number,
	broken: boolean, -- đã hỏng về 0: tụt độ bền tối đa gấp đôi (D-019)
	quote: Quote?, -- nil: đã mòn hết độ bền tối đa, không sửa được
}
-- Phần của ItemDef và Stack mà danh sách đọc.
type Def = { kind: string, durability: number?, rank: number? }
type Stack = { id: string, durability: number?, maxDurability: number? }
type Inventory = { equipment: { [string]: Stack }, cells: { [number]: Stack } }

local BenchRepair = {}

local function round2(v: number): number
	return math.floor(v * 100 + 0.5) / 100
end

-- Tính báo giá và kết quả sửa đầy tại Bàn trang bị. Trả về nil nếu giáp còn nguyên hoặc đã mòn hết maxDurability.
function BenchRepair.quote(wear: Armor.Wear, armorTuning: Armor.Tuning, benchTuning: BenchTuning): Quote?
	if wear.maxDurability <= 0 then
		return nil
	end
	local cur = math.max(0, wear.durability)
	local missing = wear.maxDurability - cur
	if missing <= 0 then
		return nil
	end
	local lossMul = math.max(0, benchTuning.maxLossMul)
	if cur <= 0 then
		lossMul *= armorTuning.brokenRepairMul
	end
	local maxLoss = round2(missing * armorTuning.repairMaxLoss * lossMul)
	local maxAfter = round2(math.max(0, wear.maxDurability - maxLoss))
	local durAfter = round2(math.min(maxAfter, cur + missing))
	if durAfter <= cur then
		return nil
	end
	local restored = round2(durAfter - cur)
	local tier = math.clamp(math.floor(wear.tier), 1, 7)
	local cost = math.max(1, math.ceil(restored * benchTuning.costPerPoint * tier))
	return {
		restored = restored,
		maxLoss = round2(wear.maxDurability - maxAfter),
		durability = durAfter,
		maxDurability = maxAfter,
		cost = cost,
	}
end

-- Giáp và mũ bị hỏng mà bàn sửa được: món đang mặc trước (giáp, mũ), rồi các ô balo 1..cellCount theo thứ tự.
-- Món còn nguyên không vào danh sách. Món đã mòn hết độ bền tối đa vẫn vào, không có báo giá.
function BenchRepair.rows(
	inv: Inventory,
	defs: { [string]: Def },
	cellCount: number,
	armorTuning: Armor.Tuning,
	benchTuning: BenchTuning
): { Row }
	local rows: { Row } = {}
	local function add(from: string, key: string | number, stack: Stack?)
		local def = if stack then defs[stack.id] else nil
		if stack == nil or def == nil or (def.kind ~= "armor" and def.kind ~= "helmet") then
			return
		end
		local base, tier = def.durability, def.rank
		if base == nil or tier == nil then
			return
		end
		local maxDur = stack.maxDurability or base
		local cur = math.max(0, stack.durability or maxDur)
		if maxDur > 0 and cur >= maxDur then
			return
		end
		table.insert(rows, {
			from = from,
			key = key,
			id = stack.id,
			tier = tier,
			durability = cur,
			maxDurability = maxDur,
			broken = cur <= 0,
			quote = BenchRepair.quote(
				{ tier = tier, durability = cur, maxDurability = maxDur },
				armorTuning,
				benchTuning
			),
		})
	end
	add("equip", "armor", inv.equipment.armor)
	add("equip", "head", inv.equipment.head)
	for i = 1, cellCount do
		add("cell", i, inv.cells[i])
	end
	return rows
end

return BenchRepair
