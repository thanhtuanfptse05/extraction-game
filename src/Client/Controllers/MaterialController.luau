--!strict
-- Lỗi một gói chỉ hạ lớp PBR đó trên máy gặp lỗi. Màu nền đã có trên MeshPart.
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Log = require(game:GetService("ReplicatedStorage").Shared.Util.Log)
local MaterialController = {}
local tag = "FieldPBR"
local failed: { [string]: boolean } = {}
local notified = false
local known: { [string]: boolean } = {}
local function useColor(surface: Instance)
	local parent = surface.Parent
	if parent and parent:IsA("MeshPart") and parent.TextureID ~= "" then
		parent.Material = Enum.Material.Plastic
		parent.Reflectance = 0
		surface:Destroy()
	end
end

function MaterialController.onFailure(uri: string)
	local id = uri:match("^rbxassetid://(%d+)$") or uri:match("[?&]id=(%d+)") or uri:match("^(%d+)$")
	if not id or not known[id] or failed[id] then
		return
	end
	failed[id] = true
	if not notified then
		notified = true
		Log.warn(`Gói vật liệu {id} không tải được. Máy này dùng ảnh màu cho các gói lỗi.`)
	end
	for _, surface in CollectionService:GetTagged(tag) do
		if surface:GetAttribute("PackId") == id then
			useColor(surface)
		end
	end
end

local function track(surface: Instance)
	local id = surface:GetAttribute("PackId")
	if type(id) ~= "string" or not surface:IsA("SurfaceAppearance") then
		return
	end
	if failed[id] then
		useColor(surface)
	elseif not known[id] then
		known[id] = true
		local uri = "rbxassetid://" .. id
		local status = ContentProvider:GetAssetFetchStatus(uri)
		if status == Enum.AssetFetchStatus.Failure or status == Enum.AssetFetchStatus.TimedOut then
			MaterialController.onFailure(uri)
		end
	end
end

function MaterialController:Start()
	ContentProvider.AssetFetchFailed:Connect(MaterialController.onFailure)
	-- Khi nhận bản sao từ server, Roblox còn đặt Parent sau khi báo tín hiệu tag.
	-- Chờ hoàn tất lượt sao chép để lớp PBR lỗi không xuất hiện lại khi đổi đồ.
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(surface)
		task.defer(track, surface)
	end)
	for _, surface in CollectionService:GetTagged(tag) do
		track(surface)
	end
end
return MaterialController
