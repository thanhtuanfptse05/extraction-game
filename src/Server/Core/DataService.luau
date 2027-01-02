--!strict
-- Lưu hồ sơ người chơi bằng ProfileStore (phiếu G2.1, Tuán duyệt 16/12). Cách dùng: docs/data.md.
--   * Khóa phiên: một hồ sơ chỉ mở ở một server. Vào server khác thì server cũ đuổi người chơi,
--     nên không nhân đôi được đồ giữa hai server.
--   * Tải lỗi, quá hạn, hồ sơ hỏng hay mới hơn server: đuổi người chơi, KHÔNG cho chơi với hồ sơ
--     trống. Chơi với hồ sơ trống rồi lưu đè là cách mất đồ phổ biến nhất.
--   * Bản Dev và bản chính dùng kho khác tên (Config/Data, Shared/Core/Profile.storeName).
--   * Studio mặc định dùng kho giả trong bộ nhớ, tắt Play là mất (issue 77). Lưu thật trong Studio: đặt
--     workspace.StudioUseRealData = true ở chế độ Edit trước Play. Ngoài Studio luôn dùng kho thật, mọi
--     thuộc tính bị bỏ qua (place có thể lưu sẵn chúng; Profile.useMockStore, issue 74).
--     Studio chưa bật API Services: ProfileStore tự dùng kho giả.
--   * ProfileStore tự lưu định kỳ và lưu khi server tắt (BindToClose).
--   * Hồ sơ bản 2 (GĐ0.4): đồ trên người lưu lại sau mỗi giao dịch (InventoryService), tiền, rương kho,
--     phòng, nhiệm vụ, kinh nghiệm, quyền nhận gói khởi đầu.
--   * Chuyển place (GĐ0.5): beginTravel ngay trước khi teleport, cancelTravel khi teleport lỗi.
-- Logic thuần (cấu trúc, nâng cấp, cờ đang trong trận, đóng gói túi đồ) ở Shared/Core/Profile.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Data)
local Format = require(ReplicatedStorage.Shared.Localization.Format)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Pipeline = require(ReplicatedStorage.Shared.Core.Pipeline)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Profile = require(ReplicatedStorage.Shared.Core.Profile)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local Strings = require(ReplicatedStorage.Shared.Localization.Strings)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local Events = require(script.Parent.Events)

type Data = Profile.Data

-- Phần API của ProfileStore mà game dùng. Wally chỉ tạo file chuyển tiếp nên kiểu của thư viện
-- không đi qua được; khai báo lại đúng chữ ký trong ProfileStore.luau (bản 1.0.3).
type Session = {
	MessageHandler: (self: Session, fn: (any, () -> ()) -> ()) -> (),
	Data: Data,
	IsActive: (self: Session) -> boolean,
	Save: (self: Session) -> (),
	EndSession: (self: Session) -> (),
	AddUserId: (self: Session, userId: number) -> (),
	Reconcile: (self: Session) -> (),
	OnSessionEnd: { Connect: (self: any, listener: () -> ()) -> any },
}
type StoreApi = {
	MessageAsync: (self: StoreApi, key: string, message: any) -> boolean,
	Name: string,
	StartSessionAsync: (self: StoreApi, key: string, params: { Cancel: () -> boolean }) -> Session?,
}
type Store = StoreApi & { Mock: StoreApi }

local DataService = {}

local mockSessions: { [Player]: boolean } = {}
local sessions: { [Player]: Session } = {}
local waiting: { [Player]: { thread } } = {}
local traveling: { [Player]: boolean } = {}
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
function DataService.isTestSession(player: Player): boolean
	return mockSessions[player] == true and sessions[player] ~= nil and not DataService.isTraveling(player)
end

function DataService.get(player: Player): Data?
	local session = sessions[player]
	if session and session:IsActive() then
		return session.Data
	end
	return nil
end

