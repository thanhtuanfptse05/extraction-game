--!strict
-- Theo dõi tiến độ nhiệm vụ trong place trận (GĐ4.2): hạ địch (D-016) và bước vào khu nhiệm vụ trên map (D-025).
-- Tách riêng để chỉ chạy ở place "raid" (không kéo MapService vào place "base").

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestsConfig = require(ReplicatedStorage.Shared.Config.Quests)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local QuestZones = require(ReplicatedStorage.Shared.Util.QuestZones)
local Quests = require(ReplicatedStorage.Shared.Util.Quests)

local CombatService = require(script.Parent.CombatService)
local DataService = require(script.Parent.DataService)
local MapService = require(script.Parent.MapService)
local QuestService = require(script.Parent.QuestService)

local QuestRaidService = { Places = { "raid" } }

local visits: { [Player]: { character: Model, held: number, last: number } } = {}

local function checkQuestZones()
	local layout = MapService.layout()
	local zone = layout.questZone
	if not zone then
		table.clear(visits)
		return
	end
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if
			not data
			or not Quests.needsQuestZone(data, nil, "visit_zone")
			or not character
			or not root
			or not root:IsA("BasePart")
			or not CombatService.isTargetable(character)
			or not QuestZones.inside(root.Position.X, root.Position.Z, zone, layout.questZoneSize / 2)
		then
			visits[player] = nil
			continue
		end
		local visit = visits[player]
		if not visit or visit.character ~= character then
			visits[player] = { character = character, held = 0, last = now }
			continue
		end
		local held, done = QuestZones.stepVisit(visit.held, true, now - visit.last, QuestsConfig.visitSeconds)
		visit.held = held
		visit.last = now
		if done then
			visits[player] = nil
			QuestService.recordRaidEvent(player, "visit_zone", { zoneId = "quest_zone", map = layout.id })
		end
	end
end

function QuestRaidService:Start()
	Players.PlayerRemoving:Connect(function(player)
		visits[player] = nil
	end)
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
