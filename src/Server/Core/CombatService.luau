--!strict
-- Máu và sát thương dùng chung cho người chơi, kẻ địch và hình nộm (bản giao phần 3, D-007; kế hoạch A4).
--   * Máu 100, không tự hồi, hồi chỉ bằng đồ. Hết máu là chết ngay.
--   * Trúng đầu tăng 50%. Đang lăn né thì đạn và đòn không trúng.
--   * Kẻ địch không làm hại nhau (chừa khung lính và quái đánh nhau).
--   * Giáp (D-019, phiếu GĐ1.2): đòn của vũ khí đi qua `strike`: vùng trúng (đầu hay thân), giáp che vùng đó,
--     cấp xuyên của đòn, phép tính ở Shared/Core/Armor. Giáp mòn ghi thẳng vào độ bền của món đang mặc.
--     Sau mỗi đòn trúng phát `onHit(HitInfo)` (StatusService của luồng trạng thái xấu nghe để gây trạng thái).
--   * `damage` là sát thương thẳng vào máu, không qua giáp, không phát onHit (chảy máu, rơi...).
--   * Ở căn cứ (GĐ2.1, D-089): không ai gây sát thương cho ai (canDamage luôn false). Máu không tự hồi như trong
--     trận; VitalsService đặt máu mang theo người sau khi nhân vật được dựng (onSetup).
--   * Gục (GĐ3.5, D-101, D-102): đòn làm người chơi hết máu thì hỏi `setLethalGuard` (DownService) trước; được nhận
--     là gục thì máu giữ ở Config/Downed.downedHealth, không chết. Người gục (thuộc tính Downed) không nhận sát
--     thương, không được hồi máu bằng đồ, và không phải mục tiêu của địch (`isTargetable`).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")

local Armor = require(ReplicatedStorage.Shared.Core.Armor)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Combat)
local DownedConfig = require(ReplicatedStorage.Shared.Config.Downed)
local CharStats = require(ReplicatedStorage.Shared.Core.CharStats)
local CombatMath = require(ReplicatedStorage.Shared.Core.CombatMath)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local RollGuard = require(ReplicatedStorage.Shared.Core.RollGuard)
local Stamina = require(ReplicatedStorage.Shared.Core.Stamina)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local Events = require(script.Parent.Events)
local HealthService = require(script.Parent.HealthService)
local InventoryService = require(script.Parent.InventoryService)

export type Side = "player" | "enemy" | "dummy"

export type HitResult = {
	hit: boolean, -- trúng (kể cả khi bị chặn vì lăn né thì false)
	killed: boolean,
	dodged: boolean,
	penetrated: boolean?, -- chỉ có với `strike`: xuyên giáp hoặc không có giáp còn tác dụng
	armored: boolean?, -- chỉ có với `strike`: vùng trúng có giáp còn độ bền
}

-- Một đòn của vũ khí (đạn, dao, quái cắn) trước khi tính giáp.
export type Strike = {
	target: Model,
	source: Model?,
	baseDamage: number, -- sát thương của vũ khí, đã giảm theo cự ly (GĐ1.3)
	penTier: number, -- cấp xuyên: cấp của món đạn, Config.meleePenTier, hay cấp của loại quái
	zone: Types.HitZone,
	weapon: string?, -- id súng, dao, hoặc id loại quái
	ammo: string?, -- id món đạn
	statusTraits: { Types.StatusTrait }?,
}

-- Giáp đang che một vùng: món giáp (`stack`), lớp da có độ bền (`hide`), hoặc vỏ thân vĩnh viễn (`permanent`, CX-024).
type Cover = {
	tier: number,
	id: string,
	stack: Types.Stack?,
	hide: { durability: number }?,
	permanent: boolean?,
}

local function durabilityOf(cover: Cover): number
	if cover.permanent then
		return 1000
	end
	if cover.stack then
		return cover.stack.durability or 0
	end
	return if cover.hide then cover.hide.durability else 0
end

local function setDurability(cover: Cover, value: number)
	if cover.permanent then
		return
	end
	if cover.stack then
		cover.stack.durability = value
	elseif cover.hide then
		cover.hide.durability = value
	end
end

local COMBATANT_TAG = "Combatant"

