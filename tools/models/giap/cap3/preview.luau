-- Lune only. Creates independent local Studio files from the two QA builds.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local serde = require("@lune/serde")
local args = require("@lune/process").args
local full = args[3] == "all"
local out = if full then "build/giap-7-cap/" else "build/giap-mu-cap3-r15/"
local source = "tools/models/giap/cap3/"
local data = serde.decode("json", fs.readFile(out .. "pieces.json"))
local F, V, RGB = r.CFrame.new, r.Vector3.new, r.Color3.fromRGB
local function make(class, name, parent)
	local inst = r.Instance.new(class)
	inst.Name, inst.Parent = name, parent
	return inst
end
local rig = r.deserializeModel(fs.readFile(args[1] .. "/avatar/characterR15.rbxm"))[1]
assert(rig:FindFirstChild("UpperTorso") and rig:FindFirstChild("Head"), "Need Roblox R15")
rig.Name = "StarterCharacter"
rig.PrimaryPart = rig.HumanoidRootPart
rig.Humanoid.AutomaticScalingEnabled = false
rig.Humanoid.DisplayDistanceType = r.Enum.HumanoidDisplayDistanceType.None
for _, v in rig:GetChildren() do
	if v:IsA("BasePart") then
		local skin = v.Name == "Head" or v.Name:find("Hand")
		local pant = v.Name:find("Leg") or v.Name:find("Foot")
		v.Color = if skin then RGB(239, 176, 122) elseif pant then RGB(80, 75, 75) else RGB(115, 108, 108)
		v.Anchored = false
	end
end
local face = rig.Head:FindFirstChildWhichIsA("Decal") or make("Decal", "face", rig.Head)
face.Texture = "rbxasset://textures/face.png"
local function parts(parent, id, person)
	local pack = make("Model", id, parent)
	pack:SetAttribute("ModelReal", true)
	for _, row in data[id].parts do
		local arm = (person or rig)[row.bone]
		local mount = arm[row.point]
		local obj = make("MeshPart", row.name, pack)
		obj.MeshId = "rbxasset://DesertR15/" .. args[2] .. "/" .. row.file
		obj.Size = V(table.unpack(row.size))
		obj.InitialSize = obj.Size
		obj.DoubleSided = false
		if row.name == "Kinh" then
			obj.Transparency = 0.35
		end
		obj.Color = RGB(255, 255, 255)
		if full then
			obj.Material = r.Enum.Material.SmoothPlastic
			local size = if id:sub(1, 2) == "GT" then 1024 else 512
			obj:SetAttribute("FieldSize", size)
			obj.TextureID = "rbxasset://DesertR15/" .. args[2] .. "/field-" .. size .. "-color.png"
		end
		obj.CanCollide, obj.CanQuery, obj.CanTouch = false, false, false
		obj.Anchored, obj.Massless = person ~= nil, true
		obj.RenderFidelity = r.Enum.RenderFidelity.Precise
		local delta = F(table.unpack(row.offset))
		obj.CFrame = if person then arm.CFrame * delta else delta
		local socket = make("Attachment", row.point, obj)
		socket.CFrame = delta:Inverse() * mount.CFrame
		assert((delta * socket.CFrame).Position:FuzzyEq(mount.CFrame.Position, 0.0001))
	end
	return pack
end
local function display(root, id, cf)
	local dummy = rig:Clone()
	dummy.Name = "R15_" .. id
	local origin = dummy.UpperTorso.CFrame * F(0, -3.2, 0)
	for _, v in dummy:GetDescendants() do
		if v:IsA("BasePart") then
			v.Anchored = true
			v.CanCollide, v.CanQuery, v.CanTouch = false, false, false
			v.CFrame = cf * origin:ToObjectSpace(v.CFrame)
		elseif v:IsA("BaseScript") then
			v.Enabled = false
		end
	end
	parts(dummy, "GT" .. id, dummy)
	parts(dummy, "MU" .. id, dummy)
	dummy.Parent = root
