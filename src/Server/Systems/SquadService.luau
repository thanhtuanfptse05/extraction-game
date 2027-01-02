--!strict
-- Tổ đội ở place căn cứ (phiếu GĐ3.2, GĐ3.3, GĐ3.4; D-013, D-101, D-102). Logic thuần ở Shared/Systems/Squad,
-- Shared/Systems/SquadInvites, Shared/Systems/RaidPick, Shared/Systems/EntryRules, Shared/Systems/SquadView; bản ghi sống qua các server ở SquadStoreService.
--   * Mỗi người luôn ở một tổ đội; đi một mình là tổ đội 1 người. Vào căn cứ: đọc tổ đội cũ (về từ trận, sang từ căn
--     cứ khác khi nhận lời mời), không có thì lập tổ đội một người.
--   * Remote (hợp đồng GĐ3.0): SquadPick, SquadReady, InviteListOpen, SquadInvite, SquadAnswer, SquadLeave,
--     SquadGiveLead. Bảng điều khiển mở ở RaidGateService (RaidPanelOpen), nút Vào trận cũng ở đó (NewRaid).
--   * Server kiểm mọi thứ (SYSTEMS-R02): kiểu, quyền trưởng, lời mời còn hạn, đứng ở bãi xe, có trong tổ đội.
--   * Lời mời sang căn cứ khác và trả lời đi qua SquadStoreService.publish. Nhận lời từ căn cứ khác: server của người
--     mời giữ chỗ trong tổ đội rồi báo lại, server của người được mời chuyển người đó sang (PlaceService, instanceId).
--   * Thoát game ở căn cứ là rời tổ đội (GD3-can-quyet-dinh.md, T6); chuyển place (vào trận, sang căn cứ khác) thì
--     không.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Squad)
local EntryRules = require(ReplicatedStorage.Shared.Systems.EntryRules)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local PlacesConfig = require(ReplicatedStorage.Shared.Config.Places)
local RaidGate = require(ReplicatedStorage.Shared.Systems.RaidGate)
local RaidMaps = require(ReplicatedStorage.Shared.Config.RaidMaps)
local RaidPick = require(ReplicatedStorage.Shared.Systems.RaidPick)
local Squad = require(ReplicatedStorage.Shared.Systems.Squad)
local SquadInvites = require(ReplicatedStorage.Shared.Systems.SquadInvites)
local SquadView = require(ReplicatedStorage.Shared.Systems.SquadView)
local Travel = require(ReplicatedStorage.Shared.Core.Travel)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local BaseRegistryService = require(script.Parent.Parent.Core.BaseRegistryService)
local DataService = require(script.Parent.Parent.Core.DataService)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local PlaceService = require(script.Parent.Parent.Core.PlaceService)
local SquadStoreService = require(script.Parent.SquadStoreService)
local VitalsService = require(script.Parent.Parent.Core.VitalsService)

local SquadService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local CATALOG: RaidPick.Catalog = { maps = RaidMaps.catalog, panel = RaidMaps.panel }
local IS_DEV = Travel.isDev(PlacesConfig, game.PlaceId, RunService:IsStudio())

-- userId gửi lên từ client: số nguyên dương. Trong Studio (Test > Clients and Servers) người chơi thử có id âm
-- (-1, -2...), nên chỉ ở Studio mới nhận id âm (như RoomService; chạy thử 23/12: lời mời không tới).
local MIN_USER_ID = if RunService:IsStudio() then -(2 ^ 31) else 1
local function validUserId(value: any): boolean
	return Net.isInt(value, MIN_USER_ID, 2 ^ 53) and value ~= 0
end

