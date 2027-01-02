--!strict
-- Map trận đang dùng (Config/RaidMaps, logic chọn ở Util/RaidLayout.pick). Tệp này chỉ đọc engine.
--   Server: chọn một lần lúc khởi động, ghi thuộc tính RaidMap lên ReplicatedStorage.
--   Client: đọc thuộc tính đó (chờ tối đa CLIENT_WAIT giây), nên hai bên luôn cùng map.
--   GĐ3.3: server trận thật (chuyển place được, server riêng) dùng map trưởng tổ đội chọn ở bảng điều khiển, đọc từ
--   thông tin trận (hợp đồng GĐ3.0, Util/RaidTicket) của người vào đầu tiên. Đọc trước khi RaidTicketService chạy
--   (nó xóa bản sau khi đọc), vì map được chọn lúc các service còn đang nạp.

local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.Parent.Config.RaidMaps)
local Log = require(script.Parent.Log)
local Place = require(script.Parent.Place)
local PlacesConfig = require(script.Parent.Parent.Config.Places)
local RaidLayout = require(script.Parent.RaidLayout)
local RaidTicket = require(script.Parent.RaidTicket)
local Travel = require(script.Parent.Travel)

local CLIENT_WAIT = 30 -- server trận thật chờ người vào đầu tiên rồi mới chọn map
local TICKET_WAIT = 20 -- giây server trận chờ thông tin trận của người vào đầu tiên

local RaidMap = {}

local current: RaidLayout.Layout? = nil
-- Mức độ trưởng tổ đội chọn, đọc cùng lúc với map từ thông tin trận. nil: không có thông tin trận (Studio, một place).
local ticketLevel: string? = nil

-- Map trong thông tin trận của người vào đầu tiên; nil khi không phải server trận thật hay không đọc được.
local function ticketMap(): string?
	local accepts = RunService:IsStudio() or Travel.isReserved(game.PrivateServerId, game.PrivateServerOwnerId)
	if Place.role() ~= "raid" or not Place.travel() or not accepts then
		return nil
	end
	local deadline = os.clock() + TICKET_WAIT
	while os.clock() < deadline do
		for _, player in Players:GetPlayers() do
			local ok, value = pcall(function()
				return MemoryStoreService:GetHashMap(Place.travelStoreName(PlacesConfig.ticket.store))
					:GetAsync(RaidTicket.key(player.UserId))
			end)
			local ticket = if ok
				then RaidTicket.validate(value, player.UserId, os.time(), PlacesConfig.ticket.maxAge)
				else nil
			if
				ticket
				and Config.maps[ticket.pick.map]
				and Travel.targetOf(PlacesConfig, game.PlaceId, "raid", ticket.pick.map) == game.PlaceId
			then
				ticketLevel = ticket.pick.level
				return ticket.pick.map
			end
		end
		task.wait(0.5)
	end
	Log.warn("không đọc được map từ vé trận, chọn theo place")
	return nil
end

local function decide(): string
	local forced = workspace:GetAttribute(Config.attribute)
	if RunService:IsServer() then
		-- RaidMap trên Workspace chọn layout khi Play hoặc khi server riêng không đọc được vé.
		forced = ticketMap() or forced
	end
	local id, note = RaidLayout.pick(Config.maps, Config.order, Config.fallback, forced, function(name: string): boolean
		return workspace:FindFirstChild(name) ~= nil
	end)
	if note then
		Log.warn(note)
	end
	return id
end

local function fromServer(): string?
	local started = os.clock()
	repeat
		local value = ReplicatedStorage:GetAttribute(Config.attribute)
		if type(value) == "string" and Config.maps[value] then
			return value
		end
		task.wait(0.1)
	until os.clock() - started > CLIENT_WAIT
	return nil
end

-- Bảng của map đang dùng. Client gọi lần đầu có thể chờ server tới CLIENT_WAIT giây.
function RaidMap.get(): RaidLayout.Layout
	local known = current
	if known then
		return known
	end
	local id: string
	if RunService:IsServer() then
		id = decide()
		ReplicatedStorage:SetAttribute(Config.attribute, id)
		Log.info(`Map trận: {id}`)
	else
		id = fromServer() or decide()
	end
	local layout = Config.maps[id]
	current = layout
	return layout
end

-- Mức độ của trận trên server này (chỉ server biết): mức trong thông tin trận. nil khi không có thông tin trận.
function RaidMap.level(): string?
	return ticketLevel
end

-- Thư mục hình học của map dựng sẵn trong Workspace (nil với map xám hoặc khi place thiếu thư mục).
function RaidMap.world(): Instance?
	local folder = RaidMap.get().worldFolder
	return if folder then workspace:FindFirstChild(folder) else nil
end

return RaidMap
