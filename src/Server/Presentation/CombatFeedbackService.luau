--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudMath = require(ReplicatedStorage.Shared.Systems.CombatHudMath)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local SettingsConfig = require(ReplicatedStorage.Shared.Config.Settings)
local HeadsetService = require(script.Parent.Parent.Systems.HeadsetService)
local WeaponService = require(script.Parent.Parent.Core.WeaponService)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.Parent.Core.CombatService)
local Events = require(script.Parent.Parent.Core.Events)

local CombatFeedbackService = { Places = { "raid" } }

local function sameSquad(a: Player?, b: Player): boolean
	if a == nil then
		return false
	end
	if a == b then
		return true
	end
	local sa = a:GetAttribute(Attributes.Squad)
	local sb = b:GetAttribute(Attributes.Squad)
	return CombatHudMath.sameSquad(sa, sb)
end

function CombatFeedbackService:Init()
	Net.event("SoundCue")
	Net.event("DamageNumber")
	Net.event("DamageDirection")
end

function CombatFeedbackService:Start()
	-- Tiếng nổ của đồ ném (ThrowableService chạy bước "Explosion").
	Events.onStep("Explosion", function(info: { position: Vector3, source: Model?, radius: number })
		CombatFeedbackService.sound(info.position, info.source, info.radius, "explosion")
	end)
	CombatService.onHit(function(info: Types.HitInfo)
		if info.damage <= 0 then
			return
		end
		local attacker = if info.source then Players:GetPlayerFromCharacter(info.source) else nil
		if attacker and info.target.Parent then
			local pos = info.target:GetPivot().Position + Vector3.new(0, 2.2, 0)
			Net.event("DamageNumber")
				:FireClient(
					attacker,
					pos,
					CombatHudMath.damageAmount(info.damage),
					info.zone == "head",
					info.penetrated
				)
		end

		local victim = Players:GetPlayerFromCharacter(info.target)
		if victim and info.source and info.source.Parent then
			Net.event("DamageDirection"):FireClient(victim, info.source:GetPivot().Position, info.damage)
		end
	end)
	WeaponService.onShot(function(position: Vector3, shooter: Model?, noise: number?)
		CombatFeedbackService.sound(position, shooter, noise, "gunshot")
	end)
end

function CombatFeedbackService.sound(position: Vector3, shooter: Model?, noise: number?, kind: string)
	local shooterPlayer = if shooter then Players:GetPlayerFromCharacter(shooter) else nil

	local loudness = if noise and noise > 0 then math.clamp(noise / 100, 0.4, 1.8) else 1.0
	for _, player in Players:GetPlayers() do
		if sameSquad(shooterPlayer, player) then
			continue
		end
		local maxRange = if kind == "gunshot"
			then HeadsetService.effectiveRange(player, SettingsConfig.hud.soundCompassMaxRange, "gunshot")
			else SettingsConfig.hud.soundCompassMaxRange
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			if (root.Position - position).Magnitude <= maxRange then
				Net.event("SoundCue"):FireClient(player, position, loudness, kind)
			end
		end
	end
end
return CombatFeedbackService