local squads: { [string]: Types.Squad } = {} -- tổ đội có ít nhất một người ở server này
local squadOf: { [Player]: string } = {}
local panelOpen: { [Player]: boolean } = {}
local lastSent: { [Player]: string } = {}
local invites = SquadInvites.new() -- lời mời gửi tới người ở server này
-- Lời mời người ở server này gửi đi (cả sang căn cứ khác): người mời -> người được mời -> giờ hết hạn.
local outgoing: { [number]: { [number]: number } } = {}
-- Chỗ giữ cho người nhận lời từ căn cứ khác và đang được chuyển sang: userId -> id tổ đội.
local arriving: { [number]: string } = {}
local names: { [number]: string } = {}
local friendsCache: { [Player]: { at: number, list: { any } } } = {}

local function notify(player: Player, key: string, args: { [string]: any }?)
	Net.event("Notice"):FireClient(player, { key = key, args = args })
end

local function playerOf(userId: number): Player?
	local player = Players:GetPlayerByUserId(userId)
	if player and player.Parent == Players then
		return player
	end
	return nil
end

local function nameOf(userId: number): string
	local player = playerOf(userId)
	if player then
		names[userId] = player.DisplayName
		return player.DisplayName
	end
	local cached = names[userId]
	if cached then
		return cached
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	if ok and type(name) == "string" then
		names[userId] = name
		return name
	end
	return ""
end

local function squadFor(player: Player): Types.Squad?
	local id = squadOf[player]
	return if id then squads[id] else nil
end

local function maxFor(squad: Types.Squad): number
	return RaidPick.maxSquad(CATALOG, squad.pick)
end

local function newSquad(player: Player): Types.Squad
	local pick = RaidPick.default(CATALOG, IS_DEV) or RaidMaps.defaultPick
	return Squad.new(HttpService:GenerateGUID(false), player.UserId, pick)
end

-- Lỗi điều kiện của những người đang ở server này (người ở chỗ khác chưa xét được: họ phải có mặt mới vào trận).
function SquadService.fails(squad: Types.Squad): { Types.EntryFail }
	local rules = RaidPick.rules(CATALOG, squad.pick)
	if rules == nil then
		return {}
	end
	local members: { EntryRules.Member } = {}
	for _, userId in squad.members do
		local player = playerOf(userId)
		local inv = player and InventoryService.get(player)
		if inv then
			table.insert(members, { userId = userId, inv = inv })
		end
	end
	return (EntryRules.checkSquad(members, Items.byId, rules, Config.entry))
end

local function viewOf(squad: Types.Squad): Types.SquadView
	local people: { [number]: SquadView.Person } = {}
	for _, userId in squad.members do
		local here = playerOf(userId)
		people[userId] =
			{ name = nameOf(userId), where = if here and squadOf[here] == squad.id then "here" else "other" }
	end
	return SquadView.build(squad, people, maxFor(squad), SquadService.fails(squad), BaseRegistryService.number())
end

-- Gửi bảng cho mọi người của tổ đội đang ở server này (chỉ khi có đổi, trừ khi `force`).
local function push(squad: Types.Squad, force: boolean?)
	local view = viewOf(squad)
	local encoded = HttpService:JSONEncode(view)
	for _, userId in squad.members do
		local player = playerOf(userId)
		if player and squadOf[player] == squad.id then
			local open = panelOpen[player] == true
			local key = `{open}|{encoded}`
			if force or lastSent[player] ~= key then
				lastSent[player] = key
				Net.event("SquadState"):FireClient(player, view, open)
			end
		end
	end
end

local function setAttribute(squad: Types.Squad)
	for _, userId in squad.members do
		local player = playerOf(userId)
		if player and squadOf[player] == squad.id then
			player:SetAttribute(Attributes.Squad, if Squad.size(squad) > 1 then squad.id else "")
		end
	end
end

-- Tổ đội đang chờ ghi: bản mới nhất theo id. `storing`: đang trong nhịp ghi của tổ đội đó.
local dirty: { [string]: Types.Squad } = {}
local storing: { [string]: boolean } = {}

local function save(squad: Types.Squad)
	SquadStoreService.save(squad)
	SquadStoreService.publish({ t = "changed", squad = squad.id, job = game.JobId })
end

