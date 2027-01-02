--!strict
-- Chuyển người chơi giữa place căn cứ và place trận (đợt 2 của phiếu GĐ0.5). Cách dùng: docs/places.md.
--   * Teleport bằng TeleportService:TeleportAsync trong pcall; lỗi thì thử lại (số lần, giây chờ
--     trong Config/Places, TẠM); nghe cả TeleportInitFailed (lỗi xảy ra sau khi đã gửi).
--   * Khóa phiên: DataService.beginTravel ngay trước teleport (lưu hồ sơ, khóa đổi đồ, server đích
--     mở hồ sơ mà không đuổi người chơi); hết lần thử thì DataService.cancelTravel.
--   * Không gửi gì qua TeleportData (dữ liệu đó đi qua máy người chơi, không mã hóa).
--     Server đích đọc mọi thứ từ hồ sơ.
--   * Vào trận: mỗi trận một server riêng (TeleportOptions.ReservedServerId = GUID mới). GĐ3.3: cả tổ đội dùng chung
--     một id (`reservedId`) nên vào cùng một server.
--   * Về căn cứ từ trận (GĐ3.2, D-102): về server căn cứ của trưởng lúc vào trận (RaidTicket.homeBase, tra JobId ở
--     BaseRegistryService). Server đó không còn hay đầy thì về một server căn cứ bất kỳ.
--   * Sang một server căn cứ cụ thể (`instanceId`): nhận lời mời từ căn cứ khác (GĐ3.2).
--   * Studio và game chưa đủ hai place: không chuyển (Place.travel() = false), chặng A chạy như cũ.
-- Logic thuần (place đích, khi nào thử lại) ở Util/Travel.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local Config = require(ReplicatedStorage.Shared.Config.Places)
local Format = require(ReplicatedStorage.Shared.Localization.Format)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local PlaceRole = require(ReplicatedStorage.Shared.Util.PlaceRole)
local Strings = require(ReplicatedStorage.Shared.Localization.Strings)
local Travel = require(ReplicatedStorage.Shared.Util.Travel)

local BaseRegistryService = require(script.Parent.BaseRegistryService)
local ConsumableBuffService = require(script.Parent.ConsumableBuffService)
local DataService = require(script.Parent.DataService)
local RaidTicketService = require(script.Parent.RaidTicketService)

export type SendOptions = {
	-- true: server riêng mới (một trận). false/nil: server chung bất kỳ của place đích (căn cứ).
	reserved: boolean?,
	-- Id server riêng dùng chung cho cả tổ đội (GĐ3.3). Có thì thay cho `reserved`.
	reservedId: string?,
	-- Mã trên vé của server, không nhận PlaceId từ máy người chơi.
	raidMap: string?,
	-- JobId của một server căn cứ cụ thể (GĐ3.2). Không vào được server đó thì thôi, không sang server khác.
	instanceId: string?,
	-- Gọi khi hết lần thử mà vẫn không chuyển được (người chơi còn ở server này).
	onFail: (() -> ())?,
}

type Pending = {
	role: PlaceRole.Role,
	placeId: number,
	options: TeleportOptions,
	tries: number,
	onFail: (() -> ())?,
	-- Về căn cứ của trưởng: lần thử đầu tra JobId; server đó lỗi thì các lần sau về server bất kỳ.
	homeBase: number?,
}

local PlaceService = {}

local pending: { [Player]: Pending } = {}

-- Server không có Text.get theo ngôn ngữ người chơi: tra thẳng bảng chuỗi theo LocaleId.
function PlaceService.kick(player: Player, key: string)
	local language = Format.languageOf(player.LocaleId)
	local message = Format.lookup(Strings, key, language) or Format.lookup(Strings, key, Format.FALLBACK) or key
	player:Kick(Format.fill(message))
end

-- Có chuyển place được không (đọc một lần ở Util/Place).
function PlaceService.canTravel(): boolean
	return Place.travel()
end

-- Server này là server riêng của một trận (reserved server do game tạo).
function PlaceService.isReserved(): boolean
	return Travel.isReserved(game.PrivateServerId, game.PrivateServerOwnerId)
end

-- Place trận mà người chơi vào thẳng (không qua căn cứ): phải đưa về căn cứ.
function PlaceService.mustSendHome(): boolean
	-- Studio mở server thử cho teleport nhưng không điền PrivateServerId.
	return Place.role() == "raid"
		and not Travel.raidAccepts(Place.travel(), RunService:IsStudio() or PlaceService.isReserved())
end

-- Người chơi đang chờ teleport từ server này.
function PlaceService.isSending(player: Player): boolean
	return pending[player] ~= nil
end

local function giveUp(player: Player, reason: string)
	local job = pending[player]
	if job == nil then
		return
	end
	pending[player] = nil
	Log.warn(
		`{player.Name}: không chuyển sang place {job.role} được sau {job.tries} lần ({reason}), ở lại`
	)
	DataService.cancelTravel(player)
	local onFail = job.onFail
	if onFail and player.Parent == Players then
		onFail()
	end