-- Đường ống hồ sơ (docs/kien-truc.md mục 3.3, phiếu GĐ0.7 đợt 3): cửa ghi hồ sơ cho mọi thay đổi không phải đồ và
-- tiền (đồ và tiền đi qua TransactionService.run).
--   Kiểm      hồ sơ đang mở
--   Ghi       gọi `mutate(hồ sơ)`: nơi duy nhất được sửa
--   Phát tin  "ProfileChanged" trên Events: { player, reason }
local profilePipeline = Pipeline.new({
	name = "Profile",
	event = "ProfileChanged",
	bus = Events.bus,
	validate = function(command: { player: Player }): string?
		return if DataService.get(command.player) == nil then "closed" else nil
	end,
	commit = function(command: { player: Player, reason: string, mutate: (Data) -> () })
		command.mutate(DataService.get(command.player) :: Data)
		return { player = command.player, reason = command.reason }
	end,
})

DataService.profilePipeline = profilePipeline

-- Sửa hồ sơ qua đường ống. `reason` nói việc gì (để log và để người nghe lọc). Trả về false nếu hồ sơ không mở.
--   DataService.update(player, "settings", function(profile) profile.settings = clean end)
function DataService.update(player: Player, reason: string, mutate: (profile: Data) -> ()): boolean
	local ok = Pipeline.run(profilePipeline, { player = player, reason = reason, mutate = mutate })
	return ok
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

local warnedStore = false

local function useMock(): boolean
	local noSave = workspace:GetAttribute("StudioTestNoSave")
	local useReal = workspace:GetAttribute("StudioUseRealData")
	local studio = RunService:IsStudio()
	if studio and Place.travel() and noSave ~= true then
		if not warnedStore then
			warnedStore = true
			Log.info("Studio: dùng kho riêng để thử chuyển place")
		end
		return false
	end
	local mock = Profile.useMockStore(studio, useReal, noSave)
	if not warnedStore then
		warnedStore = true
		if not studio and (noSave ~= nil or useReal ~= nil) then
			Log.error(
				"Place đang lưu sẵn StudioTestNoSave hoặc StudioUseRealData ngoài Studio: bỏ qua, dùng kho thật. Xóa thuộc tính khỏi Workspace."
			)
		elseif studio and mock then
			Log.info(
				"Studio: dùng kho giả, tắt Play là mất. Lưu thật: đặt StudioUseRealData = true ở Edit trước Play."
			)
		elseif studio then
			Log.warn("Studio: StudioUseRealData = true, đang ghi vào kho thật của game Dev.")
		end
	end
	return mock
end

-- Chuyển thông báo bền theo hồ sơ, kể cả khi người chơi đang ngoại tuyến.
function DataService.postMessage(userId: number, message: any): boolean
	local target = if useMock() then store.Mock else store
	return target:MessageAsync(Profile.key(Config, userId), message)
end

function DataService.onMessage(player: Player, callback: (any, () -> ()) -> ())
	local session = sessions[player]
	if session and session:IsActive() then
		session:MessageHandler(callback)
	end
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
		mockSessions[player] = nil
		if traveling[player] then
			-- Đang chuyển place: server đích mở hồ sơ trước khi người chơi rời server này. Bình thường.
			Log.info(`{player.Name}: server đích đã mở hồ sơ`)
		elseif player.Parent == Players then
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
	mockSessions[player] = mock
	local data = session.Data
	local q = data.quests
	if data.starter.claim and not q.done.q_start_01 and not q.active.q_start_01 then
		q.active.q_start_01 = { counts = {}, acceptedAt = os.time() }
		q.pinned = q.pinned or "q_start_01"
	end
	local quit, lost = Profile.resolveQuitInRaid(data, Items.byId)
	if quit then
		Log.info(`{player.Name}: lần trước thoát giữa trận: tính là chết, mất {lost} ô đồ`)
	end
	local where = if mock then "kho giả" else store.Name
	local body = Profile.unpackInventory(data.body, Items.byId)
	-- Đếm theo ô đồ (một chồng là một ô) như dòng chết, kèm tổng số món.
	local stacks, carried = 0, 0
	Inventory.each(body, function(stack: Types.Stack)
		stacks += 1
		carried += stack.count
	end)
	Log.info(
		`{player.Name}: hồ sơ đã tải ({where}, bản {data.version}), {stacks} ô đồ trên người ({carried} món), tiền {data.money}, stats: rút {data.stats.extracted}, chết {data.stats.died}`
	)
	wake(player)