-- Ghi vào kho và báo server khác: lần đầu ngay, các lần đổi trong Config.store.saveGap giây sau đó gộp thành một.
local function storeSoon(squad: Types.Squad)
	local id = squad.id
	dirty[id] = squad
	if storing[id] then
		return
	end
	storing[id] = true
	task.spawn(function()
		while true do
			local pending = dirty[id]
			if pending == nil then
				break
			end
			dirty[id] = nil
			-- Server khác vừa đổi tổ đội thì bản trong bộ nhớ đã là bản mới của họ: ghi bản đó, không ghi đè bản cũ.
			save(squads[id] or pending)
			task.wait(Config.store.saveGap)
		end
		storing[id] = nil
	end)
end

-- Người vào, rời tổ đội đổi: lưu và báo server khác ngay, gửi bảng.
local function commit(squad: Types.Squad)
	setAttribute(squad)
	push(squad)
	dirty[squad.id] = nil -- lần ghi này đã gồm cả phần đang chờ
	task.spawn(save, squad)
end

-- Chỉ đổi lựa chọn trong bảng (trận, sẵn sàng, trưởng), bấm được liên tục: gửi bảng ngay, ghi kho có nhịp.
local function commitSoon(squad: Types.Squad)
	push(squad)
	storeSoon(squad)
end

local function attach(player: Player, squad: Types.Squad)
	squads[squad.id] = squad
	squadOf[player] = squad.id
end

-- Bỏ tổ đội khỏi bộ nhớ của server khi không còn ai của nó ở đây.
local function release(id: string)
	for _, other in Players:GetPlayers() do
		if squadOf[other] == id then
			return
		end
	end
	for _, squadId in arriving do
		if squadId == id then
			return
		end
	end
	squads[id] = nil
end

-- Đưa người chơi ra khỏi tổ đội hiện tại sang một tổ đội một người mới (rời tổ đội, chuẩn bị nhận lời mời).
local function leaveCurrent(player: Player, quiet: boolean?): Types.Squad?
	local squad = squadFor(player)
	if squad == nil then
		return nil
	end
	local userId = player.UserId
	if Squad.size(squad) == 1 then
		squadOf[player] = nil
		release(squad.id)
		dirty[squad.id] = nil -- không để lần ghi đang chờ dựng lại bản vừa xóa
		task.spawn(SquadStoreService.remove, squad.id)
		return nil
	end
	local newLeader = Squad.remove(squad, userId)
	squadOf[player] = nil
	task.spawn(SquadStoreService.forgetUser, userId, squad.id)
	if not quiet then
		for _, other in squad.members do
			local mate = playerOf(other)
			if mate and squadOf[mate] == squad.id then
				notify(mate, "squad.left", { name = player.DisplayName })
				if newLeader then
					notify(mate, "squad.new_leader", { name = nameOf(newLeader) })
				end
			end
		end
	end
	commit(squad)
	release(squad.id)
	return squad
end

local function soloFor(player: Player): Types.Squad
	local squad = newSquad(player)
	attach(player, squad)
	commit(squad)
	return squad
end

---------------------------------------------------------------------------------------------------------------------
-- Vào, rời server

local function onJoin(player: Player)
	local userId = player.UserId
	names[userId] = player.DisplayName
	local id = arriving[userId] or SquadStoreService.idOf(userId)
	arriving[userId] = nil
	local squad: Types.Squad? = nil
	if id and player.Parent == Players then
		squad = squads[id]
		if squad == nil then
			local loaded = SquadStoreService.load(id)
			-- Hai người của tổ đội về cùng lúc: trong lúc chờ đọc, người kia có thể đã đưa bản ghi vào bộ nhớ. Dùng
			-- đúng bản đó, không thì hai bản đè nhau và một người bị kẹt ở "Đang trong trận".
			squad = squads[id] or loaded
		end
	end
	if player.Parent ~= Players then
		-- Thoát ngay trong lúc chờ đọc: onLeave chưa biết tổ đội của người này nên phải rời ở đây.
		if id then
			SquadStoreService.quit(userId, player.Name, id)
		end
		return
	end
	if squad and Squad.has(squad, userId) then
		Squad.back(squad, userId)
		Squad.leftCarPark(squad, userId)
		attach(player, squad)
		Log.info(`{player.Name}: vào căn cứ, tổ đội {squad.id} ({Squad.size(squad)} người)`)
		commit(squad)
	else
		soloFor(player)
	end
