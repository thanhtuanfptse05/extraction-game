--!strict
-- Theo dõi tiến độ nhiệm vụ trong place trận (GĐ4.2): hạ địch (D-016) và bước vào khu nhiệm vụ trên map (D-025).
-- Tách riêng để chỉ chạy ở place "raid" (không kéo MapService vào place "base").

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestsConfig = require(ReplicatedStorage.Shared.Config.Quests)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local Quests = require(ReplicatedStorage.Shared.Util.Quests)

local CombatService = require(script.Parent.CombatService)
local DataService = require(script.Parent.DataService)
local MapService = require(script.Parent.MapService)
local QuestService = require(script.Parent.QuestService)

local QuestRaidService = { Places = { "raid" } }

local function checkQuestZones()
	local layout = MapService.layout()
	local zone = layout and layout.questZone
	if zone == nil then
		return
	end
	local half = (layout.questZoneSize or 20) / 2
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data == nil or not Quests.needsQuestZone(data) then
			continue
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root == nil or not root:IsA("BasePart") or not CombatService.isTargetable(character) then
			continue
		end
		local pos = root.Position
		if math.abs(pos.X - zone.x) <= half and math.abs(pos.Z - zone.z) <= half then
			QuestService.recordRaidEvent(player, "visit_zone", {
				zoneId = "quest_zone",
				map = layout.id,
			})
			QuestService.recordRaidEvent(player, "quest_item", {
				zoneId = "quest_zone",
				map = layout.id,
			})
		end
	end
end

function QuestRaidService:Start()
	CombatService.onKilled(function(model: Model, source: Model?)
		if source == nil or CombatService.sideOf(model) ~= "enemy" then
			return
		end
		local killer = Players:GetPlayerFromCharacter(source)
		if killer == nil then
			return
		end
		local enemyId = model:GetAttribute("EnemyId")
		local def = if type(enemyId) == "string" then Enemies.byId[enemyId] else nil
		local layout = MapService.layout()
		QuestService.recordRaidEvent(killer, "kill", {
			enemyId = if type(enemyId) == "string" then enemyId else nil,
			enemyKind = if def then def.kind else nil,
			map = if layout then layout.id else nil,
		})
	end)

	task.spawn(function()
		while true do
			task.wait(QuestsConfig.zoneCheckInterval)
			checkQuestZones()
		end
	end)
end

return QuestRaidService
