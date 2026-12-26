--!strict
-- Đường vẽ của vệt đạn. Logic thuần, test bằng Lune.
-- Viên đạn thật (server) đi từ đầu nhân vật, còn mắt người xem phải thấy nó bay ra từ đầu nòng (HELD_POINTS.muzzle).
-- Vì vậy vệt đạn nối đầu nòng với đúng chỗ viên đạn thật chạm tới, không chép hướng bắn từ đầu.

local TracerPath = {}

export type Point = { x: number, y: number, z: number }
export type Path = { start: Point, direction: Point, length: number }

local MIN_LENGTH = 0.05 -- ngắn hơn thì không có gì để vẽ (stud)

local function sub(a: Point, b: Point): Point
	return { x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }
end

local function dot(a: Point, b: Point): number
	return a.x * b.x + a.y * b.y + a.z * b.z
end

-- `origin`: gốc viên đạn thật, `hit`: chỗ nó dừng, `muzzle`: đầu nòng đang thấy trên máy này (nil: chưa có model
-- súng, vẽ từ `origin`). Trả về nil khi không nên vẽ.
function TracerPath.between(origin: Point, hit: Point, muzzle: Point?): Path?
	local start = muzzle or origin
	local line = sub(hit, start)
	-- Dí súng vào vật chắn: đầu nòng đã vượt qua chỗ chạm, vẽ thì vệt bay ngược về phía người bắn.
	if dot(line, sub(hit, origin)) <= 0 then
		return nil
	end
	local length = math.sqrt(dot(line, line))
	if length < MIN_LENGTH then
		return nil
	end
	return {
		start = start,
		direction = { x = line.x / length, y = line.y / length, z = line.z / length },
		length = length,
	}
end

return TracerPath