local invulnerable: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local CombatService = { Places = { "base", "raid" } } -- căn cứ: không ai gây sát thương (docs/places.md)

local rollStarted: { [Player]: number } = {}
local rollGuards: { [Player]: RollGuard.State } = {} -- thể lực server tự tính cho lăn né
-- Giáp của lính, hình nộm, quái theo vùng. Người chơi không nằm ở đây: đọc ô armor, head trong túi đồ.
local worn: { [Model]: { [string]: Cover? } } = {}
local pendingSend: { [Player]: boolean } = {}
-- GĐ7 (CX-026): lưu đối thủ người chơi gây sát thương gần nhất lên nạn nhân để tính hạ & nhật ký gian lận khi chết vì hết giờ gục.
local lastPlayerAttacker: { [number]: { killerId: number, at: number } } = {}

-- Đăng ký một nhân vật có máu. Mọi thứ đánh được đều phải đăng ký.
function CombatService.register(model: Model, side: Side)
	model:SetAttribute("Side", side)
	CollectionService:AddTag(model, COMBATANT_TAG)
end

function CombatService.sideOf(model: Instance?): Side?
	if model == nil then
		return nil
	end
	return model:GetAttribute("Side") :: Side?
end

function CombatService.combatants(): { Model }
	local result: { Model } = {}
	for _, item in CollectionService:GetTagged(COMBATANT_TAG) do
		if item:IsA("Model") and item.Parent then
			table.insert(result, item)
		end
	end
	return result
end

-- Tìm nhân vật chứa part (đạn trúng tay, chân, đầu...).
function CombatService.modelOf(part: Instance): Model?
	local current: Instance? = part
	while current and current ~= workspace do
		if current:IsA("Model") and CollectionService:HasTag(current, COMBATANT_TAG) then
			return current
		end
		current = current.Parent
	end
	return nil
end

function CombatService.humanoidOf(model: Model): Humanoid?
	return model:FindFirstChildOfClass("Humanoid")
end

function CombatService.isAlive(model: Model?): boolean
	if model == nil or model.Parent == nil then
		return false
	end
	local humanoid = CombatService.humanoidOf(model)
	return humanoid ~= nil and humanoid.Health > 0
end

-- Đang lăn né: đạn và đòn không trúng.
-- Đang gục (DownService đặt thuộc tính Downed): không nhận sát thương, không làm gì được.
function CombatService.isDowned(model: Model?): boolean
	return model ~= nil and model:GetAttribute(Attributes.Downed) == true
end

-- Địch nhắm được: còn sống và không gục (D-102: địch bỏ qua người gục).
function CombatService.isTargetable(model: Model?): boolean
	return CombatService.isAlive(model) and not CombatService.isDowned(model)
end

-- Hỏi trước khi một đòn làm người chơi hết máu: trả về true là người đó gục thay vì chết (DownService đặt).
-- Hàm phải chạy ngay, không yield.
local lethalGuard: ((Model) -> boolean)? = nil
function CombatService.setLethalGuard(guard: (Model) -> boolean)
	lethalGuard = guard
end

function CombatService.isRolling(model: Model): boolean
	local untilTime = model:GetAttribute("RollUntil")
	return type(untilTime) == "number" and os.clock() < untilTime
end

-- Ở căn cứ không ai làm hại ai (D-089). Trong trận, lính và quái đánh nhau hạn chế theo EnemyFaction (D-008, CX-024).
function CombatService.canDamage(source: Model?, target: Model): boolean
	local sourceFaction = if source then source:GetAttribute(Attributes.EnemyFaction) :: string? else nil
	local targetFaction = target:GetAttribute(Attributes.EnemyFaction) :: string?
	local raidMode = ReplicatedStorage:GetAttribute(Attributes.RaidMode)
	local sameSquad = false
	if source and target then
		local srcPlayer = Players:GetPlayerFromCharacter(source)
		local dstPlayer = Players:GetPlayerFromCharacter(target)
		if srcPlayer and dstPlayer then
			local a = srcPlayer:GetAttribute(Attributes.Squad)
			local b = dstPlayer:GetAttribute(Attributes.Squad)
			if type(a) == "string" and a ~= "" and a == b then
				sameSquad = true
			end
		end
	end
	return CombatMath.canDamage(
		Place.role(),
		source == target,
		CombatService.sideOf(source),
		CombatService.sideOf(target),
		sourceFaction,
		targetFaction,
		if type(raidMode) == "string" then raidMode else nil,
		sameSquad
	)
