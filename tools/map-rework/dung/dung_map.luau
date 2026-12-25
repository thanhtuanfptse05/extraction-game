--!strict
-- Dựng map Hồ Marlow mới trong Studio từ dung.json và bảng ô nền. Chạy ở chế độ Edit, place Map Test 1. Không publish.
-- Dùng: local D = require(module này); D.chay(HttpService:JSONDecode(dung), JSONDecode(ô nền kèm id), { "NEN", "SAN", "P01", ... })
-- Mỗi phần là một thư mục con riêng, chạy lại phần nào thì phần đó được dựng lại từ đầu; không đụng tới Workspace.Map08 cũ.

local AssetService = game:GetService("AssetService")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local PLACE = 136080559577270 -- Map Test 1
local TEN = "Map08_Moi"
local SAN = -0.11 -- mặt sàn đi được, trùng Config/Map08.floorY
local CAO_TUONG = 12.4

local D = {}

type Mon = { any }

local function goc(): Folder
	assert(game.PlaceId == PLACE, "Sai place: chỉ chạy trong Map Test 1")
	local f = workspace:FindFirstChild(TEN)
	if not f then
		f = Instance.new("Folder")
		f.Name = TEN
		f.Parent = workspace
	end
	return f :: Folder
end

local function muc(cha: Instance, ten: string): Folder
	local cu = cha:FindFirstChild(ten)
	if cu then
		cu:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = ten
	return f
end

-- Hai nhóm va chạm mà code game dựa vào (Util/MapRay): MapLimits chỉ chặn người, tia MapRay bay qua.
function D.nhom()
	for _, ten in { "MapLimits", "MapRay" } do
		if not PhysicsService:IsCollisionGroupRegistered(ten) then
			PhysicsService:RegisterCollisionGroup(ten)
		end
	end
	PhysicsService:CollisionGroupSetCollidable("MapRay", "MapLimits", false)
	PhysicsService:CollisionGroupSetCollidable("MapLimits", "MapLimits", false)
	PhysicsService:CollisionGroupSetCollidable("Default", "MapLimits", true)
end

local function kho(): { [string]: BasePart }
	local kit = assert(ServerStorage:FindFirstChild("KitMap"), "Chưa có ServerStorage.KitMap")
	local t = {}
	for _, d in kit:GetDescendants() do
		if d:IsA("MeshPart") then
			t[d.Name] = d
		end
	end
	return t
end

-- Mẫu mây khối: chép nhóm `sky` của KitMap sang ReplicatedStorage.MapSky để máy người chơi tự đặt lên trời
-- (Controllers/CloudController). Trả về số mẫu.
function D.may(): number
	assert(game.PlaceId == PLACE, "Sai place: chỉ chạy trong Map Test 1")
	local nguon = assert(ServerStorage.KitMap:FindFirstChild("sky"), "Chưa có nhóm sky trong KitMap")
	local dich = muc(ReplicatedStorage, "MapSky")
	for _, mau in nguon:GetChildren() do
		local p = mau:Clone()
		if p:IsA("BasePart") then -- tự sáng: sáng tối đã tô sẵn trong màu đỉnh, đáy mây không bị xám
			p.Material = Enum.Material.Neon
			p.MaterialVariant = ""
		end
		p.Parent = dich
	end
	dich.Parent = ReplicatedStorage
	return #dich:GetChildren()
end

local function khoi(ten: string, size: Vector3, cf: CFrame, nhom: string): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Anchored = true
	p.CanTouch = false
	p.Transparency = 1
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.CollisionGroup = nhom
	return p
end

function D.nen(o: { any }): number
	local f = muc(goc(), "Nen")
	for _, m in o do
		local p = AssetService:CreateMeshPartAsync(
			Content.fromAssetId(m.meshId),
			{ CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise }
		)
		p.Name = m.name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Color = Color3.new(1, 1, 1)
		p.Material = Enum.Material.Plastic
		p.MaterialVariant = "DatSet"
		p.CastShadow = not string.find(m.name, "^nuoc")
		p.Size = Vector3.new(m.size[1], m.size[2], m.size[3])
		p.CFrame = CFrame.new(m.tam[1], m.tam[2] + SAN, m.tam[3])
		p.Parent = f
	end
	f.Parent = goc()
	return #o
end

