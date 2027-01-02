--!strict
-- Súng, dao, thay đạn, đạn bay (bản giao phần 3, D-007; kế hoạch A4).
--   * Server quyết định trúng hay trượt: máy người chơi gửi nòng súng và hướng bắn, server cho viên đạn
--     bay thật (600 stud/giây, không rơi) và tính va chạm từng nhịp. Vật nấp chặn viên đạn trúng nó.
--   * Máy người chơi tự tính độ lệch và vẽ vệt đạn ngay; server kiểm nhịp bắn, số đạn trong băng,
--     vị trí nòng súng. Bản PvE tin hướng bắn của máy người chơi; PvP sẽ kiểm thêm (bản giao phần 11).
--   * Thay đạn lấy đạn trong balo. Đổi vũ khí hủy thay đạn.
--   * Dao: một nhát, không tốn thể lực, trúng kẻ gần nhất trong vùng chém phía trước.
--   * Giáp (phiếu GĐ1.2): đòn đi qua CombatService.strike. Cấp xuyên của viên đạn là cấp của món đạn nằm trong
--     băng lúc bắn; dao dùng cấp xuyên chung Config.meleePenTier (hoặc penTier của dao).
--   * Đổi cấp đạn (D-020, D-054): Remote SwitchAmmo chọn món đạn cho lần thay tới (ghi vào Stack.ammoPick của
--     súng). Thay đạn nạp đúng món đã chọn; băng còn đạn món khác thì trả về balo trong cùng giao dịch,
--     balo hết chỗ thì phần thừa rơi thành rương đồ rơi (Tuán chọn 19/12).
--   * Sáu nhóm súng (D-022, phiếu GĐ1.3): sát thương giảm theo quãng viên đạn đã bay (CombatMath.falloff) rồi
--     mới đi qua giáp; súng săn bắn nhiều viên chì, mỗi viên tự giảm và tự gặp giáp; súng có `pierce` xuyên
--     thêm người (viên bị giáp chặn thì dừng); tiếng súng báo cho địch kèm độ ồn của khẩu; đổi sang ô súng
--     thì phải chờ cầm súng lên (drawTime) mới bắn, thay đạn được; chế độ bắn ghi vào Stack.fireMode.
--   * Ở căn cứ (D-089, GĐ2.1): chỉ ở chỗ có nguồn cho mượn băng đạn (WeaponService.setLoaner; hiện là bãi tập
--     bắn của RangeService) mới cầm súng và dao lên tay; ngoài chỗ đó tay không cầm vũ khí (đèn pin vẫn cầm được).
--     Khẩu đang cầm ở đó dùng bản mượn có băng riêng: bắn vẫn vơi, thay đạn không tốn viên nào, băng thật và đạn
--     trong túi giữ nguyên (D-214). Nguồn cho mượn giữ bản mượn và quyết lúc nào bỏ; tệp này không biết nó là gì.
--   * Đạn của người chơi chạm một vật không phải nhân vật thì chạy bước nối `BulletHitPart`: tính năng nào nhận vật
--     đó là của mình (bia tập) thì viên đạn dừng ở đó và người bắn thấy dấu trúng. Ở căn cứ không ai mất máu
--     (CombatService.canDamage), nên đạn bay xuyên người chơi khác.

--   * GĐ4-SÚNG: số súng đọc qua Shared/Core/LiveGuns (menu chỉnh súng đổi được lúc đang chơi). Máy người chơi báo bóp cò, nhả
--     cò (Remote Trigger): đang chạy nhanh mà bóp cò thì chờ sprintFireDelay, M134 chờ quay nòng spinUpTime, server tự
--     đo thời gian chờ đó. Remington 870, SPAS-12 nạp từng viên, bắn là ngắt nạp. Đổi súng: cất khẩu cũ (holsterTime)
--     rồi mới cầm khẩu mới lên.
--   * Súng thử của menu chỉnh súng (WeaponService.setTrial): cầm trên tay mà không nằm trong túi đồ, thay đạn không tốn
--     đạn, không lưu vào hồ sơ. Ở căn cứ súng thử ra tay ở mọi chỗ, không cần vào khu tập bắn (phiếu GD4-chinh-sung).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CharStats = require(ReplicatedStorage.Shared.Core.CharStats)
local CombatMath = require(ReplicatedStorage.Shared.Core.CombatMath)
local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local AttachmentParts = require(ReplicatedStorage.Shared.Core.AttachmentParts)
local LiveGuns = require(ReplicatedStorage.Shared.Core.LiveGuns)
local Audio = require(ReplicatedStorage.Shared.Config.GunAudio)
local ImpactMaterial = require(ReplicatedStorage.Shared.Core.ImpactMaterial)
local MapRay = require(ReplicatedStorage.Shared.Core.MapRay)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Firing = require(ReplicatedStorage.Shared.Core.Firing)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local VisionMath = require(ReplicatedStorage.Shared.Core.VisionMath)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local Events = require(script.Parent.Events)
local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local ContainerService = require(script.Parent.ContainerService)
local InventoryService = require(script.Parent.InventoryService)
local TransactionService = require(script.Parent.TransactionService)

local SLOTS = { "gun1", "gun2", "melee" }

type State = {
	slot: string,
	fireDue: number, -- giờ phát tiếp theo đúng nhịp (CombatMath.shotDue)
	meleeDue: number,
	reloadToken: number,
	reloadEnds: number?,
	reloadTotal: number?, -- cả lần thay đang chạy dài bấy nhiêu giây
	trigger: boolean, -- máy người chơi báo đang giữ cò
	triggerAt: number, -- lần bóp cò gần nhất
	readyAt: number, -- bóp cò lúc đang chạy hay phải quay nòng: từ lúc này mới bắn được
	lastShot: number,
	trial: Types.Stack?, -- súng thử của menu chỉnh súng, thay cho món ở ô đang chọn
	drawEnds: number?, -- còn đang cầm súng lên tới lúc này (os.clock); nil là đã cầm xong
	light: string?, -- uid món đèn đang cầm trên tay (D-083); nil là đang cầm vũ khí của ô `slot`
	lastHeld: string?, -- giá trị Held, HeldItem đã đặt lần trước, để báo onHeldChanged khi đổi
	lastHeldItem: string?,
}

