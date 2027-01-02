--!strict
-- Người đi lại trong căn cứ: vị trí trên một tuyến khép kín theo giờ chung của server, và góc khớp khi bước. Logic thuần,
-- test bằng Lune; máy người chơi áp vào model. Cùng giờ thì máy nào cũng ra cùng chỗ, nên không cần gửi gì qua mạng.
--   * Tuyến là vòng các điểm (x, z). Người đi qua `stops` (phần của vòng, 0 đến 1) thì đứng lại `rest` giây.
--   * Góc theo độ quanh khớp như Util/NpcIdle: x dương là đưa chân hay tay ra trước.

local NpcIdle = require("./NpcIdle")

export type Route = {
	points: { { number } },
	length: number, -- stud một vòng
	at: { number }, -- quãng đường tới từng điểm
	speed: number,
	stops: { number }, -- stud, tăng dần
	rest: number, -- giây mỗi lần đứng lại
	period: number, -- giây một vòng, tính cả lúc đứng lại
}
export type Place = { x: number, z: number, yaw: number, distance: number, moving: number }
export type Gait = {
	swing: number, -- độ, biên độ đưa chân
	arms: number, -- độ, biên độ đưa tay (nhỏ khi tay cầm đồ)
}

local NpcWalk = {}

local EASE = 0.7 -- giây lấy đà và dừng lại
local ROUND = 1.6 -- stud, bo góc rẽ
local ROUND_TIME = 0.3 -- giây, người chạy nhanh thì bo rộng hơn
local SAMPLES = 8 -- số điểm lấy trung bình quanh chỗ đang đứng để bo góc
local EASY_SPEED = 5.5 -- stud/giây, nhanh hơn thì sải chân dài hơn
local MAX_SWING = 42 -- độ

