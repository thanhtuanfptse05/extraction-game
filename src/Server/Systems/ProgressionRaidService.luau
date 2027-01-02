--!strict
-- Móc XP trong trận cho GĐ4.3 (chỉ chạy ở place trận theo PlaceRole.spec).
-- Nghe CombatService.onKilled để cộng XP khi hạ kẻ địch; chết vẫn giữ XP đã kiếm (D-017).
-- Nghe các bước của RaidService (docs/kien-truc.md mục 3.5): vào trận thì đặt lại XP của trận, hạ người chơi và rút
-- được thì cộng XP, rồi điền XP của trận vào bảng tổng kết. RaidService không gọi tới đây.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Progression)

local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.Parent.Core.CombatService)
local Events = require(script.Parent.Parent.Core.Events)
local ProgressionService = require(script.Parent.ProgressionService)

local ProgressionRaidService = { Places = { "raid" } }

function ProgressionRaidService:Init()
	Events.onStep("RaidJoined", function(info: { player: Player })
		ProgressionService.resetRaidXp(info.player)
	end)
	Events.onStep("PvpKill", function(info: { killer: Player, xp: number })
		ProgressionService.awardXp(info.killer, info.xp, true)
	end)
	Events.onStep("RaidSummary", function(info: { player: Player, outcome: string, summary: Types.RaidSummary })
		if info.outcome == "extracted" then
			ProgressionService.awardXp(info.player, Config.raidXp.extract, true)
		end
		info.summary.xp = ProgressionService.getRaidXp(info.player)
	end)
end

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
