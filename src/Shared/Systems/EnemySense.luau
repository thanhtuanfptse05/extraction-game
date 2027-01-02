--!strict
-- Phép tính thuần cho giác quan kẻ địch (kế hoạch A5). Test bằng Lune.

local Types = require("../Contracts/Types")

local EnemySense = {}

-- Tầm nhìn theo độ tối: lính nhìn ngắn đi ban đêm, quái không bị ảnh hưởng.
function EnemySense.visionRange(def: Types.EnemyDef, darkness: number, nightMul: number): number
	if not def.darknessAffects then
		return def.visionRange
	end
	local t = math.clamp(darkness, 0, 1)
	return def.visionRange * (1 + (nightMul - 1) * t)
end

-- Lệch riêng cho từng con: nhân với số gốc, trong khoảng [1 - spread, 1 + spread]. `u` trong [0, 1).
function EnemySense.variance(spread: number, u: number): number
	return 1 + spread * (2 * u - 1)
end

-- Điểm đến khi nghe tiếng súng: lệch ngẫu nhiên tới `offset` stud quanh chỗ phát ra.
-- `u`, `v` là số ngẫu nhiên trong [0, 1).
function EnemySense.offsetPoint(x: number, z: number, offset: number, u: number, v: number): (number, number)
	local r = offset * math.sqrt(u)
	local a = v * 2 * math.pi
	return x + math.cos(a) * r, z + math.sin(a) * r
end

-- Nghe được tiếng súng không.
function EnemySense.hears(dx: number, dz: number, range: number): boolean
	return dx * dx + dz * dz <= range * range
end

-- Điểm (x, z) có cách một điểm nào trong `points` không quá `radius` stud (mặt phẳng ngang) không.
function EnemySense.nearAny(x: number, z: number, points: { { x: number, z: number } }, radius: number): boolean
	for _, p in points do
		local dx, dz = x - p.x, z - p.z
		if dx * dx + dz * dz <= radius * radius then
			return true
		end
	end
	return false
end

-- Mất dấu: lâu quá không thấy mục tiêu.
function EnemySense.lostTrack(now: number, lastSeen: number, loseTime: number): boolean
	return now - lastSeen >= loseTime
end

-- Đích đang đi tới đã lệch quá `drift` stud so với chỗ cần tới (mặt phẳng ngang): phải tính lại đường.
function EnemySense.goalStale(goalX: number, goalZ: number, x: number, z: number, drift: number): boolean
	local dx, dz = goalX - x, goalZ - z
	return dx * dx + dz * dz > drift * drift
end

return EnemySense