type Bullet = {
	impacts: { [string]: boolean },
	position: Vector3,
	direction: Vector3,
	speed: number,
	range: number,
	remaining: number,
	damage: number,
	falloff: Types.Falloff,
	pierceLeft: number, -- còn xuyên thêm được bao nhiêu người
	pierced: number, -- đã xuyên qua bao nhiêu người
	penTier: number, -- cấp của món đạn lúc bắn
	weapon: string,
	ammo: string?,
	statusTraits: { Types.StatusTrait }?,
	shooter: Model?,
	player: Player?,
	ignore: { Instance },
}

local WeaponService = { Places = { "base", "raid" } } -- căn cứ: vũ khí chỉ ở chỗ có nguồn cho mượn (docs/places.md)

-- Nguồn cho mượn băng đạn: một tính năng đăng ký (WeaponService.setLoaner). Lõi giữ giao diện, không biết bên đăng ký.
export type Loaner = {
	-- Người chơi có đang ở chỗ được mượn không.
	active: (Player) -> boolean,
	-- Bản mượn của khẩu `real` đang cầm: cùng uid và phụ kiện, băng riêng. Gọi lại nhiều lần phải trả cùng một bản.
	stack: (Player, Types.Stack, Types.GunDef) -> Types.Stack,
}
local loaner: Loaner? = nil

local infiniteAmmo: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local states: { [Player]: State } = {}
local bullets: { Bullet } = {}
local random = Random.new()

local function stateOf(player: Player): State
	local existing = states[player]
	if existing then
		return existing
	end
	local created: State = {
		slot = "gun1",
		fireDue = 0,
		meleeDue = 0,
		reloadToken = 0,
		reloadEnds = nil,
		reloadTotal = nil,
		trigger = false,
		triggerAt = -math.huge,
		readyAt = 0,
		lastShot = -math.huge,
		trial = nil,
		drawEnds = nil,
	}
	states[player] = created
	return created
end

-- Món có `uid` ở đâu đó trong túi (ô trang bị, ô balo, ngăn dùng nhanh, ô an toàn). nil nếu không còn.
local function findStack(inv: Types.Inventory, uid: string): Types.Stack?
	for _, stack in inv.equipment do
		if stack.uid == uid then
			return stack
		end
	end
	for _, stack in Inventory.carried(inv) do
		if stack.uid == uid then
			return stack
		end
	end
	for _, stack in inv.safe do
		if stack.uid == uid then
			return stack
		end
	end
	return nil
end

-- Món đèn đang cầm trên tay, nếu còn trong túi và đúng nhóm đèn.
local function lightStack(player: Player): Types.Stack?
	local uid = stateOf(player).light
	local inv = InventoryService.get(player)
	if uid == nil or inv == nil then
		return nil
	end
	local stack = findStack(inv, uid)
	local def = if stack then Items.byId[stack.id] else nil
	return if def and def.kind == "light" then stack else nil
end

-- Súng hoặc dao đang cầm: (chồng đồ trên ô trang bị, chỉ số súng, chỉ số dao). Đang cầm đèn thì không có vũ khí
-- nào trên tay (không bắn, không thay đạn, không đánh dao).
-- Ở căn cứ: chỉ ở chỗ có nguồn cho mượn băng đạn mới cầm vũ khí lên tay (D-089).
local function armed(player: Player): boolean
	local seated = player.Character
	if seated and seated:GetAttribute(Attributes.Seated) == true then
		return false -- ngồi ghế giao dịch thì cất súng (D-181), kể cả khi thử súng bằng menu dev
	end
	if Place.role() ~= "base" or stateOf(player).trial ~= nil then
		return true
	end
	return loaner ~= nil and loaner.active(player)
end

-- Giá trị thứ tư: khẩu trên tay là bản không lấy đạn trong túi (súng thử của menu chỉnh súng, hoặc bản mượn của
-- nguồn cho mượn, D-214): thay đạn không tốn viên nào, đổi loại đạn là đổi ngay.
local function held(player: Player): (Types.Stack?, Types.GunDef?, Types.MeleeDef?, boolean)
	local inv = InventoryService.get(player)
	if inv == nil or stateOf(player).light ~= nil or not armed(player) then
		return nil, nil, nil, false
	end
	local state = stateOf(player)
	local stack = state.trial or inv.equipment[state.slot]
	if stack == nil then
		return nil, nil, nil, false
	end
	local def = Items.byId[stack.id]
	local weaponId = def and def.weapon
	if weaponId == nil then
		return stack, nil, nil, false
	end
	local gun = LiveGuns.forStack(weaponId, stack)
	local free = state.trial ~= nil
	local source = loaner
	if gun and not free and source and source.active(player) then
		stack = source.stack(player, stack, gun)
		free = true
	end
	return stack, gun, Weapons.melee[weaponId], free
end

-- Hệ số tốc độ đi và chạy của khẩu đang cầm (GunDef.moveMul); 1 khi không cầm súng. Máy người chơi lấy cùng số
-- này từ khẩu nó đang cầm (CombatController.refreshGun).
function WeaponService.moveMul(player: Player): number
	local _, gun = held(player)
	return if gun then gun.moveMul else 1
end

-- Cấp xuyên của một món đạn (cấp của món, D-019). Không rõ thì cấp 1.
local function tierOf(ammoId: string?): number
	local def = if ammoId then Items.byId[ammoId] else nil
	return if def and def.rank then def.rank else 1
end

-- Món đạn đang nằm trong băng. Băng có đạn mà chưa ghi món (hồ sơ cũ: bộ đồ mẫu nạp sẵn trước GĐ1.1 ghi
-- magAmmo) thì coi là món cấp thấp nhất cùng loại, để đổi cấp đạn không biến số đạn đó thành cấp khác.
local function loadedAmmo(stack: Types.Stack, gun: Types.GunDef): string?
	if (stack.mag or 0) <= 0 then
		return nil
	end
	return stack.magAmmo or Inventory.lowestAmmo(Items.byId, gun.ammoType)
end

