--!strict
-- Người ngoại cảnh của căn cứ: chỗ đứng và tuyến (Data/NpcCrowdPlaces), động tác (Config/NpcCrowd), bước đi (Util/NpcWalk).

local NpcCrowd = require("../src/Shared/Config/NpcCrowd")
local NpcCrowdParts = require("../src/Shared/Models/NpcCrowdParts")
local NpcCrowdPick = require("../src/Shared/Util/NpcCrowdPick")
local NpcCrowdPlaces = require("../src/Shared/Data/NpcCrowdPlaces")
local NpcIdle = require("../src/Shared/Util/NpcIdle")
local NpcWalk = require("../src/Shared/Util/NpcWalk")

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
				local first = NpcWalk.place(route, 0, walker.share, walker.side)
				local last = NpcWalk.place(route, route.period, walker.share, walker.side)
				t.ok(math.abs(first.x - last.x) + math.abs(first.z - last.z) < 0.01, walker.id)
				local before = first
				local dt = 1 / 30
				for step = 1, math.ceil(route.period / dt) do
					local now = NpcWalk.place(route, step * dt, walker.share, walker.side)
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
		local pose, bob = NpcWalk.pose(NpcCrowd.gait.n16, 1.95, 5.5, 12.3, 0)
		t.eq(pose.ChanT.x, 0)
		t.eq(math.abs(bob), 0)
	end)

	t.test("hai chân đưa ngược nhau, tay cầm đồ giữ yên", function()
		local pose = NpcWalk.pose(NpcCrowd.gait.n32, 1.95, 5, 0.1, 1, NpcCrowd.still.n32)
		t.ok(pose.ChanT.x > 5 and pose.ChanP.x < -5)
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
		"chân trụ đứng yên trên đất khi đi đều, ở cả đường thẳng lẫn đường thật",
		function()
			for id, gait in NpcCrowd.gait do
				local leg = NpcCrowdParts[id].joints.ChanT.at[2]
				for _, speed in { 5, 7 } do
					local before
					for step = 0, 400 do
						local d = step * 0.02
						local pose, drop = NpcWalk.pose(gait, leg, speed, d, 1)
						local lowest, spot, name = math.huge, 0, ""
						for _, joint in { "ChanT", "ChanP" } do
							local angle = math.rad(pose[joint].x)
							local height = leg + drop - leg * math.cos(angle)
							if height < lowest - 1e-9 then
								lowest, spot, name = height, d + leg * math.sin(angle), joint
							end
						end
						t.ok(math.abs(lowest) < 1e-6, `{id} chân cách đất {lowest}`)
						if before and before.name == name then
							t.ok(math.abs(before.spot - spot) < 1e-6, `{id} trượt {spot - before.spot}`)
						end
						before = { name = name, spot = spot }
					end
				end
			end
			-- Trên tuyến thật: hướng mặt trùng hướng đi.
			for _, walk in NpcCrowdPlaces.walks do
				local route = NpcWalk.route(walk.points, walk.speed, walk.stops, walk.rest)
				for step = 0, math.ceil(route.period * 10) do
					local a = NpcWalk.place(route, step / 10, 0, 0)
					local b = NpcWalk.place(route, step / 10 + 0.01, 0, 0)
					local dx, dz = b.x - a.x, b.z - a.z
					if math.sqrt(dx * dx + dz * dz) > 0.02 then
						local off = math.abs((math.deg(math.atan2(-dx, -dz)) - a.yaw + 180) % 360 - 180)
						t.ok(off < 20, `lệch hướng đi {off} độ`)
					end
				end
			end
		end
	)
end