end

-- Ghi đồ trên người vào hồ sơ (gọi sau mỗi giao dịch đụng tới túi đồ). Trả về false nếu hồ sơ
-- không mở (đang tải, đã rời, bị server khác giành): khi đó không được coi như đã lưu.
function DataService.saveBody(player: Player, inv: Types.Inventory): boolean
	local data = DataService.get(player)
	if data == nil then
		return false
	end
	data.body = Profile.packInventory(inv)
	return true
end

-- Súng lớn không còn chỗ 2 ô khi đọc hồ sơ (D-178, xếp lại một lần): gửi vào hòm nhận đồ. Bên gọi ghi lại chỗ chứa ngay.
function DataService.sendOverflow(player: Player, list: { Types.Stack })
	local data = DataService.get(player)
	if data == nil or #list == 0 then
		return
	end
	for _, stack in list do
		table.insert(data.mailbox, stack)
	end
	Log.info(
		`{player.Name}: {#list} khẩu súng lớn không còn chỗ trong lưới, đã gửi vào hòm nhận đồ`
	)
end

-- Cất các món đọc lại không được vào hồ sơ, không làm mất (Shared/Core/Profile.unpackInventory).
function DataService.keepOrphans(player: Player, list: { Types.Stack })
	local data = DataService.get(player)
	if data == nil or #list == 0 then
		return
	end
	for _, stack in list do
		table.insert(data.orphans, stack)
	end
	Log.error(`{player.Name}: {#list} món trong hồ sơ không đọc lại được, đã cất vào orphans`)
end

-- Trạng thái xấu mang theo người giữa các trận (D-033, GĐ1.4). Trả về bản sao; nil nếu hồ sơ không mở.
function DataService.getStatuses(player: Player): { Types.StatusEntry }?
	local data = DataService.get(player)
	if data == nil then
		return nil
	end
	local copy: { Types.StatusEntry } = {}
	local saved = data.statuses
	if saved then
		for _, entry in saved do
			table.insert(copy, { id = entry.id, left = entry.left })
		end
	end
	return copy
end

-- Ghi trạng thái xấu vào hồ sơ (danh sách rỗng thì xóa trường). Trả về false nếu hồ sơ không mở.
function DataService.setStatuses(player: Player, list: { Types.StatusEntry }): boolean
	local data = DataService.get(player)
	if data == nil then
		return false
	end
	local copy: { Types.StatusEntry } = {}
	for _, entry in list do
		table.insert(copy, { id = entry.id, left = entry.left })
	end
	data.statuses = if #copy > 0 then copy else nil
	return true
end

-- Máu, đói, khát mang theo người giữa căn cứ và trận (hợp đồng GĐ2.0). Trả về bản sao; nil nếu chưa
-- lưu (coi như đầy) hoặc hồ sơ không mở.
function DataService.getVitals(player: Player): Types.Vitals?
	local data = DataService.get(player)
	return if data then Profile.getVitals(data) else nil
end

-- Ghi máu, đói, khát (nil là xóa). Trả về false nếu hồ sơ không mở.
function DataService.setVitals(player: Player, vitals: Types.Vitals?): boolean
	local data = DataService.get(player)
	if data == nil then
		return false
	end
	Profile.setVitals(data, vitals)
	return true
end

-- Đặt chỗ hiện ra ở căn cứ cho lần tới ("carpark": bãi xe; nil: xóa). Place trận gọi lúc bắt đầu trận.
function DataService.setArrival(player: Player, arrival: string?): boolean
	local data = DataService.get(player)
	if data == nil then
		return false
	end
	data.arrival = arrival
	return true
