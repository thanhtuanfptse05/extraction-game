--!strict
-- Bản đồ nhỏ góc trên phải ở cả hai place (kế hoạch A7, D-010; bản vẽ GĐ1.6-9a, 9b, 9d): cập nhật vị trí và hướng
-- của người chơi mỗi khung hình. Hình tĩnh do place cấp (Util/MinimapShapes): place trận lấy Config/TestMap, căn cứ
-- lấy các khối khu mang tag BaseZone (Contracts/BaseMarkers), nên sảnh dựng lại không phải sửa file này.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local MinimapShapes = require(ReplicatedStorage.Shared.Util.MinimapShapes)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local TestMap = require(ReplicatedStorage.Shared.Config.TestMap)
local Minimap = require(script.Parent.Parent.UI.Minimap)

local MinimapController = {}

-- Các khối khu của sảnh, trong Workspace (bỏ khối nằm ngoài Workspace, ví dụ còn trong ReplicatedStorage).
local function zoneBlocks(): { MinimapShapes.Block }
	local blocks: { MinimapShapes.Block } = {}
	for _, instance in CollectionService:GetTagged(BaseMarkers.Tags.Zone) do
		if instance:IsA("BasePart") and instance:IsDescendantOf(workspace) then
			local _, yaw, _ = instance.CFrame:ToOrientation()
			table.insert(blocks, {
				x = instance.Position.X,
				z = instance.Position.Z,
				w = instance.Size.X,
				d = instance.Size.Z,
				turn = math.deg(yaw),
			})
		end
	end
	return blocks
end

function MinimapController:Start()
	local player = Players.LocalPlayer :: Player
	local map = Minimap.create(player:WaitForChild("PlayerGui"))

	if Place.role() == "base" then
		-- Khu có thể tới sau (sảnh dựng lúc chạy, nhân bản chậm): vẽ lại khi có khối khu mới hay mất khối.
		local pending = false
		local function redraw()
			if pending then
				return
			end
			pending = true
			task.defer(function()
				pending = false
				map.setShapes(MinimapShapes.fromZones(zoneBlocks()))
			end)
		end
		CollectionService:GetInstanceAddedSignal(BaseMarkers.Tags.Zone):Connect(redraw)
		CollectionService:GetInstanceRemovedSignal(BaseMarkers.Tags.Zone):Connect(redraw)
		redraw()
	else
		map.setShapes(MinimapShapes.fromTestMap(TestMap))
	end

	RunService.RenderStepped:Connect(function()
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
			map.setPlayer(nil, nil, nil, nil)
			return
		end
		local camera = workspace.CurrentCamera
		local look = if camera then camera.CFrame.LookVector else root.CFrame.LookVector
		map.setPlayer(root.Position.X, root.Position.Z, look.X, look.Z)
	end)
end

return MinimapController
