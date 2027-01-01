--!strict
-- Nạp model thật của các món từ Roblox vào ReplicatedStorage.Models (phiếu docs/demos/GD1.7-dua-model-vao-game.md,
-- hợp đồng Contracts/Assets). Chạy ở mọi place.
--   * Mỗi mục danh mục có assetId: InsertService:LoadAsset (Rojo không đồng bộ được MeshPart.MeshId, nên model
--     nạp lúc chạy theo mã asset, không nằm trong file place).
--   * Ghép từng MeshPart vào đúng mảnh theo tên, kiểm cỡ với danh mục: cùng tỉ lệ ba trục thì co về đúng cỡ,
--     lệch trục thì bỏ model đó (code vẫn nhận khối xám) và báo lỗi để sửa.
--   * Đặt mảnh theo tâm danh mục, thêm điểm gắn, gỡ mọi script lẫn trong gói.
-- Chưa nạp xong, nạp lỗi hay chưa có assetId: Models/Spawner trả khối xám đúng cỡ, game vẫn chạy.

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local Catalog = require(ReplicatedStorage.Shared.Models.Catalog)
local Shape = require(ReplicatedStorage.Shared.Models.Shape)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Log = require(ReplicatedStorage.Shared.Util.Log)

type ModelEntry = Assets.ModelEntry

local ModelService = {}

local folder: Folder

local function vector(v: Assets.Vec3): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

-- Tìm MeshPart của một mảnh trong gói: đúng tên, rồi tên bắt đầu bằng tên đó (bộ nhập có thể thêm đuôi), rồi
-- (model một mảnh) MeshPart duy nhất của gói.
local function findMesh(meshes: { MeshPart }, entry: ModelEntry, piece: string): MeshPart?
	local name = Shape.meshName(entry, piece)
	for _, mesh in meshes do
		if mesh.Name == name then
			return mesh
		end
	end
	for _, mesh in meshes do
		if string.sub(mesh.Name, 1, #name) == name then
			return mesh
		end
	end
	if #entry.pieces == 1 and #meshes == 1 then
		return meshes[1]
	end
	return nil
end

-- Dựng model thật từ gói nạp về. Trả nil (kèm lý do) khi không dùng được.
local function assemble(entry: ModelEntry, container: Instance): (Model?, string?)
	local meshes: { MeshPart } = {}
	for _, item in container:GetDescendants() do
		if item:IsA("LuaSourceContainer") then
			item:Destroy()
		elseif item:IsA("MeshPart") then
			table.insert(meshes, item)
		end
	end
	local model = Instance.new("Model")
	model.Name = entry.id
	local centers = Catalog.centers[entry.id]
	local texture = Catalog.textures[entry.id]
	for _, piece in Shape.layout(entry, centers) do
		local mesh = findMesh(meshes, entry, piece.name)
		if mesh == nil then
			model:Destroy()
			return nil, `không thấy MeshPart của mảnh {piece.name} (có {#meshes} MeshPart)`
		end
		local size = mesh.Size
		local factor = Shape.scaleFactor(piece.size, { size.X, size.Y, size.Z })
		if factor == nil then
			model:Destroy()
			return nil,
				`mảnh {piece.name} lệch trục: nạp về {size}, danh mục {vector(piece.size)} (xoay hoặc đổi trục khi xuất)`
		end
		if math.abs(factor - 1) > Shape.SCALE_TOLERANCE then
			Log.warn(`model {entry.id}.{piece.name}: cỡ nạp về {size} lệch danh mục, co x{factor}`)
			mesh.Size = size * factor
		end
		if texture and mesh.TextureID == "" then
			local applied = pcall(function()
				mesh.TextureID = `rbxassetid://{texture}`
			end)
			if not applied then
				Log.warn(`model {entry.id}.{piece.name}: không gán được texture dự phòng {texture}`)
			end
		end
		for _, child in mesh:GetChildren() do
			if not child:IsA("SurfaceAppearance") then
				child:Destroy()
			end
		end
		if entry.source and string.sub(entry.source, -4) == ".glb" then
			mesh.Color = Color3.new(1, 1, 1)
			mesh.Material = Enum.Material.SmoothPlastic
			mesh.Transparency = if piece.name == "Kinh" then 0.35 else 0
		end
		mesh.Name = piece.name
		mesh.CFrame = CFrame.new(vector(piece.center))
		Spawner.preparePart(mesh)
		mesh.Parent = model
	end
	Spawner.finish(model, entry, true)
	return model, nil
end

local function load(entry: ModelEntry)
	local assetId = entry.assetId
	if assetId == nil then
		return
	end
	local ok, result = pcall(InsertService.LoadAsset, InsertService, assetId)
	if not ok then
		Log.error(`model {entry.id}: nạp asset {assetId} lỗi: {result}`)
		return
	end
	local container = result :: Instance
	local model, problem = assemble(entry, container)
	container:Destroy()
	if model == nil then
		Log.error(`model {entry.id}: không dùng được asset {assetId}: {problem}; giữ khối xám`)
		return
	end
	local old = folder:FindFirstChild(entry.id)
	if old then
		old:Destroy()
	end
	model.Parent = folder
end

function ModelService:Init()
	local existing = ReplicatedStorage:FindFirstChild(Assets.FOLDER)
	if existing and existing:IsA("Folder") then
		folder = existing
	else
		folder = Instance.new("Folder")
		folder.Name = Assets.FOLDER
		folder.Parent = ReplicatedStorage
	end
	for _, entry in Catalog.list do
		local problems = Shape.problems(entry, Catalog.centers[entry.id])
		if #problems > 0 then
			Log.error(`danh mục model lỗi: {table.concat(problems, "; ")}`)
		end
	end
end

function ModelService:Start()
	local pending, total = 0, 0
	for _, entry in Catalog.list do
		if entry.assetId then
			total += 1
			pending += 1
			task.spawn(function()
				load(entry)
				pending -= 1
				if pending == 0 then
					local ready = 0
					for _, child in folder:GetChildren() do
						if child:GetAttribute("ModelReal") == true then
							ready += 1
						end
					end
					Log.info(
						`model: nạp xong {ready}/{total} model thật, {#Catalog.list - ready} món dùng khối xám`
					)
				end
			end)
		end
	end
	if total == 0 then
		Log.info(`model: chưa có model nào có mã asset, {#Catalog.list} món dùng khối xám`)
	end
end

return ModelService
