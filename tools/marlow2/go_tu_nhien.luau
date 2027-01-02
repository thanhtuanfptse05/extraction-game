--!strict
-- Bộ dựng ở Edit. Truyền từng gói do go_tu_nhien.py xuất, không tạo script chạy cùng trận.
local function rebuild(key: string, rows: { any }): { any }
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
	local root = map:FindFirstChild("Relief04R") :: Folder
	assert(
		root
			and root:GetAttribute("Build") == token
			and root:GetAttribute("BuildState") == "Ready"
			and root:GetAttribute("HillCount") == 87,
		"Sai lớp địa hình"
	)
	local label = "M2_04R_hills_17"
	local backup = storage:FindFirstChild(label)
	if key == "start" then
		assert(
			backup == nil and not root:GetAttribute("Hills17") and #map:GetDescendants() == 33458,
			"Cần bản 16 gốc"
		)
		for j = 0, 12 do
			local group = root:FindFirstChild(string.format("hill%02d", j)) :: Folder
			assert(
				group:GetAttribute("Build") == token and #group:GetChildren() == math.min(7, 87 - 7 * j),
				"Sai nhóm gò"
			)
			for _, old in group:GetChildren() do
				assert(#old:GetChildren() == 120 and old:GetAttribute("Peak") ~= nil, "Sai hình gò cũ")
			end
		end
		game:GetService("ChangeHistoryService"):SetWaypoint("Marlow 2 - truoc khi doi dang go")
		local folder = Instance.new("Folder")
		folder.Name = label
		folder:SetAttribute("Source", token)
		folder.Parent = storage
		return { key, game.PlaceId }
	end
	assert(backup and backup:GetAttribute("Source") == token, "Thiếu bản sao")
	if key == "finish" then
		assert(#backup:GetChildren() == 13 and #map:GetDescendants() == 32918, "Chưa đủ nhóm mới")
		for _, old in backup:GetChildren() do
			local block = root:FindFirstChild(old.Name)
			assert(
				block and block:GetAttribute("Hills17") and old:GetAttribute("Build") == token,
				"Thiếu nhóm thay thế"
			)
		end
		root:SetAttribute("Hills17", true)
		backup:Destroy()
		game:GetService("ChangeHistoryService"):SetWaypoint("Marlow 2 - song go lech")
		return { key, #map:GetDescendants() }
	end
	assert(key:match("^hill%d%d$") and not backup:FindFirstChild(key), "Sai tên hoặc trùng nhóm")
	local group = root:FindFirstChild(key) :: Folder
	assert(
		group and group:GetAttribute("Build") == token and not group:GetAttribute("Hills17"),
		"Nhóm đã thay đổi"
	)
	assert(#rows == #group:GetChildren(), "Sai số gò")
	local block = Instance.new("Folder")
	block.Name = key
	block:SetAttribute("Build", token)
	block:SetAttribute("Hills17", true)
	local function face(parent: Instance, a: Vector3, b: Vector3, c: Vector3, tone: Color3)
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
			local cf = CFrame.fromMatrix((v + c) / 2 - n * 0.145, x, up, z)
			local p = Instance.new("WedgePart")
			p.Name = "Go"
			p.Size = Vector3.new(0.29, height, length)
			p.CFrame = cf
			p.Anchored = true
			p.CastShadow = false
			p.CanTouch = false
			p.Material = Enum.Material.Plastic
			p.MaterialVariant = "DatSet"
			p.Color = tone
			p.Parent = parent
		end
	end

	local total = 0
	for _, hill in rows do
		local original = group:FindFirstChild(hill.id)
		assert(original and #original:GetChildren() == 120 and not block:FindFirstChild(hill.id), "Sai mã gò")
		local peak = Vector3.new(hill.peak[1], hill.peak[2], hill.peak[3])
		local before = original:GetAttribute("Peak") :: Vector3
		assert(
			math.abs(peak.Y - before.Y) < 0.002 and (peak - before).Magnitude < 18 and hill.slope < 18,
			"Sai đỉnh hoặc độ dốc"
		)
		local item = Instance.new("Folder")
		item.Name = hill.id
		item:SetAttribute("Build", token)
		item:SetAttribute("Peak", peak)
		item.Parent = block
		local vertices: { Vector3 } = {}
		for _, v in hill.verts do
			local pt = Vector3.new(v[1], v[2], v[3])
			assert(
				(pt - before).Magnitude < 50 and pt.Y >= -0.111 and pt.Y <= peak.Y + 0.001,
				"Điểm ngoài phạm vi"
			)
			table.insert(vertices, pt)
		end
		for _, f in hill.faces do
			face(item, vertices[f[1]], vertices[f[2]], vertices[f[3]], Color3.fromHex(f[4]))
		end
		assert(#item:GetChildren() == 2 * #hill.faces, "Thiếu nửa nêm")
		total += #item:GetChildren()
	end
	block:SetAttribute("Parts", total)
	group.Parent = backup
	block.Parent = root
	return { key, total, #backup:GetChildren() }
end
return rebuild
