--!strict
-- Map trận đang dùng (Config/RaidMaps, logic chọn ở Util/RaidLayout.pick). Tệp này chỉ đọc engine.
--   Server: chọn một lần lúc khởi động, ghi thuộc tính RaidMap lên ReplicatedStorage.
--   Client: đọc thuộc tính đó (chờ tối đa CLIENT_WAIT giây), nên hai bên luôn cùng map.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.Parent.Config.RaidMaps)
local Log = require(script.Parent.Log)
local RaidLayout = require(script.Parent.RaidLayout)

local CLIENT_WAIT = 10

local RaidMap = {}

local current: RaidLayout.Layout? = nil

local function decide(): string
	local id, note = RaidLayout.pick(
		Config.maps,
		Config.order,
		Config.fallback,
		workspace:GetAttribute(Config.attribute),
		function(name: string): boolean
			return workspace:FindFirstChild(name) ~= nil
		end
	)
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

-- Thư mục hình học của map dựng sẵn trong Workspace (nil với map xám hoặc khi place thiếu thư mục).
function RaidMap.world(): Instance?
	local folder = RaidMap.get().worldFolder
	return if folder then workspace:FindFirstChild(folder) else nil
end

return RaidMap