local function tuong(f: Folder, ds: { any }, ten: string, day: number, nhom: string, cao: number?)
	for _, t in ds do
		local a, b = Vector3.new(t[1], 0, t[2]), Vector3.new(t[3], 0, t[4])
		local h: number = cao or t[5]
		local giua = (a + b) / 2 + Vector3.new(0, SAN + h / 2 - 0.5, 0)
		local dai = (b - a).Magnitude
		khoi(ten, Vector3.new(day, h + 1, dai + day), CFrame.lookAt(giua, giua + (b - a)), nhom).Parent = f
	end
end

function D.san(d: any): number
	D.nhom()
	local f = muc(goc(), "Collision")
	local x, z, rx, rz = d.san[1], d.san[2], d.san[3], d.san[4]
	for i = 0, 1 do -- một Part dài tối đa 2048 stud nên chia bốn
		for j = 0, 1 do
			khoi(
				"Floor",
				Vector3.new(rx / 2, 4, rz / 2),
				CFrame.new(x + (i - 0.5) * rx / 2, SAN - 2, z + (j - 0.5) * rz / 2),
				"Default"
			).Parent =
				f
		end
	end
	tuong(f, d.tuong, "Bank", 0.4, "MapLimits", CAO_TUONG)
	tuong(f, d.chan, "Hill", 1.5, "Default", nil)
	f.Parent = goc()
	return 4 + #d.tuong + #d.chan
end

function D.phan(
	ten: string,
	ds: { Mon },
	co: { [string]: number },
	tan: { [string]: { cao: number, r: number } }
): (number, { string })
	local f, kit, thieu = muc(goc(), ten), kho(), {}
	for i, m in ds do
		local mau = kit[m[1]]
		if not mau then
			table.insert(thieu, m[1])
			continue
		end
		local p = mau:Clone()
		if m[6] then
			p.Size = Vector3.new(p.Size.X, p.Size.Y, p.Size.Z * m[6])
		end
		local ty = co[m[1]]
		if ty then
			p.Size *= ty
			p.PivotOffset = CFrame.new(p.PivotOffset.Position * ty) * p.PivotOffset.Rotation
		end
		p:PivotTo(CFrame.new(m[2], SAN + m[5], m[3]) * CFrame.Angles(0, math.rad(m[4]), 0))
		p.Parent = f
		-- cây chỉ va chạm ở thân, và chỉ những cây đứng trên mặt phẳng nơi người chơi tới được
		local dk, cao = mau:GetAttribute("TrunkD"), mau:GetAttribute("TrunkH")
		if dk and cao and m[5] < 0.5 then
			local v = khoi(
				"VaCham",
				Vector3.new(cao, dk, dk),
				CFrame.new(m[2], SAN + cao / 2, m[3]) * CFrame.Angles(0, 0, math.rad(90)),
				"Default"
			)
			v.Shape = Enum.PartType.Cylinder
			v.Parent = f
		end
		-- tán xòe thấp hơn đầu người: khối chặn người, đạn và tia vẫn bay qua lá
		local la = tan[m[1]]
		if la and m[5] < la.cao then
			local v = khoi(
				"VaChamTan",
				Vector3.new(7, la.r * 2, la.r * 2),
				CFrame.new(m[2], SAN + m[5] + 3.5, m[3]) * CFrame.Angles(0, 0, math.rad(90)),
				"MapLimits"
			)
			v.Shape = Enum.PartType.Cylinder
			v.Parent = f
		end
		if i % 400 == 0 then
			task.wait()
		end
	end
	f.Parent = goc()
	return #ds - #thieu, thieu
end

function D.chay(d: any, o: { any }, chon: { string }): { [string]: any }
	local ra = {}
	for _, ten in chon do
		if ten == "NEN" then
			ra[ten] = D.nen(o)
		elseif ten == "SAN" then
			ra[ten] = D.san(d)
		else
			local n, thieu = D.phan(ten, assert(d.phan[ten], "Không có phần " .. ten), d.co or {}, d.tan or {})
			ra[ten] = if #thieu > 0 then { n = n, thieu = thieu } else n
		end
	end
	return ra
end

