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
--   * Trạng thái nằm ở cửa chung (Server/Core/EffectService, phiếu GĐ0.8): tệp này gửi lệnh vào cửa và chỉ đọc lại.
--     Ai gây hay chữa trạng thái (đòn trúng, lựu đạn choáng, đồ y tế, ống tăng sức) cũng qua cửa đó; tệp này nghe
--     bản tin `EffectChanged` để đặt hậu quả lên nhân vật và gửi danh sách cho máy người chơi.
-- Logic thuần ở Shared/Core/Status (test Lune), số tạm ở Config/Status.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Status)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Pipeline = require(ReplicatedStorage.Shared.Core.Pipeline)
local Status = require(ReplicatedStorage.Shared.Core.Status)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.CombatService)
local DataService = require(script.Parent.DataService)
local EffectService = require(script.Parent.EffectService)
local Events = require(script.Parent.Events)
local HealthService = require(script.Parent.HealthService)
local ItemUseService = require(script.Parent.ItemUseService)
local PlaceService = require(script.Parent.PlaceService)
local RaidService = require(script.Parent.RaidService)

local StatusService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local TICK = 0.5 -- giây giữa hai nhịp

type Subject = Player | Model

type Entry = {
	baseMaxHealth: number,
	sentKey: string?, -- gói đã gửi lần trước (người chơi), để chỉ gửi khi đổi
}

local players: { [Player]: Entry } = {}
local others: { [Model]: Entry } = {}
local saved: { [Player]: boolean } = {} -- đã ghi trạng thái vào hồ sơ khi rút
local random = Random.new()
local NONE: Status.State = Status.new() -- để đọc khi cửa chưa có gì về nhân vật; không bao giờ bị sửa

local function stateOf(subject: Subject): Status.State
	return EffectService.status(subject) or NONE
end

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

local function newEntry(model: Model?): Entry
	local humanoid = if model then CombatService.humanoidOf(model) else nil
	return {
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
local function applyEffects(model: Model, subject: Subject, entry: Entry, active: boolean)
	local effects = Status.effects(stateOf(subject), active, Config)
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
	local state = stateOf(player)
	local packed = Status.pack(state)
	local ids = {}
	for _, item in packed do
		table.insert(ids, item.id)
	end
	local stunLeft = if state.stunLeft > 0 then state.stunLeft else nil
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
	-- Bản tin `StatusChanged` cho phần còn lại của game do cửa phát (Shared/Core/Effects).
	Net.event("StatusState"):FireClient(player, list, stunLeft)
end

local function refresh(model: Model, entry: Entry, player: Player?, force: boolean?)
	applyEffects(model, player or model, entry, isActive(player))
	if player then
		send(player, entry, force)
	end
end

-- Trạng thái đang có của người chơi (cho màn khác đọc, ví dụ icon trong balo).
function StatusService.list(player: Player): { string }
	return if players[player] then Status.list(stateOf(player)) else {}
end

-- Bước kiểm thêm vào cửa: chỉ nhân vật còn sống mới dính trạng thái mới; người chơi thì hồ sơ phải đọc xong và
-- đang trong trận.
local function canInflict(command: EffectService.Command): string?
	if command.kind ~= "inflict" then
		return nil
	end
	local model = command.model
	if typeof(model) ~= "Instance" or not model:IsA("Model") or not CombatService.isAlive(model) then
		return "dead"
	end
	local player = Players:GetPlayerFromCharacter(model)
	if player then
		if players[player] == nil then
			return "loading"
		end
		if not isActive(player) then
			return "inactive"
		end
	end
	return nil
end

-- Cửa vừa ghi xong một lệnh gây hay chữa: đặt hậu quả lên nhân vật, gửi danh sách cho máy người chơi.
local function onEffect(result: EffectService.Result)
	if result.kind ~= "inflict" and result.kind ~= "cure" then
		return
	end
	local subject = result.subject
	if typeof(subject) ~= "Instance" then
		return
	end
	local changed = #result.ids > 0 or result.stunned
	if subject:IsA("Player") then
		local entry = players[subject]
		local model = modelOf(subject)
		if entry == nil or model == nil or not changed then
			return
		end
		refresh(model, entry, subject, true)
	elseif subject:IsA("Model") and result.kind == "inflict" then
		local entry = others[subject]
		if entry == nil then
			entry = newEntry(subject)
			others[subject] = entry
		end
		if not changed then
			return
		end
		refresh(subject, entry, nil, true)
	else
		return
	end
	if result.kind == "inflict" then
		local names = table.clone(result.ids)
		if result.stunned and not table.find(names, "stun") then
			table.insert(names, "stun")
		end
		Log.info(`Trạng thái xấu trên {subject.Name}: {table.concat(names, ", ")}`)
	end
end

local function onHit(info: Types.HitInfo)
	local ids = Status.fromHit({
		penetrated = info.penetrated,
		damage = info.damage,
		traits = info.statusTraits,
	}, roll, Config)
	if #ids > 0 then
		EffectService.inflict(info.target, ids)
	end
end

local function onKilled(model: Model)
	local player = Players:GetPlayerFromCharacter(model)
	if player then
		if RaidService.status(player) == "extracted" then
			return -- đã rút xong mới chết: trạng thái đã ghi vào hồ sơ theo về căn cứ (D-033), không xóa
		end
		local entry = players[player]
		if entry then
			EffectService.run({ kind = "clear_status", subject = player, model = model })
			applyEffects(model, player, entry, false)
			send(player, entry, true)
		end
		-- D-043: chết thì xóa hết, cả trong hồ sơ.
		DataService.setStatuses(player, {})
	elseif others[model] then
		others[model] = nil
		EffectService.drop(model)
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
	EffectService.run({ kind = "load_status", subject = player, list = list })
	players[player] = entry
	DataService.setStatuses(player, {})
	local state = stateOf(player)
	if not Status.isEmpty(state) then
		Log.info(`{player.Name} vào trận với trạng thái: {table.concat(Status.list(state), ", ")}`)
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
			DataService.setStatuses(player, Status.pack(stateOf(player)))
		end
		if model and CombatService.isAlive(model) then
			local bleed = EffectService.tickStatus(player, dt, active)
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
			EffectService.drop(model)
			continue
		end
		local bleed = EffectService.tickStatus(model, dt, true)
		if bleed > 0 then
			CombatService.damage(model, bleed, nil)
		end
		if CombatService.isAlive(model) then
			applyEffects(model, model, entry, true)
		end
	end
end

-- Đồ y tế: chữa khi dùng xong. Món chỉ chữa trạng thái (không hồi máu) mà người dùng không có trạng thái đó
-- thì không cho dùng, để khỏi phí món (cách hiểu 11 của phiếu GĐ1.4; logic ở Shared/Core/Status, căn cứ dùng chung).
local function canUseMed(player: Player, def: Types.ItemDef): boolean
	return Status.medUseful(if players[player] then EffectService.status(player) else nil, def.use)
end

local function onMedDone(player: Player, def: Types.ItemDef)
	local use = def.use
	if use == nil then
		return
	end
	if use.cureAll then
		EffectService.cure(player, nil)
	elseif use.cures then
		EffectService.cure(player, use.cures)
	end
end

function StatusService:Init()
	Net.event("StatusState")
	Pipeline.addValidator(EffectService.pipeline, "raid_status", canInflict)
	Events.on("EffectChanged", onEffect)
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