-- Món đạn sẽ nạp ở lần thay tới: món đã chọn, không thì món đang trong băng.
local function pickOf(stack: Types.Stack, gun: Types.GunDef): string?
	return stack.ammoPick or loadedAmmo(stack, gun)
end

-- Chế độ bắn đang chọn của khẩu súng: Stack.fireMode nếu khẩu đó có, không thì chế độ đầu (D-022).
local function fireModeOf(stack: Types.Stack, gun: Types.GunDef): Types.FireMode
	local modes: { Types.FireMode } = gun.fireModes
	for index = 1, #modes do
		if modes[index] == stack.fireMode then
			return modes[index]
		end
	end
	local fallback: Types.FireMode = "semi"
	return gun.fireModes[1] or fallback
end

-- Món đạn mà lần thay tới sẽ nạp (CombatMath.nextLoad): ô vũ khí hiện cấp này và số viên của nó.
local function nextLoadOf(inv: Types.Inventory, stack: Types.Stack, gun: Types.GunDef): string?
	local loaded = loadedAmmo(stack, gun)
	return CombatMath.nextLoad(
		stack.mag or 0,
		loaded,
		pickOf(stack, gun),
		Inventory.pickAmmo(inv, Items.byId, gun.ammoType, loaded),
		function(id: string): number
			return Inventory.countOf(inv, id)
		end
	)
end

-- Đạn cũ trả khỏi băng ở lần thay đạn vừa xong (đổi cấp đạn): `dropped` viên không vừa balo đã vào rương đồ rơi.
export type Unloaded = { ammo: string, count: number, dropped: number }

-- `unloaded` chỉ gửi một lần, ngay sau lần thay đạn có trả đạn cũ (máy người chơi hiện báo ngắn).
local function sendState(player: Player, unloaded: Unloaded?)
	local state = stateOf(player)
	local lamp = lightStack(player)
	if state.light ~= nil and lamp == nil then
		-- Đèn đang cầm đã rời túi (vứt, chuyển vào rương): tay trở lại vũ khí của ô đang chọn, không phải chờ.
		state.light = nil
	end
	local stack, gun = held(player)
	local inv = InventoryService.get(player)
	local upcoming = if stack and gun and inv then nextLoadOf(inv, stack, gun) else nil
	local heldName = if lamp then "light" elseif stack then state.slot else ""
	local heldItem = if lamp then lamp.uid elseif stack then stack.uid else ""
	local character = player.Character
	if character then
		-- Món đang cầm (Contracts/Attributes): luồng trạng thái và đồ trên người đọc.
		character:SetAttribute(Attributes.Held, heldName)
		character:SetAttribute(Attributes.HeldItem, heldItem)
	end
	if character then
		-- Đang thay đạn: máy nào cũng vẽ được động tác (Contracts/Attributes).
		character:SetAttribute(Attributes.ReloadFor, if state.reloadEnds and gun then state.reloadTotal else nil)
		character:SetAttribute(
			Attributes.ReloadEmpty,
			if state.reloadEnds and stack and (stack.mag or 0) <= 0 then true else nil
		)
	end
	if heldName ~= state.lastHeld or heldItem ~= state.lastHeldItem then
		state.lastHeld = heldName
		state.lastHeldItem = heldItem
		Events.emit("HeldChanged", { player = player })
	end
	Net.event("WeaponState"):FireClient(player, {
		slot = if lamp then "light" else state.slot,
		item = if lamp then lamp.id elseif stack then stack.id else nil,
		mag = if stack and gun then stack.mag or 0 else nil,
		magazine = if gun then gun.magazine else nil,
		parts = if gun and stack then AttachmentParts.selection(stack) else nil,
		reserve = if gun and inv then (if upcoming then Inventory.countOf(inv, upcoming) else 0) else nil,
		reloadLeft = if state.reloadEnds then math.max(0, state.reloadEnds - os.clock()) else nil,
		reloadTotal = if state.reloadEnds then state.reloadTotal else nil,
		ammo = if stack and gun then upcoming or pickOf(stack, gun) else nil,
		magAmmo = if stack and gun then loadedAmmo(stack, gun) else nil,
		fireMode = if stack and gun then fireModeOf(stack, gun) else nil,
		drawLeft = if state.drawEnds then math.max(0, state.drawEnds - os.clock()) else nil,
		unloaded = unloaded,
		trial = if state.trial then true else nil,
		devInfiniteAmmo = infiniteAmmo[player] == true,
	})
end

local function cancelReload(player: Player)
	local state = stateOf(player)
	state.reloadToken += 1
	state.reloadEnds = nil
end

-- Nhả cò (hay coi như đã nhả: đổi vũ khí, thay đạn, chết). Nòng M134 thôi quay.
local function releaseTrigger(player: Player)
	local state = stateOf(player)
	state.trigger = false
	local character = player.Character
	if character then
		character:SetAttribute(Attributes.Spinning, nil)
	end
end

-- Gọi `callback(vị trí, người bắn, độ ồn)` mỗi khi có tiếng súng (kẻ địch nghe, A5). Độ ồn là bán kính nghe
-- được, stud (GunDef.noise, D-022).
function WeaponService.onShot(callback: (Vector3, Model?, number) -> ())
	Events.on("Shot", function(info: any)
		callback(info.position, info.shooter, info.noise)
	end)
end

-- Cho một viên đạn (hay một viên chì) bay. `ammo`: id món đạn (quyết định cấp xuyên).
type ShotSound = { id: string, muted: boolean, both: boolean, pump: boolean }

local function closeTo(player: Player, position: Vector3, range: number): boolean
	local character = player.Character
	return character ~= nil and (character:GetPivot().Position - position).Magnitude <= range
end

