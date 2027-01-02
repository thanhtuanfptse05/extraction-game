--!strict
-- Trạng thái xấu trong trận (phiếu docs/demos/GD1.4-trang-thai-xau.md; D-021, D-033, D-043, D-069).
--   * Nghe CombatService.onHit: đòn xuyên giáp (hoặc trúng chỗ không giáp) bốc thăm theo đặc tính của vũ khí hay
--     của quái (Shared/Core/Status.fromHit). Đòn bị giáp chặn không gây gì.
--   * Mỗi nhịp: chảy máu trừ máu (sát thương thẳng, không qua giáp), choáng đếm lùi, đặt máu tối đa (vết thương
--     nặng) và các thuộc tính hậu quả lên nhân vật (Contracts/Attributes) cho di chuyển, bắn, lính đọc.
--   * Người chơi và kẻ địch dùng cùng luật. Lính chảy máu thì mất máu tới chết.
--   * Đồ y tế (nhóm "med"): dùng xong trọn thời gian thì chữa đúng trạng thái món đó chữa (ItemUse.cures),
--     hoặc mọi trạng thái (ItemUse.cureAll).
--   * Theo về căn cứ: vào trận thì đọc từ hồ sơ rồi xóa bản trong hồ sơ (thoát giữa trận là chết, D-010, nên
--     hồ sơ không được giữ trạng thái của trận đang chơi); rút thì ghi lại; chết thì xóa hết.
--   * Hết trận (rút hay chết) thì hậu quả dừng.
-- Logic thuần ở Shared/Core/Status (test Lune), số tạm ở Config/Status.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Status)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Status = require(ReplicatedStorage.Shared.Core.Status)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.CombatService)
local DataService = require(script.Parent.DataService)
local Events = require(script.Parent.Events)
local HealthService = require(script.Parent.HealthService)
local ItemUseService = require(script.Parent.ItemUseService)
local PlaceService = require(script.Parent.PlaceService)
local RaidService = require(script.Parent.RaidService)

local StatusService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local TICK = 0.5 -- giây giữa hai nhịp

type Entry = {
	state: Status.State,
	baseMaxHealth: number,
	sentKey: string?, -- gói đã gửi lần trước (người chơi), để chỉ gửi khi đổi
}

local players: { [Player]: Entry } = {}
local others: { [Model]: Entry } = {}
local saved: { [Player]: boolean } = {} -- đã ghi trạng thái vào hồ sơ khi rút
local random = Random.new()

local function roll(): number
	return random:NextNumber()
end

local function modelOf(player: Player): Model?
	local character = player.Character
	return if character and character.Parent then character else nil
end

-- Hậu quả có chạy không: người chơi chỉ khi đang trong trận; kẻ địch luôn chạy.
local function isActive(player: Player?): boolean
	if player == nil then
		return true
	end
	return RaidService.status(player) == "in_raid"
end

local function entryOf(model: Model): (Entry?, Player?)
	local player = Players:GetPlayerFromCharacter(model)
	if player then
		return players[player], player
	end
	return others[model], nil
end

local function newEntry(model: Model?): Entry
	local humanoid = if model then CombatService.humanoidOf(model) else nil
	return {
		state = Status.new(),
		baseMaxHealth = if humanoid then humanoid.MaxHealth else CombatConfig.maxHealth,
	}
end

local function setAttribute(model: Model, name: string, value: any)
	if model:GetAttribute(name) ~= value then
		model:SetAttribute(name, value)
	end
end

-- Đặt hậu quả lên model: thuộc tính (thiếu = bình thường) và máu tối đa.
-- TS5 (BuffPainGuard, D-112 / CX-027): khi gãy xương vẫn cho phép chạy nhanh (StatusNoSprint = nil), nhưng vẫn chặn lăn.
local function applyEffects(model: Model, entry: Entry, active: boolean)
	local effects = Status.effects(entry.state, active, Config)
	local painGuard = model:GetAttribute(Attributes.BuffPainGuard) == true
	local canSprint = effects.canSprint or painGuard
	setAttribute(model, Attributes.StatusSpeedMul, if effects.speedMul ~= 1 then effects.speedMul else nil)
	setAttribute(model, Attributes.StatusStaminaMul, if effects.staminaMul ~= 1 then effects.staminaMul else nil)
	setAttribute(model, Attributes.StatusSpreadMul, if effects.spreadMul ~= 1 then effects.spreadMul else nil)
	setAttribute(model, Attributes.StatusNoSprint, if canSprint then nil else true)
	setAttribute(model, Attributes.StatusNoRoll, if effects.canRoll then nil else true)
	local humanoid = CombatService.humanoidOf(model)
	if humanoid and humanoid.Health > 0 then
		-- Vết thương nặng hạ máu tối đa; máu đang có cao hơn thì Roblox tự hạ theo. Không ai chết vì việc này.
		local wanted = Status.maxHealth(entry.baseMaxHealth, effects)
		if humanoid.MaxHealth ~= wanted then
			HealthService.setMax(humanoid, wanted, "status")
		end
	end
