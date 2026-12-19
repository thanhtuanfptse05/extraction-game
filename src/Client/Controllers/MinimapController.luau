--!strict
-- Mini map góc trên phải (kế hoạch A7, D-010): cập nhật vị trí và hướng của người chơi mỗi khung hình.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Minimap = require(script.Parent.Parent.UI.Minimap)

local MinimapController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

function MinimapController:Start()
	local player = Players.LocalPlayer :: Player
	local map = Minimap.create(player:WaitForChild("PlayerGui"))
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
