--!strict
-- Số căn cứ (phiếu GĐ3.2; D-013): mỗi server căn cứ giữ một số nhỏ nhất còn trống, hiện là "Căn cứ" kèm số. Bạn bè
-- tìm nhau theo số này; lời mời sang căn cứ khác và việc về căn cứ của trưởng sau trận đi theo số này.
--   * Số và JobId của server giữ ở HashMap MemoryStore (Config/Squad.registry), có hạn; server làm mới định kỳ, server
--     tắt hay sập thì số tự trống lại sau `lifetime` giây.
--   * Studio và game chưa đủ hai place (Place.travel() = false): không đọc MemoryStore, căn cứ là số 1.
-- Đọc: SquadService (bảng, lời mời), PlaceService (về căn cứ của trưởng), máy người chơi qua SquadView.base.

local MemoryStoreService = game:GetService("MemoryStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Squad)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Place = require(ReplicatedStorage.Shared.Util.Place)

local BaseRegistryService = {}

type Entry = { job: string }

local myNumber: number? = nil
local jobCache: { [string]: { number: number?, at: number } } = {}
local JOB_CACHE_SECONDS = 30

local map: MemoryStoreHashMap? = nil
local function store(): MemoryStoreHashMap
	local existing = map
	if existing then
		return existing
	end
	local created = MemoryStoreService:GetHashMap(Place.travelStoreName(Config.registry.map))
	map = created
	return created
end

local function baseKey(n: number): string
	return `base_{n}`
end

local function jobKey(job: string): string
	return `job_{job}`
end

-- Số của server căn cứ này; nil khi chưa có (đang lấy số, hay không phải place căn cứ).
function BaseRegistryService.number(): number?
	return myNumber
end

-- JobId của server căn cứ số `n`; nil khi không có server nào giữ số đó. Có yield.
function BaseRegistryService.jobOf(n: number): string?
	if not Place.travel() then
		return if n == 1 then game.JobId else nil
	end
	local ok, value = pcall(function()
		return store():GetAsync(baseKey(n))
	end)
	if ok and type(value) == "table" and type(value.job) == "string" then
		return value.job
	end
	return nil
end

-- Số căn cứ của server có JobId `job`; nil khi không biết. Có yield (giữ kết quả 30 giây).
function BaseRegistryService.numberOf(job: string): number?
	if job == game.JobId then
		return myNumber
	end
	if not Place.travel() then
		return nil
	end
	local cached = jobCache[job]
	if cached and os.clock() - cached.at < JOB_CACHE_SECONDS then
		return cached.number
	end
	local ok, value = pcall(function()
		return store():GetAsync(jobKey(job))
	end)
	local number = if ok and type(value) == "number" then value else nil
	jobCache[job] = { number = number, at = os.clock() }
	return number
end

-- Giữ số `n` cho server này. true khi giữ được (số trống, hết hạn, hay đã là của mình); false khi server khác giữ;
-- nil khi gọi MemoryStore lỗi (chưa biết).
local function hold(n: number): boolean?
	local ok, result = pcall(function()
		return store():UpdateAsync(baseKey(n), function(old: any): any
			if old == nil or (type(old) == "table" and old.job == game.JobId) then
				return { job = game.JobId } :: Entry
			end
			return nil
		end, Config.registry.lifetime)
	end)
	if not ok then
		Log.warn(`không giữ được số căn cứ {n}: {result}`)
		return nil
	end
	if result == nil then
		return false
	end
	pcall(function()
		store():SetAsync(jobKey(game.JobId), n, Config.registry.lifetime)
	end)
	return true
end

local function claim(): number?
	local errors = 0
	for n = 1, Config.registry.maxNumber do
		local held = hold(n)
		if held then
			return n
		elseif held == nil then
			errors += 1
			if errors >= 3 then
				return nil -- MemoryStore đang lỗi: thử lại ở nhịp sau, không dò hết các số
			end
		end
	end
	return nil
end

function BaseRegistryService:Start()
	if Place.role() ~= "base" then
		return
	end
	if not Place.travel() then
		myNumber = 1
		return
	end
	myNumber = claim()
	Log.info(`căn cứ số {myNumber or "?"}`)
	task.spawn(function()
		while true do
			task.wait(Config.registry.heartbeat)
			local current = myNumber
			-- Lỗi mạng (nil) thì giữ số cũ, nhịp sau làm mới lại; chỉ lấy số khác khi server khác đã giữ số này.
			if current == nil or hold(current) == false then
				myNumber = claim()
				Log.warn(`mất số căn cứ {current or "?"}, nay là {myNumber or "?"}`)
			end
		end
	end)
	game:BindToClose(function()
		local current = myNumber
		if current then
			pcall(function()
				store():RemoveAsync(baseKey(current))
				store():RemoveAsync(jobKey(game.JobId))
			end)
		end
	end)
end

return BaseRegistryService
