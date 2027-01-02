--!strict
-- Theo dõi tiến độ nhiệm vụ trong place trận (GĐ4.2): hạ địch (D-016) và bước vào khu nhiệm vụ trên map (D-025).
-- Tách riêng để chỉ chạy ở place "raid" (không kéo MapService vào place "base").

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestsConfig = require(ReplicatedStorage.Shared.Config.Quests)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local QuestZones = require(ReplicatedStorage.Shared.Systems.QuestZones)
local Quests = require(ReplicatedStorage.Shared.Systems.Quests)

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local ActionService = require(script.Parent.Parent.Core.ActionService)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local CombatService = require(script.Parent.Parent.Core.CombatService)
local DataService = require(script.Parent.Parent.Core.DataService)
local Events = require(script.Parent.Parent.Core.Events)
local MapService = require(script.Parent.Parent.Core.MapService)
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

local function canPlace(player: Player): boolean
	local layout = MapService.layout()
	local z = layout.questZone
	local data = DataService.get(player)
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if
		not z
		or not data
		or not data.inRaid
		or not c
		or not root
		or not root:IsA("BasePart")
		or not CombatService.isTargetable(c)
		or CombatService.isRolling(c)
	then
		return false
	end
	local velocity = root.AssemblyLinearVelocity
	return QuestZones.inside(root.Position.X, root.Position.Z, z, layout.questZoneSize / 2)
		and Vector3.new(velocity.X, 0, velocity.Z).Magnitude <= Movement.walkSpeed * 1.1
		and Quests.canPlace(data, InventoryService.get(player))
end

function QuestRaidService:Init()
	Net.event("QuestZoneInteract")
	-- Kết quả trận của một người chơi (bước của RaidService, chạy trước khi hồ sơ ghi hết trận): chốt nhiệm vụ.
	Events.onStep("RaidOutcome", function(info: {
		player: Player,
		outcome: string,
		startTotals: { [string]: number }?,
		totals: { [string]: number }?,
		mapId: string?,
	})
		if info.outcome == "extracted" then
			if info.startTotals and info.totals then
				QuestService.onRaidExtract(info.player, info.startTotals, info.totals, info.mapId)
			end
		else
			QuestService.onRaidDeath(info.player)
		end
	end)
end

function QuestRaidService:Start()
	Net.on("QuestZoneInteract", function(player: Player, holding: any)
		if holding == false then
			if ActionService.current(player) == "quest_place" then
				ActionService.cancel(player)
			end
			return
		end
		if holding ~= true or ActionService.current(player) or not canPlace(player) then
			return
		end
		ActionService.start(player, {
			kind = "quest_place",
			labelKey = "quest.place",
			duration = QuestsConfig.placeSeconds,
			onTick = function()
				return canPlace(player)
			end,
			onDone = function()
				if canPlace(player) then
					QuestService.placeBeacon(player, MapService.layout().id)
				end
			end,
		})
	end)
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
