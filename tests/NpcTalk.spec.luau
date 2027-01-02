--!strict
-- Phím F ở NPC (Shared/Systems/NpcTalk) và công cụ đặt NPC vào sảnh 16B (tools/base16/npc_places).

local roblox = require("@lune/roblox")

local BaseMarkers = require("../src/Shared/Contracts/BaseMarkers")
local NpcPlaces = require("../tools/base16/npc_places")
local NpcTalk = require("../src/Shared/Systems/NpcTalk")
local Npcs = require("../src/Shared/Config/Npcs")

local function v(x: number, y: number, z: number): NpcTalk.Vec
	return { x = x, y = y, z = z }
end

-- Sảnh giả: đủ quầy, khối NPC, đèn và dây điện để thử công cụ mà không cần tệp place thật.
local function fakeBase(): (any, { any })
	local root = roblox.Instance.new("Folder")
	root.Name = "BaseMap"
	root:SetAttribute("Revision", "16B")
	local folders = {}
	for _, name in { "Locations", "Lighting", "Collision", "Environment", "Interaction" } do
		local folder = roblox.Instance.new("Folder")
		folder.Name = name
		folder.Parent = root
		folders[name] = folder
	end
	local function part(name: string, parent: any, cframe: any): any
		local p = roblox.Instance.new("Part")
		p.Name = name
		p.CFrame = cframe
		p.Parent = parent
		return p
	end
	local models = {}
	for index, stall in NpcPlaces.stalls do
		local model = roblox.Instance.new("Model")
		model.Name = stall.model
		model:SetAttribute("PlanId", stall.id)
		model:SetAttribute("Asset", stall.model)
		model.Parent = folders.Locations
		local at = roblox.CFrame.new(stall.old[1], 0, stall.old[2])
			* roblox.CFrame.Angles(0, -math.rad(stall.old[3]), 0)
		for _, mark in stall.marks do
			part(mark[1], model, at * roblox.CFrame.new(mark[2], 1, mark[3]))
		end
		part("Counter", model, at * roblox.CFrame.new(1, 2, 3))
		part("Bulb" .. index, folders.Lighting, at * roblox.CFrame.new(-2, 8, 1))
		local pole = roblox.Instance.new("Attachment")
		pole.Name = "Pole" .. index
		pole.Parent = part("PolePart" .. index, root, at * roblox.CFrame.new(0, 20, 20))
		local head = part("Service", model, at * roblox.CFrame.new(0, 9, 5))
		local wire = roblox.Instance.new("Beam")
		wire.Name = "Wire"
		wire.Attachment1 = pole
		wire.Parent = head
		models[index] = model
	end
	part("Far", folders.Lighting, roblox.CFrame.new(0, 8, 0))
	for id in NpcPlaces.npcs do
		part("Npc_" .. id, folders.Interaction, roblox.CFrame.new(0, 2.7, 0))
	end
	part("traders", folders.Interaction, roblox.CFrame.new(233, 10, 147))
	return root, models
end

