--!strict
-- Phép tính cho tư thế ngồi (GĐ3.10, D-106). Logic thuần, test bằng Lune.

local Crouch = {}

export type Bend = { hip: number, knee: number, ankle: number } -- radian; hip dương là đùi đưa ra trước

-- Góc gập chân để hông thấp xuống `drop` mà bàn chân vẫn đứng nguyên chỗ, bàn chân nằm phẳng.
-- `upper`: hông tới gối, `lower`: gối tới cổ chân.
function Crouch.bend(upper: number, lower: number, drop: number): Bend
	if upper <= 0 or lower <= 0 or drop <= 0 then
		return { hip = 0, knee = 0, ankle = 0 }
	end
	local shortest = math.abs(upper - lower) + 0.05
	local reach = math.clamp(upper + lower - drop, shortest, upper + lower)
	local hip = math.acos(math.clamp((upper ^ 2 + reach ^ 2 - lower ^ 2) / (2 * upper * reach), -1, 1))
	local inner = math.acos(math.clamp((upper ^ 2 + lower ^ 2 - reach ^ 2) / (2 * upper * lower), -1, 1))
	local knee = math.pi - inner
	return { hip = hip, knee = -knee, ankle = knee - hip }
end

-- Tiến dần từ đứng (0) tới ngồi (1) trong `seconds` giây.
function Crouch.step(blend: number, crouching: boolean, dt: number, seconds: number): number
	local delta = if seconds > 0 then dt / seconds else 1
	return math.clamp(blend + (if crouching then delta else -delta), 0, 1)
end

-- Hệ số tốc độ đi: vừa ngồi vừa ngắm thì lấy số chậm hơn, không nhân dồn.
function Crouch.walkMul(crouching: boolean, crouchMul: number, aiming: boolean, aimMul: number): number
	return math.min(if crouching then crouchMul else 1, if aiming then aimMul else 1)
end

return Crouch
