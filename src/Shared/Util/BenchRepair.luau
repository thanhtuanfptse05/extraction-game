--!strict
-- Logic thuần sửa giáp thân & mũ trực tiếp tại Bàn trang bị bằng Tiền (D-018, D-019, CX-028 A3). Test bằng Lune.
-- Luật: tụt độ bền tối đa giảm 1/2 (maxLossMul = 0.5, TẠM) so với tự sửa ngoài trận bằng bộ sửa cùng cấp;
-- để giáp hỏng về 0 rồi mới sửa vẫn chịu brokenRepairMul (x2) theo D-019.

local Armor = require("./Armor")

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

return BenchRepair
