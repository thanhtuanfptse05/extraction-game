--!strict
-- Đọc hoạt ảnh súng trong Models/GunClips/<khẩu>.luau (sinh bởi tools/models/sung/nen_hoat_anh.py). Logic thuần.
-- Mỗi rãnh là dãy khóa hình; giữa hai khóa thì nội suy. Kết quả là số thuần (vị trí x y z, quaternion x y z w).
--   LT: hông so với HumanoidRootPart (vị trí là phần lệch so với lúc đứng thẳng). UT: hướng thân trên so với
--   HumanoidRootPart. HD: hướng đầu so với thân trên. GN: súng so với vai phải, theo trục thân trên.
--   HR, HL: hai bàn tay trong hệ súng. ER, EL: hướng khuỷu tay nhô ra, theo trục thân trên; độ dài của nó cho biết
--   khuỷu gập hay duỗi quá thẳng (dưới STRAIGHT là duỗi quá).
--   1R..3L: đùi, cẳng chân, bàn chân so với phần trên nó.

export type Track = { any } -- { tên, "P" | "Q" | "V", chỗ bắt đầu, số khóa }
export type Prop = { any } -- { tên mảnh hoặc { r, l, color, metal }, khung đầu, khung cuối, rồi như Track từ mục thứ hai }
export type Clip = {
	n: number,
	loop: boolean?,
	speed: number?, -- tốc độ đi (stud/giây) mà đoạn này được dựng
	marks: { { any } }, -- { khung, tên mốc }
	shots: { number }, -- khung nổ súng
	body: { Track },
	parts: { Track },
	hidden: { { any } }, -- { tên mảnh, khung đầu, khung cuối, ... }
	props: { Prop },
}
export type Library = { scale: number, clips: { [string]: Clip }, data: string }
export type Pose = { x: number, y: number, z: number, qx: number, qy: number, qz: number, qw: number }

local GunClip = {}

GunClip.FPS = 30
GunClip.STRAIGHT = 0.6

local STRIDE = { P = 14, Q = 8, V = 8 }
local MOVE = 1 / 2048
local TURN = 1 / 32767

local cache: { [Library]: buffer } = setmetatable({}, { __mode = "k" }) :: any

