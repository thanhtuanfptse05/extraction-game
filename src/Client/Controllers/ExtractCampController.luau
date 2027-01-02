--!strict
-- Trạm rút của đội mình (Tuán 25/12): đoàn xe thợ săn, vòng tròn viền xanh và cột sáng, chỉ có trên máy của đội có điểm rút.
-- Server chỉ dựng lùm đá, bụi rậm và khối va chạm giống nhau ở cả sáu chỗ (MapService). Ở điểm rút của mình, máy này ẩn
-- lùm rồi đặt xe đúng chỗ đó; người khác vẫn thấy lùm. Va chạm của xe là khối chung của server nên chỗ nấp như nhau.
-- Vật do máy tạo không bị StreamingEnabled dỡ đi, nên đứng xa vẫn thấy cột sáng.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local BeamConfig = require(ReplicatedStorage.Shared.Config.ExtractBeam)
local ExtractCamp = require(ReplicatedStorage.Shared.Core.ExtractCamp)
local RaidLayout = require(ReplicatedStorage.Shared.Core.RaidLayout)
local RaidMap = require(ReplicatedStorage.Shared.Core.RaidMap)

-- Nhóm va chạm chỉ chặn người, tia đạn và tầm nhìn bay qua (Shared/Core/MapRay): bàn, giá da chỉ mình thấy thì không được chắn
-- đạn của người khác.
local PEOPLE_ONLY = "MapLimits"

local ExtractCampController = { Places = { "raid" } }

type Ray = { beam: Beam, at: Vector3, width: number, perStud: number }

local layout: RaidLayout.Layout
local shown: Folder? = nil
local rays: { Ray } = {}
local mine: { [number]: boolean } = {}

local function cover(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	local index = instance:GetAttribute(ExtractCamp.INDEX_ATTRIBUTE)
	local hide = type(index) == "number" and mine[index] == true
	instance.LocalTransparencyModifier = if hide then 1 else 0
	instance.CastShadow = not hide
end

local function addBeam(parent: Instance, at: Vector3)
	local anchor = Instance.new("Part")
	anchor.Name = "ExtractBeam"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.CFrame = CFrame.new(at)
	local bottom = Instance.new("Attachment")
	bottom.Parent = anchor
	local top = Instance.new("Attachment")
	top.Position = Vector3.new(0, BeamConfig.height, 0)
	top.Parent = anchor
	for _, layer in BeamConfig.layers do
		local beam = Instance.new("Beam")
		beam.Attachment0 = bottom
		beam.Attachment1 = top
		beam.Color = ColorSequence.new(Color3.fromRGB(BeamConfig.color[1], BeamConfig.color[2], BeamConfig.color[3]))
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, layer.transparency),
			NumberSequenceKeypoint.new(0.3, layer.transparency),
			NumberSequenceKeypoint.new(1, 1),
		})
		beam.Width0 = layer.width
		beam.Width1 = layer.width
		beam.FaceCamera = true
		beam.LightEmission = 0.6
		beam.LightInfluence = 0
		beam.Segments = 10
		beam.Parent = anchor
		table.insert(rays, { beam = beam, at = at, width = layer.width, perStud = layer.perStud })
	end
	anchor.Parent = parent
end

local function build(camp: RaidLayout.ExtractCamp, models: Instance)
	if shown then
		shown:Destroy()
	end
	table.clear(rays)
	table.clear(mine)
	local folder = Instance.new("Folder")
	folder.Name = "ExtractCamps"
	for _, index in ExtractCamp.mine(layout) do
		local spot = layout.extractionPoints[index].camp
		if spot == nil then
			continue
		end
		mine[index] = true
		local origin = ExtractCamp.origin(spot, layout.floorY)
		for _, piece in camp.own do
			local part = ExtractCamp.clone(models, piece, origin)
			if part then
				if piece.solid then
					part.CollisionGroup = PEOPLE_ONLY
					part.CanCollide = true
				end
				part.Parent = folder
			end
		end
		addBeam(folder, (origin * CFrame.new(camp.beam.x, camp.beam.y, camp.beam.z)).Position)
	end
	folder.Parent = Workspace
	shown = folder
	for _, instance in CollectionService:GetTagged(ExtractCamp.COVER_TAG) do
		cover(instance)
	end
end

function ExtractCampController:Start()
	task.spawn(function()
		layout = RaidMap.get()
		local camp = layout.extractCamp
		local models = if camp then ReplicatedStorage:WaitForChild(camp.folder, 10) else nil
		if camp == nil or models == nil then
			return -- map không có trạm rút: server vẽ vòng xám
		end
		-- Lùm tải về dần theo StreamingEnabled và được dựng lại mỗi trận.
		CollectionService:GetInstanceAddedSignal(ExtractCamp.COVER_TAG):Connect(cover)
		ExtractCamp.changed(function()
			build(camp, models)
		end)
		build(camp, models)

		local wait = 0
		RunService.Heartbeat:Connect(function(dt: number)
			wait -= dt
			local camera = Workspace.CurrentCamera
			if wait > 0 or camera == nil then
				return
			end
			wait = BeamConfig.refresh
			local eye = camera.CFrame.Position
			for _, ray in rays do
				local width = math.max(ray.width, (ray.at - eye).Magnitude * ray.perStud)
				ray.beam.Width0 = width
				ray.beam.Width1 = width
			end
		end)
	end)
end

return ExtractCampController
