--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatHudMath = require(ReplicatedStorage.Shared.Util.CombatHudMath)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.CombatService)

local CombatFeedbackService = { Places = { "raid" } }

function CombatFeedbackService:Init()
	Net.event("DamageNumber")
	Net.event("DamageDirection")
end

function CombatFeedbackService:Start()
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
end
return CombatFeedbackService
