--!strict
-- Người đi lại trong căn cứ: vị trí trên một tuyến khép kín theo giờ chung của server, và góc khớp khi bước. Logic thuần,
-- test bằng Lune; máy người chơi áp vào model. Cùng giờ thì máy nào cũng ra cùng chỗ, nên không cần gửi gì qua mạng.
--   * Tuyến là vòng các điểm (x, z). Người đi qua `stops` (phần của vòng, 0 đến 1) thì đứng lại `rest` giây.
--   * Góc theo độ quanh khớp như Shared/View/NpcIdle: x dương là đưa chân hay tay ra trước.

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
export type Walker = {
	route: Route,
	share: number, -- đi trước bao nhiêu phần vòng
	side: number, -- stud, lệch sang phải của tuyến
	real: { number }, -- stud người này thật sự đi được tới từng mốc GRAIN của tuyến: chỗ rẽ bo góc nên ngắn hơn tuyến
}
export type Place = {
	x: number,
	z: number,
	yaw: number,
	moving: number, -- 0 đứng yên, 1 đi đều
	along: number, -- stud đã đi từ lần đứng trước
	stretch: number, -- stud từ lần đứng trước tới lần đứng sau
}
export type Stride = {
	down: string, -- khớp của chân trụ
	share: number, -- đã đi được bao nhiêu phần của bước này
}
-- Bàn chân của một người đang hiện, nhớ giữa các khung hình (NpcWalk.plant).
export type Feet = {
	down: string?,
	spotX: number, -- chỗ bàn chân trụ đang đặt, theo thế giới
	spotZ: number,
	offX: number, -- lúc nhấc lên, chân kia lệch nhịp bước bao nhiêu (sang phải, ra trước)
	offZ: number,
	atX: { [string]: number }, -- chỗ hai bàn chân ở khung hình trước, theo thế giới
	atZ: { [string]: number },
}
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
local MAX_SIDE = 0.4 -- phần của chân dài, chân dang ra ngoài xa nhất
local MAX_CROSS = 0.12 -- phần của chân dài, chân nghiêng vào trong nhiều nhất, để hai chân không chồng nhau
local REST_SPEED = 0.6 -- stud/giây, lúc đứng lại hai bàn chân thu về ngay dưới hông
local MAX_REACH = 0.76 -- phần của chân dài, bàn chân trụ bị bỏ xa hông hơn mức này thì kéo theo
local GRAIN = 0.25 -- stud, khoảng cách giữa hai mốc đo quãng đi thật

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

-- Quãng đường đã đi sau `t` giây của một vòng, và độ mạnh của bước chân (0 đứng yên, 1 đi đều). Trả thêm chặng đang
-- đi: đầu chặng và độ dài, tính theo tuyến; quãng đường có thể vượt quá một vòng để luôn nằm trong chặng.
function NpcWalk.travel(route: Route, t: number): (number, number, number, number)
	local count = #route.stops
	if count == 0 then
		return (t * route.speed) % route.length, 1, 0, route.length
	end
	local left = t % route.period
	for index, start in route.stops do
		local finish = route.stops[index + 1] or route.stops[1] + route.length
		local leg = finish - start
		if left < route.rest then
			return start, 0, start, leg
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
			return start + s, math.clamp(math.min(left, time - left) / EASE, 0, 1), start, leg
		end
		left -= time
	end
	return route.stops[1], 0, route.stops[1], (route.stops[2] or route.stops[1] + route.length) - route.stops[1]
end

-- Chỗ đứng ở quãng đường `distance` và hướng đi (véc tơ dài 1).
local function spot(route: Route, distance: number, side: number): (number, number, number, number)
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
	return x - dz * side, z + dx * side, dx, dz
end

