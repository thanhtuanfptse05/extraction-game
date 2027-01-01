--!strict
-- Chỗ đứng của 11 NPC trong căn cứ 16B, theo bảng Tuán chọn ngày 02/01/2027 (D-213, D-211; phiếu GD4-npc-can-cu):
-- vũ khí và trang bị ở hai phòng trong hầm, sự kiện giữa khu sự kiện, bốn quầy chợ tụm ở góc trái khu chợ.
--   * QUAY: quầy dời chỗ, từng cặp đổi cho nhau nên chợ vẫn đủ 32 quầy. Cùng số với bản 2D (thay-doi.js).
--   * NPC: chỗ đứng, bục dưới chân và vùng chặn khách. Đo từ khối thật của place căn cứ bản 153.
-- Chạy được cả ở Lune (npc.luau, build.luau) lẫn Studio, nên các kiểu Roblox được truyền vào qua `env`.
-- Chạy lại nhiều lần vẫn ra một kết quả.

-- Trục: x sang đông, z xuống nam. `yaw` của quầy thuận chiều kim đồng hồ nhìn từ trên (như bản 2D); `yaw` của NPC là
-- FaceYaw của hợp đồng sảnh (ngược chiều kim đồng hồ, 0 là nhìn về -Z).
local STALLS = {
	{
		id = "1b067c57-2157-40fa-bdaa-551f6f7de569",
		old = { 171, 170.0787, 180 },
		marks = { { "3_234_00488", 0, 0 }, { "Riser", 0.7, 5.915 } },
		model = "market5",
		x = 109.14,
		z = 37.45,
		yaw = 5,
		box = { -10.876, -9.585, 10.876, 9.585 },
	}, -- nhu yếu phẩm
	{
		id = "df02dca5-1720-40bb-9614-036083cad81e",
		old = { 109, 39, 5 },
		marks = { { "3_217_00471", -0.219, 0.2 }, { "Riser", -7.562, 5.198 } },
		model = "market2",
		x = 171,
		z = 168.52,
		yaw = 180,
		box = { -9.2, -8.721, 9.2, 8.721 },
	}, -- đổi chỗ với quầy nhu yếu phẩm
	{
		id = "753ea528-7314-44b8-a1c2-96a5f2c6ec26",
		old = { 289, 124.6785, 0 },
		marks = { { "3_241_00495", 0, 0 }, { "Riser", -6, -1.52 } },
		model = "market18",
		x = 146,
		z = 41.23,
		yaw = 359,
		box = { -10.685, -8.48, 10.685, 8.48 },
	}, -- linh tinh
	{
		id = "6fe63188-fc18-466d-9a31-6594d0edb099",
		old = { 146, 41, 359 },
		marks = { { "3_218_00472", -0.012, -0.028 }, { "Riser", -0.611, 0.131 } },
		model = "market6",
		x = 289,
		z = 124.45,
		yaw = 0,
		box = { -12.06, -8.71, 12.06, 8.71 },
	}, -- đổi chỗ với quầy linh tinh
	{
		id = "d399dd22-4035-452c-991c-0f822f513d02",
		old = { 205, 168.8792, 180 },
		marks = { { "3_236_00490", 0.054, 0 }, { "Riser", -2.732, 4.286 } },
		model = "market11",
		x = 137,
		z = 86.48,
		yaw = 180,
		box = { -15.118, -9.246, 15.118, 9.246 },
	}, -- thu mua
	{
		id = "5f1c89b2-950a-4e31-8389-0ef4663b3b2a",
		old = { 137, 85.2785, 180 },
		marks = { { "3_224_00478", 0, 0 }, { "Riser", -0.077, 5.198 } },
		model = "market2",
		x = 205,
		z = 167.67,
		yaw = 180,
		box = { -9.2, -8.721, 9.2, 8.721 },
	}, -- đổi chỗ với quầy thu mua
	{
		id = "ba5f1e12-8645-40ff-91ad-bb62ba19fbda",
		old = { 255, 122.6184, 0 },
		marks = { { "3_239_00493", 0, 0 }, { "Riser", -11.349, 3.499 } },
		model = "market13",
		x = 171,
		z = 84.74,
		yaw = 180,
		box = { -15.241, -9.296, 15.241, 9.296 },
	}, -- vật liệu
	{
		id = "35aa8062-ea2c-41bf-81ef-a3d5c45468a4",
		old = { 171, 84.29, 180 },
		marks = { { "3_226_00480", 0, 0 }, { "Riser", -0.611, 0.131 } },
		model = "market6",
		x = 255,
		z = 123.07,
		yaw = 0,
		box = { -12.06, -8.71, 12.06, 8.71 },
	}, -- đổi chỗ với quầy vật liệu
}
-- Dòng lẻ và dòng chẵn liền nhau là một cặp đổi chỗ.
-- old: chỗ cũ (x, z, yaw) theo bản 2D; marks: vài khối của quầy (tên, x, z theo trục quầy) để nhận ra quầy đang ở chỗ cũ
-- hay đã dời. Không đọc WorldPivot: Lune không giữ giá trị này khi mở lại tệp place.