end

local function onLeave(player: Player)
	panelOpen[player] = nil
	lastSent[player] = nil
	friendsCache[player] = nil
	local userId = player.UserId
	local dropped = SquadInvites.dropUser(invites, userId)
	for _, invite in dropped do
		local other = playerOf(if invite.from == userId then invite.to else invite.from)
		if other then
			Net.event("SquadInviteShow"):FireClient(other, nil)
		end
	end
	outgoing[userId] = nil
	local id = squadOf[player]
	if id == nil then
		return
	end
	if PlaceService.isSending(player) or DataService.isTraveling(player) then
		-- Đi trận hay sang căn cứ khác: vẫn trong tổ đội.
		squadOf[player] = nil
		local squad = squads[id]
		if squad then
			push(squad)
		end
		release(id)
		return
	end
	leaveCurrent(player)
end

---------------------------------------------------------------------------------------------------------------------
-- Lời mời

local function showInvite(target: Player)
	local now = os.time()
	local list = SquadInvites.forTarget(invites, target.UserId, now)
	local invite = list[1]
	if invite == nil then
		Net.event("SquadInviteShow"):FireClient(target, nil)
		return
	end
	local serverNow = workspace:GetServerTimeNow()
	Net.event("SquadInviteShow"):FireClient(
		target,
		{
			from = invite.from,
			fromName = nameOf(invite.from),
			expiresAt = serverNow + (invite.expires - now),
			fromBase = invite.fromBase,
		} :: Types.SquadInviteView
	)
end

local function friendsOnline(player: Player): { any }
	local cached = friendsCache[player]
	if cached and os.clock() - cached.at < Config.friendsCache then
		return cached.list
	end
	local ok, list = pcall(function()
		return player:GetFriendsOnlineAsync(200)
	end)
	local result = if ok and type(list) == "table" then list else {}
	friendsCache[player] = { at = os.clock(), list = result }
	return result
end

-- Ứng viên trong danh sách mời: người cùng căn cứ và bạn bè đang online.
local function candidates(player: Player): { SquadView.Candidate }
	local result: { SquadView.Candidate } = {}
	local friendIds: { [number]: boolean } = {}
	local basePlace = PlacesConfig.dev.base
	local raidPlace = PlacesConfig.dev.raid
	if game.PlaceId == PlacesConfig.main.base then
		basePlace, raidPlace = PlacesConfig.main.base, PlacesConfig.main.raid
	end
	for _, friend in friendsOnline(player) do
		local userId = friend.VisitorId
		if type(userId) ~= "number" then
			continue
		end
		friendIds[userId] = true
		if playerOf(userId) then
			continue -- người cùng căn cứ thêm ở dưới
		end
		local where: Types.SquadWhere = "off"
		local base: number? = nil
		if friend.PlaceId == basePlace and basePlace ~= 0 and type(friend.GameId) == "string" then
			where = "other"
			base = BaseRegistryService.numberOf(friend.GameId)
		elseif friend.PlaceId == raidPlace and raidPlace ~= 0 then
			where = "raid"
		end
		local name = if type(friend.DisplayName) == "string" then friend.DisplayName else friend.UserName
		table.insert(result, {
			userId = userId,
			name = if type(name) == "string" then name else "",
			friend = true,
			where = where,
			squadSize = 1,
			base = base,
		})
	end
	for _, other in Players:GetPlayers() do
		if other == player then
			continue
		end
		local squad = squadFor(other)
		table.insert(result, {
			userId = other.UserId,
			name = other.DisplayName,
			friend = friendIds[other.UserId] == true,
			where = "here",
			squadSize = if squad then Squad.size(squad) else 1,
			base = BaseRegistryService.number(),
		})
	end
	return result
