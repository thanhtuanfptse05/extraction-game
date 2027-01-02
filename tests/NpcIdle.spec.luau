--!strict
-- NPC căn cứ: động tác đứng (Shared/View/NpcIdle), bảng vai (Config/Npcs) và bảng mảnh sinh từ tệp .glb (Models/NpcParts).

local NpcIdle = require("../src/Shared/View/NpcIdle")
local NpcParts = require("../src/Shared/Models/NpcParts")
local Npcs = require("../src/Shared/Config/Npcs")

return function(t: any)
	t.test("mọi NPC của căn cứ trừ hai đồ vật đều có model riêng", function()
		local used = {}
		-- 11 vai NPC của sảnh (sáu thương nhân, sự kiện, nhiệm vụ khởi đầu, đồ y tế, chữa trị, chủ quán rượu).
		local roles = {
			"misc",
			"weapons",
			"gear",
			"supplies",
			"materials",
			"buyer",
			"event",
			"starter",
			"medic_trader",
			"healer",
			"tavern_keeper",
		}
		for _, role in roles do
			local id = Npcs.models[role]
			t.ok(id ~= nil, role)
			t.ok(used[id] == nil, `{role} dùng trùng model {id}`)
			t.ok(NpcParts[id] ~= nil, id)
			t.ok(Npcs.idle[id] ~= nil, id)
			t.ok(Npcs.faceYaw[role] ~= nil, role)
			used[id] = true
		end
	end)

	t.test("bảng mảnh: khớp nối về thân, chân chạm đất, cao cỡ người", function()
		for id, npc in NpcParts do
			local low, high = math.huge, -math.huge
			for name, mesh in npc.meshes do
				local joint: string? = mesh.joint
				local steps = 0
				while joint and joint ~= "Than" and steps < 5 do
					joint = npc.joints[joint].parent
					steps += 1
				end
				t.eq(joint, "Than", `{id}.{name}`)
				if mesh.outline == nil then
					low = math.min(low, mesh.center[2] - mesh.size[2] / 2)
					high = math.max(high, mesh.center[2] + mesh.size[2] / 2)
				end
			end
			t.ok(math.abs(low) < 0.1, `{id} chân ở {low}`)
			t.ok(high > 5 and high < 6.5, `{id} cao {high}`)
		end
	end)

	t.test("động tác chỉ dùng khớp có thật, không giật giữa hai khung hình", function()
		for id, list in Npcs.idle do
			local joints = NpcParts[id].joints
			for _, track in list do
				t.ok(joints[track.joint] ~= nil, `{id} {track.joint}`)
				t.ok(track.hold or track.period ~= nil, `{id} {track.joint} thiếu chu kỳ`)
			end
			local last: NpcIdle.Pose? = nil
			for frame = 0, 60 * 12 do
				local pose = NpcIdle.pose({ Npcs.common, list }, Npcs.still[id], frame / 60, 1)
				if last then
					for joint, angles in pose do
						for _, axis in { "x", "y", "z" } do
							local change = math.abs((angles :: any)[axis] - (last :: any)[joint][axis])
							t.ok(change < 5, `{id} {joint} {axis} nhảy {change} độ`)
						end
					end
				end
				last = pose
			end
		end
	end)

	t.test("NPC khởi đầu chỉ giơ tay khi có người ở gần", function()
		local list = { Npcs.idle.n09 }
		t.eq(NpcIdle.pose(list, nil, 0, 0).TayP.z, -138)
		t.ok(math.abs(NpcIdle.pose(list, nil, 0, 1).TayP.z) < 11)
	end)

	t.test("tay cầm gậy của NPC sự kiện đứng yên", function()
		t.eq(NpcIdle.pose({ Npcs.common, Npcs.idle.n11 }, Npcs.still.n11, 1.3, 0).TayP, nil)
	end)

	t.test("dòng có on và off: nghỉ thì bằng 0, giữa lúc làm thì đủ", function()
		local track = { joint = "Dau", axis = "x", deg = 10, hold = true, on = 2, off = 3, delay = 1 }
		t.eq(NpcIdle.weight(track, 0.5), 0)
		t.eq(NpcIdle.weight(track, 2), 1)
		t.eq(NpcIdle.weight(track, 4), 0)
		t.eq(NpcIdle.weight(track, 7), 1)
	end)
end
