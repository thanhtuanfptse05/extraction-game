--!strict
-- Khu tập bắn ở căn cứ (phiếu docs/demos/GD2.7-khu-tap-ban.md; D-089, Tuán 22/12): logic thuần, test bằng Lune.
--   * Người chơi ở trong khu khi thân nằm trong khối phủ khu (tag Config/Base.range.volumeTag).
--   * Trong khu, khẩu đang cầm dùng băng tập riêng (D-214): vào khu là băng tập đầy, bắn vẫn vơi, thay đạn không tốn viên
--     nào. Băng thật của khẩu súng và đạn trong túi không bị đụng tới, nên ra khỏi khu đạn vẫn y như lúc vào.
--   * Bia: trúng phần trên cùng cao Config/Base.range.headHeight stud là trúng đầu.

local Firing = require("../Core/Firing")

export type Vec3 = { x: number, y: number, z: number }

local Range = {}

-- Điểm (đã đổi sang toạ độ riêng của khối, tâm khối là gốc) có nằm trong khối kích thước `size` không.
-- Nằm đúng trên mặt khối tính là trong.
function Range.inside(localPoint: Vec3, size: Vec3): boolean
	return math.abs(localPoint.x) <= size.x / 2
		and math.abs(localPoint.y) <= size.y / 2
		and math.abs(localPoint.z) <= size.z / 2
end

-- Luật băng đạn và bia tập nằm ở Shared/Core/Firing (đường bắn của WeaponService dùng); giữ tên cũ ở đây.
Range.isHeadshot = Firing.isHeadshot
Range.practice = Firing.practice
Range.canFire = Firing.canFire
Range.afterShot = Firing.afterShot

return Range