-- Ánh sáng, không khí, bầu trời của bộ phong cách faceted-clay-daylight (style.toml: map.lighting.props, map.atmosphere, map.post, map.bloom, map.sky).
-- troi: { Ft = "rbxassetid://...", Bk, Rt, Lf, Up, Dn }, bản đã tải dưới tài khoản chủ game Dev. Giá trị cũ được cất vào ServerStorage.AnhSang_Cu.
function D.anh_sang(troi: { [string]: string })
	assert(game.PlaceId == PLACE, "Sai place: chỉ chạy trong Map Test 1")
	local L = game:GetService("Lighting")
	if not ServerStorage:FindFirstChild("AnhSang_Cu") then
		local cu = Instance.new("Folder")
		cu.Name = "AnhSang_Cu"
		for _, k in
			{
				"ClockTime",
				"GeographicLatitude",
				"Brightness",
				"Ambient",
				"OutdoorAmbient",
				"ColorShift_Top",
				"ColorShift_Bottom",
				"EnvironmentDiffuseScale",
				"EnvironmentSpecularScale",
				"ExposureCompensation",
				"GlobalShadows",
				"ShadowSoftness",
			}
		do
			cu:SetAttribute(k, (L :: any)[k])
		end
		for _, c in L:GetChildren() do
			c.Parent = cu
		end
		cu.Parent = ServerStorage
	end
	for _, c in L:GetChildren() do
		c:Destroy()
	end
	L.ClockTime = 14
	L.GeographicLatitude = 52
	L.Brightness = 2.1
	L.Ambient = Color3.fromHex("#6E737E")
	L.OutdoorAmbient = Color3.fromHex("#949BA8")
	L.ColorShift_Top = Color3.fromHex("#FFF6E0")
	L.ColorShift_Bottom = Color3.new()
	L.EnvironmentDiffuseScale = 0.25
	L.EnvironmentSpecularScale = 0.15
	L.ExposureCompensation = 0
	L.GlobalShadows = true
	L.ShadowSoftness = 0.3
	local function them(lop: string, p: { [string]: any })
		local o = Instance.new(lop)
		for k, v in p do
			(o :: any)[k] = v
		end
		o.Parent = L
	end
	them("Atmosphere", {
		Density = 0.16,
		Offset = 0.35,
		Color = Color3.fromHex("#C3E0F5"),
		Decay = Color3.fromHex("#78AFE1"),
		Haze = 0.6,
		Glare = 0.15,
	})
	them(
		"ColorCorrectionEffect",
		{ Brightness = 0, Contrast = 0.1, Saturation = 0.15, TintColor = Color3.fromHex("#FFFDF8") }
	)
	them("BloomEffect", { Intensity = 0.15, Threshold = 1.6, Size = 20 })
	local anh: { [string]: any } = { CelestialBodiesShown = false, StarCount = 0 }
	for _, mat in { "Ft", "Bk", "Rt", "Lf", "Up", "Dn" } do
		anh["Skybox" .. mat] = assert(troi[mat], "thiếu ảnh trời " .. mat)
	end
	them("Sky", anh)
end

-- Cho một hộp cỡ thân người (rộng 2, từ 1,2 tới 5,2 stud) đi hết các cửa và tuyến trong kiem.json, trả về chỗ bị vật cản.
function D.kiem(k: any): { [string]: any }
	local map = goc()
	local than = Instance.new("Part")
	than.Size = Vector3.new(2, 4, 1)
	than.Anchored = true
	than.CanCollide = true
	than.Transparency = 1
	than.Parent = workspace
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = { map }
	op.RespectCanCollide = true
	local vuong: { any } = {}
	local so = 0
	local function di(ten: string, a: Vector3, b: Vector3)
		local dai = (b - a).Magnitude
		local n = math.max(1, math.ceil(dai))
		for i = 0, n do
			than.CFrame = CFrame.lookAt(a:Lerp(b, i / n), b + (b - a).Unit)
			so += 1
			if so % 2000 == 0 then
				task.wait()
			end
			local cham = workspace:GetPartsInPart(than, op)
			if #cham > 0 then
				local p = than.Position
				table.insert(vuong, { ten, math.round(p.X), math.round(p.Z), cham[1]:GetFullName() })
				return
			end
		end
	end
	local y = SAN + 3.2
	for _, c in k.cua do
		di("cửa " .. c[1], Vector3.new(c[2], y, c[3]), Vector3.new(c[4], y, c[5]))
	end
	for _, t in k.tuyen do
		for i = 1, #t[2] - 1 do
			local a, b = t[2][i], t[2][i + 1]
			di(t[1], Vector3.new(a[1], y, a[2]), Vector3.new(b[1], y, b[2]))
		end
	end
	than:Destroy()
	return { diem = so, vuong = vuong }
end

return D