local function spawnBullet(
	shooter: Model?,
	player: Player?,
	origin: Vector3,
	direction: Vector3,
	gun: Types.GunDef,
	ammo: string?,
	audio: ShotSound?,
	impacts: { [string]: boolean }
)
	table.insert(bullets, {
		impacts = impacts,
		position = origin,
		direction = direction.Unit,
		speed = gun.bulletSpeed,
		range = gun.range,
		remaining = gun.range,
		damage = gun.damage,
		falloff = gun.falloff,
		pierceLeft = gun.pierce or 0,
		pierced = 0,
		penTier = tierOf(ammo),
		weapon = gun.id,
		ammo = ammo,
		statusTraits = gun.statusTraits,
		shooter = shooter,
		player = player,
		ignore = if shooter then { shooter } else {},
	})
	local shotEvent = Net.event("ShotFired")
	for _, other in Players:GetPlayers() do
		if other ~= player then
			local info: (ShotSound | boolean)? = false
			if audio then
				local radius = if audio.muted then Audio.suppressedDistance else Audio.maxDistance
				info = if closeTo(other, origin, radius * (other:GetAttribute(Attributes.HearingMul) or 1))
					then audio
					else nil
			end
			shotEvent:FireClient(other, shooter, origin, direction.Unit, gun.bulletSpeed, gun.range, info)
		end
	end
end

-- Một phát súng: một viên, hay `pellets` viên chì tỏa trong nón `pelletSpread` độ quanh hướng bắn (súng săn).
-- Dùng cho cả người chơi và lính. Tiếng súng báo một lần mỗi phát, kèm độ ồn của khẩu.
-- Có vật của map chắn giữa hai điểm không (người, địch, xác không tính).
function WeaponService.wallBetween(from: Vector3, to: Vector3): boolean
	local ignore: { Instance } = {}
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	MapRay.apply(params)
	for _ = 1, 8 do
		params.FilterDescendantsInstances = ignore
		local result = workspace:Raycast(from, to - from, params)
		if result == nil then
			return false
		end
		local model = CombatService.modelOf(result.Instance)
		if model == nil then
			return true
		end
		table.insert(ignore, model)
	end
	return false
end

function WeaponService.fireGun(
	shooter: Model?,
	player: Player?,
	origin: Vector3,
	direction: Vector3,
	gun: Types.GunDef,
	ammo: string?,
	muted: boolean?,
	both: boolean?,
	pump: boolean?
)
	local audio: ShotSound = { id = gun.id, muted = muted == true, both = both == true, pump = pump == true }
	local impacts: { [string]: boolean } = {}
	local pellets = math.max(1, gun.pellets or 1)
	if pellets == 1 then
		spawnBullet(shooter, player, origin, direction, gun, ammo, audio, impacts)
	else
		local look = CFrame.lookAt(Vector3.zero, direction.Unit)
		local wide, tall = CombatMath.pelletCone(gun)
		for pellet = 1, pellets do
			local yaw, pitch = CombatMath.ovalOffset(wide, tall, random:NextNumber(), random:NextNumber())
			spawnBullet(
				shooter,
				player,
				origin,
				(look * CFrame.Angles(pitch, yaw, 0)).LookVector,
				gun,
				ammo,
				if pellet == 1 then audio else nil,
				impacts
			)
		end
	end
	Events.emit("Shot", { position = origin, shooter = shooter, noise = gun.noise })
end

-- Lính bắn: lệch thêm `extraSpread` độ (kém chính xác hơn người chơi). `ammo`: món đạn của lính (cấp xuyên).
-- Lính dùng số súng của người chơi (Tuán 26/12) và luôn kê vai bắn, nên lấy độ lệch khi ngắm. Lính bị choáng thì độ lệch nhân thêm StatusSpreadMul (luồng trạng thái xấu đặt).
function WeaponService.enemyFire(
	shooter: Model,
	origin: Vector3,
	direction: Vector3,
	gun: Types.GunDef,
	extraSpread: number,
	ammo: string?
)
	local yaw, pitch = CombatMath.coneOffset(
		CharStats.spread({
			base = (gun.spread.aim or gun.spread.stand) + extraSpread,
			statusMul = CharStats.mul(shooter:GetAttribute(Attributes.StatusSpreadMul)),
			buffMul = 1,
			crouching = false,
			crouchMul = 1,
		}),
		random:NextNumber(),
		random:NextNumber()
	)
	local look = CFrame.lookAt(Vector3.zero, direction.Unit)
	local spreadDirection = (look * CFrame.Angles(pitch, yaw, 0)).LookVector
	WeaponService.fireGun(shooter, nil, origin, spreadDirection, gun, ammo)
end

-- Nhiều viên chì cùng trúng một loại bề mặt chỉ báo một lần cho người ở gần.
local function impact(bullet: Bullet, position: Vector3, key: string)
	if bullet.impacts[key] then
		return
	end
	bullet.impacts[key] = true
	for _, listener in Players:GetPlayers() do
		if closeTo(listener, position, Audio.impactDistance) then
			Net.event("GunSound"):FireClient(listener, key, position)
		end
	end
end

