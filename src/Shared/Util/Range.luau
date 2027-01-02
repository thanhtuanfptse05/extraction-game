--!strict
-- Khu tập bắn ở căn cứ (phiếu docs/demos/GD2.7-khu-tap-ban.md; D-089, Tuán 22/12): logic thuần, test bằng Lune.
--   * Người chơi ở trong khu khi thân nằm trong khối phủ khu (tag Config/Base.range.volumeTag).
--   * Trong khu, khẩu đang cầm dùng băng tập riêng (D-214): vào khu là băng tập đầy, bắn vẫn vơi, thay đạn không tốn viên
--     nào. Băng thật của khẩu súng và đạn trong túi không bị đụng tới, nên ra khỏi khu đạn vẫn y như lúc vào.
--   * Bia: trúng phần trên cùng cao Config/Base.range.headHeight stud là trúng đầu.

local Types = require("../Contracts/Types")

export type Vec3 = { x: number, y: number, z: number }

local Range = {}

-- Điểm (đã đổi sang toạ độ riêng của khối, tâm khối là gốc) có nằm trong khối kích thước `size` không.
-- Nằm đúng trên mặt khối tính là trong.
function Range.inside(localPoint: Vec3, size: Vec3): boolean
	return math.abs(localPoint.x) <= size.x / 2
		and math.abs(localPoint.y) <= size.y / 2
		and math.abs(localPoint.z) <= size.z / 2
end

-- Viên đạn trúng bia ở độ cao `hitY` có phải trúng đầu không. `centerY`, `height`: tâm và chiều cao bia.
function Range.isHeadshot(hitY: number, centerY: number, height: number, headHeight: number): boolean
	local top = centerY + height / 2
	return hitY >= top - math.min(headHeight, height)
end

-- Trường của băng tập: có giá trị riêng trong khu, không theo khẩu thật và không ghi ngược lại.
local OWN = { mag = true, magAmmo = true, magLock = true, ammoPick = true, fireMode = true }

-- Bản tập của khẩu `real`: cùng uid, cùng phụ kiện, băng đầy `magazine` viên đạn `ammo`. Bản đang có (`old`) của đúng
-- khẩu đó thì giữ băng tập và chế độ bắn đang chọn, chỉ cập nhật phần còn lại (ví dụ vừa thay phụ kiện).
function Range.practice(real: Types.Stack, old: Types.Stack?, magazine: number, ammo: string?): Types.Stack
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
function Range.canFire(mag: number?, usesAmmo: boolean): boolean
	return not usesAmmo or (mag or 0) >= 1
end

-- Số đạn trong băng sau một phát.
function Range.afterShot(mag: number?, usesAmmo: boolean): number
	local current = mag or 0
	return if usesAmmo then math.max(0, current - 1) else current
end

return Range