end

local function invitedBy(userId: number): { [number]: boolean }
	local now = os.time()
	local result: { [number]: boolean } = {}
	local list = outgoing[userId]
	if list then
		for to, expires in list do
			if now < expires then
				result[to] = true
			end
		end
	end
	return result
end

local function sendInviteList(player: Player)
	local squad = squadFor(player)
	if squad == nil then
		return
	end
	local list = SquadView.targets(player.UserId, squad, candidates(player), invitedBy(player.UserId))
	Net.event("InviteList"):FireClient(player, list)
end

local function onInvite(player: Player, target: any)
	local squad = squadFor(player)
	if squad == nil or not validUserId(target) then
		return
	end
	local targetId = target :: number
	local now = os.time()
	local local_ = playerOf(targetId)
	local where: Types.SquadWhere = "off"
	local targetSize = 1
	local base: number? = nil
	if local_ then
		where = "here"
		local targetSquad = squadFor(local_)
		targetSize = if targetSquad then Squad.size(targetSquad) else 1
	else
		-- Chỉ bạn bè ở căn cứ khác mới mời được từ xa.
		for _, candidate in candidates(player) do
			if candidate.userId == targetId and candidate.friend then
				where = candidate.where
				base = candidate.base
			end
		end
	end
	local status = SquadInvites.check(invites, squad, player.UserId, targetId, maxFor(squad), where, targetSize, now)
	if status == "ok" and (outgoing[player.UserId] or {})[targetId] and now < outgoing[player.UserId][targetId] then
		status = "invited"
	end
	if status ~= "ok" then
		if status ~= "invited" then
			notify(player, "squad.invite_failed", { name = nameOf(targetId) })
		end
		return
	end
	local list = outgoing[player.UserId] or {}
	outgoing[player.UserId] = list
	list[targetId] = now + Config.inviteSeconds
	local myBase = BaseRegistryService.number()
	if local_ then
		SquadInvites.add(invites, player.UserId, targetId, squad.id, now, Config.inviteSeconds, nil)
		showInvite(local_)
	else
		SquadStoreService.publish({
			t = "invite",
			to = targetId,
			from = player.UserId,
			fromName = player.DisplayName,
			squad = squad.id,
			expires = now + Config.inviteSeconds,
			fromBase = myBase,
			job = game.JobId,
		})
	end
	Log.info(`{player.Name}: mời {targetId} ({where}{if base then ` căn cứ {base}` else ""})`)
	sendInviteList(player)
end

-- Server của người mời: thêm người nhận lời vào tổ đội. Trả về true khi còn chỗ.
local function admit(squad: Types.Squad, userId: number): boolean
	local ok = Squad.add(squad, userId, maxFor(squad))
	if not ok then
		return false
	end
	for _, other in squad.members do
		local mate = playerOf(other)
		if mate and squadOf[mate] == squad.id and other ~= userId then
			notify(mate, "squad.joined", { name = nameOf(userId) })
		end
	end
	return true
end

