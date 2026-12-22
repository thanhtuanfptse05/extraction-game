--!strict
-- Gắn bảng trạng thái (UI/StatusHud) vào màn hình: máu từ Humanoid, thể lực và trọng lượng từ MovementController.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local SurvivalConfig = require(ReplicatedStorage.Shared.Config.Survival)

local MovementController = require(script.Parent.MovementController)
local StatusHud = require(script.Parent.Parent.UI.StatusHud)

local StatusHudController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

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

local function attribute(character: Model?, name: string, default: number): number
	local value = if character then character:GetAttribute(name) else nil
	return if type(value) == "number" then value else default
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
			-- Đói và khát (A8): server ghi vào thuộc tính nhân vật.
			hunger = attribute(character, "Hunger", SurvivalConfig.max),
			thirst = attribute(character, "Thirst", SurvivalConfig.max),
			survivalMax = SurvivalConfig.max,
			rollWait = status.rollWait,
			rollReady = status.rollReady,
			rollBlocked = status.rollBlocked,
		})
	end)
end

return StatusHudController