end

-- Chỗ nhân vật hiện ra ở căn cứ lần này (D-089), đọc rồi xóa dấu. nil nếu hồ sơ không mở.
function DataService.takeSpawnPoint(player: Player): Profile.SpawnPoint?
	local data = DataService.get(player)
	return if data then Profile.takeSpawnPoint(data) else nil
end

-- Kết quả trận gần nhất ("extracted" | "dead"; thoát giữa trận là "dead"), chỉ đọc. nil nếu chưa đánh trận nào
-- hoặc hồ sơ không mở.
function DataService.lastRaid(player: Player): ("extracted" | "dead")?
	local data = DataService.get(player)
	return if data then data.lastRaid else nil
end

-- Dùng quyền nhận gói khởi đầu (D-012): true nếu đang bật, và tắt nó.
function DataService.takeStarterClaim(player: Player): boolean
	local data = DataService.get(player)
	return data ~= nil and Profile.takeStarterClaim(data)
end

-- Ví tiền của người chơi cho lớp giao dịch (hồ sơ có trường money).
function DataService.wallet(player: Player): { money: number }?
	return DataService.get(player)
end

-- Gọi ngay trước TeleportAsync. Lưu hồ sơ ngay; từ đây server không nhận thay đổi đồ nào của
-- người chơi (TransactionService từ chối) và server đích được mở hồ sơ mà không đuổi người chơi.
-- Trả về false nếu hồ sơ không mở: không được teleport.
function DataService.beginTravel(player: Player): boolean
	local session = sessions[player]
	if session == nil or not session:IsActive() then
		return false
	end
	traveling[player] = true
	session:Save()
	return true
end

-- Teleport lỗi: bỏ dấu đang chuyển. Nếu trong lúc đó server đích đã mở hồ sơ thì server này
-- không còn hồ sơ: đuổi người chơi để họ vào lại, không chơi tiếp mà không có hồ sơ.
function DataService.cancelTravel(player: Player)
	traveling[player] = nil
	if DataService.get(player) == nil and player.Parent == Players then
		Log.warn(`{player.Name}: teleport lỗi sau khi hồ sơ đã sang server khác, đuổi ra`)
		kick(player, "data.session_taken")
	end
end

function DataService.isTraveling(player: Player): boolean
	return traveling[player] == true
end

-- Lưu hồ sơ ngay, không chờ lượt tự lưu (300 giây).
local function saveNow(player: Player)
	local session = sessions[player]
	if session ~= nil and session:IsActive() then
		session:Save()
	end
end

-- Vào trận: bật cờ để nếu thoát giữa chừng thì lần sau tính là chết. Lưu ngay, để server trận sập trước
-- lượt tự lưu thì kho vẫn có cờ, vào lại vẫn tính là chết (D-035, D-063), không giữ nguyên đồ mang vào.
function DataService.raidStarted(player: Player)
	local data = DataService.get(player)
	if data then
		Profile.raidStarted(data)
		saveNow(player)
	end
end

-- Rút hoặc chết: tắt cờ, đếm. Lưu ngay, để server sập lúc đang xem màn tổng kết sau khi rút không bị
-- tính là chết.
function DataService.raidEnded(player: Player, outcome: "extracted" | "dead")
	local data = DataService.get(player)
	if data then
		Profile.raidEnded(data, outcome)
		saveNow(player)
		Log.info(`{player.Name}: stats: rút {data.stats.extracted}, chết {data.stats.died}`)
	end
end

function DataService:Init()
	local name = Profile.storeName(Config, game.GameId)
	if RunService:IsStudio() and Place.travel() then
		name = Place.travelStoreName(name)
	end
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
		mockSessions[player] = nil
		traveling[player] = nil
		if session then
			session:EndSession()
		end
		wake(player)
	end)
end

return DataService