-- floor: mặt sàn; step: bục dưới chân để quầy không che mất người; block: x, z, rộng, sâu, góc (như quầy), cao.
local NPCS = {
	weapons = { x = 34.5, z = -81.2, floor = 0.48, step = 1.2, yaw = 180, block = { 35.95, -86.5, 22.7, 20.6, 0, 12 } },
	gear = { x = 36.5, z = -43.9, floor = 0.48, step = 1.2, yaw = 0, block = { 36, -38.6, 22.6, 20.4, 0, 12 } },
	medic_trader = {
		x = -60.5,
		z = -81.2,
		floor = 0.48,
		step = 1.2,
		yaw = 180,
		block = { -60, -86.2, 22.6, 20.4, 0, 12 },
	},
	supplies = { x = 107.9, z = 35.5, floor = 0, step = 1.6, yaw = 175, block = { 111.27, 36.08, 14.4, 11.3, 5, 14 } },
	materials = { x = 167.8, z = 87.5, floor = 0, step = 1.6, yaw = 0, block = { 166.75, 86.79, 16.5, 9.9, 180, 14 } },
	misc = { x = 147.4, z = 37.9, floor = 0, step = 1.4, yaw = 181, block = { 145.95, 38.58, 19.6, 10.7, 359, 14 } },
	buyer = { x = 134.3, z = 90.5, floor = 0, step = 2, yaw = 0, block = { 132.7, 90.48, 20, 9.8, 180, 14 } },
	healer = { x = -37.6, z = -80.2, floor = 0.48, step = 0, yaw = 180, block = { -37.6, -80.2, 3, 3, 0, 6 } },
	starter = { x = -20.3, z = 71.9, floor = 0, step = 0, yaw = 192.8, block = { -20.3, 71.9, 3, 3, 0, 6 } },
	tavern_keeper = {
		x = -110.2,
		z = 143,
		floor = 0,
		step = 1.4,
		yaw = 270,
		block = { -112.9, 145.6, 16, 30.6, -2, 14 },
	},
	event = { x = -196.6, z = 35, floor = 0.63, step = 0, yaw = 180, block = { -196.6, 35, 3, 3, 0, 6 } },
}

local TALK_RANGE = 14 -- stud, TẠM: khoảng hiện phím F
local MARKER_HEIGHT = 2.7 -- tâm khối NPC so với chân
local STEP_SIZE = 4
local MARGIN = 0.35 -- đèn và khối chặn nhô ra mép quầy vẫn đi theo quầy

local NpcPlaces = { stalls = STALLS, npcs = NPCS, talkRange = TALK_RANGE }

type Env = { CFrame: any, Vector3: any, Color3: any, Instance: any, Enum: any }

local MARK_ERROR = 0.25 -- stud, sai số khi so khối mốc của quầy

local function frame(env: Env, x: number, z: number, yaw: number): any
	return env.CFrame.new(x, 0, z) * env.CFrame.Angles(0, -math.rad(yaw), 0)
end

-- Mọi khối mốc của quầy có nằm đúng chỗ theo khung này không (chỉ xét x và z).
local function standsAt(stall: any, model: any, at: any): boolean
	for _, mark in stall.marks do
		local part = model:FindFirstChild(mark[1], true)
		if part == nil then
			return false
		end
		local p = at:PointToObjectSpace(part.CFrame.Position)
		if math.abs(p.X - mark[2]) > MARK_ERROR or math.abs(p.Z - mark[3]) > MARK_ERROR then
			return false
		end
	end
	return true
end

