--!strict
-- Hình nộm xám đứng yên trước điểm vào trận để thử bắn (kế hoạch A4).
-- Hồi đầy máu khi một lúc không bị bắn; bị hạ thì dựng lại sau ít giây.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Combat)

local CombatService = require(script.Parent.CombatService)
local MapService = require(script.Parent.MapService)
local Rig = require(script.Parent.Rig)

local DummyService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local current: Model? = nil
local lastHit = 0

local function spawnDummy()
	if current then
		current:Destroy()
	end
	local spawn = MapService.spawnCFrame()
	local position = (spawn * CFrame.new(0, 0, -Config.dummyDistance)).Position
	local cframe = CFrame.lookAt(position, Vector3.new(spawn.Position.X, position.Y, spawn.Position.Z))
	local dummy = Rig.make("TestDummy", Color3.fromRGB(160, 160, 160), 1, cframe)
	local root = dummy:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		root.Anchored = true
	end
	local humanoid = dummy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.MaxHealth = Config.maxHealth
		humanoid.Health = Config.maxHealth
	end
	CombatService.register(dummy, "dummy")
	dummy.Parent = Rig.folder("Dummies")
	current = dummy
end

function DummyService:Init()
	MapService.onRaid(function()
		spawnDummy()
	end)
end

function DummyService:Start()
	CombatService.onDamaged(function(model: Model)
		if model ~= current then
			return
		end
		lastHit = os.clock()
		local stamp = lastHit
		task.delay(Config.dummyRegenDelay, function()
			if lastHit == stamp and current == model and CombatService.isAlive(model) then
				CombatService.heal(model, Config.maxHealth)
			end
		end)
	end)
	CombatService.onKilled(function(model: Model)
		if model == current then
			task.delay(Config.dummyRegenDelay, spawnDummy)
		end
	end)
end

return DummyService
