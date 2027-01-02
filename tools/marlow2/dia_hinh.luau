--!strict
-- Bộ dựng ở Edit. Truyền từng gói do dia_hinh.py xuất, không tạo script chạy cùng trận.
local function build(key: string, rows: { any }): { any }
	assert(game.PlaceId == 78227367823729 and game.GameId == 10788644661 and game.CreatorId == 12054910019, "Sai place")
	assert(
		not game:GetService("RunService"):IsRunning() and workspace:GetAttribute("RaidMap") == "marlow2",
		"Sai vai hoặc đang Play"
	)
	assert(
		workspace:GetAttribute("StudioUseRealData") == false and workspace:GetAttribute("StudioTestNoSave") == true,
		"Kho thật chưa tắt"
	)
	local map = workspace:FindFirstChild("Map08") :: Folder
	assert(map and map:GetAttribute("Version2") == game.PlaceId, "Sai bản đồ")
	local token = "M2_04R_V10"
	local storage = game:GetService("ServerStorage")
	local base = -0.11
	local root = map:FindFirstChild("Relief04R")
	local back = storage:FindFirstChild("M2_before_04R")
	local function folder(name: string, parent: Instance?): Folder
		local f = Instance.new("Folder")
		f.Name = name
		f:SetAttribute("Build", token)
		f.Parent = parent
		return f
	end
	if key == "objects" then
		assert(
			not root and not back and #rows == 217 and #map:GetDescendants() == 8497,
			"Bản trước đã thay đổi"
		)
		local index = {}
		for _, v in map:GetDescendants() do
			local id = v:GetAttribute("Marlow2Id")
			if id then
				assert(not index[id], "Trùng mã vật")
				index[id] = v
			end
		end
		local kit = storage:FindFirstChild("KitMap") :: Instance
		local pending: { { part: Instance, parent: Instance, archive: boolean } } = {}
		local function prepare(p: Instance, group: Instance, previous: Instance?)
			table.insert(pending, { part = p, parent = group, archive = previous ~= nil })
		end
		local removed, created, pines = 0, 0, 0
		for _, r in rows do
			local id = r[1] + 1
			local rock = index[id]
			assert(rock and rock:IsA("MeshPart") and rock.Name == "rock_c" and rock.Anchored, tostring(id))
			assert((rock:GetPivot().Position - Vector3.new(r[3], base + r[6], r[4])).Magnitude < 0.015, tostring(id))
			assert(rock.Parent and rock.Parent.Parent == map, "Sai thư mục")
			local dest = rock.Parent
			prepare(rock, dest, rock)
			removed += 1
			local t = r[7]
			if t then
				local source = kit:FindFirstChild(t[1], true)
				assert(source and source:IsA("MeshPart") and source.Anchored, "Thiếu mẫu")
				local obj = source:Clone()
				obj:SetAttribute("Marlow2Id", id)
				obj:SetAttribute("Relief", token)
				obj:PivotTo(CFrame.new(t[2], base + t[5], t[3]) * CFrame.Angles(0, math.rad(-t[4]), 0))
				prepare(obj, dest, nil)
				created += 1
				if t[1] == "pine_c" then
					local trunk = Instance.new("Part")
					trunk.Name = "VaChamTan"
					trunk.Anchored = true
					trunk.Transparency = 1
					trunk.CanTouch = false
					trunk.CastShadow = false
					trunk.Shape = Enum.PartType.Cylinder
					local top = t[5] + 6.6
					trunk.Size = Vector3.new(top, 7.8, 7.8)
					trunk.CFrame = CFrame.new(t[2], base + top / 2, t[3]) * CFrame.Angles(0, 0, math.pi / 2)
					trunk:SetAttribute("Relief", token)
					trunk:SetAttribute("Tree", id)
					prepare(trunk, dest, nil)
					pines += 1
				end
			end
		end
		assert(removed == 217 and created == 92 and pines == 20, "Số lượng khác bản duyệt")
		game:GetService("ChangeHistoryService"):SetWaypoint("Marlow Lake 2 v10")
		local archive = folder("M2_before_04R", storage)
		archive:SetAttribute("PlaceVersion", game.PlaceVersion)
		local track = folder("Relief04R", map)
		track:SetAttribute("BuildState", "Staging")
		for _, change in pending do
			local p, group, prev = change.part, change.parent, change.archive
			if prev then
				p:SetAttribute("FormerGroup", group.Name)
				p.Parent = archive
			else
				p.Parent = group
			end
		end
		return { removed, created, pines }
	end
	assert(
		root and back and root:GetAttribute("Build") == token and back:GetAttribute("Build") == token,
		"Sai đợt dựng"
	)
	assert(root:GetAttribute("BuildState") == "Staging" and not root:FindFirstChild(key), "Gói đã có")
	local block = folder(key, nil)
	local colors = {
		Color3.fromRGB(126, 134, 150),
		Color3.fromRGB(190, 150, 105),
		Color3.fromRGB(193, 155, 108),
		Color3.fromRGB(153, 142, 94),
		Color3.fromRGB(116, 166, 91),
		Color3.fromRGB(115, 163, 92),
		Color3.fromRGB(113, 162, 90),
		Color3.fromRGB(235, 228, 208),
	}
	local labels = { "Nhua", "Dat", "Loi", "Le", "Go", "Go", "Go", "Vach" }
	local count = 0
	local function put(p: BasePart, parent: Instance, kind: number, size: Vector3, cf: CFrame, tone: number)
		p.Name = labels[kind]
		p.Size = size
		p.CFrame = cf
		p.Anchored = true
		p.CanTouch = false
		p.CanCollide = kind ~= 8
		p.CanQuery = kind ~= 8
		p.CastShadow = false
		p.Material = Enum.Material.Plastic
		p.MaterialVariant = "DatSet"
		p.Color = colors[kind]:Lerp(Color3.new(), tone)
		p.Parent = parent
		count += 1
	end
	-- Mặt trên của hai nửa tam giác ghép kín tại cạnh chung.
	local function face(parent: Instance, a: Vector3, b: Vector3, c: Vector3, kind: number, tone: number)
		local ab, bc, ac = (a - b).Magnitude, (b - c).Magnitude, (a - c).Magnitude
		if bc >= ab and bc >= ac then
			a, b, c = b, c, a
		elseif ac >= ab then
			a, b, c = c, a, b
		end
		local axis = (b - a).Unit
		local foot = a + axis * (c - a):Dot(axis)
		local height = (c - foot).Magnitude
		if height < 0.003 then
			return
		end
		local up = (c - foot).Unit
		for _, v in { a, b } do
			local length = (foot - v).Magnitude
			if length < 0.003 then
				continue
			end
			local z = (foot - v).Unit
			local x = up:Cross(z).Unit
			local n = if x.Y > 0 then x else -x
			local deep = if kind >= 5 then 0.29 else 0.16
			local cf = CFrame.fromMatrix((v + c) / 2 - n * (deep / 2), x, up, z)
			put(
				Instance.new("WedgePart"),
				parent,
				kind,
				Vector3.new(deep, math.max(0.01, height), math.max(0.01, length)),
				cf,
				tone
			)
		end
	end
	if key:sub(1, 4) == "road" then
		for i, r in rows do
			local function at(j: number): Vector3
				return Vector3.new(r[j], base + r[j + 1], r[j + 2])
			end
			face(block, at(2), at(5), at(8), r[1], 0.005 * ((i * 7) % 5))
		end
	elseif key == "seams" then
		-- Tia đúng đỉnh tam giác có thể lọt khe làm tròn dưới 0,001 stud.
		-- Đỡ bên dưới, không thêm mặt hiển thị hoặc vật lồi trên đường.
		for _, v in rows do
			local pad = Instance.new("Part")
			pad.Name = "Dem"
			pad.Anchored = true
			pad.CanTouch = false
			pad.CastShadow = false
			pad.Transparency = 1
			pad.Size = Vector3.new(0.6, 0.15, 0.6)
			pad.Position = Vector3.new(v[1], base + v[3] - 0.08, v[2])
			pad.Parent = block
			count += 1
		end
	elseif key == "marks" then
		for _, v in rows do
			local a = Vector3.new(v[1], base + 0.411, v[2])
			local b = Vector3.new(v[3], a.Y, v[4])
			put(
				Instance.new("Part"),
				block,
				8,
				Vector3.new(0.68, 0.018, (a - b).Magnitude),
				CFrame.lookAt((a + b) / 2, b),
				0
			)
		end
	else
		assert(key:sub(1, 4) == "hill", "Sai loại gói")
		for _, r in rows do
			local id, x, z, a, b, phi, yaw, h = table.unpack(r)
			local group = folder(id, block)
			group:SetAttribute("Peak", Vector3.new(x, base + h, z))
			local frame = CFrame.new(x, base, z) * CFrame.Angles(0, math.rad(-yaw), 0)
			local function point(j: number, u: number): Vector3
				local t = math.pi * 2 * (j % 12) / 12
				local f = 1
					+ 0.085 * math.sin(3 * t + phi)
					+ 0.048 * math.cos(2 * t - 2 * phi)
					+ 0.052 * math.sin(t - phi)
				return frame * Vector3.new(a * math.cos(t) * f * u, h * (1 - u * u) ^ 2, b * math.sin(t) * f * u)
			end
			for j = 0, 11 do
				local c, d = point(j, 0.34), point(j + 1, 0.34)
				face(group, point(j, 0), c, d, 5, 0.006 * (j % 4))
				for k, u in { 0.72, 1 } do
					local e, f = point(j, u), point(j + 1, u)
					face(group, c, e, f, k + 5, 0.006 * ((j * 13 + k) % 5))
					face(group, c, d, f, k + 5, 0.006 * ((j * 7 + 2 * k) % 5))
					c, d = e, f
				end
			end
		end
	end
	assert(count > 0 and count <= 1000, "Sai số khối")
	block:SetAttribute("Parts", count)
	block.Parent = root
	task.wait()
	return { key, count }
end
return build
