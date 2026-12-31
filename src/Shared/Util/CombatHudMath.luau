--!strict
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

function CombatHudMath.damageAmount(damage: number): number
	return math.max(1, math.floor(damage + 0.5))
end
return CombatHudMath