local function stepBullets(dt: number)
	for index = #bullets, 1, -1 do
		local bullet = bullets[index]
		local distance = math.min(bullet.speed * dt, bullet.remaining)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = bullet.ignore
		MapRay.apply(params) -- đạn bay qua giới hạn vô hình của map (D-094)
		local result = workspace:Raycast(bullet.position, bullet.direction * distance, params)
		if result == nil then
			bullet.position += bullet.direction * distance
			bullet.remaining -= distance
			if bullet.remaining <= 0 then
				table.remove(bullets, index)
			end
			continue
		end
		local hitPart = result.Instance
		local model = CombatService.modelOf(hitPart)
		if model == nil and bullet.player and hitPart:IsA("BasePart") then
			-- Bước nối: tính năng nào nhận vật này là của mình (bia tập) thì đặt `claimed`. Viên đạn dừng ở đó, người bắn
			-- thấy dấu trúng như trúng người (xuyên, không hạ gục).
			local hit = {
				player = bullet.player,
				part = hitPart,
				position = result.Position,
				claimed = false,
				headshot = false,
				surface = "",
			}
			Events.step("BulletHitPart", hit)
			if hit.claimed then
				Net.event("HitConfirm"):FireClient(bullet.player, hit.headshot == true, false, true)
				impact(bullet, result.Position, hit.surface)
				table.remove(bullets, index)
				continue
			end
		end
		if model and not CombatService.isTargetable(model) then
			-- Người gục và xác không chắn đạn (D-102: người gục coi như vô hình với đòn đánh).
			table.insert(bullet.ignore, model)
			bullet.remaining -= (result.Position - bullet.position).Magnitude
			bullet.position = result.Position
			if bullet.remaining <= 0 then
				table.remove(bullets, index)
			end
			continue
		end
		if model then
			local zone: Types.HitZone = CombatService.zoneOf(result.Instance)
			local headshot = zone == "head"
			-- Quãng đã bay tới chỗ trúng: sát thương giảm theo cự ly, rồi theo số người đã xuyên qua.
			local traveled = bullet.range - bullet.remaining + (result.Position - bullet.position).Magnitude
			local damage = CombatMath.pierceDamage(
				bullet.damage * CombatMath.falloff(traveled, bullet.falloff),
				bullet.pierced,
				Config.pierceDamageMul
			)
			local hit = CombatService.strike({
				target = model,
				source = bullet.shooter,
				baseDamage = damage,
				penTier = bullet.penTier,
				zone = zone,
				weapon = bullet.weapon,
				ammo = bullet.ammo,
				statusTraits = bullet.statusTraits,
			})
			if hit.dodged or not CombatService.canDamage(bullet.shooter, model) then
				-- Lăn né hoặc đồng bọn: viên đạn bay xuyên qua người này.
				table.insert(bullet.ignore, model)
				bullet.remaining -= (result.Position - bullet.position).Magnitude
				bullet.position = result.Position
				if bullet.remaining <= 0 then
					table.remove(bullets, index)
				end
				continue
			end
			if hit.hit then
				impact(bullet, result.Position, if hit.penetrated == false then "armor" else "body")
			end
			if hit.hit and bullet.player then
				Net.event("HitConfirm"):FireClient(bullet.player, headshot, hit.killed, hit.penetrated ~= false)
			end
			-- Đặc tính xuyên người (GunDef.pierce): viên xuyên giáp hay trúng chỗ không giáp thì bay tiếp.
			if hit.hit and hit.penetrated ~= false and bullet.pierceLeft > 0 then
				bullet.pierceLeft -= 1
				bullet.pierced += 1
				table.insert(bullet.ignore, model)
				bullet.remaining -= (result.Position - bullet.position).Magnitude
				bullet.position = result.Position
				if bullet.remaining <= 0 then
					table.remove(bullets, index)
				end
				continue
			end
		else
			impact(bullet, result.Position, ImpactMaterial.of(result.Material.Name))
		end
		table.remove(bullets, index)
	end
end

local function onFire(player: Player, origin: any, direction: any)
	if not Net.isVector(origin) or not Net.isVector(direction) then
		return
	end
	local dir = direction :: Vector3
	if dir.Magnitude < 0.5 or dir.Magnitude > 1.5 then
		return
	end
	local character = player.Character
	if character == nil or not CombatService.isAlive(character) then
		return
	end
	local head = character:FindFirstChild("Head")
	if head == nil or not head:IsA("BasePart") or (head.Position - origin).Magnitude > Config.maxOriginOffset then
		return
	end
	local state = stateOf(player)
	local stack, gun = held(player)
	if stack == nil or gun == nil then
		return
	end
	if state.reloadEnds ~= nil and not (gun.reloadPerShell and (stack.mag or 0) > 0) then
		return -- nạp từng viên thì bắn được ngay giữa chừng, lần nạp dừng ở đó
	end
	local now = os.clock()
	-- Phải có bóp cò trước (loạt bắn dở thì vừa bắn xong là đủ), và đã chờ hết phần giơ súng lúc đang chạy, quay nòng.
	if not state.trigger and now - math.max(state.triggerAt, state.lastShot) > Config.triggerGrace then
		return
	end
	if now < state.readyAt then
		return
	end
	-- Chưa cầm súng lên xong thì chưa bắn (D-022). Cho sớm một chút vì độ trễ mạng như nhịp bắn.
	if state.drawEnds and now < state.drawEnds - (gun.drawTime * (1 - Config.fireIntervalTolerance)) then
		return
	end
	local mode: Types.FireMode = fireModeOf(stack, gun)
	local allowed, due = CombatMath.shotDue(
		state.fireDue,
		now,
		CombatMath.fireInterval(CombatMath.rpmOf(gun, mode)),
		Config.fireIntervalTolerance
	)
	if not allowed then
		return
	end
	local usesAmmo = not infiniteAmmo[player]
	if not Firing.canFire(stack.mag, usesAmmo) then
		return
	end
	state.fireDue = due
	state.lastShot = now
	if state.reloadEnds ~= nil then
		cancelReload(player)
	end
	local ammo = loadedAmmo(stack, gun) or pickOf(stack, gun)
	local rounds = CombatMath.roundsPerShot(mode, if usesAmmo then stack.mag else nil)
	for _ = 1, rounds do
		stack.mag = Firing.afterShot(stack.mag, usesAmmo)
		if stack.mag == 0 then
			stack.magLock = nil
		end
	end
	ActionService.cancel(player)
	-- Có tường giữa đầu và điểm bắn (client sửa gửi điểm bắn bên kia tường): đạn bay từ đầu, trúng tường.
	local from = if WeaponService.wallBetween(head.Position, origin) then head.Position else origin
	local look = LiveGuns.look(gun.id, AttachmentParts.selection(stack))
	WeaponService.fireGun(
		character,
		player,
		from,
		dir,
		CombatMath.volley(gun, rounds, Config.bothBarrelsMul),
		ammo,
		look ~= nil and look.dau == "giam_thanh",
		rounds > 1,
		mode == "pump"
	)
	sendState(player)
end

-- Bóp cò, nhả cò. Đang chạy nhanh (theo tốc độ server thấy) mà súng chưa giơ thì phải chờ; M134 phải quay nòng.
local function onTrigger(player: Player, held_: any)
	if type(held_) ~= "boolean" then
		return
	end
	if not held_ then
		releaseTrigger(player)
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local _, gun = held(player)
	if character == nil or root == nil or not root:IsA("BasePart") or gun == nil then
		return
	end
	local state = stateOf(player)
	local now = os.clock()
	if state.trigger then
		return -- đang giữ sẵn: không tính lại thời gian chờ
	end
	state.trigger = true
	state.triggerAt = now
	local velocity = root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local wait = 0
	if speed > Movement.walkSpeed * 1.1 and now - state.lastShot > Config.raisedFor then
		wait = gun.sprintFireDelay
	end
	if gun.spinUpTime then
		wait = math.max(wait, gun.spinUpTime)
		character:SetAttribute(Attributes.Spinning, true)
	end
	state.readyAt = now + wait * (1 - Config.fireIntervalTolerance)