end

-- GĐ7: trả về userId người chơi đội khác gây sát thương gần nhất lên `victim` trong `windowSec` giây (đủ phủ 90s gục).
function CombatService.lastPlayerKiller(victim: Player, windowSec: number): number?
	local rec = lastPlayerAttacker[victim.UserId]
	if rec == nil or (os.clock() - rec.at) > windowSec then
		return nil
	end
	return rec.killerId
end

function CombatService.clearPlayerKiller(victim: Player)
	lastPlayerAttacker[victim.UserId] = nil
end

-- Nguồn đòn và khoảng cách cho dòng Output (chạy thử GĐ2 22/12: người chơi không giáp chết mà Output không nói vì sao).
local function sourceText(target: Model, source: Model?): string
	if source == nil or source.Parent == nil then
		return "không rõ nguồn (trạng thái, đói khát...)"
	end
	local distance = (source:GetPivot().Position - target:GetPivot().Position).Magnitude
	return `{source.Name}, cách {math.floor(distance + 0.5)} stud`
end

function CombatService.toggleDevInvulnerability(player: Player): boolean
	invulnerable[player] = not invulnerable[player]
	return invulnerable[player]
end

local function devInvulnerable(target: Model): boolean
	local player = Players:GetPlayerFromCharacter(target)
	return player ~= nil and invulnerable[player] == true
end

local function apply(target: Model, amount: number, source: Model?): boolean
	if devInvulnerable(target) then
		return false
	end
	local humanoid = CombatService.humanoidOf(target) :: Humanoid
	if CombatService.isDowned(target) then
		return false -- người gục không mất máu thêm ở cả PvE và PvP (D-102, CX-026: chỉ hết giờ gục / bỏ cuộc)
	end
	local victimPlayer = Players:GetPlayerFromCharacter(target)
	local attackerPlayer = if source then Players:GetPlayerFromCharacter(source) else nil
	local after, killed = CombatMath.applyDamage(humanoid.Health, amount)
	if victimPlayer and killed then
		lastPlayerAttacker[victimPlayer.UserId] = nil
	end
	if killed and victimPlayer and attackerPlayer and attackerPlayer ~= victimPlayer then
		lastPlayerAttacker[victimPlayer.UserId] = { killerId = attackerPlayer.UserId, at = os.clock() }
	end
	if killed then
		target:SetAttribute("CombatDefeat", source ~= nil and source ~= target)
	end
	local guard = lethalGuard
	if killed and guard and Players:GetPlayerFromCharacter(target) and guard(target) then
		-- Gục thay vì chết: giữ máu ở sàn để Humanoid không chết (D-101).
		after, killed = DownedConfig.downedHealth, false
		Log.info(`{target.Name} gục do {sourceText(target, source)}, đòn cuối mất {amount} máu`)
	end
	HealthService.set(humanoid, after, "damage")
	if amount > 0 and CombatService.sideOf(target) == "enemy" then
		target:SetAttribute(Attributes.EnemyLastHit, workspace:GetServerTimeNow())
	end
	if killed and Players:GetPlayerFromCharacter(target) then
		Log.info(`{target.Name} chết do {sourceText(target, source)}, đòn cuối mất {amount} máu`)
	end
	Events.emit("Damaged", { target = target, amount = amount, source = source })
	if killed then
		Events.emit("Killed", { target = target, source = source })
	end
	return killed
end

-- Sát thương thẳng vào máu, không qua giáp, không phát onHit. `headshot` nhân thêm theo Config.headshotMul.
function CombatService.damage(target: Model, base: number, source: Model?, headshot: boolean?): HitResult
	if
		devInvulnerable(target)
		or not CombatService.isTargetable(target)
		or not CombatService.canDamage(source, target)
	then
		return { hit = false, killed = false, dodged = false }
	end
	if CombatService.isRolling(target) then
		return { hit = false, killed = false, dodged = true }
	end
	local amount = CombatMath.damage(base, headshot == true, Config.headshotMul)
	local killed = apply(target, amount, source)
	return { hit = true, killed = killed, dodged = false }
