--!strict
-- Chạy trong Studio ở Edit trên bản dựng Rojo cục bộ để chuẩn bị mẫu từ các ID đã duyệt.
-- Dùng bản sao riêng, giữ lại những mẫu đã có, không publish. Nếu Studio báo lỗi tải
-- TexturePack thì dừng, đợi hết giới hạn, chỉ xóa mẫu thiếu trong Lab và chạy tiếp.
assert(game.GameId == 0 and game.PlaceId == 0 and not game:GetService("RunService"):IsRunning(), "Local Edit only")
local shared = game:GetService("ReplicatedStorage").Shared
local loading = require(shared.Util.ModelLoading)
local ids = {}
for _, e in require(shared.Models.Catalog).list do
	if e.assetId then
		table.insert(ids, e.assetId)
	end
end
for _, id in require(shared.Models.GunIds) do
	table.insert(ids, id)
end
local storage = game:GetService("ServerStorage")
local folder = storage:FindFirstChild("FieldSurfaces") or Instance.new("Folder")
folder.Name = "FieldSurfaces"
folder.Parent = storage
local failed = false
local connection = game:GetService("LogService").MessageOut:Connect(function(message)
	if message:find("Failed to upload TexturePack", 1, true) then
		failed = true
	end
end)
local function collect()
	for _, id in ids do
		if failed then
			break
		end
		local asset = game:GetService("InsertService"):LoadAsset(id)
		for _, child in asset:GetDescendants() do
			if failed then
				break
			end
			if child:IsA("SurfaceAppearance") then
				local name = assert(
					loading.key(child.ColorMapContent.Uri or "", child.AlphaMode == Enum.AlphaMode.Transparency),
					child.Name
				)
				local prev = folder:FindFirstChild(name)
				if prev then
					assert(
						prev:IsA("SurfaceAppearance")
							and child.RoughnessMapContent.Uri == prev.RoughnessMapContent.Uri
							and child.MetalnessMapContent.Uri == prev.MetalnessMapContent.Uri,
						name
					)
				else
					assert(
						not child.NormalMapContent.Uri
							and not child.EmissiveMaskContent.Uri
							and child.Color == Color3.new(1, 1, 1),
						name
					)
					local template = Instance.new("SurfaceAppearance")
					template.Name = name
					template.ColorMapContent = child.ColorMapContent
					template.RoughnessMapContent = child.RoughnessMapContent
					template.MetalnessMapContent = child.MetalnessMapContent
					template.AlphaMode = child.AlphaMode
					template.Parent = folder
					task.wait(0.85)
				end
			end
		end
		asset:Destroy()
		task.wait(0.12)
	end
end
local ok, err = pcall(collect)
connection:Disconnect()
assert(ok, tostring(err))
assert(not failed, "TexturePack")
print("FieldSurfaces", #folder:GetChildren())
