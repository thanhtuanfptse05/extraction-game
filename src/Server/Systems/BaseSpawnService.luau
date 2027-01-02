--!strict
-- Chỗ nhân vật hiện ra ở căn cứ (phiếu docs/demos/GD2.1-can-cu-khoi-xam.md; D-018, D-089).
--   * Server tự sinh nhân vật sau khi hồ sơ tải xong (tắt CharacterAutoLoads), để chọn đúng chỗ hiện ngay lần đầu:
--     người mới cạnh NPC nhiệm vụ khởi đầu; sau mỗi trận ở bãi xe (place trận đặt dấu "carpark" lúc bắt đầu trận,
--     nên rút, chết hay thoát giữa trận đều về bãi xe); vào game lại thì trong phòng riêng. Luật chọn ở
--     Shared/Core/Profile.takeSpawnPoint (hợp đồng GĐ2.0).
--   * Điểm hiện trong phòng do luồng phòng riêng cấp qua BaseSpawnService.setRoomSpawn; chưa có thì ở bãi xe.
--   * Bãi xe và chỗ người mới là khối có tag BaseSpawn trong sảnh (Contracts/BaseMarkers, docs/base-map.md), tìm qua
--     Shared/Systems/BaseSites, không đọc tọa độ. Sảnh thiếu điểm người mới thì hiện ở bãi xe; thiếu cả bãi xe thì ở gốc tọa độ
--     (BaseMapService đã báo đỏ lúc bắt đầu).
--   * Nhân vật chết ở căn cứ (không ai gây sát thương ở căn cứ; chỉ có nút Reset của Roblox) thì sinh lại sau
--     Config/Base.respawnDelay giây, theo cùng luật vào game lại. Máu, đói, khát không vì thế mà đầy lại
--     (VitalsService, GĐ2.3).
--   * Lần hiện đầu tiên của mỗi lần vào place có một báo ngắn (bản vẽ GĐ2.6-4b ô 3): về bãi xe sau khi rút, về bãi
--     xe sau khi chết (hồ sơ lastRaid), hiện trong phòng riêng. Người mới cạnh NPC khởi đầu và sinh lại sau Reset
--     không có báo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseLayout = require(ReplicatedStorage.Shared.Systems.BaseLayout)
local BaseSites = require(ReplicatedStorage.Shared.Systems.BaseSites)
local Config = require(ReplicatedStorage.Shared.Config.Base)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local DataService = require(script.Parent.Parent.Core.DataService)
local PlayerAppearance = require(script.Parent.Parent.Core.PlayerAppearance)
local Relocate = require(script.Parent.Parent.Core.Relocate)

local BaseSpawnService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

-- Điểm hiện trong phòng riêng của người chơi (luồng phòng riêng). nil: chưa có phòng, hiện ở bãi xe.
local roomSpawn: ((Player) -> CFrame?)? = nil
local counter = 0
-- Người chơi đã hiện ít nhất một lần trong place này (báo khi hiện ra chỉ cho lần đầu).
local arrived: { [Player]: boolean } = {}

-- Luồng phòng riêng gọi một lần (trong Init): trả về CFrame chỗ hiện trong phòng của người chơi, hoặc nil.
function BaseSpawnService.setRoomSpawn(callback: (Player) -> CFrame?)
	roomSpawn = callback
end

local FALLBACK = CFrame.new(0, 5, 0) -- sảnh không có điểm hiện ở bãi xe (lỗi sảnh, đã báo lúc bắt đầu)

local function placeFor(player: Player, point: string?): (CFrame, string)
	counter += 1
	if point == "starter" then
		local starter = BaseSites.spawn("starter", counter)
		if starter then
			return starter, "starter"
		end
	elseif point == "room" and roomSpawn then
		local ok, cframe = pcall(roomSpawn, player)
		if ok and cframe then
			return cframe, "room"
		elseif not ok then
			Log.warn(`{player.Name}: lỗi lấy điểm hiện trong phòng ({cframe}), hiện ở bãi xe`)
		end
	end
	-- Bãi xe: rải nhiều người quanh điểm hiện (sảnh có nhiều điểm bãi xe thì lần lượt từng điểm).
	local offset = BaseLayout.spreadOffset(counter, Config.spawnSpread)
	local carpark = BaseSites.spawn("carpark", counter) or FALLBACK
	return carpark + Vector3.new(offset.x, 0, offset.z), "carpark"
end

-- Khóa chuỗi của báo khi hiện ra (bản vẽ GĐ2.6-4b ô 3), hoặc nil nếu lần này không báo.
local function arrivalNotice(player: Player, point: string, where: string): string?
	if point == "carpark" then
		return if DataService.lastRaid(player) == "dead" then "base.arrive.died" else "base.arrive.carpark"
	elseif point == "room" and where == "room" then
		return "base.arrive.room"
	end
	return nil
end

local function spawn(player: Player)
	if player.Parent ~= Players then
		return
	end
	local point = DataService.takeSpawnPoint(player)
	if point == nil then
		return -- hồ sơ không mở (đang chuyển place, bị đuổi)
	end
	local cframe, where = placeFor(player, point)
	local ok, err = pcall(function()
		PlayerAppearance.spawn(player)
	end)
	if not ok then
		Log.warn(`{player.Name}: không sinh được nhân vật ở căn cứ: {err}`)
		return
	end
	-- Roblox còn đặt lại vị trí sau CharacterAdded. Đợi tải xong rồi mới đưa nhân vật tới điểm đã chọn.
	local character = player.Character
	if player.Parent ~= Players or character == nil or character.Parent == nil then
		return
	end
	Relocate.pivot(character, cframe)
	Log.info(`{player.Name}: hiện ở căn cứ ({where})`)
	if not arrived[player] then
		arrived[player] = true
		local key = arrivalNotice(player, point, where)
		if key then
			Net.event("Notice"):FireClient(player, { key = key })
		end
	end
end

local function watchDeath(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	humanoid.Died:Connect(function()
		task.delay(Config.respawnDelay, function()
			if player.Parent == Players and player.Character == character then
				spawn(player)
			end
		end)
	end)
end

function BaseSpawnService:Init()
	Players.CharacterAutoLoads = false
end

function BaseSpawnService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			watchDeath(player, character)
		end)
		if DataService.waitFor(player) == nil then
			return -- tải hồ sơ lỗi: người chơi đã bị đuổi
		end
		spawn(player)
	end
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		arrived[player] = nil
	end)
end

return BaseSpawnService