end

-- Gửi danh sách trạng thái cho máy người chơi khi có đổi (choáng gửi số giây còn lại, máy tự đếm lùi).
local function send(player: Player, entry: Entry, force: boolean?)
	local packed = Status.pack(entry.state)
	local ids = {}
	for _, item in packed do
		table.insert(ids, item.id)
	end
	local stunLeft = if entry.state.stunLeft > 0 then entry.state.stunLeft else nil
	local key = table.concat(ids, ",")
	-- Choáng đang đếm thì máy người chơi tự đếm lùi: chỉ gửi lại khi danh sách đổi hay vừa dính lại (force).
	if not force and key == entry.sentKey then
		return
	end
	entry.sentKey = key
	local list: { Types.StatusEntry } = {}
	for _, item in packed do
		table.insert(list, { id = item.id, left = item.left })
	end
	Net.event("StatusState"):FireClient(player, list, stunLeft)
	-- Bản tin cho phần còn lại của game (docs/kien-truc.md mục 3.5): danh sách nhãn trạng thái xấu vừa đổi.
	Events.emit("StatusChanged", { player = player, ids = ids, stunLeft = stunLeft })
end

local function refresh(model: Model, entry: Entry, player: Player?, force: boolean?)
	applyEffects(model, entry, isActive(player))
	if player then
		send(player, entry, force)
	end
end

-- Thêm trạng thái lên một model (đòn trúng). Trả về các trạng thái vừa thêm.
function StatusService.inflict(model: Model, ids: { string }, stunSeconds: number?): { string }
	if #ids == 0 or not CombatService.isAlive(model) then
		return {}
	end
	local found, player = entryOf(model)
	if found == nil and player then
		return {} -- hồ sơ chưa đọc xong
	end
	if player and not isActive(player) then
		return {}
	end
	local entry: Entry = found or newEntry(model)
	if player == nil then
		others[model] = entry
	end
	local added: { string } = {}
	for _, id in ids do
		if
			(id == "pain" and model:GetAttribute(Attributes.BuffPainGuard))
			or (id == "bleeding" and model:GetAttribute(Attributes.BuffClotting))
		then
			continue
		end
		local previous = entry.state.stunLeft
		if Status.apply(entry.state, id, Config) then
			table.insert(added, id)
		end
		if id == "stun" and stunSeconds then
			entry.state.stunLeft = math.max(previous, stunSeconds)
		end
	end
	local stunned = table.find(ids, "stun") ~= nil
	if #added > 0 or stunned then
		refresh(model, entry, player, true)
		Log.info(`Trạng thái xấu trên {model.Name}: {table.concat(ids, ", ")}`)
	end
	return added
end

-- Chữa trên người chơi. `ids` nil là chữa hết. Trả về các trạng thái đã chữa.
function StatusService.cure(player: Player, ids: { string }?): { string }
	local entry = players[player]
	local model = modelOf(player)
	if entry == nil then
		return {}
	end
	local cured = if ids then Status.cure(entry.state, ids) else Status.cureAll(entry.state)
	if #cured > 0 and model then
		refresh(model, entry, player, true)
	end
	return cured
end

-- Trạng thái đang có của người chơi (cho màn khác đọc, ví dụ icon trong balo).
function StatusService.list(player: Player): { string }
	local entry = players[player]
	return if entry then Status.list(entry.state) else {}
end

local function onHit(info: Types.HitInfo)
	local ids = Status.fromHit({
		penetrated = info.penetrated,
		damage = info.damage,
		traits = info.statusTraits,
	}, roll, Config)
	if #ids > 0 then
		StatusService.inflict(info.target, ids)
	end
end

