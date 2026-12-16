--!strict
-- Gắn bảng trạng thái (UI/StatusHud) vào màn hình: máu từ Humanoid, thể lực và trọng lượng từ MovementController.

local Players = game:GetService("Players")

local MovementController = require(script.Parent.MovementController)
local StatusHud = require(script.Parent.Parent.UI.StatusHud)

local StatusHudController = {}

function StatusHudController:Start()
	local player = Players.LocalPlayer :: Player
	local hud = StatusHud.create(player:WaitForChild("PlayerGui"))
	MovementController.onStatus(function(status)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		hud.update({
			health = if humanoid then humanoid.Health else 0,
			healthMax = if humanoid then humanoid.MaxHealth else 100,
			stamina = status.stamina,
			staminaMax = status.staminaMax,
			exhausted = status.exhausted,
			weight = status.weight,
			capacity = status.capacity,
			tierIndex = status.tierIndex,
			tierKey = status.tierKey,
		})
	end)
end

return StatusHudController