local function onAnswer(player: Player, from: any, accept: any)
	if not validUserId(from) or type(accept) ~= "boolean" then
		return
	end
	local fromId = from :: number
	local now = os.time()
	local invite = SquadInvites.get(invites, player.UserId, fromId, now)
	if invite == nil then
		showInvite(player)
		return
	end
	local inviter = playerOf(fromId)
	if not accept then
		SquadInvites.remove(invites, player.UserId, fromId)
		showInvite(player)
		if inviter then
			notify(inviter, "squad.declined", { name = player.DisplayName })
			local list = outgoing[fromId]
			if list then
				list[player.UserId] = nil
			end
			sendInviteList(inviter) -- dòng người này thôi "Đã mời", mời lại được
		else
			SquadStoreService.publish({ t = "declined", to = fromId, from = player.UserId, name = player.DisplayName })
		end
		return
	end
	local mine = squadFor(player)
	if mine and Squad.size(mine) > 1 then
		notify(player, "squad.where_squad")
		return
	end
	SquadInvites.accept(invites, player.UserId, fromId, now)
	Net.event("SquadInviteShow"):FireClient(player, nil)
	if inviter then
		local squad = squadFor(inviter)
		if squad == nil or squad.id ~= invite.squad or not admit(squad, player.UserId) then
			notify(player, "squad.invite_failed", { name = inviter.DisplayName })
			return
		end
		local list = outgoing[fromId]
		if list then
			list[player.UserId] = nil
		end
		leaveCurrent(player, true)
		attach(player, squad)
		notify(player, "squad.you_joined", { name = inviter.DisplayName })
		commit(squad)
	else
		-- Người mời ở căn cứ khác: xin chỗ; server đó trả lời "accepted" (kèm JobId) hay "full".
		SquadStoreService.publish({ t = "accept", to = fromId, from = player.UserId, squad = invite.squad })
	end
end

local function onLeaveSquad(player: Player)
	local squad = squadFor(player)
	if squad == nil or Squad.size(squad) == 1 then
		return
	end
	leaveCurrent(player)
	notify(player, "squad.you_left")
	local solo = soloFor(player)
	push(solo, true)
end

local function onGiveLead(player: Player, target: any)
	local squad = squadFor(player)
	if squad == nil or not validUserId(target) then
		return
	end
	if Squad.giveLead(squad, player.UserId, target :: number) then
		for _, userId in squad.members do
			local mate = playerOf(userId)
			if mate and squadOf[mate] == squad.id then
				notify(mate, "squad.new_leader", { name = nameOf(squad.leader) })
			end
		end
		commitSoon(squad)
	end
end

local function onPick(player: Player, value: any)
	local squad = squadFor(player)
	local pick = RaidPick.fromClient(value)
	if squad == nil or pick == nil then
		return
	end
	if not RaidPick.validate(CATALOG, pick, IS_DEV) then
		return
	end
	local before = squad.pick
	if Squad.setPick(squad, player.UserId, pick) and squad.pick ~= before then
		commitSoon(squad)
	end
end

