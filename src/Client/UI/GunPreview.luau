--!strict
-- Hiển thị súng và phụ kiện trong menu bằng các model đã nạp cho trận.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local GunLoadout = require(ReplicatedStorage.Shared.Models.GunLoadout)
local GunModels = require(ReplicatedStorage.Shared.Models.GunModels)

local GunPreview = {}

function GunPreview.mount(
	parent: GuiObject,
	gun: string,
	size: UDim2,
	position: UDim2,
	attachment: GunLoadout.Loadout?,
	mounted: GunLoadout.Loadout?
)
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "GunPreview"
	viewport.BackgroundTransparency = 1
	viewport.ZIndex = parent.ZIndex
	viewport.Ambient = Color3.fromRGB(190, 190, 190)
	viewport.LightDirection = Vector3.new(-1, -1, -0.5)
	viewport.Size = size
	viewport.Position = position
	viewport.Parent = parent
	local camera = Instance.new("Camera")
	camera.FieldOfView = 32
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local folderConnection: RBXScriptConnection?
	local storageConnection: RBXScriptConnection?
	local function disconnect()
		if folderConnection then
			folderConnection:Disconnect()
			folderConnection = nil
		end
		if storageConnection then
			storageConnection:Disconnect()
			storageConnection = nil
		end
	end
	local function render(): boolean
		local model: Model?
		if attachment then
			local preview = Instance.new("Model")
			local parts = GunModels.parts(gun)
			local scale = GunModels.library(gun).scale
			for _, part in GunModels.placed(gun, GunLoadout.clean(parts, attachment)) do
				local match = false
				for slot, choice in attachment do
					local prefix = `{slot}_{choice}`
					match = match or part.name == prefix or string.sub(part.name, 1, #prefix + 1) == prefix .. "_"
				end
				if match then
					local piece = GunModels.clonePiece(part, gun, scale)
					if piece then
						piece.CFrame = GunModels.placement(part, scale) * piece.CFrame.Rotation
						piece.Parent = preview
					end
				end
			end
			model = preview
		else
			model = GunModels.build(gun, mounted)
		end
		if not model then
			return false
		end
		if #model:GetChildren() == 0 then
			model:Destroy()
			return false
		end
		local _, originalExtent = model:GetBoundingBox()
		local originalSize = math.max(originalExtent.X, originalExtent.Y, originalExtent.Z)
		if originalSize <= 0 then
			model:Destroy()
			return false
		end
		-- Phụ kiện nhỏ cần cùng tỷ lệ khung với model lớn để không lọt vào mặt cắt gần của camera.
		model:ScaleTo(5 / originalSize)
		local bounds, extent = model:GetBoundingBox()
		local aspect = math.max(0.6, viewport.AbsoluteSize.X / math.max(1, viewport.AbsoluteSize.Y))
		local span = math.max(extent.Z / aspect, extent.Y, extent.X * 0.7)
		camera.CFrame = CFrame.lookAt(bounds.Position + Vector3.new(1, 0.17, -0.14).Unit * span * 2.1, bounds.Position)
		model.Parent = viewport
		disconnect()
		return true
	end
	local function tryRender()
		if viewport.Parent and GunModels.ready(gun) then
			render()
		end
	end
	local function watch(folder: Instance)
		folderConnection = folder.ChildAdded:Connect(tryRender)
		tryRender()
	end
	viewport.Destroying:Connect(disconnect)
	local folder = ReplicatedStorage:FindFirstChild(Assets.FOLDER)
	if folder then
		watch(folder)
	else
		storageConnection = ReplicatedStorage.ChildAdded:Connect(function(child)
			if child.Name == Assets.FOLDER then
				watch(child)
			end
		end)
	end
end

return GunPreview