return function(t: any)
	t.test("F ở NPC: phải đứng trước mặt, sau quầy thì không", function()
		local npc = v(0, 4, 0)
		t.ok(NpcTalk.inFront(npc, 0, v(0, 3, -10)), "yaw 0 nhìn về -Z")
		t.ok(not NpcTalk.inFront(npc, 0, v(0, 3, 10)), "sau lưng")
		t.ok(NpcTalk.inFront(npc, 180, v(4, 3, 10)), "yaw 180 nhìn về +Z")
		t.ok(NpcTalk.inFront(npc, 270, v(10, 3, 0)), "yaw 270 nhìn về +X")
		t.ok(not NpcTalk.inFront(npc, 0, v(10, 3, 0)), "ngang hông")
	end)

	t.test("F ở NPC: camera phải nhìn vào, đang hiện thì được lệch thêm", function()
		local npc, eye = v(0, 4, 0), v(0, 4, -12)
		local function look(deg: number): NpcTalk.Vec
			return v(math.sin(math.rad(deg)), 0, math.cos(math.rad(deg)))
		end
		local limit = Npcs.talk.lookAngle
		t.ok(NpcTalk.lookingAt(eye, look(0), npc, false), "nhìn thẳng")
		t.ok(NpcTalk.lookingAt(eye, look(limit - 1), npc, false), "trong giới hạn")
		t.ok(not NpcTalk.lookingAt(eye, look(limit + 1), npc, false), "ngoài giới hạn")
		t.ok(NpcTalk.lookingAt(eye, look(limit + 1), npc, true), "đang hiện")
		t.ok(not NpcTalk.lookingAt(eye, look(180), npc, true), "quay lưng")
	end)

	t.test("F ở NPC: khối không có TalkRange giữ khoảng cũ, số sai bị bỏ qua", function()
		t.eq(NpcTalk.range(nil, 7), 7)
		t.eq(NpcTalk.reach(nil, 10), 10)
		t.eq(NpcTalk.range(14, 7), 14)
		t.eq(NpcTalk.reach(14, 10), 14 + Npcs.talk.slack)
		t.eq(NpcTalk.range(900, 7), 7)
		t.eq(NpcTalk.range("14", 7), 7)
	end)

	t.test(
		"công cụ đặt NPC: quầy, đèn và dây đổi chỗ từng cặp; chạy lại không đổi thêm",
		function()
			local root, models = fakeBase()
			t.eq(NpcPlaces.apply(roblox :: any, root), #NpcPlaces.stalls)
			local function check()
				for index, stall in NpcPlaces.stalls do
					local pivot = roblox.CFrame.new(stall.x, 0, stall.z)
						* roblox.CFrame.Angles(0, -math.rad(stall.yaw), 0)
					local counter = pivot:PointToObjectSpace(models[index].Counter.CFrame.Position)
					t.ok(math.abs(counter.X - 1) < 0.01)
					t.ok(math.abs(counter.Z - 3) < 0.01)
					local bulb = pivot:PointToObjectSpace(root.Lighting["Bulb" .. index].CFrame.Position)
					t.ok(math.abs(bulb.X + 2) < 0.01)
					t.ok(math.abs(bulb.Y - 8) < 0.01)
					local other = if index % 2 == 1 then index + 1 else index - 1
					t.eq(models[index].Service.Wire.Attachment1.Name, "Pole" .. other)
				end
				t.ok(math.abs(root.Lighting.Far.CFrame.Position.X) < 0.001)
			end
			check()
			t.eq(NpcPlaces.apply(roblox :: any, root), 0)
			check()
		end
	)

	t.test("công cụ đặt NPC: chạy được trên tệp place đã lưu rồi mở lại", function()
		local game = roblox.Instance.new("DataModel")
		local made = fakeBase()
		made.Parent = game:GetService("Workspace")
		local opened = roblox.deserializePlace(roblox.serializePlace(game))
		local root = opened:GetService("Workspace").BaseMap
		t.eq(NpcPlaces.apply(roblox :: any, root), #NpcPlaces.stalls)
		local again = roblox.deserializePlace(roblox.serializePlace(opened)):GetService("Workspace").BaseMap
		t.eq(NpcPlaces.apply(roblox :: any, again), 0)
	end)

	t.test("công cụ đặt NPC: đủ 11 người có bục, vùng chặn, hướng mặt và khoảng F", function()
		local root = fakeBase()
		NpcPlaces.apply(roblox :: any, root)
		local count = 0
		for id, spot in NpcPlaces.npcs :: { [string]: any } do
			count += 1
			t.ok(Npcs.models[id] ~= nil, id)
			local marker = root.Interaction["Npc_" .. id]
			t.eq(marker:GetAttribute(BaseMarkers.Attributes.FaceYaw), spot.yaw)
			local range = marker:GetAttribute(BaseMarkers.Attributes.TalkRange)
			t.eq(NpcTalk.range(range, 0), NpcPlaces.talkRange)
			local wall = root.NpcPlaces["Block_" .. id]
			t.ok(wall.CanCollide and not wall.CanQuery, id)
			local inside = wall.CFrame:PointToObjectSpace(marker.CFrame.Position)
			t.ok(
				math.abs(inside.X) <= wall.Size.X / 2 and math.abs(inside.Z) <= wall.Size.Z / 2,
				`{id} ngoài vùng chặn`
			)
			t.eq(root.NpcPlaces:FindFirstChild("Step_" .. id) ~= nil, spot.step > 0)
		end
		t.eq(count, 11)
	end)
end
