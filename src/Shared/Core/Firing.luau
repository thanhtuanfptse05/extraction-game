--!strict
-- Luật băng đạn của một khẩu súng trong đường bắn (WeaponService), logic thuần, test bằng Lune (tests/Range.spec):
-- bắn được không và băng còn bao nhiêu sau một phát.

local Firing = {}

-- Bắn được một phát không: băng còn đạn, hoặc không tốn đạn (nút đạn vô hạn của menu dev).
function Firing.canFire(mag: number?, usesAmmo: boolean): boolean
	return not usesAmmo or (mag or 0) >= 1
end

-- Số đạn trong băng sau một phát.
function Firing.afterShot(mag: number?, usesAmmo: boolean): number
	local current = mag or 0
	return if usesAmmo then math.max(0, current - 1) else current
end

return Firing