end

-- Vùng trúng theo part bị trúng (D-019): part `Head` là đầu, mọi part khác là thân.
function CombatService.zoneOf(part: Instance): Types.HitZone
	local zone: Types.HitZone = if part.Name == "Head" then "head" else "body"
	return zone
end

local function itemCover(stack: Types.Stack?, kind: string): Cover?
	if stack == nil then
		return nil
	end
	local def = Items.byId[stack.id]
	if def == nil or def.kind ~= kind or def.rank == nil then
		return nil
	end
	return { tier = def.rank, id = stack.id, stack = stack }
end

-- Giáp che vùng `zone` của `target`, nil nếu không có.
local function coverOf(target: Model, zone: Types.HitZone): (Cover?, Player?)
	local player = Players:GetPlayerFromCharacter(target)
	if player then
		local inv = InventoryService.get(player)
		if inv == nil then
			return nil, player
		end
		-- Chỉ giáp thân và giáp đầu chặn đạn; mũ đặc biệt ở ô đội đầu không chặn (phiếu GĐ1.2 mục 4).
		if zone == "head" then
			return itemCover(inv.equipment.head, "helmet"), player
		end
		return itemCover(inv.equipment.armor, "armor"), player
	end
	local covers = worn[target]
	return if covers then covers[zone] else nil, nil
end

-- D-127: vùng nổ và lửa có thể gây sát thương lên chính người ném.
function CombatService.throwDamage(target: Model, amount: number, source: Model?)
	if amount <= 0 or Place.role() ~= "raid" or not CombatService.isTargetable(target) then
		return
	end
	if source == target or CombatService.canDamage(source, target) then
		apply(target, amount, source)
	end
end

function CombatService.bodyTier(target: Model): number
	local cover = coverOf(target, "body")
	return if cover and durabilityOf(cover) > 0 then cover.tier else 0
end

-- Mặc món giáp cho lính hay hình nộm (vùng thân: giáp thân; vùng đầu: giáp đầu). `stack` nil là cởi.
-- Bản ghi được giữ nguyên: giáp mòn sửa thẳng `stack.durability`, xác lính chứa đúng bản ghi này.
function CombatService.wear(model: Model, zone: Types.HitZone, stack: Types.Stack?)
	local covers = worn[model]
	if covers == nil then
		local created: { [string]: Cover? } = {}
		covers = created
		worn[model] = created
		model.Destroying:Connect(function()
			worn[model] = nil
		end)
	end
	local cover = itemCover(stack, if zone == "head" then "helmet" else "armor")
	if stack and cover == nil then
		Log.warn(`CombatService.wear: {stack.id} không phải giáp vùng {zone}`)
	end
	(covers :: { [string]: Cover? })[zone] = cover
end

-- Lớp da hay vỏ của quái (D-019): tính như giáp có cấp, che cả đầu lẫn thân, một độ bền chung.
function CombatService.wearHide(model: Model, hide: { tier: number, durability: number }, id: string)
	CombatService.wear(model, "body", nil)
	local covers = worn[model] :: { [string]: Cover? }
	local cover: Cover = { tier = hide.tier, id = id, hide = { durability = hide.durability } }
	covers.body = cover
	covers.head = cover
end

-- Lớp vỏ thân tự nhiên vĩnh viễn của Quái (GĐ5.1, CX-024): không vỡ, chỉ che phần thân; bắn trúng đầu xuyên 100%.
function CombatService.wearShell(model: Model, tier: number, id: string)
	if tier <= 0 then
		return
	end
	CombatService.wear(model, "body", nil)
	local covers = worn[model] :: { [string]: Cover? }
	covers.body = { tier = tier, id = id, permanent = true }
	covers.head = nil
end

-- Món giáp đang mặc ở một vùng (lính, hình nộm). Quái và người chơi: nil.
function CombatService.wornStack(model: Model, zone: Types.HitZone): Types.Stack?
	local covers = worn[model]
	local cover = if covers then covers[zone] else nil
	return if cover then cover.stack else nil
end

