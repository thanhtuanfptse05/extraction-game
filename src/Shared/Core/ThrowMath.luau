--!strict
-- Logic thuần cho 8 món đồ ném (GĐ4.0, D-127, docs/design/GD4/danh-muc/do-nem-can-chien.md).
-- Không đụng dịch vụ Roblox; test trực tiếp bằng Lune trong tests/CatalogGD4.spec.luau.

local ThrowMath = {}

-- Phần sát thương nổ lọt qua giáp theo cấp giáp 0..7 (N2, bảng trong do-nem-can-chien.md).
ThrowMath.ARMOR_MULT = table.freeze({
	[0] = 1.00,
	[1] = 0.85,
	[2] = 0.70,
	[3] = 0.55,
	[4] = 0.42,
	[5] = 0.32,
	[6] = 0.24,
	[7] = 0.18,
})

ThrowMath.FULL_DAMAGE_RADIUS = 4 -- stud quanh tâm chịu 100% sát thương
ThrowMath.EDGE_FALLOFF = 0.2 -- mép bán kính còn 20%
ThrowMath.FIRE_LINGER_SECONDS = 2 -- cháy thêm 2 giây sau khi rời vùng lửa
ThrowMath.FIRE_LINGER_MULT = 0.5 -- nửa sát thương khi cháy thêm
ThrowMath.EXPLOSION_NOISE_RANGE = 200 -- K5: tiếng nổ kéo địch từ 200 stud
ThrowMath.STEP_DT = 0.05
ThrowMath.MAX_FLIGHT = 3.5
ThrowMath.LIFT = 12
ThrowMath.DEFAULT_SPEED = 58 -- stud/giây (TẠM)
ThrowMath.GRAVITY = 65 -- stud/giây^2 (TẠM)

-- Hệ số giảm sát thương theo khoảng cách từ tâm nổ (stud).
function ThrowMath.distanceFalloff(dist: number, radius: number): number
	if radius <= 0 or dist > radius then
		return 0
	end
	if dist <= ThrowMath.FULL_DAMAGE_RADIUS or radius <= ThrowMath.FULL_DAMAGE_RADIUS then
		return 1
	end
	local t = (dist - ThrowMath.FULL_DAMAGE_RADIUS) / (radius - ThrowMath.FULL_DAMAGE_RADIUS)
	return 1 - t * (1 - ThrowMath.EDGE_FALLOFF)
end

-- Sát thương lựu đạn nổ sau khi xét khoảng cách và cấp giáp (N2).
function ThrowMath.blastDamage(baseDamage: number, dist: number, radius: number, armorTier: number): number
	if baseDamage <= 0 then
		return 0
	end
	local falloff = ThrowMath.distanceFalloff(dist, radius)
	if falloff <= 0 then
		return 0
	end
	local tier = math.clamp(math.floor(armorTier), 0, 7)
	local armorMult = ThrowMath.ARMOR_MULT[tier] or 1
	return math.floor(baseDamage * falloff * armorMult + 0.5)
end

-- Thời gian choáng (giây): quay lưng lại (dot < 0) chỉ bị nửa thời gian.
function ThrowMath.stunDuration(baseStun: number, dist: number, radius: number, facingDot: number): number
	if baseStun <= 0 or dist > radius then
		return 0
	end
	if facingDot < 0 then
		return baseStun * 0.5
	end
	return baseStun
end

-- Luật sát thương đồng đội (N3, K3): đau chính người ném, không đau đồng đội, đau địch.
function ThrowMath.affectsTarget(isSelf: boolean, isTeammate: boolean): boolean
	if isSelf then
		return true
	end
	return not isTeammate
end

-- Lấy mẫu vị trí theo quỹ đạo ném parabol tại thời điểm t (giây).
function ThrowMath.positionAt(
	ox: number,
	oy: number,
	oz: number,
	vx: number,
	vy: number,
	vz: number,
	t: number,
	gravity: number?
): (number, number, number)
	local g = gravity or ThrowMath.GRAVITY
	return ox + vx * t, oy + vy * t - 0.5 * g * t * t, oz + vz * t
end

-- Sát thương vùng lửa trong `dt` giây (K2: giáp không đỡ được lửa; vùng chồng nhau lấy mức cao nhất).
function ThrowMath.fireTickDamage(maxDps: number, dt: number, lingering: boolean): number
	if maxDps <= 0 or dt <= 0 then
		return 0
	end
	local mult = if lingering then ThrowMath.FIRE_LINGER_MULT else 1
	return maxDps * mult * dt
end

return ThrowMath
