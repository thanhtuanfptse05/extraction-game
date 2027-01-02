--!strict
-- Phép tính thuần cho GĐ6 (CX-025):
--   * Góc tương đối của cung đỏ có mũi tên chỉ hướng bị bắn trúng (Damage Direction Indicator).
--   * Thanh la bàn sóng âm kiểu Delta Force (chỉ chạy trên điện thoại): vị trí ngang [-90°..+90°], kẹp mép trái/phải
--     khi nguồn âm sau lưng, và cường độ sóng theo khoảng cách & độ to.
--   * Hỗ trợ ngắm nhẹ 2 lớp cho điện thoại (Slow-down + Soft pull, tắt hẳn trên PC).
--   * Phân loại Ping thường / nguy hiểm.

export type CompassEntry = {
	xNorm: number, -- 0 (mép trái -90°) .. 0.5 (chính giữa 0°) .. 1 (mép phải +90°)
	clamped: ("left" | "right")?, -- khác nil khi nguồn âm nằm sau lưng (|góc| > 90°)
	intensity: number, -- 0..1: độ to / chiều cao sóng đỏ trên thanh la bàn
}

local CombatHudMath = {}

-- Góc lệch ngang (độ, trong khoảng (-180, 180]) từ hướng nhìn `forward` (fx, fz) tới vector `toTarget` (tx, tz).
-- Quy ước: 0 = thẳng trước mặt, +90 = bên phải, -90 = bên trái, ±180 = ngay sau lưng.
-- Trong Roblox, nhìn theo (fx, fz) thì bên phải là (-fz, fx).
function CombatHudMath.relativeBearingDeg(fx: number, fz: number, tx: number, tz: number): number
	local fl = math.sqrt(fx * fx + fz * fz)
	local tl = math.sqrt(tx * tx + tz * tz)
	if fl < 1e-5 or tl < 1e-5 then
		return 0
	end
	local nfx, nfz = fx / fl, fz / fl
	local ntx, ntz = tx / tl, tz / tl
	local forwardDot = nfx * ntx + nfz * ntz
	local rightDot = -nfz * ntx + nfx * ntz
	return math.deg(math.atan2(rightDot, forwardDot))
end

-- Quy đổi nguồn tiếng súng/nổ thành vị trí & độ cao sóng trên thanh la bàn kiểu Delta Force (chỉ ĐT).
-- Trả về nil nếu ngoài tầm nghe `maxRange` hoặc `loudness <= 0`.
function CombatHudMath.soundCompass(
	bearingDeg: number,
	dist: number,
	maxRange: number,
	loudness: number?
): CompassEntry?
	local range = math.max(1, maxRange)
	if dist > range or (loudness ~= nil and loudness <= 0) then
		return nil
	end
	local loud = if loudness and loudness > 0 then math.clamp(loudness, 0.2, 2.0) else 1.0
	local distFactor = math.clamp(1 - (dist / range) * 0.85, 0.15, 1.0)
	local intensity = math.clamp(distFactor * loud, 0.15, 1.0)

	local clamped: ("left" | "right")? = nil
	local xNorm: number
	if bearingDeg < -90 then
		clamped = "left"
		xNorm = 0
	elseif bearingDeg > 90 then
		clamped = "right"
		xNorm = 1
	else
		xNorm = (bearingDeg + 90) / 180
	end
	return {
		xNorm = xNorm,
		clamped = clamped,
		intensity = intensity,
	}
end

-- Hỗ trợ ngắm nhẹ lớp 1 (Slow-down): giảm nhẹ độ nhạy kéo camera khi tâm cảm ứng quét sát địch.
-- Tắt hoàn toàn trên PC (`isTouchOnly == false`) hoặc khi người chơi tắt trong Cài đặt.
function CombatHudMath.aimSlowDown(
	angleToTargetDeg: number?,
	coneDeg: number,
	slowMul: number,
	enabled: boolean,
	isTouchOnly: boolean
): number
	if not isTouchOnly or not enabled or angleToTargetDeg == nil or coneDeg <= 0 then
		return 1
	end
	if angleToTargetDeg <= coneDeg then
		return math.clamp(slowMul, 0.2, 1)
	end
	return 1
end

-- Hỗ trợ ngắm nhẹ lớp 2 (Soft pull): kéo nhẹ tâm về thân địch khi đang bắn/ngắm trên cảm ứng.
-- Trả về bước góc (dyawDeg, dpitchDeg) giới hạn theo `maxDegPerSec * dt`. Luôn trả (0, 0) trên PC.
function CombatHudMath.aimSoftPull(
	errYawDeg: number,
	errPitchDeg: number,
	maxDegPerSec: number,
	dt: number,
	active: boolean,
	isTouchOnly: boolean
): (number, number)
	if not isTouchOnly or not active or dt <= 0 or maxDegPerSec <= 0 then
		return 0, 0
	end
	local mag = math.sqrt(errYawDeg * errYawDeg + errPitchDeg * errPitchDeg)
	if mag < 0.05 then
		return 0, 0
	end
	local step = math.min(mag, maxDegPerSec * dt)
	local k = step / mag
	return errYawDeg * k, errPitchDeg * k
end

-- Phân loại dấu đánh dấu tổ đội: bấm đúp nhanh hoặc chĩa vào kẻ địch -> nguy hiểm (đỏ), còn lại -> vị trí (vàng).
function CombatHudMath.pingKind(isDoubleTap: boolean, hitEnemy: boolean): "location" | "danger"
	if isDoubleTap or hitEnemy then
		return "danger"
	end
	return "location"
end

function CombatHudMath.damageAmount(damage: number): number
	return math.max(1, math.floor(damage + 0.5))
end
function CombatHudMath.sameSquad(a: any, b: any): boolean
	return type(a) == "string" and a ~= "" and a == b
end
return CombatHudMath