function NpcWalk.walker(route: Route, share: number, side: number): Walker
	local count = math.max(1, math.ceil(route.length / GRAIN))
	local real = { 0 }
	local x, z = spot(route, 0, side)
	for index = 1, count do
		local nx, nz = spot(route, index / count * route.length, side)
		real[index + 1] = real[index] + math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2)
		x, z = nx, nz
	end
	return { route = route, share = share, side = side, real = real }
end

-- Stud người đó thật sự đi được khi tuyến tính là `distance`.
local function gone(walker: Walker, distance: number): number
	local real = walker.real
	local count = #real - 1
	local laps = distance // walker.route.length
	local at = (distance - laps * walker.route.length) / walker.route.length * count
	local index = math.min(count - 1, math.floor(at))
	local low, high = real[index + 1], real[index + 2]
	return laps * real[count + 1] + low + (high - low) * (at - index)
end

-- Chỗ đứng, hướng mặt và chặng đang đi của một người ở giây `t`.
function NpcWalk.place(walker: Walker, t: number): Place
	local route = walker.route
	local distance, moving, start, leg = NpcWalk.travel(route, t + walker.share * route.period)
	local x, z, dx, dz = spot(route, distance, walker.side)
	local from = gone(walker, start)
	return {
		x = x,
		z = z,
		yaw = math.deg(math.atan2(-dx, -dz)),
		moving = moving,
		along = gone(walker, distance) - from,
		stretch = gone(walker, start + leg) - from,
	}
end

-- Góc khớp khi bước; trả thêm độ hạ người (stud). `leg`: stud từ hông xuống đất; `slope`: độ dốc của mặt đất, dương là
-- lên dốc; `still`: khớp giữ yên vì tay cầm đồ.
--   * Chân trụ lùi đúng bằng quãng người đi tới nên bàn chân đứng yên trên đất; chân kia đưa ra trước trong lúc đó.
--   * Sải chân chỉnh một chút để mỗi chặng vừa đủ số bước: lúc bắt đầu đi và lúc dừng hai chân đều đứng thẳng.
--   * Trên dốc thì cả hai chân nghiêng theo dốc, nên bàn chân trước và sau cùng nằm trên mặt dốc.
function NpcWalk.pose(
	gait: Gait,
	leg: number,
	speed: number,
	along: number,
	stretch: number,
	slope: number,
	still: { [string]: boolean }?
): (NpcIdle.Pose, number, Stride)
	local top = math.min(MAX_SWING, gait.swing * math.max(1, speed / EASY_SPEED))
	local usual = 2 * leg * math.sin(math.rad(top)) -- một bước
	local step = stretch / math.max(1, math.round(stretch / usual))
	local reach = math.min(step / 2, leg * 0.9) -- bàn chân đưa xa nhất, tính từ dưới hông
	local phase = (if step > 0 then along / step else 0) + 0.5
	local leftDown = phase % 2 < 1
	local share = phase % 1
	local planted = reach * (1 - 2 * share)
	local swinging = reach * (2 * share * share * (3 - 2 * share) - 1)
	local back, front = math.deg(math.asin(planted / leg)), math.deg(math.asin(swinging / leg))
	local left, right = if leftDown then back else front, if leftDown then front else back
	local swing = math.clamp((left - right) / (2 * top), -1, 1)
	local pose: NpcIdle.Pose = {
		ChanT = { x = left + slope, y = 0, z = 0 },
		ChanP = { x = right + slope, y = 0, z = 0 },
		TayT = { x = -gait.arms * swing, y = 0, z = 0 },
		TayP = { x = gait.arms * swing, y = 0, z = 0 },
	}
	if still then
		for joint in still do
			pose[joint] = nil
		end
	end
	-- Chân trụ nghiêng thì hông thấp xuống, để bàn chân vẫn chạm đất.
	local drop = math.sqrt(leg * leg - planted * planted) / math.cos(math.rad(slope)) - leg
	return pose, drop, { down = if leftDown then "ChanT" else "ChanP", share = share }
end