-- Túi đồ trên máy người chơi cập nhật sau khi giáp mòn, gộp tối đa 4 lần mỗi giây (phiếu GĐ1.2 mục 5).
local function sendLater(player: Player)
	if pendingSend[player] then
		return
	end
	pendingSend[player] = true
	task.delay(0.25, function()
		pendingSend[player] = nil
		InventoryService.changed(player)
	end)
end

-- Một đòn của vũ khí: tính giáp vùng trúng, trừ máu, mòn giáp, phát onHit.
-- Thứ tự (phiếu GĐ1.2 mục 4): sát thương của vũ khí, giảm theo cự ly (bên gọi), giáp, trúng đầu.
function CombatService.strike(strike: Strike): HitResult
	local target = strike.target
	if not CombatService.isTargetable(target) or not CombatService.canDamage(strike.source, target) then
		return { hit = false, killed = false, dodged = false }
	end
	if CombatService.isRolling(target) then
		return { hit = false, killed = false, dodged = true }
	end
	local cover, player = coverOf(target, strike.zone)
	local piece: Armor.Piece? = if cover then { tier = cover.tier, durability = durabilityOf(cover) } else nil
	local result =
		Armor.resolve(strike.baseDamage, strike.penTier, piece, strike.zone == "head", Config.headshotMul, Config.armor)
	if cover and result.durability ~= nil and result.durability ~= durabilityOf(cover) then
		setDurability(cover, result.durability)
		if player then
			sendLater(player)
		end
	end
	local killed = apply(target, result.damage, strike.source)
	local info: Types.HitInfo = {
		target = target,
		source = strike.source,
		weapon = strike.weapon,
		ammo = strike.ammo,
		penTier = strike.penTier,
		zone = strike.zone,
		baseDamage = strike.baseDamage,
		damage = result.damage,
		armored = result.armored,
		penetrated = result.penetrated,
		armorWear = result.wear,
		killed = killed,
		statusTraits = strike.statusTraits,
	}
	if cover and RunService:IsStudio() then
		-- Phiếu GĐ1.2 mục 10: trước khi có dấu trúng theo bản vẽ, Output ghi từng đòn trúng giáp (chỉ trong Studio).
		Log.info(
			`Trúng {target.Name} ({strike.zone}): giáp {cover.id} cấp {cover.tier}, đòn cấp {strike.penTier}, `
				.. `{if result.penetrated then "xuyên" else "chặn"}, mất {result.damage} máu, `
				.. `giáp còn {durabilityOf(cover)}`
		)
	end
	if cover == nil and player and RunService:IsStudio() then
		-- Người chơi không giáp: dòng trúng có nguồn và khoảng cách (chỉ trong Studio, như dòng trúng giáp ở trên).
		Log.info(
			`Trúng {target.Name} ({strike.zone}): không giáp, từ {sourceText(target, strike.source)}, `
				.. `mất {result.damage} máu, còn {math.floor(
					(CombatService.humanoidOf(target) :: Humanoid).Health + 0.5
				)}`
		)
	end
	Events.emit("Hit", info)
	return {
		hit = true,
		killed = killed,
		dodged = false,
		penetrated = result.penetrated,
		armored = result.armored,
	}
end

-- Gọi `callback(HitInfo)` sau mỗi đòn trúng của vũ khí (StatusService gây trạng thái xấu, GĐ1.4).
function CombatService.onHit(callback: (Types.HitInfo) -> ())
	Events.on("Hit", callback)
end

-- Mất máu không do ai gây ra và không né được bằng lăn (đói khát, SurvivalService). Vẫn đi qua gục (GĐ3.5).
function CombatService.drain(target: Model, amount: number)
	if CombatService.isAlive(target) and amount > 0 then
		apply(target, amount, nil)
	end
end

-- Hồi máu (đồ hồi máu ở A6). Không vượt máu tối đa. Người gục không hồi bằng đồ (máu giữ ở sàn tới khi được cứu).
function CombatService.heal(target: Model, amount: number)
	local humanoid = CombatService.humanoidOf(target)
	if humanoid and humanoid.Health > 0 and not CombatService.isDowned(target) then
		HealthService.heal(humanoid, amount, "heal")
	end
end

-- Chừa khung trạng thái xấu: ghi nhận, chưa có hiệu ứng.
function CombatService.applyStatus(target: Model, status: string)
	Log.info(`Trạng thái {status} trên {target.Name}: chưa có hiệu ứng (chừa khung)`)
