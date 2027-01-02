--!strict
-- Luật băng đạn của một khẩu súng trong đường bắn (WeaponService), logic thuần, test bằng Lune (tests/Range.spec).
--   * Bắn được không và băng còn bao nhiêu sau một phát.
--   * Băng tập của khu tập bắn (D-214): khẩu đang cầm dùng băng riêng, băng thật và đạn trong túi không bị đụng tới.
--   * Bia tập: trúng phần trên cùng là trúng đầu.
-- Khu tập bắn ở đâu và ai đang đứng trong đó là việc của Shared/Systems/Range và RangeService.

local Types = require("../Contracts/Types")

local Firing = {}

-- Viên đạn trúng bia ở độ cao `hitY` có phải trúng đầu không. `centerY`, `height`: tâm và chiều cao bia.
function Firing.isHeadshot(hitY: number, centerY: number, height: number, headHeight: number): boolean
	local top = centerY + height / 2
	return hitY >= top - math.min(headHeight, height)
end

-- Trường của băng tập: có giá trị riêng trong khu, không theo khẩu thật và không ghi ngược lại.
local OWN = { mag = true, magAmmo = true, magLock = true, ammoPick = true, fireMode = true }

-- Bản tập của khẩu `real`: cùng uid, cùng phụ kiện, băng đầy `magazine` viên đạn `ammo`. Bản đang có (`old`) của đúng
-- khẩu đó thì giữ băng tập và chế độ bắn đang chọn, chỉ cập nhật phần còn lại (ví dụ vừa thay phụ kiện).
function Firing.practice(real: Types.Stack, old: Types.Stack?, magazine: number, ammo: string?): Types.Stack
	local copy: any = if old and old.uid == real.uid and old.id == real.id then old else nil
	if copy == nil then
		copy = { mag = magazine, magAmmo = ammo, fireMode = real.fireMode }
	end
	for key in copy do
		if not OWN[key] then
			copy[key] = nil
		end
	end
	for key, value in real :: any do
		if not OWN[key] then
			copy[key] = value
		end
	end
	copy.mag = math.min(copy.mag or 0, magazine)
	return copy
end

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