function NpcWalk.feet(): Feet
	return { down = nil, spotX = 0, spotZ = 0, offX = 0, offZ = 0, atX = {}, atZ = {} }
end

-- Giữ bàn chân trụ đúng một chỗ trên đất kể cả khi người đang xoay: sửa góc hai chân trong `pose`, trả độ hạ người mới.
--   * Chân trụ nghiêng về chỗ đã đặt. Chân kia đi tiếp từ chỗ vừa nhấc lên và về đúng nhịp bước trước khi chạm đất.
--   * Đứng lại thì hai bàn chân thu dần về dưới hông.
--   * `dt`: giây từ khung hình trước. `hips`: khớp hông của hai chân theo trục của thân; các số còn lại như NpcWalk.pose.
function NpcWalk.plant(
	feet: Feet,
	pose: NpcIdle.Pose,
	stride: Stride,
	at: Place,
	hips: { [string]: { number } },
	leg: number,
	slope: number,
	dt: number
): number
	local sin, cos = math.sin(math.rad(at.yaw)), math.cos(math.rad(at.yaw))
	-- Trục của thân: phải (cos, -sin), trước (-sin, -cos).
	local function toWorld(right: number, front: number): (number, number)
		return at.x + cos * right - sin * front, at.z - sin * right - cos * front
	end
	local function toBody(x: number, z: number): (number, number)
		local dx, dz = x - at.x, z - at.z
		return cos * dx - sin * dz, -sin * dx - cos * dz
	end
	local function planned(name: string): number
		return leg * math.sin(math.rad(pose[name].x - slope))
	end

	local down = stride.down
	local up = if down == "ChanT" then "ChanP" else "ChanT"
	if feet.down ~= down then
		local plannedX, plannedZ = toWorld(hips[down][1], planned(down) - hips[down][3])
		feet.spotX, feet.spotZ = feet.atX[down] or plannedX, feet.atZ[down] or plannedZ
		feet.offX, feet.offZ = 0, 0
		if feet.atX[up] then
			local right, front = toBody(feet.atX[up], feet.atZ[up])
			local left = math.max(0.1, 1 - stride.share)
			feet.offX = (right - hips[up][1]) / left
			feet.offZ = (front - planned(up) + hips[up][3]) / left
		end
		feet.down = down
	end

	local rest = REST_SPEED * dt * (1 - at.moving)
	local function settle(right: number, front: number): (number, number)
		local far = math.sqrt(right * right + front * front)
		local keep = if far > rest then 1 - rest / far else 0
		return right * keep, front * keep
	end
	local drop = 0
	for _, name in { down, up } do
		local hip = hips[name]
		local right, front
		if name == down then
			right, front = toBody(feet.spotX, feet.spotZ)
			local goal = planned(name)
			right, front = settle(right - hip[1], front + hip[3] - goal)
			front += goal
		else
			feet.offX, feet.offZ = settle(feet.offX, feet.offZ)
			right = feet.offX * (1 - stride.share)
			front = planned(name) + feet.offZ * (1 - stride.share)
		end
		local out = if hip[1] < 0 then -1 else 1
		right = out * math.clamp(right * out, -MAX_CROSS * leg, MAX_SIDE * leg)
		local far = math.sqrt(right * right + front * front)
		if far > MAX_REACH * leg then
			right *= MAX_REACH * leg / far
			front *= MAX_REACH * leg / far
		end
		feet.atX[name], feet.atZ[name] = toWorld(hip[1] + right, front - hip[3])
		if name == down then
			feet.spotX, feet.spotZ = feet.atX[name], feet.atZ[name]
		end
		local roll = math.asin(right / leg)
		local pitch = math.asin(front / (leg * math.cos(roll)))
		pose[name] = { x = math.deg(pitch) + slope, y = 0, z = math.deg(roll) }
		if name == down then
			drop = leg * math.cos(roll) * math.cos(pitch) / math.cos(math.rad(slope)) - leg
		end
	end
	return drop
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
