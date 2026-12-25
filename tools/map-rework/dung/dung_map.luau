--!strict
-- Dựng map Hồ Marlow mới trong Studio từ dung.json và bảng ô nền. Chạy ở chế độ Edit, place Map Test 1. Không publish.
-- Dùng: local D = require(module này); D.chay(HttpService:JSONDecode(dung), JSONDecode(ô nền kèm id), { "NEN", "SAN", "P01", ... })
-- Mỗi phần là một thư mục con riêng, chạy lại phần nào thì phần đó được dựng lại từ đầu; không đụng tới Workspace.Map08 cũ.

local AssetService = game:GetService("AssetService")
local PhysicsService = game:GetService("PhysicsService")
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

function D.phan(ten: string, ds: { Mon }): (number, { string })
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
			local n, thieu = D.phan(ten, assert(d.phan[ten], "Không có phần " .. ten))
			ra[ten] = if #thieu > 0 then { n = n, thieu = thieu } else n
		end
	end
	return ra
end

return D