end

-- Kế hoạch thay đạn cho khẩu đang cầm, theo món đạn đã chọn (D-020, D-054).
local function planFor(inv: Types.Inventory, stack: Types.Stack, gun: Types.GunDef): CombatMath.ReloadPlan?
	local loaded = loadedAmmo(stack, gun)
	local fallback = Inventory.pickAmmo(inv, Items.byId, gun.ammoType, loaded)
	return CombatMath.reloadPlan(
		gun.magazine,
		stack.mag or 0,
		loaded,
		pickOf(stack, gun),
		fallback,
		function(id: string): number
			return Inventory.countOf(inv, id)
		end
	)
end

-- Một bước của khẩu nạp từng viên: như kế hoạch đầy đủ nhưng chỉ nạp một viên.
local function shellPlan(gun: Types.GunDef, plan: CombatMath.ReloadPlan): CombatMath.ReloadPlan
	return if gun.reloadPerShell then { ammo = plan.ammo, unload = plan.unload, load = 1 } else plan
end

-- Nạp đạn theo kế hoạch trong một giao dịch: lấy món mới khỏi balo, trả đạn cũ trong băng về balo,
-- phần không vừa balo vào rương đồ rơi.
local function load(
	player: Player,
	inv: Types.Inventory,
	stack: Types.Stack,
	gun: Types.GunDef,
	plan: CombatMath.ReloadPlan
): (boolean, Unloaded?)
	local old = loadedAmmo(stack, gun)
	local dropped = 0
	-- Rương đồ rơi của GĐ1.1 cho đạn cũ không vừa balo (Tuán chọn 19/12). nil (người chơi không còn sống):
	-- giao dịch hủy nếu có đạn thừa, băng giữ nguyên, không viên nào mất.
	local drop = if plan.unload > 0 then ContainerService.newDrop(player) else nil
	local places = { TransactionService.body(player, inv) }
	if drop then
		table.insert(places, drop.place)
	end
	-- Đạn rời túi vào băng: tính là mất khỏi kho đồ (băng súng không phải chỗ chứa đồ); đạn từ băng ra là sinh ra.
	local loaded = TransactionService.run(player, "reload", places, function(tx)
		local taken: number, sourceLock: Types.ItemLock? =
			Inventory.loadRounds(inv, stack, plan.ammo, plan.load, plan.unload)
		if taken <= 0 then
			return false
		end
		tx:destroy(plan.ammo, taken, "nạp vào băng")
		if plan.unload > 0 and old then
			tx:create(old, plan.unload, "trả từ băng khi đổi cấp đạn")
			local added =
				Inventory.returnRounds(inv, Items.byId, InventoryService.baseCells, old, plan.unload, stack.magLock)
			local left = plan.unload - added
			dropped = math.max(0, left)
			if left > 0 then
				local def = Items.byId[old]
				if stack.magLock or drop == nil or def == nil then
					return false
				end
				while left > 0 do
					local count = math.min(left, def.stack)
					table.insert(drop.list, Inventory.newStack(def, count))
					left -= count
				end
			end
		end
		stack.mag = (stack.mag or 0) - plan.unload + taken
		stack.magAmmo = plan.ammo
		stack.magLock = sourceLock
		return true
	end)
	if drop then
		drop.open()
	end
	if loaded and old and plan.unload > 0 then
		return true, { ammo = old, count = plan.unload, dropped = dropped }
	end
	return loaded, nil
end

local function onReload(player: Player)
	local state = stateOf(player)
	local reloadCharacter = player.Character
	if
		not reloadCharacter
		or not CombatService.isAlive(reloadCharacter)
		or CombatService.isRolling(reloadCharacter)
		or reloadCharacter:GetAttribute(Attributes.Downed)
	then
		return
	end
	local stack, gun, _, free = held(player)
	local inv = InventoryService.get(player)
	if stack == nil or gun == nil or inv == nil or state.reloadEnds ~= nil then
		return
	end
	if not CombatMath.drawn(os.clock(), state.drawEnds) then
		return
	end
	-- Súng thử và bản mượn: không lấy đạn trong túi, thay xong là đầy băng.
	local first = planFor(inv, stack, gun)
	local count = if free then gun.magazine - (stack.mag or 0) elseif first then first.load else 0
	if count <= 0 then
		return
	end
	ActionService.cancel(player)
	state.reloadToken += 1
	local token = state.reloadToken
	local reloadChar = player.Character
	-- Tính lại từ số gốc bằng công thức chung (Shared/Core/CharStats, Modifiers).
	local reloadMul = CharStats.mul(if reloadChar then reloadChar:GetAttribute(Attributes.BuffReloadMul) else nil)
	local total = CharStats.reloadSeconds(CombatMath.reloadSeconds(gun, count, Config.shellReloadOpen), reloadMul)
	state.reloadTotal = total
	state.reloadEnds = os.clock() + total
	sendState(player)

	-- Một bước nạp: cả băng, hay một viên với khẩu nạp từng viên. Trả về true nếu còn viên phải nạp.
	local function finish(last: boolean): boolean
		local character = player.Character
		local currentStack, currentGun = held(player)
		local currentInv = InventoryService.get(player)
		if last then
			state.reloadEnds = nil
		end
		if
			character == nil
			or not CombatService.isAlive(character)
			or currentStack == nil
			or currentStack.uid ~= stack.uid
			or currentGun == nil
			or currentInv == nil
		then
			state.reloadEnds = nil
			sendState(player)
			return false
		end
		local unloaded: Unloaded? = nil
		if free then
			currentStack.mag = if currentGun.reloadPerShell
				then math.min(currentGun.magazine, (currentStack.mag or 0) + 1)
				else currentGun.magazine
		else
			-- Băng chỉ chứa một món đạn (D-020). Kế hoạch tính lại lúc nạp: trong lúc thay, balo có thể đã đổi.
			local plan = planFor(currentInv, currentStack, currentGun)
			if plan == nil then
				state.reloadEnds = nil
			else
				local loaded, info = load(player, currentInv, currentStack, currentGun, shellPlan(currentGun, plan))
				if loaded then
					unloaded = info
					InventoryService.changed(player)
				else
					state.reloadEnds = nil
				end
			end
		end
		sendState(player, unloaded)
		return state.reloadEnds ~= nil
	end

	if not gun.reloadPerShell then
		task.delay(total, function()
			if state.reloadToken == token then
				finish(true)
			end
		end)
		return
	end
	task.spawn(function()
		task.wait(CharStats.reloadSeconds(Config.shellReloadOpen, reloadMul))
		for index = 1, count do
			task.wait(CharStats.reloadSeconds(gun.reloadTime, reloadMul))
			if state.reloadToken ~= token or not finish(index == count) then
				return
			end
		end
	end)
