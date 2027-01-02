--!strict
-- Động tác đứng của NPC căn cứ: tính góc từng khớp theo thời gian từ bảng trong Config/Npcs. Logic thuần, test bằng
-- Lune; máy người chơi áp góc vào model (Controllers/NpcController).
--   * Một dòng `hold` giữ nguyên góc `deg`; không `hold` thì đu đưa hình sin, biên độ `deg`, chu kỳ `period` giây.
--   * Có `on` và `off`: làm trong `on` giây rồi nghỉ `off` giây, lặp lại, lệch `delay` giây; vào ra êm.
--   * `when`: "near" chỉ làm khi có người ở gần, "far" chỉ làm khi không có ai.

local ConfigTypes = require("../Contracts/ConfigTypes")
export type Track = ConfigTypes.NpcTrack
export type Angles = { x: number, y: number, z: number }
export type Pose = { [string]: Angles }

local NpcIdle = {}

local EASE = 0.35 -- giây vào và ra một động tác

local function smooth(a: number): number
	local v = math.clamp(a, 0, 1)
	return v * v * (3 - 2 * v)
end

-- Độ mạnh 0 đến 1 của một dòng tại giây `t` (chưa xét gần hay xa).
function NpcIdle.weight(track: Track, t: number): number
	local on = track.on
	if on == nil then
		return 1
	end
	local at = (t - (track.delay or 0)) % (on + (track.off or 0))
	if at >= on then
		return 0
	end
	local ease = math.min(EASE, on / 2)
	return math.min(smooth(at / ease), smooth((on - at) / ease))
end

-- Cộng mọi dòng thành góc (độ) của từng khớp. `near` từ 0 (không có ai) đến 1 (có người ở gần).
function NpcIdle.pose(lists: { { Track } }, still: { [string]: boolean }?, t: number, near: number): Pose
	local pose: Pose = {}
	for _, list in lists do
		for _, track in list do
			if still and still[track.joint] then
				continue
			end
			local amount = NpcIdle.weight(track, t)
			if track.when == "near" then
				amount *= near
			elseif track.when == "far" then
				amount *= 1 - near
			end
			if not track.hold then
				amount *= math.sin(2 * math.pi * (t / (track.period or 1) + (track.phase or 0)))
			end
			local angles = pose[track.joint]
			if angles == nil then
				angles = { x = 0, y = 0, z = 0 }
				pose[track.joint] = angles
			end
			(angles :: any)[track.axis] += track.deg * amount
		end
	end
	return pose
end

-- Mã của bảng động tác: bản đổi màu (n32b) dùng chung với bản gốc.
function NpcIdle.kind(id: string): string
	return string.match(id, "^n%d+") :: string
end

return NpcIdle