local function moveStalls(env: Env, root: any): number
	local byId: { [string]: any } = {}
	for _, model in root.Locations:GetChildren() do
		byId[model:GetAttribute("PlanId")] = model
	end
	-- Xét mọi quầy ở chỗ cũ trước rồi mới dời, để đèn của quầy này không bị tính cho quầy vừa dời tới.
	local jobs = {}
	local moved = 0
	for index, stall in STALLS do
		local model = byId[stall.id]
		assert(model and model:GetAttribute("Asset") == stall.model, `Không thấy quầy {stall.model} {stall.id}`)
		local old = frame(env, stall.old[1], stall.old[2], stall.old[3])
		local new = frame(env, stall.x, stall.z, stall.yaw)
		local done = standsAt(stall, model, new)
		assert(done or standsAt(stall, model, old), `Quầy {model.Name} không ở chỗ cũ lẫn chỗ mới`)
		local parts: { any } = {}
		local wires: { any } = {}
		for _, item in model:GetDescendants() do
			if item:IsA("BasePart") then
				table.insert(parts, item)
			elseif item:IsA("Beam") then
				table.insert(wires, item)
			end
		end
		for _, name in { "Lighting", "Collision", "Environment" } do
			for _, item in root[name]:GetChildren() do
				if item:IsA("BasePart") then
					local at = old:PointToObjectSpace(item.CFrame.Position)
					local box = stall.box
					if
						at.X >= box[1] - MARGIN
						and at.X <= box[3] + MARGIN
						and at.Z >= box[2] - MARGIN
						and at.Z <= box[4] + MARGIN
					then
						table.insert(parts, item)
					end
				end
			end
		end
		jobs[index] = { model = model, done = done, old = old, new = new, parts = parts, wires = wires }
	end
	for index = 1, #jobs, 2 do
		local a, b = jobs[index], jobs[index + 1]
		assert(a.done == b.done, `{a.model.Name}, {b.model.Name}: một quầy đã dời, một quầy chưa`)
		if a.done then
			continue -- cặp này đã đổi rồi
		end
		-- Dây điện nối vào cột gần nhất: đổi chỗ thì đổi luôn cột.
		assert(#a.wires == #b.wires, `{a.model.Name}, {b.model.Name}: số dây khác nhau`)
		for w, wire in a.wires do
			local other = b.wires[w]
			wire.Attachment1, other.Attachment1 = other.Attachment1, wire.Attachment1
		end
		for _, job in { a, b } do
			local shift = job.new * job.old:Inverse()
			for _, part in job.parts do
				part.CFrame = shift * part.CFrame
			end
			job.model.WorldPivot = job.new
			moved += 1
		end
	end
	return moved
end

local function placeNpcs(env: Env, root: any)
	local old = root:FindFirstChild("NpcPlaces")
	if old then
		old:Destroy()
	end
	local folder = env.Instance.new("Folder")
	folder.Name = "NpcPlaces"
	folder.Parent = root
	local function block(name: string, cframe: any, size: any): any
		local part = env.Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = cframe
		part.Anchored = true
		part.CanTouch = false
		part.Parent = folder
		return part
	end
	for id, spot in NPCS :: { [string]: any } do
		local marker = root.Interaction:FindFirstChild("Npc_" .. id)
		assert(marker, `Không thấy khối Npc_{id}`)
		local foot = spot.floor + spot.step
		marker.CFrame = env.CFrame.new(spot.x, foot + MARKER_HEIGHT, spot.z)
		marker:SetAttribute("FaceYaw", spot.yaw)
		marker:SetAttribute("TalkRange", TALK_RANGE)
		if spot.step > 0 then
			local step = block(
				"Step_" .. id,
				env.CFrame.new(spot.x, spot.floor + spot.step / 2, spot.z) * env.CFrame.Angles(0, math.rad(spot.yaw), 0),
				env.Vector3.new(STEP_SIZE, spot.step, STEP_SIZE)
			)
			step.Color = env.Color3.fromRGB(104, 66, 40)
			step.Material = env.Enum.Material.Wood
		end
		-- Chặn người đi vào trong quầy. Tia (camera, đạn, dò mặt đất của NPC) đi xuyên qua.
		local b = spot.block
		local wall = block(
			"Block_" .. id,
			env.CFrame.new(b[1], spot.floor + b[6] / 2, b[2]) * env.CFrame.Angles(0, -math.rad(b[5]), 0),
			env.Vector3.new(b[3], b[6], b[4])
		)
		wall.Transparency = 1
		wall.CanQuery = false
		wall.CastShadow = false
	end
	-- Khu thương nhân phủ thêm dãy quầy phía bắc, nơi có quầy nhu yếu phẩm và linh tinh.
	local zone = root.Interaction:FindFirstChild("traders")
	assert(zone, "Không thấy khối khu traders")
	zone.CFrame = env.CFrame.new(233, 10, 126)
	zone.Size = env.Vector3.new(310, 24, 208)
end

-- `root` là Workspace.BaseMap. Trả về số quầy vừa dời.
function NpcPlaces.apply(env: Env, root: any): number
	assert(root:GetAttribute("Revision") == "16B", "Cần BaseMap 16B")
	local moved = moveStalls(env, root)
	placeNpcs(env, root)
	root:SetAttribute("NpcPlaces", "02.01")
	return moved
end

return NpcPlaces
