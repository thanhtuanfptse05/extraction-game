--!strict
-- Mây khối trôi trên trời của trận. Máy người chơi tự tạo, vì vật đặt trong map ở xa thì StreamingEnabled không tải về.
-- Mây chỉ để nhìn: không va chạm, không chặn tia (đạn, camera), không đổ bóng.
-- Chỗ và cỡ: Util/CloudField. Thông số: Config/Clouds.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CloudField = require(ReplicatedStorage.Shared.Util.CloudField)
local Config = require(ReplicatedStorage.Shared.Config.Clouds)
local RaidLayout = require(ReplicatedStorage.Shared.Util.RaidLayout)
local RaidMap = require(ReplicatedStorage.Shared.Util.RaidMap)

local CloudController = { Places = { "raid" } }

type Live = { part: MeshPart, cloud: CloudField.Cloud, turn: CFrame, y: number, transparency: number }

local function templates(folder: Instance): { MeshPart }
	local list: { MeshPart } = {}
	for _, child in folder:GetChildren() do
		if child:IsA("MeshPart") then
			table.insert(list, child)
		end
	end
	table.sort(list, function(a, b)
		return a.Name < b.Name
	end)
	return list
end

local function spawnClouds(kinds: { MeshPart }, floorY: number): { Live }
	local folder = Instance.new("Folder")
	folder.Name = "Clouds"
	local live: { Live } = {}
	for _, cloud in CloudField.build(Config, #kinds) do
		local part = kinds[cloud.kind]:Clone()
		local height = part.Size.Y * cloud.scale
		part.Size *= cloud.scale * Config.pull
		part.Color = Color3.fromRGB(Config.color[1], Config.color[2], Config.color[3])
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Parent = folder
		table.insert(live, {
			part = part,
			cloud = cloud,
			turn = CFrame.Angles(0, math.rad(cloud.yaw), 0),
			y = floorY + cloud.y + height / 2,
			transparency = 0,
		})
	end
	folder.Parent = Workspace
	return live
end

function CloudController:Start()
	task.spawn(function()
		local folder = ReplicatedStorage:WaitForChild(Config.folder, 10)
		local kinds = if folder then templates(folder) else {}
		if #kinds == 0 then
			return -- map không có mẫu mây (map cũ, map thử): giữ trời như cũ
		end
		local layout = RaidMap.get()
		local bounds = RaidLayout.bounds(layout)
		local centreX, centreZ = bounds.minX + bounds.size / 2, bounds.minZ + bounds.size / 2
		local live = spawnClouds(kinds, layout.floorY)

		local parts: { BasePart } = {}
		local frames: { CFrame } = {}
		for index, item in live do
			parts[index] = item.part
		end
		-- Sau khi camera của khung hình này đã đặt xong, để mây không rung khi chạy.
		RunService:BindToRenderStep("Clouds", Enum.RenderPriority.Last.Value, function()
			local camera = Workspace.CurrentCamera
			if camera == nil then
				return
			end
			local eye = camera.CFrame.Position
			local now = Workspace:GetServerTimeNow()
			for index, item in live do
				local x, z, transparency = CloudField.at(Config, item.cloud, now)
				frames[index] = CFrame.new(
					CloudField.pull(eye.X, centreX + x, Config.pull),
					CloudField.pull(eye.Y, item.y, Config.pull),
					CloudField.pull(eye.Z, centreZ + z, Config.pull)
				) * item.turn
				if transparency ~= item.transparency then
					item.transparency = transparency
					item.part.Transparency = transparency
				end
			end
			Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end)
	end)
end

return CloudController