local function atCarPark(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return false
	end
	return RaidGate.atCarPark(root.Position)
end

local function onReady(player: Player, on: any)
	local squad = squadFor(player)
	if squad == nil or type(on) ~= "boolean" then
		return
	end
	local before = squad.ready[player.UserId] == true
	local ok, reason = Squad.setReady(squad, player.UserId, on, atCarPark(player))
	if ok then
		if (squad.ready[player.UserId] == true) ~= before then
			commitSoon(squad)
		end
	elseif reason == "not_at_car" then
		notify(player, "squad.go_car")
	end
end

---------------------------------------------------------------------------------------------------------------------
-- Tin từ server khác

local function onMessage(message: SquadStoreService.Message)
	local kind = message.t
	if kind == "changed" then
		local id = message.squad
		if type(id) ~= "string" or squads[id] == nil or message.job == game.JobId then
			return
		end
		local fresh = SquadStoreService.load(id)
		if fresh == nil then
			return
		end
		squads[id] = fresh
		local present: { number } = {}
		for _, other in Players:GetPlayers() do
			if squadOf[other] ~= id then
				continue
			end
			if not Squad.has(fresh, other.UserId) then
				squadOf[other] = nil
				soloFor(other)
			elseif not PlaceService.isSending(other) and not DataService.isTraveling(other) then
				table.insert(present, other.UserId)
			end
		end
		-- Bản trong kho còn ghi người đang đứng ở đây là "trong trận" (server khác ghi đè bằng bản cũ): sửa và ghi lại.
		if Squad.arrived(fresh, present) then
			commit(fresh)
			return
		end
		setAttribute(fresh)
		push(fresh)
		return
	end
	local to = message.to
	local target = if type(to) == "number" then playerOf(to) else nil
	if target == nil then
		return
	end
	if kind == "invite" then
		if type(message.from) ~= "number" or type(message.squad) ~= "string" or type(message.expires) ~= "number" then
			return
		end
		local seconds = math.clamp(message.expires - os.time(), 0, Config.inviteSeconds)
		if seconds <= 0 then
			return
		end
		if type(message.fromName) == "string" then
			names[message.from] = message.fromName
		end
		local fromBase = if type(message.fromBase) == "number" then message.fromBase else nil
		SquadInvites.add(invites, message.from, to, message.squad, os.time(), seconds, fromBase)
		showInvite(target)
	elseif kind == "declined" then
		local list = outgoing[to]
		if list and type(message.from) == "number" then
			list[message.from] = nil
		end
		notify(target, "squad.declined", { name = if type(message.name) == "string" then message.name else "" })
		sendInviteList(target)
	elseif kind == "accept" then
		-- Server của người mời: giữ chỗ rồi báo lại.
		local from = message.from
		local squad = squadFor(target)
		local list = outgoing[to]
		local expires: number? = nil
		if list and type(from) == "number" then
			expires = list[from]
		end
		if type(from) ~= "number" or list == nil or squad == nil or squad.id ~= message.squad or expires == nil then
			SquadStoreService.publish({ t = "full", to = from, from = to })
			return
		end
		list[from] = nil
		if os.time() > expires + 5 or not admit(squad, from) then
			SquadStoreService.publish({ t = "full", to = from, from = to })
			return
		end
		arriving[from] = squad.id
		task.delay(Config.arriveTimeout, function()
			-- Vẫn chưa tới (thoát game giữa chừng): bỏ khỏi tổ đội.
			local current = squads[squad.id]
			if arriving[from] ~= squad.id or playerOf(from) ~= nil then
				return
			end
			arriving[from] = nil
			if current and Squad.has(current, from) then
				Squad.remove(current, from)
				for _, userId in current.members do
					local mate = playerOf(userId)
					if mate and squadOf[mate] == current.id then
						notify(mate, "squad.left", { name = nameOf(from) })
					end
				end
				commit(current)
			end
			release(squad.id)
		end)
		commit(squad)
		SquadStoreService.publish({ t = "accepted", to = from, from = to, job = game.JobId, squad = squad.id })
	elseif kind == "accepted" then
		-- Server của người được mời: chuyển sang căn cứ của người mời.
		local job = message.job
		local from = message.from
		if type(job) ~= "string" or type(from) ~= "number" then
			return
		end
		local fromName = nameOf(from)
		-- Trong lúc chờ trả lời, người này có thể đã vào tổ đội khác hay đang được chuyển đi: trả lại chỗ đã giữ.
		local mine = squadFor(target)
		if (mine and Squad.size(mine) > 1) or PlaceService.isSending(target) or DataService.isTraveling(target) then
			SquadStoreService.publish({ t = "arrive_fail", to = from, from = to, squad = message.squad })
			return
		end
		local inv = InventoryService.get(target)
		if inv then
			DataService.saveBody(target, inv)
		end
		VitalsService.save(target)
		local function failed()
			notify(target, "squad.base_full", { name = fromName })
			SquadStoreService.publish({ t = "arrive_fail", to = from, from = to, squad = message.squad })
		end
		if not PlaceService.send(target, "base", { instanceId = job, onFail = failed }) then
			failed()
		else
			notify(target, "squad.you_joined", { name = fromName })
		end
	elseif kind == "full" then
		notify(target, "squad.base_full", { name = nameOf(message.from) })
	elseif kind == "arrive_fail" then
		local from = message.from
		local squad = squadFor(target)
		if type(from) == "number" and squad and squad.id == message.squad and Squad.has(squad, from) then
			arriving[from] = nil
			Squad.remove(squad, from)
			notify(target, "squad.base_full", { name = target.DisplayName })
			commit(squad)
		end
	end
end

---------------------------------------------------------------------------------------------------------------------
-- Cho RaidGateService

-- Tổ đội của người chơi ở server này.
function SquadService.get(player: Player): Types.Squad?
	return squadFor(player)
end

function SquadService.catalog(): RaidPick.Catalog
	return CATALOG
end

function SquadService.isDev(): boolean
	return IS_DEV
end

-- Mở hay đóng bảng của một người (gửi lại bảng ngay).
function SquadService.setPanel(player: Player, open: boolean)
	if open then
		panelOpen[player] = true
	else
		panelOpen[player] = nil
	end
	local squad = squadFor(player)
	if squad then
		local view = viewOf(squad)
		lastSent[player] = `{open}|{HttpService:JSONEncode(view)}`
		Net.event("SquadState"):FireClient(player, view, open)
	end
end

-- Cả tổ đội đã được đưa đi vào trận: lưu bản ghi (mọi người đang trong trận) để về căn cứ còn tổ đội.
function SquadService.started(squad: Types.Squad)
	Squad.start(squad)
	dirty[squad.id] = nil -- bản đang chờ là chính tổ đội này, ghi ngay ở dòng dưới
	SquadStoreService.save(squad)
end

-- Một người không chuyển sang trận được (đã bắt đầu đi rồi lỗi): coi như đã về.
function SquadService.back(player: Player)
	local squad = squadFor(player)
	if squad then
		Squad.back(squad, player.UserId)
		commit(squad)
	end
end

function SquadService.refresh(squad: Types.Squad)
	push(squad)
end

local queued: (string) -> boolean = function(_id)
	return false
end
function SquadService.setQueueCheck(check: (string) -> boolean)
	queued = check
end
function SquadService:Start()
	Net.on("SquadPick", onPick)
	Net.on("SquadReady", onReady)
	Net.on("InviteListOpen", function(player: Player)
		sendInviteList(player)
	end)
	Net.on("SquadInvite", onInvite)
	Net.on("SquadAnswer", onAnswer)
	Net.on("SquadLeave", onLeaveSquad)
	Net.on("SquadGiveLead", onGiveLead)
	SquadStoreService.subscribe(onMessage)

	Players.PlayerAdded:Connect(onJoin)
	for _, player in Players:GetPlayers() do
		task.spawn(onJoin, player)
	end
	Players.PlayerRemoving:Connect(onLeave)

	-- Hết hạn lời mời; mất sẵn sàng khi rời bãi xe; xét lại điều kiện cho người đang mở bảng.
	task.spawn(function()
		local nextView = 0
		while true do
			task.wait(Config.carParkCheck)
			local now = os.time()
			for _, invite in SquadInvites.expire(invites, now) do
				local target = playerOf(invite.to)
				if target then
					showInvite(target)
				end
			end
			for from, list in outgoing do
				for to, expires in list do
					if now >= expires then
						list[to] = nil
						local inviter = playerOf(from)
						if inviter then
							notify(inviter, "squad.invite_expired", { name = nameOf(to) })
							task.spawn(sendInviteList, inviter) -- danh sách có thể chờ đọc bạn bè: không chặn vòng lặp
						end
					end
				end
			end
			for member in panelOpen do
				local root = member.Character and member.Character:FindFirstChild("HumanoidRootPart")
				if root == nil or not root:IsA("BasePart") or not RaidGate.near(root.Position) then
					SquadService.setPanel(member, false)
				end
			end
			for _, squad in squads do
				local changed = false
				for userId in squad.ready do
					local member = playerOf(userId)
					if member == nil or (not queued(squad.id) and not atCarPark(member)) then
						changed = Squad.leftCarPark(squad, userId) or changed
						if member then
							notify(member, "squad.left_car")
						end
					end
				end
				if changed then
					commit(squad)
				end
			end
			if os.clock() >= nextView then
				nextView = os.clock() + Config.viewRefresh
				for _, squad in squads do
					for _, userId in squad.members do
						local member = playerOf(userId)
						if member and panelOpen[member] then
							push(squad)
							break
						end
					end
				end
			end
		end
	end)
end

return SquadService
