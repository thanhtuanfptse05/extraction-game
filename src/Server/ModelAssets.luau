--!strict
-- Hai dịch vụ dùng chung hàng đợi InsertService. 429 của Studio khi tạo TexturePack
-- được xử lý riêng bằng thư viện vật liệu đã đóng gói, không tải lại model vì lỗi đó.
local InsertService = game:GetService("InsertService")
local Shared = game:GetService("ReplicatedStorage").Shared
local Config = require(Shared.Config.ModelLoading)
local Loading = require(Shared.View.ModelLoading)
local Log = require(Shared.Util.Log)
local templates = script.Parent:FindFirstChild("FieldSurfaces")
local enqueue = Loading.queue(Config.parallel, Config.interval, function(f)
	task.defer(f)
end, function(n)
	task.wait(n)
end, os.clock)
local ModelAssets = {}
local missing: { [string]: boolean } = {}

function ModelAssets.load(id: number): (boolean, any)
	local completed = Instance.new("BindableEvent")
	local attempts = 0
	local function run()
		local ok, value = pcall(InsertService.LoadAsset, InsertService, id)
		if not ok and attempts < Config.retries and Loading.transient(tostring(value)) then
			local delaySeconds = Config.backoff * 2 ^ attempts
			attempts += 1
			enqueue(run, delaySeconds)
			return
		end
		completed:Fire(ok, value)
	end
	enqueue(run)
	local ok, value = completed.Event:Wait()
	completed:Destroy()
	return ok, value
end

-- Giữ ảnh màu trên chính MeshPart. Không đưa SurfaceAppearance thô vào cây game.
function ModelAssets.finish(mesh: MeshPart, texture: number?)
	local raw = mesh:FindFirstChildOfClass("SurfaceAppearance")
	local color = if raw then raw.ColorMapContent.Uri or "" else ""
	if color == "" and texture then
		color = `rbxassetid://{texture}`
	end
	if color ~= "" and mesh.TextureID == "" then
		local ok = pcall(function()
			mesh.TextureID = color
		end)
		if not ok then
			Log.warn(`Không gắn được màu dự phòng {color} cho {mesh.Name}`)
		end
	end
	local replacement: SurfaceAppearance? = nil
	if raw then
		local key = Loading.key(color, raw.AlphaMode == Enum.AlphaMode.Transparency)
		local found = if templates and key then templates:FindFirstChild(key) else nil
		if
			found
			and found:IsA("SurfaceAppearance")
			and found:GetAttribute("PackId")
			and found.ColorMapContent.Uri == raw.ColorMapContent.Uri
			and found.RoughnessMapContent.Uri == raw.RoughnessMapContent.Uri
			and found.MetalnessMapContent.Uri == raw.MetalnessMapContent.Uri
			and found.NormalMapContent.Uri == raw.NormalMapContent.Uri
			and found.AlphaMode == raw.AlphaMode
			and found.Color == raw.Color
		then
			replacement = found:Clone()
		elseif not missing[color] then
			missing[color] = true
			Log.warn(`Thiếu gói PBR khớp {color}. Dùng màu dự phòng.`)
		end
	end
	for _, child in mesh:GetChildren() do
		child:Destroy()
	end
	if replacement then
		replacement:AddTag("FieldPBR")
		replacement.Parent = mesh
	elseif raw or texture then
		mesh.Material = Enum.Material.Plastic
		mesh.Reflectance = 0
	end
end
return ModelAssets
