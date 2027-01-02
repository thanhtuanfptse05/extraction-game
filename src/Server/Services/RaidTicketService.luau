--!strict
-- Thông tin trận server căn cứ gửi sang server trận (hợp đồng GĐ3.0, D-013). Logic thuần ở Util/RaidTicket.
--   * Căn cứ: RaidTicketService.issue(squad, raid, homeBase) ghi một bản cho mỗi thành viên vào MemoryStore ngay
--     trước khi chuyển place (luồng tổ đội gọi, cùng `raid` là ReservedServerId truyền cho PlaceService).
--   * Trận: mỗi người vào thì đọc bản của người đó, kiểm lại (Util/RaidTicket.validate), xóa bản trong MemoryStore,
--     đặt thuộc tính Player Squad. Bản đầu tiên quyết trận của server; bản của trận khác bị bỏ.
--   * Không chuyển place được (Studio, game chưa đủ hai place): không đọc MemoryStore, mỗi người một tổ đội; đặt
--     Workspace thuộc tính StudioSquad = true ở chế độ Edit để mọi người trong server Studio là một tổ đội.
--   * Không có bản (đọc lỗi, quá hạn): người đó đi một mình, ghi cảnh báo. Server trận không bao giờ tin dữ liệu
--     từ máy người chơi.
-- Đọc: RaidService, DownService, MapService (map và mức độ của trận), máy người chơi qua thuộc tính Squad.

local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Places)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local RaidMaps = require(ReplicatedStorage.Shared.Config.RaidMaps)
local RaidTicket = require(ReplicatedStorage.Shared.Util.RaidTicket)
local Travel = require(ReplicatedStorage.Shared.Util.Travel)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local RaidTicketService = {}

local tickets: { [Player]: Types.RaidTicket } = {}
local waiting: { [Player]: { thread } } = {}
local listeners: { (Player, Types.RaidTicket) -> () } = {}
local currentRaid: string? = nil
local currentPick: Types.RaidPick? = nil

local map: MemoryStoreHashMap? = nil
local function store(): MemoryStoreHashMap
	local existing = map
	if existing then
		return existing
	end
	local created = MemoryStoreService:GetHashMap(Place.travelStoreName(Config.ticket.store))
	map = created
	return created
end

-- Căn cứ: ghi bản cho mọi thành viên. Trả về true khi ghi được hết; false thì không được chuyển place
-- (người chơi ở lại, báo lỗi như GĐ2). Có yield.
function RaidTicketService.issue(squad: Types.Squad, raid: string, homeBase: number?): boolean
	local ticket = RaidTicket.make(squad, raid, homeBase, os.time())
	for _, userId in ticket.members do
		local ok, err = pcall(function()
			store():SetAsync(RaidTicket.key(userId), ticket, Config.ticket.lifetime)
		end)
		if not ok then
			Log.warn(`không ghi được thông tin trận cho {userId}: {err}`)
			return false
		end
	end
	return true
end

-- Trận: bản của người chơi (nil khi chưa đọc xong hay không có).
function RaidTicketService.get(player: Player): Types.RaidTicket?
	return tickets[player]
end

-- Trận: chờ tới khi có bản của người chơi (tối đa Config.ticket.wait giây). nil: người đó rời server hay không có.
function RaidTicketService.await(player: Player): Types.RaidTicket?
	local ticket = tickets[player]
	if ticket or player.Parent ~= Players then
		return ticket
	end
	local list = waiting[player] or {}
	waiting[player] = list
	table.insert(list, coroutine.running())
	coroutine.yield()
	return tickets[player]
end

-- Trận: đồng đội của người chơi đang có mặt trong server (không gồm chính người đó).
function RaidTicketService.mates(player: Player): { Player }
	local mine = tickets[player]
	local out: { Player } = {}
	if mine == nil then
		return out
	end
	for other, ticket in tickets do
		if other ~= player and other.Parent == Players and RaidTicket.sameSquad(mine, ticket) then
			table.insert(out, other)
		end
	end
	return out
end

