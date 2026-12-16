--!strict
-- Gắn bảng trạng thái (UI/StatusHud) vào màn hình: máu từ Humanoid, thể lực và trọng lượng từ MovementController.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local MovementController = require(script.Parent.MovementController)
local StatusHud = require(script.Parent.Parent.UI.StatusHud)

local StatusHudController = {}

-- Tắt thanh máu và bảng người chơi mặc định của Roblox: game có thanh máu riêng, và Tab dùng để mở balo.
local function hideDefaultGui()
	for _ = 1, 10 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
		end)
		if ok then
			return
		end
		task.wait(0.5)
	end
end

function StatusHudController:Start()
	local player = Players.LocalPlayer :: Player
	task.spawn(hideDefaultGui)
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