end
local function build(base)
	local game = r.deserializePlace(
		fs.readFile("build/Base16B-16.04/" .. (if base then "QA16B-Local.rbxl" else "ExtractionGame.rbxl"))
	)
	local world = game:GetService("Workspace")
	local storage = game:GetService("ReplicatedStorage")
	local starter = game:GetService("StarterPlayer")
	assert(storage.PlaceRole.Value == (if base then "base" else "raid"), "Unexpected PlaceRole")
	local count = 0
	for _, s in game:GetDescendants() do
		if s:IsA("LuaSourceContainer") then
			local code, n = s.Source:gsub("DataStoreService:GetDataStore%(", "blockedStore(")
			if n > 0 then
				assert(not base, "Unguarded Base file")
				s.Source = "local function blockedStore(...) error('403 local test only') end\n" .. code
			end
			if s.Source:find("local function blockedStore", 1, true) then
				count += 1
			end
			assert(not s.Source:find(":GetDataStore%s*%(") and not s.Source:find(":GetOrderedDataStore%s*%("), s.Name)
		end
	end
	assert(count == 4, "All four modules must be guarded")
	world:SetAttribute("StudioTestNoSave", true)
	world:SetAttribute("StudioUseRealData", false)
	world:SetAttribute("DesertFitQA", args[2])
	world:SetAttribute("DesertFitFull", full)
	assert(not starter:FindFirstChild("StarterCharacter"), "Existing StarterCharacter")
	starter.LoadCharacterAppearance = false
	rig:Clone().Parent = starter
	-- Hai đầu vào phòng thử được dựng trước khi sửa camera sát tường.
	if full then
		local util = storage.Shared.Util
		local fade = util:FindFirstChild("CameraFade") or make("ModuleScript", "CameraFade", util)
		fade.Source = fs.readFile("src/Shared/Util/CameraFade.luau")
		storage.Shared.Config.Movement.Source = fs.readFile("src/Shared/Config/Movement.luau")
		starter.StarterPlayerScripts.Client.Controllers.CameraController.Source =
			fs.readFile("src/Client/Controllers/CameraController.luau")
	end
	local store = make("Folder", "DesertFit", storage)
	make("RemoteEvent", "TryOn", store)
	for id in data do
		parts(store, id, nil)
	end
	make("Script", "DesertFitServer", game:GetService("ServerScriptService")).Source =
		fs.readFile(source .. "server.luau")
	make("LocalScript", "DesertFitClient", starter.StarterPlayerScripts).Source = fs.readFile(source .. "client.luau")
	if base then
		local scene = make("Folder", "Desert_R15", world)
		local center = F(80, 0.26, 292) * r.CFrame.Angles(0, -math.pi / 2, 0)
		if full then
			center = F(0, 150, 0) * center
			local function slab(name, offset, size, color)
				local part = make("Part", name, scene)
				part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
				part.CastShadow = false
				part.Size, part.CFrame, part.Color, part.Material =
					size, center * offset, color, r.Enum.Material.SmoothPlastic
			end
			slab("Wall", F(0, 5.78, 1.87), V(100, 40, 0.3), RGB(222, 220, 222))
			for i = 1, 12 do
				local x, y = (2.5 - ((i - 1) % 6)) * 4.58, if i <= 6 then 6.55 else 0
				display(scene, i, center * F(x, y, 0))
				slab("Stand" .. i, F(x, y - 0.109, 0), V(4.52, 0.213, 3.36), RGB(55, 60, 69))
			end
		else
			display(scene, 3, center * F(2.29, 0, 0))
			display(scene, 4, center * F(-2.29, 0, 0))
		end
		local camera = world:FindFirstChildWhichIsA("Camera") or make("Camera", "Camera", world)
		camera.CFrame = r.CFrame.lookAt(V(92.3, 3.61, 292), V(80, 3.04, 292))
		camera.Focus = F(80, 3.04, 292)
		camera.FieldOfView = 30
		if full then
			camera.CFrame = r.CFrame.lookAt(V(114, 156.46, 292), V(80, 156.35, 292))
			camera.Focus = F(80, 156.35, 292)
		end
		world.CurrentCamera = camera
	end
	local file = out .. (if base then "ThuGiap-Base-" else "ThuGiap-Raid-") .. args[2] .. ".rbxl"
	assert(not fs.isFile(file .. ".lock"), "Already open")
	fs.writeFile(file, r.serializePlace(game))
	print(file, count, "store modules guarded", #world:GetDescendants(), "objects")
end
build(true)
build(false)
