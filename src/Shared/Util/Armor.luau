--!strict
-- Giáp gặp đòn và sửa giáp (D-019; D-051 G4, G5, G6; phiếu GĐ1.2). Phép tính thuần, test bằng Lune.
-- Mọi đòn có một cấp xuyên: đạn lấy cấp của món đạn, vũ khí cận chiến của người chơi dùng chung một cấp
-- (Config.Combat.meleePenTier), đòn của quái lấy cấp gán cho từng loại quái. Giáp là giáp thân, giáp đầu,
-- hoặc lớp da, lớp vỏ của quái tính như giáp có cấp.
--   * Cấp xuyên cao hơn giáp: xuyên hẳn, mất máu như không mặc giáp.
--   * Bằng cấp giáp: xuyên qua, sát thương bị trừ một chút.
--   * Thấp hơn giáp: giáp chặn phần lớn, vẫn lọt một ít; chênh càng nhiều cấp càng ít lọt.
--   * Cả ba trường hợp giáp đều mòn; cấp xuyên càng cao giáp càng mòn nhiều.
--   * Giáp còn độ bền thì chặn như mới; hết độ bền thì vẫn nằm trên người nhưng như không mặc.
--   * Trúng đầu: phần đã lọt qua giáp đầu nhân thêm `headshotMul` (50%, số của Tuán).
--   * Khoảng cách chỉ giảm sát thương gốc (trước khi gọi các hàm này), không đổi xuyên hay chặn.
--   * Sửa giáp: hồi độ bền và làm giảm độ bền tối đa; giáp hết hẳn độ bền rồi mới sửa thì mất gấp đôi.
--     Đồ sửa thấp hơn giáp mỗi cấp: hồi giảm 1/3, phần độ bền tối đa mất tăng 1/3; thấp hơn 3 cấp trở lên
--     không sửa được. Đồ sửa cao cấp hơn giáp tính như cùng cấp.
-- Các lượng (phần lọt qua, mức mòn, mức mất độ bền tối đa) là thông số tạm, nằm ở Config/Combat.

local Armor = {}

-- Bộ số chỉnh được, lấy từ Config/Combat.armor.
export type Tuning = {
	equalPass: number, -- phần sát thương lọt qua khi cấp xuyên bằng cấp giáp
	belowPass: { number }, -- phần lọt qua khi cấp xuyên thấp hơn giáp 1, 2, 3... cấp; quá cuối bảng dùng số cuối
	wearPerDamage: { number }, -- độ bền giáp mất trên mỗi điểm sát thương gốc, theo cấp xuyên 1..7
	repairMaxLoss: number, -- độ bền tối đa mất trên mỗi điểm độ bền sửa được, khi đồ sửa cùng cấp
	brokenRepairMul: number, -- giáp hết hẳn độ bền rồi mới sửa: phần mất nhân lên
	kitTierStep: number, -- đồ sửa thấp hơn giáp mỗi cấp: hồi giảm chừng này, phần mất tăng chừng này
	kitMaxGap: number, -- đồ sửa thấp hơn giáp từ chừng này cấp trở lên thì không sửa được
}

-- Giáp đang che vùng bị trúng.
export type Piece = {
	tier: number,
	durability: number,
}

-- Kết quả một đòn trúng.
export type Hit = {
	damage: number, -- sát thương vào máu, sau giáp và trúng đầu
	penetrated: boolean, -- xuyên giáp, hoặc không có giáp còn tác dụng (đòn như vậy mới gây được trạng thái xấu)
	armored: boolean, -- có giáp còn độ bền che vùng trúng
	wear: number, -- độ bền giáp mất vì đòn này
	durability: number?, -- độ bền giáp sau đòn; nil khi không có giáp
}

-- Trạng thái độ bền của một món giáp khi sửa.
export type Wear = {
	tier: number,
	durability: number,
	maxDurability: number,
}

-- Kết quả một lần sửa.
export type Repair = {
	restored: number, -- độ bền hồi được
	maxLoss: number, -- độ bền tối đa mất đi
	durability: number, -- độ bền sau khi sửa
	maxDurability: number, -- độ bền tối đa sau khi sửa
	pointsUsed: number, -- điểm sửa của đồ sửa đã dùng
}

export type KitFactors = {
	restoreMul: number,
	lossMul: number,
}

local MIN_TIER, MAX_TIER = 1, 7

-- Làm tròn 2 chữ số để độ bền lưu vào hồ sơ không mang số lẻ dài.
local function round2(value: number): number
	return math.floor(value * 100 + 0.5) / 100
