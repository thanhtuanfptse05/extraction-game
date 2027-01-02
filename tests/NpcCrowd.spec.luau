--!strict
-- Người ngoại cảnh của căn cứ: chỗ đứng và tuyến (Data/NpcCrowdPlaces), động tác (Config/NpcCrowd), bước đi (Shared/View/NpcWalk).

local NpcCrowd = require("../src/Shared/Config/NpcCrowd")
local NpcCrowdParts = require("../src/Shared/Models/NpcCrowdParts")
local NpcCrowdPick = require("../src/Shared/View/NpcCrowdPick")
local NpcCrowdPlaces = require("../src/Shared/Data/NpcCrowdPlaces")
local NpcIdle = require("../src/Shared/View/NpcIdle")
local NpcWalk = require("../src/Shared/View/NpcWalk")

return function(t: any)
	t.test("161 người, ai cũng có model và động tác", function()
		local count = #NpcCrowdPlaces.stands
		for _, stand in NpcCrowdPlaces.stands do
			t.ok(NpcCrowdParts[stand.id] ~= nil, stand.id)
			t.ok(NpcCrowd.idle[NpcCrowd.kind(stand.id)] ~= nil, stand.id)
		end
		for _, walk in NpcCrowdPlaces.walks do
			count += #walk.walkers
			for _, walker in walk.walkers do
				local parts = NpcCrowdParts[walker.id]
				t.ok(NpcCrowd.gait[NpcCrowd.kind(walker.id)] ~= nil, walker.id)
				t.ok(parts.joints.ChanT ~= nil and parts.joints.ChanP ~= nil, `{walker.id} chưa tách chân`)
			end
		end
		t.eq(count, 161)
	end)

	t.test("không ai đứng chồng lên ai", function()
		local stands = NpcCrowdPlaces.stands
		for i = 1, #stands do
			for j = i + 1, #stands do
				local a, b = stands[i], stands[j]
				if math.abs(a.y - b.y) < 5 then
					local gap = math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
					t.ok(gap > 2.4, `{a.id} và {b.id} cách nhau {gap}`)
				end
			end
		end
	end)

	t.test("động tác chỉ dùng khớp có thật", function()
		for id, parts in NpcCrowdParts do
			for _, track in NpcCrowd.idle[NpcCrowd.kind(id)] do
				t.ok(parts.joints[track.joint] ~= nil, `{id} không có khớp {track.joint}`)
			end
			local low = math.huge
			for _, mesh in parts.meshes do
				if mesh.outline == nil then
					low = math.min(low, mesh.center[2] - mesh.size[2] / 2)
				end
			end
			t.ok(math.abs(low) < 0.1, `{id} chân ở {low}`)
		end
	end)

	t.test("đi hết vòng thì về chỗ cũ, không nhảy cóc, không quay ngoắt", function()
		for _, walk in NpcCrowdPlaces.walks do
			local route = NpcWalk.route(walk.points, walk.speed, walk.stops, walk.rest)
			for _, walker in walk.walkers do
				local who = NpcWalk.walker(route, walker.share, walker.side)
				local first = NpcWalk.place(who, 0)
				local last = NpcWalk.place(who, route.period)
				t.ok(math.abs(first.x - last.x) + math.abs(first.z - last.z) < 0.01, walker.id)
				local before = first
				local dt = 1 / 30
				for step = 1, math.ceil(route.period / dt) do
					local now = NpcWalk.place(who, step * dt)
					local gone = math.sqrt((now.x - before.x) ^ 2 + (now.z - before.z) ^ 2)
					t.ok(gone < walk.speed * dt * 2.2, `{walker.id} nhảy {gone} stud`)
					local turn = math.abs((now.yaw - before.yaw + 180) % 360 - 180)
					t.ok(turn < 40, `{walker.id} quay {turn} độ trong một khung`)
					before = now
				end
			end
		end
	end)

	t.test("dừng đúng số giây ở chỗ nghỉ, lúc đứng thì chân không bước", function()
		local route = NpcWalk.route({ { 0, 0 }, { 30, 0 }, { 30, 30 }, { 0, 30 } }, 6, { 0.25, 0.75 }, 4)
		local still = 0
		for step = 0, math.floor(route.period * 100) - 1 do
			local _, moving = NpcWalk.travel(route, step / 100)
			if moving == 0 then
				still += 0.01
			end
		end
		t.ok(math.abs(still - 8) < 0.1, `đứng {still} giây`)
		local pose, bob = NpcWalk.pose(NpcCrowd.gait.n16, 1.95, 5.5, 0, 37, 0)
		t.ok(math.abs(pose.ChanT.x) < 1e-6 and math.abs(pose.ChanP.x) < 1e-6 and math.abs(bob) < 1e-6)
		local ended = NpcWalk.pose(NpcCrowd.gait.n16, 1.95, 5.5, 37, 37, 0)
		t.ok(math.abs(ended.ChanT.x) < 1e-6 and math.abs(ended.ChanP.x) < 1e-6, "dừng mà chân còn dang")
	end)

	t.test("hai chân đưa ngược nhau, tay cầm đồ giữ yên", function()
		local pose = NpcWalk.pose(NpcCrowd.gait.n32, 1.95, 5, 1, 40, 0, NpcCrowd.still.n32)
		t.ok(pose.ChanT.x * pose.ChanP.x < 0 and math.abs(pose.ChanT.x) > 5)
		t.ok(pose.TayT == nil and pose.TayP == nil)
		local sum = NpcWalk.add({ Dau = { x = 1, y = 2, z = 3 } } :: NpcIdle.Pose, pose, 1)
		t.eq(sum.Dau.y, 2)
		t.eq(sum.ChanT.x, pose.ChanT.x)
	end)

	t.test("chọn người gần nhất, không quá số người của máy và không quá xa", function()
		local chosen = NpcCrowdPick.pick({ 50, 10, 90, 30, 20 }, {}, { limit = 3, range = 80 }, 8)
		t.ok(chosen[2] and chosen[5] and chosen[4])
		t.ok(chosen[1] == nil and chosen[3] == nil)
		local few = NpcCrowdPick.pick({ 50, 90 }, {}, { limit = 3, range = 80 }, 8)
		t.ok(few[1] and few[2] == nil)
	end)

	t.test("người đang hiện được giữ thêm một đoạn để không chớp", function()
		local view = { limit = 1, range = 80 }
		t.ok(NpcCrowdPick.pick({ 20, 16 }, { [1] = true }, view, 8)[1])
		t.ok(NpcCrowdPick.pick({ 20, 10 }, { [1] = true }, view, 8)[2])
		t.ok(NpcCrowdPick.pick({ 86 }, { [1] = true }, view, 8)[1])
		t.ok(NpcCrowdPick.pick({ 86 }, {}, view, 8)[1] == nil)
	end)

	t.test(
		"bàn chân trụ đứng yên trên đất ở mọi đoạn: đi đều, lấy đà, dừng lại, rẽ, lên xuống dốc",
		function()
			for _, walk in NpcCrowdPlaces.walks do
				local route = NpcWalk.route(walk.points, walk.speed, walk.stops, walk.rest)
				for _, item in walk.walkers do
					local who = NpcWalk.walker(route, item.share, item.side)
					local kind = NpcCrowd.kind(item.id)
					local leg = NpcCrowdParts[item.id].joints.ChanT.at[2]
					local dt = 1 / 60
					local swing = math.rad(math.min(42, NpcCrowd.gait[kind].swing * math.max(1, walk.speed / 5.5)))
					local usual = 2 * leg * math.sin(swing)
					local before: { x: number, z: number, count: number, spot: number }?
					local worst = 0
					for step = 0, math.ceil(route.period / dt) do
						local now = NpcWalk.place(who, step * dt)
						local pose = NpcWalk.pose(NpcCrowd.gait[kind], leg, walk.speed, now.along, now.stretch, 0)
						-- Bước thứ mấy của chặng: bước chẵn chân trái trụ, bước lẻ chân phải.
						local count =
							math.floor(now.along / now.stretch * math.max(1, math.round(now.stretch / usual)) + 0.5)
						local down = if count % 2 == 0 then pose.ChanT else pose.ChanP
						local spot = leg * math.sin(math.rad(down.x))
						if before and before.count == count then
							local went = math.sqrt((now.x - before.x) ^ 2 + (now.z - before.z) ^ 2)
							worst = math.max(worst, math.abs(went + spot - before.spot))
						end
						before = { x = now.x, z = now.z, count = count, spot = spot }
					end
					t.ok(worst < 0.025, `{item.id} trượt {worst} stud trong một khung`)
				end
			end
		end
	)

	t.test("trên dốc cả hai bàn chân nằm trên mặt dốc", function()
		local leg, gait = 1.95, NpcCrowd.gait.n16
		for _, slope in { -12, 0, 12 } do
			for step = 0, 100 do
				local pose, drop = NpcWalk.pose(gait, leg, 5.5, step * 0.1, 40, slope)
				local lowest = math.huge
				for _, joint in { "ChanT", "ChanP" } do
					local angle = math.rad(pose[joint].x)
					local ground = leg * math.sin(angle) * math.tan(math.rad(slope))
					lowest = math.min(lowest, leg + drop - leg * math.cos(angle) - ground)
				end
				t.ok(math.abs(lowest) < 1e-6, `dốc {slope}: chân cách đất {lowest}`)
			end
		end
	end)

	t.test("đang xoay người thì bàn chân trụ vẫn ở yên, chân kia không nhảy", function()
		for _, walk in NpcCrowdPlaces.walks do
			local route = NpcWalk.route(walk.points, walk.speed, walk.stops, walk.rest)
			for _, item in walk.walkers do
				local who = NpcWalk.walker(route, item.share, item.side)
				local joints = NpcCrowdParts[item.id].joints
				local hips = { ChanT = joints.ChanT.at, ChanP = joints.ChanP.at }
				local leg = joints.ChanT.at[2]
				local gait = NpcCrowd.gait[NpcCrowd.kind(item.id)]
				local feet = NpcWalk.feet()
				local dt = 1 / 60
				local before: { down: string, x: { [string]: number }, z: { [string]: number } }?
				local slid, jump, time, rested = 0, 0, 0, 0
				for step = 0, math.ceil(route.period / dt) do
					local at = NpcWalk.place(who, step * dt)
					local pose, _, stride = NpcWalk.pose(gait, leg, walk.speed, at.along, at.stretch, 0)
					local drop = NpcWalk.plant(feet, pose, stride, at, hips, leg, 0, dt)
					-- Chỗ bàn chân tính lại từ góc khớp, như lúc dựng hình.
					local yaw = math.rad(at.yaw)
					local x, z = {}, {}
					for name, hip in hips do
						local pitch, roll = math.rad(pose[name].x), math.rad(pose[name].z)
						local right = hip[1] + leg * math.sin(roll)
						local back = hip[3] - leg * math.cos(roll) * math.sin(pitch)
						x[name] = at.x + math.cos(yaw) * right + math.sin(yaw) * back
						z[name] = at.z - math.sin(yaw) * right + math.cos(yaw) * back
						if at.moving == 0 then
							rested += dt
							if rested > 2 then
								t.ok(
									math.abs(pitch) + math.abs(roll) < 1e-3,
									`{item.id} đứng nghỉ mà chân nghiêng`
								)
							end
						else
							rested = 0
						end
						if name == stride.down then
							local height = leg + drop - leg * math.cos(roll) * math.cos(pitch)
							t.ok(math.abs(height) < 1e-6, `{item.id} chân trụ cách đất {height}`)
						end
					end
					if before then
						for name in hips do
							local moved = math.sqrt((x[name] - before.x[name]) ^ 2 + (z[name] - before.z[name]) ^ 2)
							jump = math.max(jump, moved)
							if name == stride.down and name == before.down then
								slid += moved
							end
						end
						time += dt
					end
					before = { down = stride.down, x = x, z = z }
				end
				t.ok(slid / time < 0.05, `{item.id} chân trụ trượt trung bình {slid / time} stud/giây`)
				t.ok(jump < walk.speed * dt * 5, `{item.id} bàn chân nhảy {jump} stud trong một khung`)
			end
		end
	end)

	t.test("mặt quay đúng hướng đang đi", function()
		for _, walk in NpcCrowdPlaces.walks do
			local route = NpcWalk.route(walk.points, walk.speed, walk.stops, walk.rest)
			local who = NpcWalk.walker(route, 0, 0)
			for step = 0, math.ceil(route.period * 10) do
				local a = NpcWalk.place(who, step / 10)
				local b = NpcWalk.place(who, step / 10 + 0.01)
				local dx, dz = b.x - a.x, b.z - a.z
				if math.sqrt(dx * dx + dz * dz) > 0.02 then
					local off = math.abs((math.deg(math.atan2(-dx, -dz)) - a.yaw + 180) % 360 - 180)
					t.ok(off < 20, `lệch hướng đi {off} độ`)
				end
			end
		end
	end)
end
