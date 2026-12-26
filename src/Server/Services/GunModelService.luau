--!strict
-- Nạp model 20 khẩu súng tháo lắp từ Roblox vào ReplicatedStorage.Models (Models/GunIds, sinh bởi
-- tools/models/sung/ghi_sung.py). Mỗi khẩu một asset gồm nhiều MeshPart; mẫu nạp xong mang tên `gun_<khẩu>`,
-- Models/GunModels ghép thành khẩu súng theo bộ phụ kiện. Chưa nạp xong hay nạp lỗi thì code dùng model cũ.
--   * Cỡ từng lưới lấy theo bảng bộ phận (đơn vị model), không theo cỡ Roblox nhập về.
--   * Hướng: khẩu nạp xong đầu tiên cho biết bộ nhập đã xoay model mấy phần tư vòng (Models/GunAlign); mọi tệp
--     xuất cùng một cách nên dùng chung kết quả đó (bộ kính nhỏ và gần gốc, tự nó không đủ để đo).

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local GunAlign = require(ReplicatedStorage.Shared.Models.GunAlign)
local GunIds = require(ReplicatedStorage.Shared.Models.GunIds)
local GunLoadout = require(ReplicatedStorage.Shared.Models.GunLoadout)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)
local Guns = require(ReplicatedStorage.Shared.Config.Guns)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local GunModelService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local MAX_ERROR = 0.02 -- tâm các mảnh lệch hơn mức này thì tệp nạp về không phải model mong đợi
local PARALLEL = 6 -- số asset nạp cùng lúc

local function meshesOf(id: string): { [string]: GunLoadout.Mesh }
	if id == GunModels.SIGHTS then
		return (require(ReplicatedStorage.Shared.Models.GunSights) :: any).meshes
	end
	return GunModels.parts(id).meshes
end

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

local function fetch(id: string): { [string]: MeshPart }?
	local ok, result = pcall(InsertService.LoadAsset, InsertService, GunIds[id])
	if not ok then
		Log.error(`súng {id}: nạp asset {GunIds[id]} lỗi: {result}`)
		return nil
	end
	local found: { [string]: MeshPart } = {}
	for _, item in (result :: Instance):GetDescendants() do
		if item:IsA("LuaSourceContainer") then
			item:Destroy()
		elseif item:IsA("MeshPart") then
			found[item.Name] = item
		end
	end
	return found
end

local function vec(v: Vector3): { number }
	return { v.X, v.Y, v.Z }
end

-- Số phần tư vòng bộ nhập đã xoay, đo trên một khẩu.
local function measure(id: string, found: { [string]: MeshPart }): number?
	local expected, actual = {}, {}
	for name, mesh in meshesOf(id) do
		local part = found[name]
		if part then
			table.insert(expected, mesh.center)
			table.insert(actual, vec(part.Position))
		end
	end
	if #expected < 4 then
		Log.error(`súng {id}: chỉ thấy {#expected} mảnh đúng tên trong asset`)
		return nil
	end
	local turns, err = GunAlign.fit(expected, actual)
	if err > MAX_ERROR then
		Log.error(`súng {id}: tâm các mảnh nạp về lệch bảng bộ phận ({err}), không dùng`)
		return nil
	end
	return turns
end

local function store(id: string, found: { [string]: MeshPart }, turns: number)
	local model = Instance.new("Model")
	model.Name = GunModels.modelId(id)
	local back = CFrame.Angles(0, -math.rad(90) * turns, 0)
	local missing = {}
	for name, mesh in meshesOf(id) do
		if mesh.copy then
			continue
		end
		local part = found[name]
		if not part then
			table.insert(missing, name)
			continue
		end
		for _, child in part:GetChildren() do
			if not child:IsA("SurfaceAppearance") then
				child:Destroy()
			end
		end
		local toGun = back * part.CFrame.Rotation
		-- Cỡ ghi theo trục của súng; đổi sang trục của lưới.
		local size = toGun:Inverse():VectorToWorldSpace(Vector3.new(mesh.size[1], mesh.size[2], mesh.size[3]))
		part.Size = Vector3.new(math.abs(size.X), math.abs(size.Y), math.abs(size.Z))
		part.CFrame = toGun
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Parent = model
	end
	if #missing > 0 then
		Log.warn(`súng {id}: asset thiếu mảnh {table.concat(missing, ", ")}`)
	end
	model:SetAttribute("ModelReal", true)
	model.Parent = modelsFolder()
end

function GunModelService:Start()
	local queue = { GunModels.SHARED, GunModels.SIGHTS }
	local turns: number? = nil
	local done = 0
	for _, id in Guns.order do
		if GunIds[id] == nil then
			Log.warn(`súng {id}: chưa có mã asset`)
		elseif turns == nil then
			local found = fetch(id)
			turns = if found then measure(id, found) else nil
			if found and turns then
				store(id, found, turns)
				done += 1
			end
		else
			table.insert(queue, id)
		end
	end
	if turns == nil then
		Log.error("súng: không nạp được khẩu nào, game dùng model súng cũ")
		return
	end
	local quarter: number = turns
	local running = 0
	for _, id in queue do
		while running >= PARALLEL do
			task.wait()
		end
		running += 1
		task.spawn(function()
			local found = fetch(id)
			if found then
				local ok, err = pcall(function()
					store(id, found, quarter)
				end)
				if ok then
					done += 1
				else
					Log.error(`súng {id}: {err}`)
				end
			end
			running -= 1
		end)
	end
	while running > 0 do
		task.wait()
	end
	Log.info(`súng: nạp xong {done}/{#Guns.order + 2} tệp model (bộ nhập xoay {quarter * 90} độ)`)
end

return GunModelService
