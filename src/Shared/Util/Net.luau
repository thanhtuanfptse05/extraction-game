--!strict
-- Remote dùng chung. Tên và tham số khai báo ở Contracts/Remotes.
--   Server: Net.setup() một lần, rồi Net.on(name, handler) để nhận (có sẵn giới hạn tần suất).
--   Client: Net.event(name) để gửi hoặc nghe.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = require(script.Parent.Parent.Contracts.Remotes)
local Log = require(script.Parent.Log)
local RateLimit = require(script.Parent.RateLimit)

local FOLDER = "Remotes"

local Net = {}

local folder: Folder? = nil

local function getFolder(): Folder
	local existing = folder
	if existing then
		return existing
	end
	if RunService:IsServer() then
		local found = ReplicatedStorage:FindFirstChild(FOLDER)
		if found == nil then
			local created = Instance.new("Folder")
			created.Name = FOLDER
			for name in Remotes do
				local remote = Instance.new("RemoteEvent")
				remote.Name = name
				remote.Parent = created
			end
			created.Parent = ReplicatedStorage
			found = created
		end
		folder = found :: Folder
	else
		folder = ReplicatedStorage:WaitForChild(FOLDER) :: Folder
	end
	return folder :: Folder
end

function Net.event(name: string): RemoteEvent
	assert(Remotes[name], `Remote "{name}" chưa khai báo trong Contracts/Remotes`)
	local f = getFolder()
	local remote = if RunService:IsServer() then f:FindFirstChild(name) else f:WaitForChild(name)
	return remote :: RemoteEvent
end

-- Cổng chặn chung theo trạng thái người chơi (GĐ3.5: người gục không bắn, không dùng đồ). Một service đặt cổng cho
-- Remote của service khác mà không phải sửa từng handler. Cổng trả về false thì lệnh bị bỏ, handler không chạy.
local gates: { [string]: { (Player) -> boolean } } = {}

function Net.gate(names: { string }, allow: (Player) -> boolean)
	for _, name in names do
		assert(Remotes[name], `Remote "{name}" chưa khai báo trong Contracts/Remotes`)
		local list = gates[name] or {}
		gates[name] = list
		table.insert(list, allow)
	end
end

-- Server nhận lệnh từ client, đã giới hạn tần suất theo Contracts/Remotes. Lỗi trong handler được ghi log.
function Net.on(name: string, handler: (Player, ...any) -> ())
	local spec = Remotes[name]
	assert(spec and spec.direction == "toServer", `Remote "{name}" không phải client -> server`)
	local limiter = RateLimit.new(spec.rate or 5)
	Players.PlayerRemoving:Connect(function(player: Player)
		RateLimit.forget(limiter, player)
	end)
	Net.event(name).OnServerEvent:Connect(function(player: Player, ...: any)
		if not RateLimit.allow(limiter, player, os.clock()) then
			return
		end
		local list = gates[name]
		if list then
			for _, allow in list do
				if not allow(player) then
					return
				end
			end
		end
		local args = table.pack(...)
		local ok, err = pcall(function()
			handler(player, table.unpack(args, 1, args.n))
		end)
		if not ok then
			Log.warn(`Remote {name} của {player.Name} lỗi: {err}`)
		end
	end)
end

-- Kiểm kiểu Vector3 từ client: đúng kiểu, không NaN, không vô cực.
function Net.isVector(value: any): boolean
	if typeof(value) ~= "Vector3" then
		return false
	end
	local v = value :: Vector3
	for _, n in { v.X, v.Y, v.Z } do
		if n ~= n or n == math.huge or n == -math.huge then
			return false
		end
	end
	return true
end

-- Số nguyên trong khoảng [min, max].
function Net.isInt(value: any, min: number, max: number): boolean
	return type(value) == "number" and value == value and value % 1 == 0 and value >= min and value <= max
end

return Net