end

-- Đổi cấp đạn (D-020, D-054): không có `tier` thì chọn cấp kế tiếp đang có; có `tier` thì chọn thẳng cấp đó
-- (kéo nút thay đạn trên điện thoại). Chỉ ghi món đã chọn; băng đổi ở lần thay đạn tới.
local function onSwitchAmmo(player: Player, tier: any)
	if tier ~= nil and not Net.isInt(tier, 1, 7) then
		return
	end
	local stack, gun, _, free = held(player)
	local inv = InventoryService.get(player)
	if stack == nil or gun == nil or inv == nil then
		return
	end
	local options =
		CombatMath.ammoOptions(Inventory.carried(inv), Items.byId, gun.ammoType, loadedAmmo(stack, gun), stack.mag)
	-- Cấp hiện tại là cấp ô vũ khí đang hiện (lần thay tới sẽ nạp), để mỗi lần nhấn đi đúng một bước trên bảng.
	local current = nextLoadOf(inv, stack, gun) or pickOf(stack, gun)
	local pick = if tier ~= nil then CombatMath.pickTier(options, tier) else CombatMath.nextAmmo(options, current)
	if pick == nil or pick == current then
		return
	end
	stack.ammoPick = pick
	if free and stateOf(player).trial == nil then
		stack.magAmmo = pick -- bản mượn không lấy đạn trong túi nên đổi loại đạn ngay
	end
	Net.event("GunSound"):FireClient(player, "ammo")
	sendState(player)
end

-- Đổi chế độ bắn của khẩu đang cầm (D-022): sang chế độ kế tiếp trong GunDef.fireModes, hết thì quay về đầu.
-- Khẩu chỉ có một chế độ thì không đổi.
local function onSwitchFireMode(player: Player)
	local stack, gun = held(player)
	if stack == nil or gun == nil or #gun.fireModes < 2 then
		return
	end
	local mode = CombatMath.nextFireMode(gun.fireModes, fireModeOf(stack, gun))
	if mode == nil then
		return
	end
	stack.fireMode = mode
	sendState(player)
end

local function onMelee(player: Player, direction: any)
	if not Net.isVector(direction) then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if character == nil or root == nil or not root:IsA("BasePart") or not CombatService.isAlive(character) then
		return
	end
	local state = stateOf(player)
	local _, _, melee = held(player)
	if melee == nil then
		return
	end
	local now = os.clock()
	local allowed, due = CombatMath.shotDue(state.meleeDue, now, melee.cooldown, Config.fireIntervalTolerance)
	if not allowed then
		return
	end
	state.meleeDue = due
	ActionService.cancel(player)

	local dir = direction :: Vector3
	local origin = { x = root.Position.X, y = root.Position.Y, z = root.Position.Z }
	local forward = { x = dir.X, y = 0, z = dir.Z }
	local best: Model? = nil
	local bestDistance = math.huge
	for _, model in CombatService.combatants() do
		-- Chỉ chọn người đánh trúng được: đồng đội hay người gục đứng gần hơn không được "hứng" nhát chém thay địch.
		if
			model == character
			or not CombatService.isTargetable(model)
			or not CombatService.canDamage(character, model)
		then
			continue
		end
		local targetRoot = model:FindFirstChild("HumanoidRootPart")
		if targetRoot == nil or not targetRoot:IsA("BasePart") then
			continue
		end
		local p = targetRoot.Position
		if math.abs(p.Y - root.Position.Y) > 4 then
			continue
		end
		local point = { x = p.X, y = p.Y, z = p.Z }
		if VisionMath.inCone(origin, forward, point, melee.range, melee.arc) then
			local d = VisionMath.flatDistance(origin, point)
			if d < bestDistance and not WeaponService.wallBetween(root.Position, p) then
				best, bestDistance = model, d
			end
		end
	end
	if best then
		local hit = CombatService.strike({
			target = best,
			source = character,
			baseDamage = melee.damage,
			penTier = melee.penTier or Config.meleePenTier,
			zone = "body" :: Types.HitZone,
			weapon = melee.id,
			statusTraits = melee.statusTraits,
		})
		if hit.hit then
			Net.event("HitConfirm"):FireClient(player, false, hit.killed, hit.penetrated ~= false)
		end
	end
end

-- Cầm vũ khí của ô đang chọn lên: súng phải chờ thời gian cầm lên (GunDef.drawTime, D-022); dao không phải chờ.
-- `holster`: giây cất khẩu vừa cầm (GunDef.holsterTime), cộng vào thời gian chờ.
local function startDraw(player: Player, holster: number?)
	local state = stateOf(player)
	local _, gun = held(player)
	local now = os.clock()
	local wait = if gun then gun.drawTime + (holster or 0) else 0
	state.drawEnds = if wait > 0 then CombatMath.drawEnds(now, wait) else nil
	releaseTrigger(player)
	local character = player.Character
	if character then
		character:SetAttribute(Attributes.DrawFor, if wait > 0 then wait else nil)
		character:SetAttribute(Attributes.DrawUntil, state.drawEnds)
	end
end