end

local function clampTier(tier: number): number
	return math.clamp(math.floor(tier), MIN_TIER, MAX_TIER)
end

-- Giáp còn tác dụng không.
function Armor.effective(piece: Piece?): boolean
	return piece ~= nil and piece.durability > 0
end

-- Phần sát thương lọt qua giáp, và đòn có xuyên không.
function Armor.passFraction(penTier: number, armorTier: number, tuning: Tuning): (number, boolean)
	local pen, armor = clampTier(penTier), clampTier(armorTier)
	if pen > armor then
		return 1, true
	elseif pen == armor then
		return tuning.equalPass, true
	end
	local gap = armor - pen
	local list = tuning.belowPass
	return list[math.min(gap, #list)], false
end

-- Độ bền giáp mất vì một đòn có sát thương gốc `baseDamage`.
function Armor.wear(baseDamage: number, penTier: number, tuning: Tuning): number
	local list = tuning.wearPerDamage
	local perDamage = list[math.min(clampTier(penTier), #list)]
	return round2(math.max(0, baseDamage) * perDamage)
end

-- Tính một đòn trúng. `baseDamage` là sát thương của vũ khí đã giảm theo khoảng cách.
-- `piece` là giáp che vùng trúng (giáp đầu khi trúng đầu, giáp thân khi trúng chỗ khác), nil nếu không mặc.
function Armor.resolve(
	baseDamage: number,
	penTier: number,
	piece: Piece?,
	headshot: boolean,
	headshotMul: number,
	tuning: Tuning
): Hit
	local base = math.max(0, baseDamage)
	local headMul = if headshot then headshotMul else 1
	if piece == nil then
		return { damage = base * headMul, penetrated = true, armored = false, wear = 0, durability = nil }
	end
	if not Armor.effective(piece) then
		-- Hết độ bền: như không mặc, không mòn thêm.
		return { damage = base * headMul, penetrated = true, armored = false, wear = 0, durability = 0 }
	end
	local pass, penetrated = Armor.passFraction(penTier, piece.tier, tuning)
	local wear = Armor.wear(base, penTier, tuning)
	return {
		damage = base * pass * headMul,
		penetrated = penetrated,
		armored = true,
		wear = wear,
		durability = round2(math.max(0, piece.durability - wear)),
	}
end

-- Hệ số của đồ sửa so với giáp: phần hồi và phần mất độ bền tối đa. nil = không sửa được.
function Armor.kitFactors(armorTier: number, kitTier: number, tuning: Tuning): KitFactors?
	local gap = clampTier(armorTier) - clampTier(kitTier)
	if gap <= 0 then
		return { restoreMul = 1, lossMul = 1 }
	end
	local restoreMul = 1 - gap * tuning.kitTierStep
	if gap >= tuning.kitMaxGap or restoreMul <= 0 then
		return nil
	end
	return { restoreMul = restoreMul, lossMul = 1 + gap * tuning.kitTierStep }
end

-- Sửa một món giáp bằng đồ sửa cấp `kitTier` có `points` điểm sửa.
-- nil khi không sửa được: đồ sửa thấp hơn quá nhiều cấp, giáp còn nguyên, hết điểm sửa, hoặc giáp đã mòn tới
-- mức độ bền tối đa bằng 0.
function Armor.repair(state: Wear, kitTier: number, points: number, tuning: Tuning): Repair?
	local factors = Armor.kitFactors(state.tier, kitTier, tuning)
	if factors == nil or points <= 0 or state.maxDurability <= 0 then
		return nil
	end
	local durability = math.max(0, state.durability)
	local missing = state.maxDurability - durability
	if missing <= 0 then
		return nil
	end
	local lossMul = factors.lossMul
	if durability <= 0 then
		lossMul *= tuning.brokenRepairMul
	end
	local restored = math.min(points * factors.restoreMul, missing)
	local maxAfter = round2(math.max(0, state.maxDurability - restored * tuning.repairMaxLoss * lossMul))
	local durabilityAfter = round2(math.min(maxAfter, durability + restored))
	if durabilityAfter <= durability then
		return nil
	end
	return {
		restored = round2(durabilityAfter - durability),
		maxLoss = round2(state.maxDurability - maxAfter),
		durability = durabilityAfter,
		maxDurability = maxAfter,
		pointsUsed = round2(restored / factors.restoreMul),
	}
end

return Armor
