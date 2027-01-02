--!strict
-- Phép tính thuần cho vùng nhìn, không cần engine (test bằng Lune).
-- Dùng chung cho người chơi (A1) và kẻ địch (A5): kẻ địch có vùng nhìn giới hạn gần giống người chơi.
-- Vector là bảng { x, y, z } để chạy được cả trong Lune lẫn Studio.

local Types = require("../Contracts/Types")

type Vec = Types.Size3

local VisionMath = {}

-- Khoảng cách trên mặt phẳng ngang (map phẳng một tầng, bản giao phần 2).
function VisionMath.flatDistance(from: Vec, to: Vec): number
	local dx, dz = to.x - from.x, to.z - from.z
	return math.sqrt(dx * dx + dz * dz)
end

-- Điểm có nằm trong nón nhìn không. `forward` là hướng nhìn, `fullAngle` là bề rộng nón (độ).
function VisionMath.inCone(origin: Vec, forward: Vec, point: Vec, range: number, fullAngle: number): boolean
	local dx, dz = point.x - origin.x, point.z - origin.z
	local distance = math.sqrt(dx * dx + dz * dz)
	if distance > range then
		return false
	end
	if distance < 1e-6 then
		return true
	end
	local fLength = math.sqrt(forward.x * forward.x + forward.z * forward.z)
	if fLength < 1e-6 then
		return false
	end
	local cosAngle = (dx * forward.x + dz * forward.z) / (distance * fLength)
	return cosAngle >= math.cos(math.rad(fullAngle / 2))
end

-- Điểm có nằm trong vòng sát quanh thân không.
function VisionMath.inBodyRadius(origin: Vec, point: Vec, radius: number): boolean
	return VisionMath.flatDistance(origin, point) <= radius
end

-- Trong vùng nhìn rõ: trong nón hoặc trong vòng quanh thân.
function VisionMath.inClearZone(
	origin: Vec,
	forward: Vec,
	point: Vec,
	config: { coneRange: number, coneAngle: number, bodyRadius: number }
): boolean
	return VisionMath.inBodyRadius(origin, point, config.bodyRadius)
		or VisionMath.inCone(origin, forward, point, config.coneRange, config.coneAngle)
end

-- Bên ngoài vùng nhìn rõ: độ sáng còn lại từ 1 (sát người) giảm dần về 0 ở `fadeRange`.
function VisionMath.fadeFactor(distance: number, fadeRange: number): number
	if fadeRange <= 0 then
		return 0
	end
	local t = math.clamp(distance / fadeRange, 0, 1)
	return 1 - t
end

return VisionMath
