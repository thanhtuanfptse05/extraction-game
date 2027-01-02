-- Phủ lại ba khúc cua ngay trên ô nền cũ. Dải cỏ che mặt đường cũ, không thêm va chạm.
-- Màu lấy từ các tam giác trong nen.npz và giữ vật liệu DatSet.
local function draw(roads)
	assert(game.PlaceId == 78227367823729 and game.GameId == 10788644661, "Sai place")
	assert(not game:GetService("RunService"):IsRunning(), "Chỉ dựng ở Edit")
	local map = workspace:FindFirstChild("Map08")
	assert(map and map:GetAttribute("Version2") == game.PlaceId, "Thiếu nền Hồ Marlow 2")
	local root = Instance.new("Folder")
	root.Name = "Marlow2Roads"
	local function set(part, cf, size, color)
		part.Size = size
		part.Name = "Surface"
		part.CFrame = cf
		part.Anchored = true
		part.CanTouch = false
		part.CanCollide = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.Plastic
		part.MaterialVariant = "DatSet"
		part.Color = color
		part.Parent = root
	end

	-- Tách tam giác theo đường cao xuống cạnh dài nhất.
	local function face(a, b, c, color)
		local ab, bc, ac = (a - b).Magnitude, (b - c).Magnitude, (a - c).Magnitude
		if bc >= ab and bc >= ac then
			a, b, c = b, c, a
		elseif ac >= ab then
			a, b, c = c, a, b
		end
		local axis = (b - a).Unit
		local foot = a + axis * (c - a):Dot(axis)
		local h = (c - foot).Magnitude
		if h < 0.01 then
			return
		end
		local y = (c - foot).Unit
		for _, v in { a, b } do
			local length = (foot - v).Magnitude
			if length > 0.01 then
				local z = (foot - v).Unit
				set(
					Instance.new("WedgePart"),
					CFrame.fromMatrix((v + c) / 2, y:Cross(z), y, z),
					Vector3.new(0.04, h, length),
					color
				)
			end
		end
	end
	local function strip(points, width, level, base, paint, grassCover)
		local path = {}
		for _, p in points do
			table.insert(path, Vector3.new(p[1], -0.11 + level - 0.02, p[2]))
		end
		if grassCover then
			path[1] += (path[2] - path[1]).Unit * 2.25
			path[#path] += (path[#path - 1] - path[#path]).Unit * 2.25
		end
		local left, right
		local at = 7
		for i, v in path do
			local prev = if i == 1 then (path[2] - v).Unit else (v - path[i - 1]).Unit
			local nextDir = if i == #path then prev else (path[i + 1] - v).Unit
			local mid = (prev + nextDir).Unit
			local side = mid:Cross(Vector3.yAxis) * (width * 0.5 / mid:Dot(prev))
			local l, r = v + side, v - side
			if i > 1 then
				local color = base:Lerp(Color3.new(), 0.012 * (i % 3))
				face(left, right, l, color)
				face(l, right, r, base)
				if paint then
					local len = (v - path[i - 1]).Magnitude
					while at < len do
						local center = path[i - 1] + prev * at + Vector3.new(0, 0.02, 0)
						set(
							Instance.new("Part"),
							CFrame.lookAt(center, center + prev),
							Vector3.new(0.7, 0.04, 6),
							Color3.fromRGB(233, 229, 218)
						)
						at += 14
					end
					at -= len
				end
			end
			left, right = l, r
		end
	end
	for _, r in roads do
		local grass = if r.asphalt then Color3.fromRGB(106, 156, 86) else Color3.fromRGB(117, 165, 96)
		local road = if r.asphalt then Color3.fromRGB(127, 135, 152) else Color3.fromRGB(189, 149, 105)
		strip(r.before, r.width + 1.1, if r.asphalt then 0.051 else 0.019, grass, false, true)
		strip(r.after, r.width, if r.asphalt then 0.074 else 0.04, road, r.asphalt, false)
	end
	local old = map:FindFirstChild(root.Name)
	if old then
		old:Destroy()
	end
	root.Parent = map
	return #root:GetChildren()
end
return draw
