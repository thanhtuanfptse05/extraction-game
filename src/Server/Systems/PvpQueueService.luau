--!strict
-- Hàng chờ ghép trận PvP ở căn cứ (GĐ7.1, D-023, D-027, D-029, D-060, D-073, CX-026).
--   * Tách hẳn PC và điện thoại; tổ đội lẫn PC + ĐT không vào hàng chờ PvP được.
--   * Cần đứng ở bãi xe mới bật Sẵn sàng được (luật SquadService giữ nguyên); sau khi vào hàng chờ PvP thì
--     đi lại, mua bán tự do trong căn cứ và hủy chờ bất cứ lúc nào.
--   * Khi đủ số tổ đội hoặc hết thời gian chờ (TẠM), server xét lại điều kiện đồ (EntryRules) của từng tổ đội;
--     một người không đạt thì cả tổ đội rời hàng chờ. Tổ đội hợp lệ vào chung một server trận PvP (ReservedServerId).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Fsm = require(ReplicatedStorage.Shared.Core.Fsm)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local PvpConfig = require(ReplicatedStorage.Shared.Config.Pvp)
local PvpMatch = require(ReplicatedStorage.Shared.Core.PvpMatch)
local PvpQueue = require(ReplicatedStorage.Shared.Systems.PvpQueue)
local RaidGate = require(ReplicatedStorage.Shared.Systems.RaidGate)
local RaidPick = require(ReplicatedStorage.Shared.Systems.RaidPick)
local Squad = require(ReplicatedStorage.Shared.Systems.Squad)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local BaseRegistryService = require(script.Parent.Parent.Core.BaseRegistryService)
local DataService = require(script.Parent.Parent.Core.DataService)
local Events = require(script.Parent.Parent.Core.Events)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local PlaceService = require(script.Parent.Parent.Core.PlaceService)
local RaidTicketService = require(script.Parent.Parent.Core.RaidTicketService)
local SquadService = require(script.Parent.SquadService)
local VitalsService = require(script.Parent.Parent.Core.VitalsService)

local PvpQueueService = { Places = { "base" } }

local queueState = PvpQueue.new()
local platforms: { [Player]: Types.Platform } = {}
local launching: { [string]: boolean } = {}
local phases: { [string]: string } = {} -- giai đoạn của từng tổ đội với hàng chờ; thiếu là "idle" (PvpQueue.phases)

-- Đổi giai đoạn của một tổ đội theo bảng mũi tên, rồi phát `StateChanged`. Đang ở đúng giai đoạn đó thì thôi.
local function setPhase(squadId: string, to: string): boolean
	local from = phases[squadId] or PvpQueue.phases.initial
	if from == to then
		return true
	end
	local change, reason = Fsm.change(PvpQueue.phases, from, to, os.clock())
	if change == nil then
		Log.warn(`PvpQueueService: {reason}`)
		return false
	end
	if to == PvpQueue.phases.initial then
		phases[squadId] = nil
	else
		phases[squadId] = to
	end
	Events.emit(
		"StateChanged",
		{ machine = change.machine, subject = squadId, from = change.from, to = change.to, at = change.at }
	)
	return true
end

local function notify(player: Player, key: string)
	Net.event("Notice"):FireClient(player, { key = key })
end

local function platformOf(player: Player): Types.Platform
	return platforms[player] or "pc"
end

local function presentMembers(squad: Types.Squad): { Player }?
	local list: { Player } = {}
	for _, userId in squad.members do
		local member = Players:GetPlayerByUserId(userId)
		if
			member == nil
			or SquadService.get(member) ~= squad
			or DataService.get(member) == nil
			or PlaceService.isSending(member)
			or DataService.isTraveling(member)
		then
			return nil
		end
		table.insert(list, member)
	end
	return list
end

local function broadcastState(members: { Player }, entry: PvpQueue.Entry?)
	local status: Types.PvpQueueStatus? = if entry
		then {
			map = entry.map,
			level = entry.level,
			platform = entry.platform,
			queuedAt = entry.queuedAt,
			maxWait = PvpConfig.queueWaitSeconds,
		}
		else nil
	for _, member in members do
		if member.Parent == Players then
			Net.event("PvpQueueState"):FireClient(member, status)
		end
	end
