--!strict
-- Móc XP trong trận cho GĐ4.3 (chỉ chạy ở place trận theo PlaceRole.spec).
-- Nghe CombatService.onKilled để cộng XP khi hạ kẻ địch; chết vẫn giữ XP đã kiếm (D-017).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Progression)

local CombatService = require(script.Parent.Parent.Core.CombatService)
local ProgressionService = require(script.Parent.ProgressionService)

local ProgressionRaidService = { Places = { "raid" } }

function ProgressionRaidService:Start()
	CombatService.onKilled(function(model: Model, source: Model?)
		if source == nil then
			return
		end
		local side = CombatService.sideOf(model)
		if side ~= "enemy" then
			return
		end
		local killer = Players:GetPlayerFromCharacter(source)
		if killer == nil then
			return
		end
		local isBoss = model:GetAttribute("IsBoss") == true
		local reward = model:GetAttribute("RewardXp")
		local xp = if type(reward) == "number"
			then reward
			elseif isBoss then Config.raidXp.killBoss
			else Config.raidXp.killEnemy
		ProgressionService.awardXp(killer, xp, true)
	end)
end

return ProgressionRaidService