function NpcWalk.route(points: { { number } }, speed: number, stops: { number }?, rest: number?): Route
	local at, length = {}, 0
	for index, point in points do
		at[index] = length
		local after = points[index % #points + 1]
		length += math.sqrt((after[1] - point[1]) ^ 2 + (after[2] - point[2]) ^ 2)
	end
	local list = {}
	if stops then
		for _, share in stops do
			table.insert(list, share * length)
		end
	end
	table.sort(list)
	local wait = rest or 0
	-- Mỗi chặng giữa hai lần đứng dài thêm EASE giây vì lấy đà và dừng lại.
	local period = length / speed + #list * (wait + EASE)
	return { points = points, length = length, at = at, speed = speed, stops = list, rest = wait, period = period }
end

-- Điểm trên vòng ở quãng đường `distance`.
function NpcWalk.point(route: Route, distance: number): (number, number)
	local d = distance % route.length
	local low, high = 1, #route.at
	while low < high do
		local middle = (low + high + 1) // 2
		if route.at[middle] <= d then
			low = middle
		else
			high = middle - 1
		end
	end
	local a, b = route.points[low], route.points[low % #route.points + 1]
	local leg = (route.at[low + 1] or route.length) - route.at[low]
	local share = if leg > 0 then (d - route.at[low]) / leg else 0
	return a[1] + (b[1] - a[1]) * share, a[2] + (b[2] - a[2]) * share
end

-- Quãng đường đã đi sau `t` giây của một vòng, và độ mạnh của bước chân (0 đứng yên, 1 đi đều).
function NpcWalk.travel(route: Route, t: number): (number, number)
	local count = #route.stops
	if count == 0 then
		return (t * route.speed) % route.length, 1
	end
	local left = t % route.period
	for index, start in route.stops do
		local finish = route.stops[index + 1] or route.stops[1] + route.length
		local leg = finish - start
		if left < route.rest then
			return start % route.length, 0
		end
		left -= route.rest
		local time = leg / route.speed + EASE
		if left < time then
			-- Nhanh dần trong EASE giây đầu, chậm dần trong EASE giây cuối.
			local s
			if left < EASE then
				s = route.speed * left * left / (2 * EASE)
			elseif left > time - EASE then
				s = leg - route.speed * (time - left) ^ 2 / (2 * EASE)
			else
				s = route.speed * (left - EASE / 2)
			end
			return (start + s) % route.length, math.clamp(math.min(left, time - left) / EASE, 0, 1)
		end
		left -= time
	end
	return route.stops[1] % route.length, 0
end

-- Chỗ đứng và hướng mặt của một người. `share`: lệch trước bao nhiêu phần vòng; `side`: lệch sang phải bao nhiêu stud.
function NpcWalk.place(route: Route, t: number, share: number, side: number): Place
	local distance, moving = NpcWalk.travel(route, t + share * route.period)
	-- Chỗ đứng là trung bình của đoạn đường quanh đó, nên hướng đi đúng bằng dây cung nối hai đầu đoạn.
	local round = math.max(ROUND, route.speed * ROUND_TIME)
	local ax, az = NpcWalk.point(route, distance - round)
	local bx, bz = NpcWalk.point(route, distance + round)
	local x, z = 0, 0
	for index = 1, SAMPLES do
		local px, pz = NpcWalk.point(route, distance + round * ((2 * index - 1) / SAMPLES - 1))
		x += px / SAMPLES
		z += pz / SAMPLES
	end
	local dx, dz = bx - ax, bz - az
	local long = math.max(1e-6, math.sqrt(dx * dx + dz * dz))
	dx, dz = dx / long, dz / long
	return {
		x = x - dz * side,
		z = z + dx * side,
		yaw = math.deg(math.atan2(-dx, -dz)),
		distance = distance,
		moving = moving,
	}
end

-- Góc khớp khi bước; trả thêm độ hạ người (stud). `leg`: stud từ hông xuống đất; `still`: khớp giữ yên vì tay cầm đồ.
-- Chân trụ lùi đúng bằng quãng người đi tới nên bàn chân đứng yên trên đất; chân kia đưa ra trước trong lúc đó.
function NpcWalk.pose(
	gait: Gait,
	leg: number,
	speed: number,
	distance: number,
	moving: number,
	still: { [string]: boolean }?
): (NpcIdle.Pose, number)
	local top = math.min(MAX_SWING, gait.swing * math.max(1, speed / EASY_SPEED))
	local reach = leg * math.sin(math.rad(top)) -- bàn chân đưa xa nhất, tính từ dưới hông
	local step = 2 * reach -- một bước
	local phase = (distance / step) % 2
	local leftDown = phase < 1
	local share = phase % 1
	local planted = reach * (1 - 2 * share) * moving
	local swinging = reach * (2 * share * share * (3 - 2 * share) - 1) * moving
	local left = math.deg(math.asin((if leftDown then planted else swinging) / leg))
	local right = math.deg(math.asin((if leftDown then swinging else planted) / leg))
	local swing = math.clamp((left - right) / (2 * top), -1, 1)
	local pose: NpcIdle.Pose = {
		ChanT = { x = left, y = 0, z = 0 },
		ChanP = { x = right, y = 0, z = 0 },
		TayT = { x = -gait.arms * swing, y = 0, z = 0 },
		TayP = { x = gait.arms * swing, y = 0, z = 0 },
	}
	if still then
		for joint in still do
			pose[joint] = nil
		end
	end
	-- Chân trụ nghiêng thì hông thấp xuống, để bàn chân vẫn chạm đất.
	return pose, math.sqrt(leg * leg - planted * planted) - leg
end

-- Cộng hai bộ góc (động tác đứng và bước chân).
function NpcWalk.add(a: NpcIdle.Pose, b: NpcIdle.Pose, scale: number): NpcIdle.Pose
	local out: NpcIdle.Pose = {}
	for joint, angles in a do
		out[joint] = { x = angles.x, y = angles.y, z = angles.z }
	end
	for joint, angles in b do
		local sum = out[joint] or { x = 0, y = 0, z = 0 }
		out[joint] = { x = sum.x + angles.x * scale, y = sum.y + angles.y * scale, z = sum.z + angles.z * scale }
	end
	return out
end

return NpcWalk