end

function PvpQueueService.cancelSquad(squadId: string, noticeKey: string?)
	local removed = PvpQueue.dequeue(queueState, squadId)
	if removed == nil then
		return
	end
	setPhase(squadId, "idle")
	for _, userId in removed.members do
		local member = Players:GetPlayerByUserId(userId)
		if member and member.Parent == Players then
			Net.event("PvpQueueState"):FireClient(member, nil)
			if noticeKey then
				notify(member, noticeKey)
			end
		end
	end
end

function PvpQueueService.join(player: Player): boolean
	if DataService.get(player) == nil or PlaceService.isSending(player) then
		return false
	end
	local squad = SquadService.get(player)
	if squad == nil or launching[squad.id] then
		return false
	end
	if PvpQueue.get(queueState, squad.id) then
		return true
	end
	local catalog = SquadService.catalog()
	if squad.pick.mode ~= "pvp" or not RaidPick.validate(catalog, squad.pick, SquadService.isDev()) then
		return false
	end
	local ok, reason = Squad.canStart(squad, player.UserId, RaidPick.maxSquad(catalog, squad.pick))
	if not ok then
		Log.info(`{player.Name}: chưa vào hàng chờ PvP được ({reason})`)
		return false
	end
	local members = presentMembers(squad)
	if members == nil then
		notify(player, "squad.not_all_here")
		return false
	end
	if #SquadService.fails(squad) > 0 then
		SquadService.refresh(squad)
		notify(player, "squad.blocked")
		return false
	end
	local squadPlatforms: { Types.Platform } = {}
	for _, member in members do
		local char = member.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if
			not root
			or not root:IsA("BasePart")
			or not hum
			or hum.Health <= 0
			or not RaidGate.atCarPark(root.Position)
			or not platforms[member]
		then
			return false
		end
		table.insert(squadPlatforms, platformOf(member))
	end
	local resolved: Types.Platform?, err: string? = PvpQueue.resolvePlatform(squadPlatforms)
	if resolved == nil then
		Log.info(`{player.Name}: tổ đội không đồng nhất nền tảng ({err})`)
		notify(player, "pvp.mixed_platform")
		return false
	end

	local ids = table.clone(squad.members)
	local lead = table.find(ids, squad.leader) :: number
	ids[1], ids[lead] = ids[lead], ids[1]
	local entry: PvpQueue.Entry = {
		squadId = squad.id,
		map = squad.pick.map,
		level = squad.pick.level,
		platform = resolved,
		members = ids,
		queuedAt = workspace:GetServerTimeNow(),
	}
	if not PvpQueue.enqueue(queueState, entry) then
		return false
	end
	setPhase(squad.id, "queued")
	broadcastState(members, entry)
	for _, member in members do
		notify(member, "pvp.queue_joined")
	end
	Log.info(
		`PvP queue: tổ đội {squad.id} ({#members} người, {resolved}) vào hàng chờ {entry.map} {entry.level}`
	)
	return true
end

local function unchanged(entry: PvpQueue.Entry, squad: Types.Squad): boolean
	if
		squad.pick.mode ~= "pvp"
		or squad.pick.map ~= entry.map
		or squad.pick.level ~= entry.level
		or #entry.members ~= #squad.members
		or squad.leader ~= entry.members[1]
	then
		return false
	end
	for _, id in entry.members do
		local member = Players:GetPlayerByUserId(id)
		if not member or not table.find(squad.members, id) or platforms[member] ~= entry.platform then
			return false
		end
	end
	return Squad.canStart(squad, squad.leader, RaidPick.maxSquad(SquadService.catalog(), squad.pick))
