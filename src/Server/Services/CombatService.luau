--!strict
-- Máu và sát thương dùng chung cho người chơi, kẻ địch và hình nộm (bản giao phần 3, D-007; kế hoạch A4).
--   * Máu 100, không tự hồi, hồi chỉ bằng đồ. Hết máu là chết ngay.
--   * Trúng đầu tăng 50%. Đang lăn né thì đạn và đòn không trúng.
--   * Kẻ địch không làm hại nhau (chừa khung lính và quái đánh nhau).
--   * Trạng thái xấu (chảy máu, chấn thương, gãy xương): chỉ có chỗ gắn, chưa có hiệu ứng.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Combat)
local CombatMath = require(ReplicatedStorage.Shared.Util.CombatMath)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)

export type Side = "player" | "enemy" | "dummy"

export type HitResult = {
	hit: boolean, -- trúng (kể cả khi bị chặn vì lăn né thì false)
	killed: boolean,
	dodged: boolean,
}

local COMBATANT_TAG = "Combatant"

local CombatService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local killedListeners: { (Model, Model?) -> () } = {}
local damagedListeners: { (Model, number, Model?) -> () } = {}
local rollStarted: { [Player]: number } = {}

-- Đăng ký một nhân vật có máu. Mọi thứ đánh được đều phải đăng ký.
function CombatService.register(model: Model, side: Side)
	model:SetAttribute("Side", side)
	CollectionService:AddTag(model, COMBATANT_TAG)
end

function CombatService.sideOf(model: Instance?): Side?
	if model == nil then
		return nil
	end
	return model:GetAttribute("Side") :: Side?
end

function CombatService.combatants(): { Model }
	local result: { Model } = {}
	for _, item in CollectionService:GetTagged(COMBATANT_TAG) do
		if item:IsA("Model") and item.Parent then
			table.insert(result, item)
		end
	end
	return result
end

-- Tìm nhân vật chứa part (đạn trúng tay, chân, đầu...).
function CombatService.modelOf(part: Instance): Model?
	local current: Instance? = part
	while current and current ~= workspace do
		if current:IsA("Model") and CollectionService:HasTag(current, COMBATANT_TAG) then
			return current
		end
		current = current.Parent
	end
	return nil
end

function CombatService.humanoidOf(model: Model): Humanoid?
	return model:FindFirstChildOfClass("Humanoid")
end

function CombatService.isAlive(model: Model?): boolean
	if model == nil or model.Parent == nil then
		return false
	end
	local humanoid = CombatService.humanoidOf(model)
	return humanoid ~= nil and humanoid.Health > 0
end

-- Đang lăn né: đạn và đòn không trúng.
function CombatService.isRolling(model: Model): boolean
	local untilTime = model:GetAttribute("RollUntil")
	return type(untilTime) == "number" and os.clock() < untilTime
end

-- Kẻ địch không làm hại nhau ở chặng A (chừa khung).
function CombatService.canDamage(source: Model?, target: Model): boolean
	if source == target then
		return false
	end
	local a, b = CombatService.sideOf(source), CombatService.sideOf(target)
	if a == "enemy" and b == "enemy" then
		return false
	end
	return true
end

-- Gây sát thương. `headshot` nhân thêm theo Config.headshotMul.
function CombatService.damage(target: Model, base: number, source: Model?, headshot: boolean?): HitResult
	if not CombatService.isAlive(target) or not CombatService.canDamage(source, target) then
		return { hit = false, killed = false, dodged = false }
	end
	if CombatService.isRolling(target) then
		return { hit = false, killed = false, dodged = true }
	end
	local humanoid = CombatService.humanoidOf(target) :: Humanoid
	local amount = CombatMath.damage(base, headshot == true, Config.headshotMul)
	local after, killed = CombatMath.applyDamage(humanoid.Health, amount)
	humanoid.Health = after
	for _, callback in damagedListeners do
		task.spawn(callback, target, amount, source)
	end
	if killed then
		for _, callback in killedListeners do
			task.spawn(callback, target, source)
		end
	end
	return { hit = true, killed = killed, dodged = false }
end

-- Hồi máu (đồ hồi máu ở A6). Không vượt máu tối đa.
function CombatService.heal(target: Model, amount: number)
	local humanoid = CombatService.humanoidOf(target)
	if humanoid and humanoid.Health > 0 then
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
	end
end

-- Chừa khung trạng thái xấu: ghi nhận, chưa có hiệu ứng.
function CombatService.applyStatus(target: Model, status: string)
	Log.info(`Trạng thái {status} trên {target.Name}: chưa có hiệu ứng (chừa khung)`)
end

function CombatService.onKilled(callback: (Model, Model?) -> ())
	table.insert(killedListeners, callback)
end

function CombatService.onDamaged(callback: (Model, number, Model?) -> ())
	table.insert(damagedListeners, callback)
end

-- Bắt đầu lăn né (máy người chơi gửi lên). Server giữ nhịp, không cho lăn liên tục.
local rollListeners: { (Player) -> () } = {}
function CombatService.onRoll(callback: (Player) -> ())
	table.insert(rollListeners, callback)
end

local function setupCharacter(character: Model)
	CombatService.register(character, "player")
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	humanoid.MaxHealth = Config.maxHealth
	humanoid.Health = Config.maxHealth
	humanoid.BreakJointsOnDeath = false
	-- Máu không tự hồi: bỏ script hồi máu mặc định của Roblox.
	local regen = character:WaitForChild("Health", 5)
	if regen and regen:IsA("Script") then
		regen:Destroy()
	end
end

function CombatService:Init()
	Net.event("HitConfirm")
end

function CombatService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(setupCharacter)
		if player.Character then
			task.spawn(setupCharacter, player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		rollStarted[player] = nil
	end)

	Net.on("Roll", function(player: Player)
		local character = player.Character
		if character == nil or not CombatService.isAlive(character) then
			return
		end
		local now = os.clock()
		local last = rollStarted[player]
		if last and now - last < Config.rollCooldown then
			return
		end
		rollStarted[player] = now
		character:SetAttribute("RollUntil", now + Config.rollInvulnerable)
		for _, callback in rollListeners do
			task.spawn(callback, player)
		end
	end)
end

return CombatService