local function onKilled(model: Model)
	local entry, player = entryOf(model)
	if player then
		if RaidService.status(player) == "extracted" then
			return -- đã rút xong mới chết: trạng thái đã ghi vào hồ sơ theo về căn cứ (D-033), không xóa
		end
		if entry then
			Status.clear(entry.state)
			applyEffects(model, entry, false)
			send(player, entry, true)
		end
		-- D-043: chết thì xóa hết, cả trong hồ sơ.
		DataService.setStatuses(player, {})
	elseif entry then
		others[model] = nil
	end
end

-- Hồ sơ mở: đọc trạng thái mang từ căn cứ, rồi xóa bản trong hồ sơ (thoát giữa trận là chết).
local function onPlayer(player: Player)
	if DataService.waitFor(player) == nil or player.Parent == nil then
		return
	end
	if PlaceService.mustSendHome() then
		return -- vào thẳng place trận, sắp bị đưa về căn cứ: không phải vào trận, giữ nguyên trạng thái trong hồ sơ
	end
	local list = DataService.getStatuses(player)
	local entry = newEntry(nil)
	entry.state = Status.unpack(list)
	players[player] = entry
	DataService.setStatuses(player, {})
	if not Status.isEmpty(entry.state) then
		Log.info(`{player.Name} vào trận với trạng thái: {table.concat(Status.list(entry.state), ", ")}`)
	end
	local model = modelOf(player)
	if model then
		refresh(model, entry, player, true)
	end
end

local function onCharacter(player: Player, character: Model)
	-- Đợi CombatService đặt máu tối đa cho nhân vật mới, rồi áp hậu quả và gửi lại danh sách.
	character:WaitForChild("Humanoid", 10)
	task.wait()
	local entry = players[player]
	if entry and character.Parent then
		refresh(character, entry, player, true)
	end
end

local function tick(dt: number)
	for player, entry in players do
		local model = modelOf(player)
		local active = isActive(player)
		if active then
			if saved[player] then
				-- Rút rồi vào trận mới trên cùng server: hồ sơ lại không giữ trạng thái của trận đang chơi.
				saved[player] = nil
				DataService.setStatuses(player, {})
			end
		elseif RaidService.status(player) == "extracted" and not saved[player] then
			-- Rút: trạng thái theo về căn cứ (D-033).
			saved[player] = true
			DataService.setStatuses(player, Status.pack(entry.state))
		end
		if model and CombatService.isAlive(model) then
			local bleed = Status.step(entry.state, dt, active, Config)
			if bleed > 0 then
				CombatService.drain(model, bleed) -- không phải đòn đánh: lăn né không tránh được
			end
			if CombatService.isAlive(model) then
				refresh(model, entry, player)
			end
		end
	end
	for model, entry in others do
		if model.Parent == nil or not CombatService.isAlive(model) then
			others[model] = nil
			continue
		end
		local bleed = Status.step(entry.state, dt, true, Config)
		if bleed > 0 then
			CombatService.damage(model, bleed, nil)
		end
		if CombatService.isAlive(model) then
			applyEffects(model, entry, true)
		end
	end
end

-- Đồ y tế: chữa khi dùng xong. Món chỉ chữa trạng thái (không hồi máu) mà người dùng không có trạng thái đó
-- thì không cho dùng, để khỏi phí món (cách hiểu 11 của phiếu GĐ1.4; logic ở Shared/Core/Status, căn cứ dùng chung).
local function canUseMed(player: Player, def: Types.ItemDef): boolean
	local entry = players[player]
	return Status.medUseful(if entry then entry.state else nil, def.use)
end

local function onMedDone(player: Player, def: Types.ItemDef)
	local use = def.use
	if use == nil then
		return
	end
	if use.cureAll then
		StatusService.cure(player, nil)
	elseif use.cures then
		StatusService.cure(player, use.cures)
	end
end

function StatusService:Init()
	Net.event("StatusState")
	ItemUseService.setStatusProvider({
		getState = function(player: Player): Status.State?
			local entry = players[player]
			return if entry then entry.state else nil
		end,
		cure = function(player: Player, ids: { string })
			StatusService.cure(player, ids)
		end,
	})
	ItemUseService.registerUse("med", { canUse = canUseMed, onDone = onMedDone })
end

function StatusService:Start()
	CombatService.onHit(onHit)
	CombatService.onKilled(onKilled)

	local function watch(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			onCharacter(player, character)
		end)
		task.spawn(onPlayer, player)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		players[player] = nil
		saved[player] = nil
	end)

	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(TICK)
			local now = os.clock()
			tick(now - last)
			last = now
		end
	end)
end

return StatusService