end
local function launchMatch(match: PvpQueue.ReadyMatch)
	local raidId = HttpService:GenerateGUID(false)
	local validSquads: { { squad: Types.Squad, members: { Player } } } = {}

	-- Xét lại điều kiện đồ lúc vào trận (D-073): 1 người không đủ -> cả tổ đội rời hàng chờ.
	for _, entry in match.entries do
		if launching[entry.squadId] then
			continue
		end
		local leader = Players:GetPlayerByUserId(entry.members[1])
		local squad = leader and SquadService.get(leader)
		if squad == nil or squad.id ~= entry.squadId then
			setPhase(entry.squadId, "idle")
			continue
		end
		local members = presentMembers(squad)
		if
			members == nil
			or not unchanged(entry, squad)
			or #members ~= #entry.members
			or #SquadService.fails(squad) > 0
		then
			for _, userId in entry.members do
				local p = Players:GetPlayerByUserId(userId)
				if p and p.Parent == Players then
					Net.event("PvpQueueState"):FireClient(p, nil)
					notify(p, "pvp.entry_recheck_failed")
				end
			end
			SquadService.refresh(squad)
			setPhase(entry.squadId, "idle")
			continue
		end
		launching[squad.id] = true
		table.insert(validSquads, { squad = squad, members = members })
	end

	if #validSquads == 0 then
		return
	end

	for _, item in validSquads do
		local squad, members = item.squad, item.members
		broadcastState(members, nil)
		if not PlaceService.canTravel() then
			for _, member in members do
				notify(member, "base.raid_failed")
			end
			launching[squad.id] = nil
			setPhase(squad.id, "idle")
			continue
		end
		for _, member in members do
			local inv = InventoryService.get(member)
			if inv then
				DataService.saveBody(member, inv)
			end
			VitalsService.save(member)
		end
		if not RaidTicketService.issue(squad, raidId, BaseRegistryService.number()) then
			for _, member in members do
				notify(member, "base.raid_failed")
			end
			launching[squad.id] = nil
			setPhase(squad.id, "idle")
			continue
		end
		local sent = 0
		for _, member in members do
			local function failed()
				notify(member, "base.raid_failed")
				SquadService.back(member)
			end
			if PlaceService.send(member, "raid", { reservedId = raidId, onFail = failed }) then
				sent += 1
			else
				notify(member, "base.raid_failed")
			end
		end
		if sent > 0 then
			SquadService.started(squad)
		end
		for _, member in members do
			if not PlaceService.isSending(member) then
				SquadService.back(member)
			end
		end
		launching[squad.id] = nil
		setPhase(squad.id, "idle")
	end
	Log.info(
		`PvP match {raidId}: mở ({match.reason}) với {#validSquads} tổ đội ({match.map}, {match.platform})`
	)
end

function PvpQueueService:Start()
	SquadService.setQueueCheck(function(id)
		return PvpQueue.get(queueState, id) ~= nil
	end)
	local function onPlayer(player: Player)
		platforms[player] = nil
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		platforms[player] = nil
		local squad = SquadService.get(player)
		if squad then
			PvpQueueService.cancelSquad(squad.id, "pvp.queue_left")
		end
	end)

	Net.on("SetPlatform", function(player: Player, raw: any)
		if raw ~= "mobile" and raw ~= "pc" then
			return
		end
		local p: Types.Platform = raw
		platforms[player] = p
		player:SetAttribute(Attributes.Platform, p)
	end)

	Net.on("PvpQueueJoin", function(player: Player)
		PvpQueueService.join(player)
	end)

	Net.on("PvpQueueLeave", function(player: Player)
		local squad = SquadService.get(player)
		if squad then
			PvpQueueService.cancelSquad(squad.id, "pvp.queue_left")
		end
	end)

	task.spawn(function()
		while true do
			task.wait(PvpConfig.queuePollInterval)
			local now = workspace:GetServerTimeNow()
			local invalid = {}
			for id, entry in queueState.bySquad do
				local owner = Players:GetPlayerByUserId(entry.members[1])
				local current = owner and SquadService.get(owner)
				if not current or current.id ~= id or not unchanged(entry, current) then
					table.insert(invalid, id)
				end
			end
			for _, id in invalid do
				PvpQueueService.cancelSquad(id, "pvp.queue_left")
			end
			local ready = PvpQueue.popReadyMatches(queueState, now, PvpMatch.maxSquadsFor, PvpConfig.queueWaitSeconds)
			for _, match in ready do
				for _, entry in match.entries do
					setPhase(entry.squadId, "launching")
				end
				task.spawn(launchMatch, match)
			end
		end
	end)
end

return PvpQueueService
