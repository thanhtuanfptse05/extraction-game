--!strict
-- Dựng map Hồ Marlow mới trong Studio từ dung.json và bảng ô nền. Chạy ở chế độ Edit, place Marlow Lake. Không publish.
-- Dùng: local D = require(module này); D.chay(HttpService:JSONDecode(dung), JSONDecode(ô nền kèm id), { "NEN", "SAN", "P01", ... })
-- Mỗi phần là một thư mục con riêng, chạy lại phần nào thì phần đó được dựng lại từ đầu. Map cũ đã cất trong ServerStorage.

local AssetService = game:GetService("AssetService")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local PLACE = 136080559577270 -- Marlow Lake
local TEN = "Map08" -- bản cũ đã cất vào ServerStorage, bản đang chơi mang tên này
local SAN = -0.11 -- mặt sàn đi được, trùng Config/Map08.floorY
local CAO_TUONG = 12.4

local D = {}

type Mon = { any }
type Tan = { cao: number, r: number, tren: number }

local function goc(): Folder
	assert(game.PlaceId == PLACE, "Sai place: chỉ chạy trong Marlow Lake")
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

-- Hai nhóm va chạm mà code game dựa vào (Shared/Core/MapRay): MapLimits chỉ chặn người, tia MapRay bay qua.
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
	assert(game.PlaceId == PLACE, "Sai place: chỉ chạy trong Marlow Lake")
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

-- Trạm rút (lop-game/tram.py): chép mẫu xe, trại và lùm che sang ReplicatedStorage.MapCamp để máy người chơi tự đặt
-- (Controllers/ExtractCampController) và MapService đặt lùm. Trả về số mẫu.
function D.tram(): number
	assert(game.PlaceId == PLACE, "Sai place: chỉ chạy trong Marlow Lake")
	local kit = kho()
	local dich = muc(ReplicatedStorage, "MapCamp")
	for _, ten in
		{
			"san_dat",
			"xe_san",
			"mai_bat",
			"ban_do_san",
			"jeep",
			"gia_da",
			"campfire",
			"noi_treo",
			"stool",
			"vong_rut",
			"den_hieu",
			"lum_xe",
			"lum_jeep",
		}
	do
		local p = assert(kit[ten], "KitMap thiếu " .. ten):Clone()
		if ten == "vong_rut" then -- vòng rút tự sáng để nhìn rõ cả trong bóng cây
			p.Material = Enum.Material.Neon
			p.MaterialVariant = ""
		end
		if ten == "vong_rut" or ten == "san_dat" then
			p.CastShadow = false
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

-- Món mà khối bao lồi (Hull) hay hộp (Box) lúc tải lên lấp cả chỗ mắt thấy trống: đổi sang khối tách nhỏ bám hình.
-- Danh sách đo bằng tia trong Studio ngày 25/12. Tệp nguồn model/export_fbx.py ghi cùng danh sách cho lần tải sau.
local BAM_HINH = {
	"flag_camp",
	"car_wreck",
	"boat_beached",
	"log_pile",
	"hay_stack",
	"saw_table",
	"wheelbarrow",
	"stall_table",
	"cot",
	"concrete_pipe",
	"drill_press",
	"stool",
	"bench",
	"bed",
	"desk",
	"well",
	"roof_shed_24",
	"stack",
	"sign_gas",
	"roof_16_lam",
	"roof_24_la",
	"roof_24_san",
	"roof_24_thong",
	"roof_32_lam",
	"roof_32_san",
	"roof_32_thong",
	"lamp",
	"campfire",
}

-- Đổi kiểu va chạm ngay trong ServerStorage.KitMap, không tải lại model. Chạy lại không sao. Trả về tên đã đổi và tên thiếu.
function D.va_cham(chon: { string }?): ({ string }, { string })
	assert(game.PlaceId == PLACE, "Sai place: chỉ chạy trong Marlow Lake")
	local kit, xong, thieu = kho(), {}, {}
	for _, ten in chon or BAM_HINH do
		local p = kit[ten]
		if not p or not p:IsA("MeshPart") then
			table.insert(thieu, ten)
			continue
		end
		local moi = AssetService:CreateMeshPartAsync(p.MeshContent, {
			CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition,
			RenderFidelity = p.RenderFidelity,
		})
		if p:GetAttribute("VaChamCu") == nil then
			p:SetAttribute("VaChamCu", p.CollisionFidelity.Name)
		end
		p:ApplyMesh(moi)
		p.CanCollide = true
		p.CanQuery = true
		moi:Destroy()
		table.insert(xong, ten)
	end
	return xong, thieu
end

-- Đồ nhỏ, cây thấp và đồ trong nhà không cần đổ bóng: mắt không nhận ra, máy yếu đỡ phải vẽ.
local function do_bong(p: BasePart, phan: string, y: number): boolean
	if phan == "PHU" or p.Size.Y < 2.5 or string.find(p.Name, "^bush_") then
		return false
	end
	return not (string.find(phan, "^P%d") and y > 0.2 and y < 1 and p.Size.Y < 9)
end

function D.phan(ten: string, ds: { Mon }, co: { [string]: number }, tan: { [string]: Tan }): (number, { string })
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
		p.CastShadow = p.CastShadow and do_bong(p, ten, m[5])
		p.Parent = f
		-- cây chỉ va chạm ở thân, và chỉ những cây đứng trên mặt phẳng nơi người chơi tới được
		local dk, cao = mau:GetAttribute("TrunkD"), mau:GetAttribute("TrunkH")
		local la = tan[m[1]]
		if dk and cao and m[5] < 0.5 and not la then
			local v = khoi(
				"VaCham",
				Vector3.new(cao, dk, dk),
				CFrame.new(m[2], SAN + cao / 2, m[3]) * CFrame.Angles(0, 0, math.rad(90)),
				"Default"
			)
			v.Shape = Enum.PartType.Cylinder
			v.Parent = f
		end
		-- tán xòe thấp hơn đầu người: khối đặc từ mặt sàn lên (hở bên dưới thì ngồi chui vào được rồi kẹt), chặn người, đạn, mắt địch và camera (Tuán 25/12, câu 49 C)
		if la and m[5] < la.cao then
			local day, dinh = math.min(m[5], 0), m[5] + la.tren
			local v = khoi(
				"VaChamTan",
				Vector3.new(dinh - day, la.r * 2, la.r * 2),
				CFrame.new(m[2], SAN + (day + dinh) / 2, m[3]) * CFrame.Angles(0, 0, math.rad(90)),
				"Default"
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
	assert(game.PlaceId == PLACE, "Sai place: chỉ chạy trong Marlow Lake")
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
	assert(#map:GetChildren() > 10, "Thư mục map trống: đang đo nhầm chỗ")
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