end

function CombatService.onKilled(callback: (Model, Model?) -> ())
	Events.on("Killed", function(info: any)
		callback(info.target, info.source)
	end)
end

function CombatService.onDamaged(callback: (Model, number, Model?) -> ())
	Events.on("Damaged", function(info: any)
		callback(info.target, info.amount, info.source)
	end)
end

-- Bắt đầu lăn né (máy người chơi gửi lên). Server giữ nhịp, không cho lăn liên tục.
-- Đồ hồi thể lực (ItemUseService): cộng cả vào số server tự tính.
function CombatService.addStamina(player: Player, amount: number)
	local guard = rollGuards[player]
	if guard then
		RollGuard.add(guard, os.clock(), amount, Movement.stamina)
	end
	Events.emit("StaminaAdded", { player = player, amount = amount })
end

function CombatService.onRoll(callback: (Player) -> ())
	Events.on("Rolled", function(info: any)
		callback(info.player)
	end)
end

-- Gọi `callback(character)` sau khi nhân vật người chơi được đặt máu tối đa (VitalsService đặt lại máu mang
-- theo người ở đây).
function CombatService.onSetup(callback: (Model) -> ())
	Events.on("CharacterSetup", function(info: any)
		callback(info.character)
	end)
end

local function setupCharacter(character: Model)
	CombatService.register(character, "player")
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	HealthService.reset(humanoid, Config.maxHealth, "spawn")
	humanoid.BreakJointsOnDeath = false
	-- Máu không tự hồi: bỏ script hồi máu mặc định của Roblox. Script chưa có thì chờ nó trong nền, để máu mang
	-- theo người được đặt ngay, không trễ theo lần chờ này.
	local regen = character:FindFirstChild("Health")
	if regen and regen:IsA("Script") then
		regen:Destroy()
	else
		task.spawn(function()
			local late = character:WaitForChild("Health", 5)
			if late and late:IsA("Script") then
				late:Destroy()
			end
		end)
	end
	Events.emit("CharacterSetup", { character = character })
end

function CombatService:Init()
	Net.event("HitConfirm")
end

function CombatService:Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			rollGuards[player] = nil -- nhân vật mới thì thể lực đầy
			setupCharacter(character)
		end)
		if player.Character then
			task.spawn(setupCharacter, player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		rollStarted[player] = nil
		rollGuards[player] = nil
		pendingSend[player] = nil
	end)

	Net.on("Roll", function(player: Player)
		local character = player.Character
		if character == nil or not CombatService.isAlive(character) then
			return
		end
		-- Gãy xương trong trận: không lăn được (StatusService đặt, GĐ1.4).
		if character:GetAttribute(Attributes.StatusNoRoll) == true then
			return
		end
		-- Nòng M134 đang quay: không lăn (Tuán 26/12).
		if character:GetAttribute(Attributes.Spinning) == true then
			return
		end
		local now = os.clock()
		local last = rollStarted[player]
		if last and now - last < Config.rollCooldown then
			return
		end
		local guard = rollGuards[player] or RollGuard.new(now, Movement.stamina)
		rollGuards[player] = guard
		-- Tính lại từ số gốc mỗi lần bằng công thức chung (Shared/Core/CharStats, Modifiers).
		local cfg = CharStats.stamina(
			Movement.stamina,
			CharStats.mul(character:GetAttribute(Attributes.BuffStaminaMaxMul)),
			CharStats.mul(character:GetAttribute(Attributes.BuffStaminaRegenMul))
		)
		local inv = InventoryService.get(player)
		local cost = CharStats.rollCost({
			base = Movement.rollCost,
			placeMul = Stamina.placeCostMul(Place.role(), Movement.staminaCostByPlace),
			tonicMul = CharStats.mul(character:GetAttribute(Attributes.BuffStaminaCostMul)),
			packMul = if inv then Inventory.staminaMul(inv, Items.byId) else 1,
		})
		if not RollGuard.try(guard, now, cost, Config.rollSlack, cfg) then
			return
		end
		rollStarted[player] = now
		character:SetAttribute("RollUntil", now + Config.rollInvulnerable)
		Events.emit("Rolled", { player = player })
	end)
end

return CombatService
