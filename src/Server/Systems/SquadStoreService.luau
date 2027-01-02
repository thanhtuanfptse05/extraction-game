--!strict
-- Bản ghi tổ đội sống qua các lần đổi server (phiếu GĐ3.2; D-013, D-102). Chạy ở cả hai place.
--   * HashMap MemoryStore (Config/Squad.store): khóa `squad_<id>` giữ bản ghi (Shared/Systems/SquadCodec), khóa `user_<userId>`
--     giữ id tổ đội của người đó. Mỗi lần ghi làm mới hạn giữ.
--   * Nhắn giữa các server (MessagingService, chủ đề Config/Squad.store.topic): lời mời sang căn cứ khác, trả lời, tổ
--     đội đổi ở server khác. SquadService ở căn cứ nghe.
--   * Server trận: người thoát game giữa trận (không phải đang chuyển place) thì rời tổ đội; trưởng thoát thì quyền
--     chuyển ngay cho người còn lại (luật Tuán 23/12). Người chết hay rút thì vẫn trong tổ đội, về căn cứ.
--   * Studio và game chưa đủ hai place: giữ trong bộ nhớ của server này, nhắn tin chỉ trong server.

local MemoryStoreService = game:GetService("MemoryStoreService")
local MessagingService = game:GetService("MessagingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Squad)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Squad = require(ReplicatedStorage.Shared.Systems.Squad)
local SquadCodec = require(ReplicatedStorage.Shared.Systems.SquadCodec)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local DataService = require(script.Parent.Parent.Core.DataService)
local PlaceService = require(script.Parent.Parent.Core.PlaceService)
local RaidTicketService = require(script.Parent.Parent.Core.RaidTicketService)

local SquadStoreService = {}

-- Tin nhắn giữa các server. `t` là loại; các trường khác tùy loại (SquadService đọc).
export type Message = { [string]: any }

local listeners: { (Message) -> () } = {}
local offlineSquads: { [string]: any } = {}
local offlineUsers: { [number]: string } = {}

local map: MemoryStoreHashMap? = nil
local function store(): MemoryStoreHashMap
	local existing = map
	if existing then
		return existing
	end
	local created = MemoryStoreService:GetHashMap(Place.travelStoreName(Config.store.map))
	map = created
	return created
end

local function squadKey(id: string): string
	return `squad_{id}`
end

local function userKey(userId: number): string
	return `user_{userId}`
end

local function online(): boolean
	return Place.travel()
end

-- Id tổ đội của một người; nil khi không có hay đọc lỗi. Có yield.
function SquadStoreService.idOf(userId: number): string?
	if not online() then
		return offlineUsers[userId]
	end
	local ok, value = pcall(function()
		return store():GetAsync(userKey(userId))
	end)
	if ok and type(value) == "string" and value ~= "" then
		return value
	end
	if not ok then
		Log.warn(`không đọc được tổ đội của {userId}: {value}`)
	end
	return nil
end

-- Bản ghi tổ đội; nil khi không có, hết hạn hay hỏng. Có yield.
function SquadStoreService.load(id: string): Types.Squad?
	local value: any
	if online() then
		local ok, result = pcall(function()
			return store():GetAsync(squadKey(id))
		end)
		if not ok then
			Log.warn(`không đọc được tổ đội {id}: {result}`)
			return nil
		end
		value = result
	else
		value = offlineSquads[id]
	end
	if value == nil then
		return nil
	end
	local squad, why = SquadCodec.decode(value)
	if squad == nil then
		Log.warn(`bản ghi tổ đội {id} hỏng ({why}), bỏ`)
	end
	return squad
end

-- Ghi bản ghi và chỉ mục của mọi thành viên. Có yield. false khi ghi lỗi.
function SquadStoreService.save(squad: Types.Squad): boolean
	local value = SquadCodec.encode(squad)
	if not online() then
		offlineSquads[squad.id] = value
		for _, userId in squad.members do
			offlineUsers[userId] = squad.id
		end
		return true
	end
	local ok, err = pcall(function()
		store():SetAsync(squadKey(squad.id), value, Config.store.lifetime)
		for _, userId in squad.members do
			store():SetAsync(userKey(userId), squad.id, Config.store.lifetime)
		end
	end)
	if not ok then
		Log.warn(`không ghi được tổ đội {squad.id}: {err}`)
	end
	return ok
end

-- Đổi bản ghi đang lưu bằng `change` (nhận bản đã đọc, trả true khi có đổi). Trả về bản sau khi đổi; nil khi không
-- có bản ghi hay lỗi. Có yield. Dùng khi server khác có thể đang giữ cùng tổ đội (server trận, lời mời khác căn cứ).
function SquadStoreService.update(id: string, change: (Types.Squad) -> boolean): Types.Squad?
	if not online() then
		local squad = SquadStoreService.load(id)
		if squad and change(squad) then
			SquadStoreService.save(squad)
		end
		return squad
	end
	local result: Types.Squad? = nil
	local ok, err = pcall(function()
		store():UpdateAsync(squadKey(id), function(old: any): any
			local squad = SquadCodec.decode(old)
			result = squad
			if squad == nil or not change(squad) then
				return nil
			end
			return SquadCodec.encode(squad)
		end, Config.store.lifetime)
	end)
	if not ok then
		Log.warn(`không đổi được tổ đội {id}: {err}`)
		return nil
	end
	return result
end

-- Bỏ chỉ mục của một người nếu nó còn trỏ tới `id` (người đó rời tổ đội). Có yield.
function SquadStoreService.forgetUser(userId: number, id: string)
	if not online() then
		if offlineUsers[userId] == id then
			offlineUsers[userId] = nil
		end
		return
	end
	pcall(function()
		store():UpdateAsync(userKey(userId), function(old: any): any
			if old == id then
				return "" -- MemoryStore không xóa trong UpdateAsync: chuỗi rỗng là không có tổ đội
			end
			return nil
		end, 60)
	end)
end

-- Xóa bản ghi tổ đội (không còn ai). Có yield.
function SquadStoreService.remove(id: string)
	if not online() then
		offlineSquads[id] = nil
		return
	end
	pcall(function()
		store():RemoveAsync(squadKey(id))
	end)
end

-- Gửi tin cho mọi server (kể cả server này).
function SquadStoreService.publish(message: Message)
	if not online() then
		for _, listener in listeners do
			task.spawn(listener, message)
		end
		return
	end
	local ok, err = pcall(function()
		MessagingService:PublishAsync(Place.travelStoreName(Config.store.topic), message)
	end)
	if not ok then
		Log.warn(`không gửi được tin tổ đội ({message.t}): {err}`)
	end
end

function SquadStoreService.subscribe(listener: (Message) -> ())
	table.insert(listeners, listener)
end

local function onMessage(packet: any)
	local data = type(packet) == "table" and packet.Data
	if type(data) ~= "table" or type(data.t) ~= "string" then
		return
	end
	for _, listener in listeners do
		task.spawn(listener, data)
	end
end

-- Người thoát game khi tổ đội của họ chỉ còn trong kho (server trận, hay căn cứ mà họ rời trước khi đọc xong bản ghi):
-- rời tổ đội, báo mọi server. Có yield.
function SquadStoreService.quit(userId: number, name: string, id: string)
	local squad = SquadStoreService.update(id, function(stored: Types.Squad): boolean
		if not Squad.has(stored, userId) then
			return false
		end
		Squad.remove(stored, userId)
		return true
	end)
	SquadStoreService.forgetUser(userId, id)
	if squad then
		Log.info(`{name}: thoát game, rời tổ đội {id} (trưởng nay là {squad.leader})`)
		SquadStoreService.publish({ t = "changed", squad = id })
	end
end

-- Server trận: id tổ đội của từng người (giữ lại vì bản thông tin trận mất khi người đó rời server).
local raidSquad: { [Player]: string } = {}

local function leftRaid(player: Player)
	local id = raidSquad[player]
	raidSquad[player] = nil
	if id == nil or PlaceService.isSending(player) or DataService.isTraveling(player) then
		return
	end
	SquadStoreService.quit(player.UserId, player.Name, id)
end

function SquadStoreService:Start()
	if online() then
		task.spawn(function()
			local ok, err = pcall(function()
				MessagingService:SubscribeAsync(Place.travelStoreName(Config.store.topic), onMessage)
			end)
			if not ok then
				Log.warn(`không nghe được tin tổ đội: {err}`)
			end
		end)
	end
	if Place.role() == "raid" then
		RaidTicketService.onTicket(function(player: Player, ticket: Types.RaidTicket)
			raidSquad[player] = ticket.squad
		end)
		Players.PlayerRemoving:Connect(function(player: Player)
			task.spawn(leftRaid, player)
		end)
	end
end

return SquadStoreService
