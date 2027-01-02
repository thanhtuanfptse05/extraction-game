--!strict
-- Nạp model 11 NPC căn cứ từ Roblox vào ReplicatedStorage.Models (mẫu `npc_<mã>`); máy người chơi đặt mẫu vào chỗ NPC
-- và cho cử động (Controllers/NpcController). Mã asset: Models/NpcIds, bảng mảnh và khớp: Models/NpcParts, cả hai
-- sinh bởi tools/models/npc/ghi_npc.py. Chưa có mã hay nạp lỗi thì NPC đó vẫn là khối có biển tên như trước.

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local GunAlign = require(ReplicatedStorage.Shared.Models.GunAlign)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local NpcIds = require(ReplicatedStorage.Shared.Models.NpcIds)
local Npcs = require(ReplicatedStorage.Shared.Config.Npcs)
local NpcParts = require(ReplicatedStorage.Shared.Models.NpcParts)

local MAX_ERROR = 0.02 -- tâm các mảnh lệch hơn mức này thì tệp nạp về không phải model mong đợi

local NpcModelService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function modelsFolder(): Folder
	local existing = ReplicatedStorage:FindFirstChild(Assets.FOLDER)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = Assets.FOLDER
	folder.Parent = ReplicatedStorage
	return folder
end

-- Mẫu dựng theo trục của thân: gốc giữa hai bàn chân, mặt trước -Z. Trả nil kèm lý do khi tệp không dùng được.
local function assemble(id: string, container: Instance): (Model?, string?)
	local found: { [string]: MeshPart } = {}
	for _, item in container:GetDescendants() do
		if item:IsA("MeshPart") then
			found[item.Name] = item
		end
	end
	local npc = NpcParts[id]
	local expected, actual = {}, {}
	for name, mesh in npc.meshes do
		local part = found[name]
		if not part then
			return nil, `thiếu mảnh {name}`
		end
		table.insert(expected, mesh.center)
		table.insert(actual, { part.Position.X, part.Position.Y, part.Position.Z })
	end
	local turns, err = GunAlign.fit(expected, actual)
	if err > MAX_ERROR then
		return nil, `tâm các mảnh lệch bảng ({err})`
	end
	local back = CFrame.Angles(0, -math.rad(90) * turns, 0)
	local model = Instance.new("Model")
	model.Name = `npc_{id}`
	for name, mesh in npc.meshes do
		local part = found[name]
		for _, child in part:GetChildren() do
			if not child:IsA("SurfaceAppearance") then
				child:Destroy()
			end
		end
		local rotation = back * part.CFrame.Rotation
		-- Cỡ ghi theo trục của thân; đổi sang trục của lưới.
		local size = rotation:Inverse():VectorToWorldSpace(Vector3.new(mesh.size[1], mesh.size[2], mesh.size[3]))
		part.Size = Vector3.new(math.abs(size.X), math.abs(size.Y), math.abs(size.Z))
		part.PivotOffset = CFrame.identity
		part.CFrame = CFrame.new(mesh.center[1], mesh.center[2], mesh.center[3]) * rotation
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		if mesh.outline then
			-- Nét viền là lưới lộn trái bọc ngoài thân: tự sáng để đều màu, không đổ bóng lên thân.
			part.Color = Color3.fromHex(mesh.outline)
			part.Material = Enum.Material.Neon
			part.CastShadow = false
		end
		part.Parent = model
	end
	return model, nil
end

function NpcModelService:Start()
	if not Npcs.enabled then
		return
	end
	local folder = modelsFolder()
	for id in NpcParts do
		local asset = NpcIds[id]
		if asset == nil then
			Log.warn(`NPC {id}: chưa có mã asset, giữ khối có biển tên`)
			continue
		end
		task.spawn(function()
			local ok, result = pcall(InsertService.LoadAsset, InsertService, asset)
			if not ok then
				Log.error(`NPC {id}: nạp asset {asset} lỗi: {result}`)
				return
			end
			local container = result :: Instance
			local model, problem = assemble(id, container)
			container:Destroy()
			if model == nil then
				Log.error(`NPC {id}: không dùng được asset {asset}: {problem}`)
				return
			end
			model.Parent = folder
		end)
	end
end

return NpcModelService