-- Trận: lựa chọn của trận này (map, mức độ, chế độ), theo bản đầu tiên. nil: chưa có ai.
function RaidTicketService.pick(): Types.RaidPick?
	return currentPick
end

-- Gọi `callback(player, ticket)` mỗi khi một người có bản (cả những người đã có trước khi đăng ký).
function RaidTicketService.onTicket(callback: (Player, Types.RaidTicket) -> ())
	table.insert(listeners, callback)
	for player, ticket in tickets do
		task.spawn(callback, player, ticket)
	end
end

local function settle(player: Player, ticket: Types.RaidTicket)
	if player.Parent ~= Players then
		return
	end
	if currentRaid == nil then
		currentRaid = ticket.raid
		currentPick = ticket.pick
	end
	tickets[player] = ticket
	player:SetAttribute(Attributes.Squad, if #ticket.members > 1 then ticket.squad else "")
	local list = waiting[player]
	waiting[player] = nil
	if list then
		for _, thread in list do
			task.spawn(thread)
		end
	end
	for _, callback in listeners do
		task.spawn(callback, player, ticket)
	end
end

-- Play trực tiếp hoặc thiếu vé: chọn đúng map riêng của place, không đổi mặc định ở sảnh.
local function localPick(): Types.RaidPick
	local mapId = workspace:GetAttribute(RaidMaps.attribute)
	if
		type(mapId) == "string"
		and RaidMaps.catalog[mapId]
		and RaidMaps.catalog[mapId].levels[RaidMaps.defaultPick.level]
		and Travel.targetOf(Config, game.PlaceId, "raid", mapId) == game.PlaceId
	then
		local pick = table.clone(RaidMaps.defaultPick)
		pick.map = mapId
		return pick
	end
	return RaidMaps.defaultPick
end

local function offline(player: Player): Types.RaidTicket
	local ids: { number } = {}
	for _, other in Players:GetPlayers() do
		table.insert(ids, other.UserId)
	end
	local together = workspace:GetAttribute("StudioSquad") == true
	return RaidTicket.offline(ids, player.UserId, together, localPick(), os.time())
end

local function load(player: Player)
	local key = RaidTicket.key(player.UserId)
	local deadline = os.clock() + Config.ticket.wait
	local why = "không có"
	while player.Parent == Players and os.clock() < deadline do
		local ok, value = pcall(function()
			return store():GetAsync(key)
		end)
		if ok and value ~= nil then
			local ticket, reason = RaidTicket.validate(value, player.UserId, os.time(), Config.ticket.maxAge)
			if
				ticket
				and Travel.targetOf(Config, game.PlaceId, "raid", ticket.pick.map) == game.PlaceId
				and RaidTicket.accepts(currentRaid, ticket)
			then
				pcall(function()
					store():RemoveAsync(key)
				end)
				settle(player, ticket)
				return
			end
			why = if ticket then "bản của trận khác" else reason or "sai"
			break
		elseif not ok then
			why = tostring(value)
		end
		task.wait(Config.ticket.retry)
	end
	if player.Parent ~= Players then
		return
	end
	Log.warn(`{player.Name}: không có thông tin trận dùng được ({why}), đi một mình`)
	local solo = RaidTicket.offline({ player.UserId }, player.UserId, false, currentPick or localPick(), os.time())
	solo.raid = currentRaid or solo.raid
	settle(player, solo)
end

local function onPlayer(player: Player)
	if Place.travel() then
		load(player)
	else
		local ticket = offline(player)
		if ticket.squad == "local" then
			-- Thử hai người trong Studio: người vào trước cũng phải thấy người vào sau trong tổ đội.
			for other, old in tickets do
				if old.squad == "local" then
					table.insert(old.members, player.UserId)
					table.sort(old.members)
					old.leader = old.members[1]
					for _, callback in listeners do
						task.spawn(callback, other, old)
					end
				end
			end
		end
		settle(player, ticket)
	end
end

function RaidTicketService:Start()
	if Place.role() ~= "raid" then
		return
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		tickets[player] = nil
		local list = waiting[player]
		waiting[player] = nil
		if list then
			for _, thread in list do
				task.spawn(thread)
			end
		end
	end)
end

return RaidTicketService