end

local attempt: (Player) -> ()

local function failed(player: Player, result: string, message: string)
	local job = pending[player]
	if job == nil then
		return
	end
	local delay = Travel.retryDelay(Config, job.tries, result)
	if job.homeBase and job.options.ServerInstanceId ~= "" then
		-- Server căn cứ của trưởng không vào được (đã tắt, đầy): về server căn cứ bất kỳ.
		Log.warn(`{player.Name}: không vào được căn cứ của trưởng ({result}), về căn cứ khác`)
		job.options.ServerInstanceId = ""
		if delay == nil and job.tries <= Config.teleportRetries then
			delay = Config.teleportRetryDelay
		end
	end
	if delay == nil then
		giveUp(player, `{result}: {message}`)
		return
	end
	Log.warn(`{player.Name}: teleport lần {job.tries} lỗi ({result}: {message}), thử lại sau {delay} giây`)
	task.delay(delay, function()
		if pending[player] == job then
			attempt(player)
		end
	end)
end

function attempt(player: Player)
	local job = pending[player]
	if job == nil or player.Parent ~= Players then
		return
	end
	job.tries += 1
	local homeBase = job.homeBase
	if homeBase and job.tries == 1 then
		local target = BaseRegistryService.jobOf(homeBase)
		if pending[player] ~= job then
			return
		end
		if target then
			job.options.ServerInstanceId = target
		end
	end
	local ok, err = pcall(function()
		TeleportService:TeleportAsync(job.placeId, { player }, job.options)
	end)
	if ok then
		Log.info(`{player.Name}: đang chuyển sang place {job.role} (lần {job.tries})`)
	else
		failed(player, "Error", tostring(err))
	end
end

-- Chuyển người chơi sang place có vai `role` của cùng game. Trả về true nếu đã bắt đầu chuyển.
-- false: không chuyển được (Studio, đang chuyển rồi, hồ sơ chưa mở, thiếu PlaceId); người chơi
-- ở lại và dữ liệu không đổi. Gọi khi túi đồ trong hồ sơ đã đúng: sau bước này không đổi đồ được nữa.
function PlaceService.send(player: Player, role: PlaceRole.Role, options: SendOptions?): boolean
	if not Place.travel() then
		Log.info(`{player.Name}: không chuyển place (Studio hoặc game chưa đủ hai place, docs/places.md)`)
		return false
	end
	if pending[player] or DataService.isTraveling(player) then
		return false
	end
	local placeId = Travel.targetOf(Config, game.PlaceId, role, if options then options.raidMap else nil)
	if placeId == nil then
		Log.warn(`chưa có PlaceId của place {role} trong Config/Places`)
		return false
	end
	if not DataService.beginTravel(player) then
		Log.warn(`{player.Name}: hồ sơ chưa mở, không chuyển place`)
		return false
	end
	-- T13 & CX-027 A1: chuyển place (vào trận từ căn cứ hoặc rời trận) hủy phần hồi máu dần chưa kịp hồi.
	ConsumableBuffService.clearHeal(player)
	local teleportOptions = Instance.new("TeleportOptions")
	local reservedId = options and options.reservedId
	local instanceId = options and options.instanceId
	local homeBase: number? = nil
	if reservedId then
		teleportOptions.ReservedServerId = reservedId
	elseif options and options.reserved then
		teleportOptions.ReservedServerId = HttpService:GenerateGUID(false)
	elseif instanceId then
		teleportOptions.ServerInstanceId = instanceId
	elseif role == "base" and Place.role() == "raid" then
		local ticket = RaidTicketService.get(player)
		homeBase = ticket and ticket.homeBase
	end
	pending[player] = {
		role = role,
		placeId = placeId,
		options = teleportOptions,
		tries = 0,
		onFail = options and options.onFail,
		homeBase = homeBase,
	}
	task.spawn(attempt, player)
	return true
end

function PlaceService:Start()
	Log.info(
		if Place.travel()
			then `chuyển place: bật (place {Place.role()}, server riêng: {PlaceService.isReserved()})`
			else "chuyển place: tắt (Studio hoặc game chưa đủ hai place)"
	)
	TeleportService.TeleportInitFailed:Connect(function(player: Player, result: Enum.TeleportResult, message: string)
		if pending[player] == nil then
			return
		end
		if result == Enum.TeleportResult.IsTeleporting then
			-- Lần thử trước vẫn đang chạy: chờ nó xong hay báo lỗi.
			return
		end
		failed(player, result.Name, message)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		-- Để các service khác (SquadStoreService) còn hỏi isSending trong lúc xử lý người rời server.
		task.defer(function()
			pending[player] = nil
		end)
	end)
end

return PlaceService
