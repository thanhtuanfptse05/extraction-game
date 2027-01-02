--!strict
-- Vai của place đang chạy (phiếu GĐ0.5). Logic quyết vai ở Util/PlaceRole; tệp này chỉ đọc engine.
--   Server: quyết một lần, ghi thuộc tính PlaceRole lên ReplicatedStorage.
--   Client: đọc thuộc tính đó, nên client và server luôn cùng vai.
--   Có chuyển place được không (đợt 2, Shared/Core/Travel): server quyết cùng lúc, ghi thuộc tính PlaceTravel
--   trước PlaceRole, nên client đã thấy PlaceRole thì cũng đã có PlaceTravel.
-- Cách dùng: docs/places.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.Parent.Config.Places)
local Log = require(script.Parent.Parent.Util.Log)
local PlaceRole = require(script.Parent.Parent.Util.PlaceRole)
local Travel = require(script.Parent.Travel)

-- StringValue do file project Rojo đặt (default.project.json: raid, base.project.json: base).
local DECLARED = "PlaceRole"
-- Thuộc tính server ghi lên ReplicatedStorage cho client đọc.
local ATTRIBUTE = "PlaceRole"
local TRAVEL_ATTRIBUTE = "PlaceTravel"
-- Giây client chờ server báo vai, quá thì tự quyết như server.
local CLIENT_WAIT = 10

local Place = {}

local current: PlaceRole.Role? = nil
local travel: boolean? = nil

local function decide(): PlaceRole.Role
	local value = ReplicatedStorage:FindFirstChild(DECLARED)
	local declared = if value and value:IsA("StringValue") then value.Value else nil
	local role, note = PlaceRole.resolve(Config, game.PlaceId, declared, RunService:IsStudio())
	if note then
		Log.warn(note)
	end
	return role
end

local function fromServer(): PlaceRole.Role?
	local started = os.clock()
	repeat
		local value = ReplicatedStorage:GetAttribute(ATTRIBUTE)
		if PlaceRole.isRole(value) then
			return value
		end
		task.wait(0.1)
	until os.clock() - started > CLIENT_WAIT
	return nil
end

-- Vai của place đang chạy: "base" hoặc "raid". Gọi lần đầu ở Main; client có thể chờ tới CLIENT_WAIT giây.
function Place.role(): PlaceRole.Role
	local known = current
	if known then
		return known
	end
	local role: PlaceRole.Role
	if RunService:IsServer() then
		role = decide()
		local studioOptIn = workspace:GetAttribute("StudioRaidTravel") == true
		travel = Travel.enabled(Config, game.PlaceId, RunService:IsStudio(), studioOptIn)
		ReplicatedStorage:SetAttribute(TRAVEL_ATTRIBUTE, travel)
		ReplicatedStorage:SetAttribute(ATTRIBUTE, role)
	else
		local told = fromServer()
		if told then
			role = told
		else
			Log.warn(`server chưa báo vai place sau {CLIENT_WAIT} giây: client tự quyết`)
			role = decide()
		end
	end
	current = role
	return role
end

-- Có chuyển người chơi giữa hai place được không (false trong Studio và khi game chưa đủ hai place).
-- Khi false: place trận chơi thẳng như chặng A, nút sau trận là vào trận mới.
function Place.travel(): boolean
	local known = travel
	if known ~= nil then
		return known
	end
	Place.role()
	if travel == nil then
		-- Client: server ghi PlaceTravel trước PlaceRole; không thấy thì coi như không chuyển được.
		travel = ReplicatedStorage:GetAttribute(TRAVEL_ATTRIBUTE) == true
	end
	return travel == true
end

-- Kho mạng của lượt thử Studio tách khỏi tên dùng trên server publish.
function Place.travelStoreName(name: string): string
	return if RunService:IsStudio() then name .. "_StudioRaid" else name
end

return Place
