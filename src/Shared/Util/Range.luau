--!strict
-- Khu tập bắn ở căn cứ (phiếu docs/demos/GD2.7-khu-tap-ban.md; D-089, Tuán 22/12): logic thuần, test bằng Lune.
--   * Người chơi ở trong khu khi thân nằm trong khối phủ khu (tag Config/Base.range.volumeTag).
--   * Ở căn cứ bắn không tốn đạn: băng không vơi, túi không bị trừ, băng rỗng vẫn bắn được, thay đạn không làm gì.
--   * Bia: trúng phần trên cùng cao Config/Base.range.headHeight stud là trúng đầu.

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

-- Bắn có tốn đạn không theo vai của place: ở căn cứ chỉ cầm được súng trong khu tập bắn, và ở đó không tốn đạn.
function Range.usesAmmo(role: string): boolean
	return role ~= "base"
end

-- Bắn được một phát không: băng còn đạn, hoặc không tốn đạn.
function Range.canFire(mag: number?, usesAmmo: boolean): boolean
	return not usesAmmo or (mag or 0) >= 1
end

-- Số đạn trong băng sau một phát.
function Range.afterShot(mag: number?, usesAmmo: boolean): number
	local current = mag or 0
	return if usesAmmo then math.max(0, current - 1) else current
end

return Range
