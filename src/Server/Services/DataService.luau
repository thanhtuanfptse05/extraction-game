--!strict
-- Lưu hồ sơ người chơi bằng ProfileStore (phiếu G2.1, Tuán duyệt 16/12). Cách dùng: docs/data.md.
--   * Khóa phiên: một hồ sơ chỉ mở ở một server. Vào server khác thì server cũ đuổi người chơi,
--     nên không nhân đôi được đồ giữa hai server.
--   * Tải lỗi, quá hạn, hồ sơ hỏng hay mới hơn server: đuổi người chơi, KHÔNG cho chơi với hồ sơ
--     trống. Chơi với hồ sơ trống rồi lưu đè là cách mất đồ phổ biến nhất.
--   * Bản Dev và bản chính dùng kho khác tên (Config/Data, Util/Profile.storeName).
--   * Studio có workspace.StudioTestNoSave = true: dùng kho giả trong bộ nhớ, tắt Play là mất.
--     Studio chưa bật API Services: ProfileStore tự dùng kho giả.
--   * ProfileStore tự lưu định kỳ và lưu khi server tắt (BindToClose).
-- Logic thuần (cấu trúc, nâng cấp, cờ đang trong trận) ở Util/Profile.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Data)
local Format = require(ReplicatedStorage.Shared.Localization.Format)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Profile = require(ReplicatedStorage.Shared.Util.Profile)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Strings = require(ReplicatedStorage.Shared.Localization.Strings)

type Data = Profile.Data

-- Phần API của ProfileStore mà game dùng. Wally chỉ tạo file chuyển tiếp nên kiểu của thư viện
-- không đi qua được; khai báo lại đúng chữ ký trong ProfileStore.luau (bản 1.0.3).
type Session = {
	Data: Data,
	IsActive: (self: Session) -> boolean,
	EndSession: (self: Session) -> (),
	AddUserId: (self: Session, userId: number) -> (),
	Reconcile: (self: Session) -> (),
	OnSessionEnd: { Connect: (self: any, listener: () -> ()) -> any },
}
type StoreApi = {
	Name: string,
	StartSessionAsync: (self: StoreApi, key: string, params: { Cancel: () -> boolean }) -> Session?,
}
type Store = StoreApi & { Mock: StoreApi }

local DataService = {}

local sessions: { [Player]: Session } = {}
local waiting: { [Player]: { thread } } = {}
local store: Store

-- Server không có Text.get theo ngôn ngữ người chơi: tra thẳng bảng chuỗi theo LocaleId.
local function kick(player: Player, key: string)
	local language = Format.languageOf(player.LocaleId)
	local message = Format.lookup(Strings, key, language) or Format.lookup(Strings, key, Format.FALLBACK) or key
	player:Kick(Format.fill(message))
end

local function wake(player: Player)
	local list = waiting[player]
	waiting[player] = nil
	if list then
		for _, thread in list do
			task.spawn(thread)
		end
	end
end

-- Hồ sơ đang mở của người chơi (nil: đang tải, tải lỗi hoặc đã rời).
-- Chỉ sửa dữ liệu qua bảng này; mọi thay đổi được lưu khi ProfileStore lưu định kỳ hay khi rời.
function DataService.get(player: Player): Data?
	local session = sessions[player]
	if session and session:IsActive() then
		return session.Data
	end
	return nil
end

-- Chờ tới khi hồ sơ tải xong. Trả về nil nếu người chơi rời hoặc bị đuổi trước đó.
function DataService.waitFor(player: Player): Data?
	local data = DataService.get(player)
	if data or player.Parent ~= Players then
		return data
	end
	local list = waiting[player]
	if list == nil then
		list = {}
		waiting[player] = list
	end
	table.insert(list, coroutine.running())
	coroutine.yield()
	return DataService.get(player)
end

local function useMock(): boolean
	return workspace:GetAttribute("StudioTestNoSave") == true
end

local function load(player: Player)
	local key = Profile.key(Config, player.UserId)
	local started = os.clock()
	local mock = useMock()
	local source = if mock then store.Mock else store
	local session = source:StartSessionAsync(
		key,
		{
			Cancel = function(): boolean
				return player.Parent ~= Players or os.clock() - started > Config.loadTimeout
			end,
		} :: any
	)

	if session == nil then
		if player.Parent == Players then
			Log.warn(`{player.Name}: không mở được hồ sơ sau {Config.loadTimeout} giây, đuổi ra`)
			kick(player, "data.load_failed")
		end
		wake(player)
		return
	end

	local ok, result = Profile.migrate(session.Data :: any)
	if not ok then
		Log.error(`{player.Name}: hồ sơ không dùng được ({result}), đuổi ra, không lưu đè`)
		-- Kết thúc phiên mà không sửa gì: dữ liệu trong kho giữ nguyên như lúc tải.
		session:EndSession()
		kick(player, "data.load_failed")
		wake(player)
		return
	end

	session:AddUserId(player.UserId) -- GDPR: xóa được dữ liệu theo UserId
	session:Reconcile() -- thêm trường mới của template còn thiếu

	session.OnSessionEnd:Connect(function()
		-- Rời game hay server tắt: PlayerRemoving đã gỡ phiên khỏi bảng trước khi đóng,
		-- nên chỉ phiên còn trong bảng mới là bị server khác giành.
		if sessions[player] ~= session or ProfileStore.IsClosing then
			return
		end
		sessions[player] = nil
		if player.Parent == Players then
			Log.warn(`{player.Name}: hồ sơ được mở ở server khác, đuổi khỏi server này`)
			kick(player, "data.session_taken")
		end
	end)

	if player.Parent ~= Players then
		-- Rời trong lúc tải: đóng phiên ngay để server khác mở được.
		session:EndSession()
		wake(player)
		return
	end

	sessions[player] = session
	local data = session.Data
	if Profile.resolveQuitInRaid(data) then
		Log.info(`{player.Name}: lần trước thoát giữa trận: tính là chết`)
	end
	local where = if mock then "kho giả" else store.Name
	Log.info(
		`{player.Name}: hồ sơ đã tải ({where}, bản {data.version}), stats: rút {data.stats.extracted}, chết {data.stats.died}`
	)
	wake(player)
end

-- Vào trận: bật cờ để nếu thoát giữa chừng thì lần sau tính là chết.
function DataService.raidStarted(player: Player)
	local data = DataService.get(player)
	if data then
		Profile.raidStarted(data)
	end
end

-- Rút hoặc chết: tắt cờ, đếm.
function DataService.raidEnded(player: Player, outcome: "extracted" | "dead")
	local data = DataService.get(player)
	if data then
		Profile.raidEnded(data, outcome)
		Log.info(`{player.Name}: stats: rút {data.stats.extracted}, chết {data.stats.died}`)
	end
end

function DataService:Init()
	local name = Profile.storeName(Config, game.GameId)
	store = ProfileStore.New(name, Profile.template() :: any) :: any
	Log.info(`kho dữ liệu: {name}`)
end

function DataService:Start()
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end
	Players.PlayerAdded:Connect(load)
	Players.PlayerRemoving:Connect(function(player: Player)
		local session = sessions[player]
		sessions[player] = nil
		if session then
			session:EndSession()
		end
		wake(player)
	end)
end

return DataService