local function onEquip(player: Player, slot: any)
	if type(slot) ~= "string" or table.find(SLOTS, slot) == nil then
		return
	end
	local state = stateOf(player)
	if state.slot == slot and state.light == nil and state.trial == nil then
		return
	end
	local _, before = held(player)
	cancelReload(player)
	ActionService.cancel(player)
	state.slot = slot
	state.trial = nil -- nhấn 1, 2, 3 là cất súng thử
	-- Đang cầm đèn thì nhấn 1, 2, 3 là cất đèn, cầm vũ khí của ô đó.
	state.light = nil
	-- Cầm súng lên khi đổi từ món khác (kể cả từ khẩu súng kia, cách đọc của phiếu GĐ1.3).
	startDraw(player, if before then before.holsterTime else nil)
	sendState(player)
end

-- Cầm một món đèn trong túi lên tay (D-083, cho luồng đèn: ItemUseService.registerUse("light")). Cất vũ khí:
-- không bắn, không thay đạn, không đánh dao tới khi cầm lại vũ khí. Gọi lại với cùng `uid`, hoặc `uid` nil, là cất
-- đèn và cầm lại vũ khí của ô đang chọn (chờ cầm súng lên như đổi ô); nhấn 1, 2, 3 cũng vậy. Không hủy việc dùng
-- đồ đang chạy (ActionService): bên gọi tự quyết. Trả về true khi món trên tay đã đổi.
function WeaponService.hold(player: Player, uid: string?): boolean
	local state = stateOf(player)
	if uid == nil or uid == state.light then
		if state.light == nil then
			return false
		end
		state.light = nil
		cancelReload(player)
		startDraw(player)
		sendState(player)
		return true
	end
	local character = player.Character
	local inv = InventoryService.get(player)
	local stack = if inv then findStack(inv, uid) else nil
	local def = if stack then Items.byId[stack.id] else nil
	if def == nil or def.kind ~= "light" or character == nil or not CombatService.isAlive(character) then
		return false
	end
	cancelReload(player)
	state.light = uid
	state.drawEnds = nil
	character:SetAttribute(Attributes.DrawUntil, nil)
	sendState(player)
	return true
end

-- Đưa súng thử vào tay (menu chỉnh súng, GunTuningService), hay cất đi (`stack` nil). Món này không nằm trong túi đồ
-- nào nên không lưu, không rơi, không bán được.
function WeaponService.setTrial(player: Player, stack: Types.Stack?)
	local state = stateOf(player)
	if state.trial == nil and stack == nil then
		return
	end
	local _, before = held(player)
	cancelReload(player)
	state.trial = stack
	state.light = nil
	startDraw(player, if before then before.holsterTime else nil)
	sendState(player)
end

-- Súng thử đang cầm (HeldVisualService dựng model theo đây).
function WeaponService.trialOf(player: Player): Types.Stack?
	return stateOf(player).trial
end

-- Số súng vừa đổi (menu chỉnh súng): băng không giữ quá số viên mới, máy người chơi nhận lại trạng thái.
function WeaponService.toggleDevAmmo(player: Player): boolean
	infiniteAmmo[player] = not infiniteAmmo[player]
	sendState(player)
	return infiniteAmmo[player]
end

function WeaponService.redrawDevWeapon(player: Player): boolean
	local stack = held(player)
	if not stack or not LiveGuns.forStack(stack.id, stack) then
		return false
	end
	cancelReload(player)
	startDraw(player, nil)
	sendState(player)
	return true
end

-- Đăng ký nguồn cho mượn băng đạn (một nguồn; bãi tập bắn của RangeService).
function WeaponService.setLoaner(source: Loaner)
	loaner = source
end

-- Nguồn cho mượn gọi khi người chơi vừa vào hay vừa ra khỏi chỗ được mượn: cầm vũ khí lên (chờ như đổi ô) hay cất đi.
function WeaponService.redraw(player: Player)
	if stateOf(player).light ~= nil then
		return
	end
	cancelReload(player)
	startDraw(player)
	sendState(player)
end

function WeaponService.refresh(player: Player)
	local trial = stateOf(player).trial
	local gun = if trial then LiveGuns.get(trial.id) else nil
	if trial and gun then
		trial.mag = math.min(trial.mag or 0, gun.magazine)
	end
	sendState(player)
end

-- Gọi `callback(player)` mỗi khi món trên tay đổi (thuộc tính Held hoặc HeldItem trên nhân vật đổi).
function WeaponService.onHeldChanged(callback: (Player) -> ())
	Events.on("HeldChanged", function(info: any)
		callback(info.player)
	end)
end

function WeaponService:Init()
	Net.event("ShotFired")
	Net.event("GunSound")
	Net.event("WeaponState")
end

function WeaponService:Start()
	Net.on("Fire", onFire)
	Net.on("Trigger", onTrigger)
	Net.on("Reload", onReload)
	Net.on("Melee", onMelee)
	-- Nút hủy hay phím X lúc đang thay đạn (bản vẽ GĐ1.6-9e): dừng thay đạn, băng giữ nguyên số viên cũ.
	ActionService.onCancelRequest(function(player: Player)
		if stateOf(player).reloadEnds ~= nil then
			cancelReload(player)
			sendState(player)
		end
	end)
	Net.on("Equip", onEquip)
	Net.on("SwitchAmmo", onSwitchAmmo)
	Net.on("SwitchFireMode", onSwitchFireMode)

	InventoryService.onChanged(function(player: Player)
		sendState(player)
	end)
	CombatService.onRoll(function(player: Player)
		ActionService.cancel(player)
		if stateOf(player).reloadEnds then
			cancelReload(player)
			sendState(player)
		end
	end)

	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			character:GetAttributeChangedSignal(Attributes.Seated):Connect(function()
				if player.Character ~= character then
					return
				end
				cancelReload(player)
				startDraw(player)
				sendState(player)
			end)
			cancelReload(player)
			local state = stateOf(player)
			state.slot = "gun1"
			state.drawEnds = nil
			state.light = nil
			state.trial = nil
			releaseTrigger(player)
			-- Nhân vật mới chưa có thuộc tính Held: báo lại món trên tay cho bên nghe onHeldChanged.
			state.lastHeld = nil
			state.lastHeldItem = nil
			sendState(player)
		end)
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		states[player] = nil
	end)

	RunService.Heartbeat:Connect(stepBullets)
end

return WeaponService