local function decode(text: string): buffer
	local value = table.create(256, 0)
	for i = 0, 25 do
		value[66 + i] = i
		value[98 + i] = 26 + i
	end
	for i = 0, 9 do
		value[49 + i] = 52 + i
	end
	value[44] = 62 -- "+"
	value[48] = 63 -- "/"
	local length = #text
	local size = length // 4 * 3
	local out = buffer.create(size)
	local at = 0
	for i = 1, length, 4 do
		local a, b, c, d = string.byte(text, i, i + 3)
		local word = value[a + 1] * 262144 + value[b + 1] * 4096 + value[c + 1] * 64 + value[d + 1]
		buffer.writeu8(out, at, word // 65536)
		buffer.writeu8(out, at + 1, word // 256 % 256)
		buffer.writeu8(out, at + 2, word % 256)
		at += 3
	end
	return out
end

local function bytes(library: Library): buffer
	local ready = cache[library]
	if ready == nil then
		ready = decode(library.data)
		cache[library] = ready
	end
	return ready
end

local function read(data: buffer, kind: string, at: number, out: Pose)
	local turn = at + 2
	if kind ~= "Q" then
		local unit = if kind == "P" then MOVE else TURN
		out.x = buffer.readi16(data, at + 2) * unit
		out.y = buffer.readi16(data, at + 4) * unit
		out.z = buffer.readi16(data, at + 6) * unit
		turn = at + 8
	end
	if kind ~= "V" then
		local x = buffer.readi16(data, turn) * TURN
		local y = buffer.readi16(data, turn + 2) * TURN
		local z = buffer.readi16(data, turn + 4) * TURN
		out.qx, out.qy, out.qz = x, y, z
		out.qw = math.sqrt(math.max(0, 1 - x * x - y * y - z * z))
	end
end

function GunClip.identity(): Pose
	return { x = 0, y = 0, z = 0, qx = 0, qy = 0, qz = 0, qw = 1 }
end

local other = GunClip.identity()

-- Giá trị của một rãnh ở khung `frame` (số lẻ được). Ngoài hai đầu thì giữ khóa ngoài cùng.
function GunClip.sample(library: Library, track: Track, frame: number): Pose
	local data = bytes(library)
	local kind: string, start: number, count: number = track[2], track[3], track[4]
	local stride = STRIDE[kind]
	local low, high = 0, count - 1
	while low < high do
		local middle = (low + high + 1) // 2
		if buffer.readu16(data, start + middle * stride) <= frame then
			low = middle
		else
			high = middle - 1
		end
	end
	local out = GunClip.identity()
	local at = start + low * stride
	read(data, kind, at, out)
	if low == count - 1 then
		return out
	end
	local from = buffer.readu16(data, at)
	local to = buffer.readu16(data, at + stride)
	local t = math.clamp((frame - from) / (to - from), 0, 1)
	if t <= 0 then
		return out
	end
	other.x, other.y, other.z = 0, 0, 0
	other.qx, other.qy, other.qz, other.qw = 0, 0, 0, 1
	read(data, kind, at + stride, other)
	return GunClip.blend(out, other, t)
end

-- Nội suy hai tư thế: vị trí thẳng, hướng theo cung ngắn nhất.
function GunClip.blend(a: Pose, b: Pose, t: number): Pose
	local dot = a.qx * b.qx + a.qy * b.qy + a.qz * b.qz + a.qw * b.qw
	local sign = if dot < 0 then -1 else 1
	dot = math.min(1, math.abs(dot))
	local wa, wb = 1 - t, t
	if dot < 0.9995 then
		local angle = math.acos(dot)
		local s = math.sin(angle)
		wa = math.sin((1 - t) * angle) / s
		wb = math.sin(t * angle) / s
	end
	wb *= sign
	local x = a.qx * wa + b.qx * wb
	local y = a.qy * wa + b.qy * wb
	local z = a.qz * wa + b.qz * wb
	local w = a.qw * wa + b.qw * wb
	local size = math.sqrt(x * x + y * y + z * z + w * w)
	return {
		x = a.x + (b.x - a.x) * t,
		y = a.y + (b.y - a.y) * t,
		z = a.z + (b.z - a.z) * t,
		qx = x / size,
		qy = y / size,
		qz = z / size,
		qw = w / size,
	}
end

-- Khung ứng với `seconds` giây từ đầu đoạn. Đoạn lặp thì quay vòng, đoạn thường thì dừng ở khung cuối.
function GunClip.frameAt(clip: Clip, seconds: number): number
	local frame = seconds * GunClip.FPS
	local last = clip.n - 1
	if last <= 0 then
		return 0
	end
	if clip.loop then
		return frame % last
	end
	return math.clamp(frame, 0, last)
end

function GunClip.seconds(clip: Clip): number
	return math.max(1, clip.n - 1) / GunClip.FPS
end

-- Mảnh `name` có bị ẩn ở khung này không (theo mục hidden của đoạn).
function GunClip.isHidden(entry: { any }, frame: number): boolean
	local index = math.floor(frame + 0.5)
	for i = 2, #entry, 2 do
		if index >= entry[i] and index <= entry[i + 1] then
			return true
		end
	end
	return false
end

-- Mảnh rời (băng đạn, viên đạn trên tay) có mặt ở khung này không. Làm tròn khung giống isHidden, để mảnh trên súng ẩn
-- đúng lúc mảnh rời hiện ra và hiện lại đúng lúc mảnh rời mất.
function GunClip.isLoose(prop: Prop, frame: number): boolean
	local index = math.floor(frame + 0.5)
	return index >= prop[2] and index <= prop[3]
end

-- Khung phát bắn thứ `shot` (đếm từ 1) và khung nổ kế tiếp. Bắn quá số phát có sẵn thì xoay vòng trong loạt giữa đoạn;
-- phát cuối của đoạn để dành cho lúc ngừng bắn (súng tự nạp có thể khóa nòng ở phát đó).
function GunClip.shotFrame(clip: Clip, shot: number): (number, number?)
	local shots = clip.shots
	if shots == nil or #shots == 0 then
		return 0, nil
	end
	local index = shot
	if #shots <= 2 then
		index = math.min(shot, #shots)
	elseif shot >= #shots then
		index = 2 + (shot - 2) % (#shots - 2)
	end
	return shots[index], shots[index + 1]
end

-- Đang bắn: đoạn hình đang ở đâu khi đã `elapsed` giây trôi qua từ phát bắn thứ `shot`. Còn trước phát kế tiếp trong
-- đoạn thì chạy thẳng; quá đó mà không có phát mới thì nhảy sang phần sau phát cuối (giật, ghìm, hạ súng).
function GunClip.fireFrame(clip: Clip, shot: number, elapsed: number): number
	local at, following = GunClip.shotFrame(clip, shot)
	local frame = at + elapsed * GunClip.FPS
	if following and frame >= following then
		local shots = clip.shots :: { number }
		frame = shots[#shots] + elapsed * GunClip.FPS
	end
	return math.clamp(frame, 0, clip.n - 1)
end

-- Như trên cho khóa nòng, khóa trượt, cò: chỉ chạy hết chu kỳ của chính phát đó.
function GunClip.actionFrame(clip: Clip, shot: number, elapsed: number): number
	local at, following = GunClip.shotFrame(clip, shot)
	return math.clamp(at + elapsed * GunClip.FPS, 0, if following then following - 0.01 else clip.n - 1)
end

return GunClip
