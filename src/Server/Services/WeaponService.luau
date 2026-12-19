--!strict
-- Súng, dao, thay đạn, đạn bay (bản giao phần 3, D-007; kế hoạch A4).
--   * Server quyết định trúng hay trượt: máy người chơi gửi nòng súng và hướng bắn, server cho viên đạn
--     bay thật (600 stud/giây, không rơi) và tính va chạm từng nhịp. Vật nấp chặn viên đạn trúng nó.
--   * Máy người chơi tự tính độ lệch và vẽ vệt đạn ngay; server kiểm nhịp bắn, số đạn trong băng,
--     vị trí nòng súng. Bản PvE tin hướng bắn của máy người chơi; PvP sẽ kiểm thêm (bản giao phần 11).
--   * Thay đạn lấy đạn trong balo. Đổi vũ khí hủy thay đạn.
--   * Dao: một nhát, không tốn thể lực, trúng kẻ gần nhất trong vùng chém phía trước.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CombatMath = require(ReplicatedStorage.Shared.Util.CombatMath)
local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local VisionMath = require(ReplicatedStorage.Shared.Util.VisionMath)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local InventoryService = require(script.Parent.InventoryService)
local TransactionService = require(script.Parent.TransactionService)

local SLOTS = { "gun1", "gun2", "melee" }

type State = {
	slot: string,
	lastFire: number,
	lastMelee: number,
	reloadToken: number,
	reloadEnds: number?,
}

type Bullet = {
	position: Vector3,
	direction: Vector3,
	speed: number,
	remaining: number,
	damage: number,
	shooter: Model?,
	player: Player?,
	ignore: { Instance },
}

local WeaponService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local states: { [Player]: State } = {}
local bullets: { Bullet } = {}
local shotListeners: { (Vector3, Model?) -> () } = {}
local random = Random.new()

local function stateOf(player: Player): State
	local existing = states[player]
	if existing then
		return existing
	end
	local created: State =
		{ slot = "gun1", lastFire = -math.huge, lastMelee = -math.huge, reloadToken = 0, reloadEnds = nil }
	states[player] = created
	return created
end

-- Súng hoặc dao đang cầm: (chồng đồ trên ô trang bị, chỉ số súng, chỉ số dao).
local function held(player: Player): (Types.Stack?, Types.GunDef?, Types.MeleeDef?)
	local inv = InventoryService.get(player)
	if inv == nil then
		return nil, nil, nil
	end
	local stack = inv.equipment[stateOf(player).slot]
	if stack == nil then
		return nil, nil, nil
	end
	local def = Items.byId[stack.id]
	local weaponId = def and def.weapon
	if weaponId == nil then
		return stack, nil, nil
	end
	return stack, Weapons.guns[weaponId], Weapons.melee[weaponId]
end

local function sendState(player: Player)
	local state = stateOf(player)
	local stack, gun = held(player)
	local inv = InventoryService.get(player)
	Net.event("WeaponState"):FireClient(player, {
		slot = state.slot,
		item = if stack then stack.id else nil,
		mag = if stack and gun then stack.mag or 0 else nil,
		magazine = if gun then gun.magazine else nil,
		reserve = if gun and inv then Inventory.ammoCount(inv, Items.byId, gun.ammoType) else nil,
		reloadLeft = if state.reloadEnds then math.max(0, state.reloadEnds - os.clock()) else nil,
	})
end

local function cancelReload(player: Player)
	local state = stateOf(player)
	state.reloadToken += 1
	state.reloadEnds = nil
end

-- Gọi `callback(vị trí, người bắn)` mỗi khi có tiếng súng (kẻ địch nghe, A5).
function WeaponService.onShot(callback: (Vector3, Model?) -> ())
	table.insert(shotListeners, callback)
end

-- Cho một viên đạn bay. Dùng cho cả người chơi và lính.
function WeaponService.spawnBullet(
	shooter: Model?,
	player: Player?,
	origin: Vector3,
	direction: Vector3,
	gun: Types.GunDef
)
	table.insert(bullets, {
		position = origin,
		direction = direction.Unit,
		speed = gun.bulletSpeed,
		remaining = gun.range,
		damage = gun.damage,
		shooter = shooter,
		player = player,
		ignore = if shooter then { shooter } else {},
	})
	local shotEvent = Net.event("ShotFired")
	for _, other in Players:GetPlayers() do
		if other ~= player then
			shotEvent:FireClient(other, shooter, origin, direction.Unit, gun.bulletSpeed, gun.range)
		end
	end
	for _, callback in shotListeners do
		task.spawn(callback, origin, shooter)
	end
end

-- Lính bắn: lệch thêm `extraSpread` độ (kém chính xác hơn người chơi).
function WeaponService.enemyFire(
	shooter: Model,
	origin: Vector3,
	direction: Vector3,
	gun: Types.GunDef,
	extraSpread: number
)
	local yaw, pitch = CombatMath.coneOffset(gun.spread.stand + extraSpread, random:NextNumber(), random:NextNumber())
	local look = CFrame.lookAt(Vector3.zero, direction.Unit)
	local spreadDirection = (look * CFrame.Angles(pitch, yaw, 0)).LookVector
	WeaponService.spawnBullet(shooter, nil, origin, spreadDirection, gun)
end

local function stepBullets(dt: number)
	for index = #bullets, 1, -1 do
		local bullet = bullets[index]
		local distance = math.min(bullet.speed * dt, bullet.remaining)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = bullet.ignore
		local result = workspace:Raycast(bullet.position, bullet.direction * distance, params)
		if result == nil then
			bullet.position += bullet.direction * distance
			bullet.remaining -= distance
			if bullet.remaining <= 0 then
				table.remove(bullets, index)
			end
			continue
		end
		local model = CombatService.modelOf(result.Instance)
		if model and CombatService.isAlive(model) then
			local headshot = result.Instance.Name == "Head"
			local hit = CombatService.damage(model, bullet.damage, bullet.shooter, headshot)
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
			if hit.hit and bullet.player then
				Net.event("HitConfirm"):FireClient(bullet.player, headshot, hit.killed)
			end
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
	if stack == nil or gun == nil or state.reloadEnds ~= nil then
		return
	end
	local now = os.clock()
	if now - state.lastFire < CombatMath.fireInterval(gun.rpm) * Config.fireIntervalTolerance then
		return
	end
	if (stack.mag or 0) < 1 then
		return
	end
	state.lastFire = now
	stack.mag = (stack.mag or 0) - 1
	ActionService.cancel(player)
	WeaponService.spawnBullet(character, player, origin, dir, gun)
	sendState(player)
end

local function onReload(player: Player)
	local state = stateOf(player)
	local stack, gun = held(player)
	local inv = InventoryService.get(player)
	if stack == nil or gun == nil or inv == nil or state.reloadEnds ~= nil then
		return
	end
	if (stack.mag or 0) >= gun.magazine or Inventory.ammoCount(inv, Items.byId, gun.ammoType) <= 0 then
		return
	end
	ActionService.cancel(player)
	state.reloadToken += 1
	local token = state.reloadToken
	state.reloadEnds = os.clock() + gun.reloadTime
	sendState(player)
	task.delay(gun.reloadTime, function()
		if state.reloadToken ~= token then
			return
		end
		state.reloadEnds = nil
		local character = player.Character
		local currentStack, currentGun = held(player)
		local currentInv = InventoryService.get(player)
		if character and CombatService.isAlive(character) and currentStack == stack and currentGun and currentInv then
			-- Băng chỉ chứa một món đạn: băng còn đạn thì nạp thêm đúng món đó (D-020; đổi cấp đạn ở GĐ1.2).
			local current = if (stack.mag or 0) > 0 then stack.magAmmo else nil
			local ammoId = if current
				then (if Inventory.countOf(currentInv, current) > 0 then current else nil)
				else Inventory.pickAmmo(currentInv, Items.byId, currentGun.ammoType, stack.magAmmo)
			if ammoId then
				local need = currentGun.magazine - (stack.mag or 0)
				local places = { TransactionService.body(player, currentInv) }
				-- Đạn rời túi vào băng: tính là mất khỏi kho đồ (băng súng không phải chỗ chứa đồ).
				local loaded = TransactionService.run(player, "reload", places, function(tx)
					local taken = Inventory.consume(currentInv, ammoId, need)
					tx:destroy(ammoId, taken, "nạp vào băng")
					stack.mag = (stack.mag or 0) + taken
					if taken > 0 then
						stack.magAmmo = ammoId
					end
					return taken > 0
				end)
				if loaded then
					InventoryService.changed(player)
				end
			end
		end
		sendState(player)
	end)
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
	if now - state.lastMelee < melee.cooldown * Config.fireIntervalTolerance then
		return
	end
	state.lastMelee = now
	ActionService.cancel(player)

	local dir = direction :: Vector3
	local origin = { x = root.Position.X, y = root.Position.Y, z = root.Position.Z }
	local forward = { x = dir.X, y = 0, z = dir.Z }
	local best: Model? = nil
	local bestDistance = math.huge
	for _, model in CombatService.combatants() do
		if model == character or not CombatService.isAlive(model) then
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
			if d < bestDistance then
				best, bestDistance = model, d
			end
		end
	end
	if best then
		local hit = CombatService.damage(best, melee.damage, character, false)
		if hit.hit then
			Net.event("HitConfirm"):FireClient(player, false, hit.killed)
		end
	end
end

local function onEquip(player: Player, slot: any)
	if type(slot) ~= "string" or table.find(SLOTS, slot) == nil then
		return
	end
	local state = stateOf(player)
	if state.slot == slot then
		return
	end
	cancelReload(player)
	ActionService.cancel(player)
	state.slot = slot
	sendState(player)
end

function WeaponService:Init()
	Net.event("ShotFired")
	Net.event("WeaponState")
end

function WeaponService:Start()
	Net.on("Fire", onFire)
	Net.on("Reload", onReload)
	Net.on("Melee", onMelee)
	Net.on("Equip", onEquip)

	InventoryService.onChanged(function(player: Player)
		sendState(player)
	end)
	CombatService.onRoll(function(player: Player)
		ActionService.cancel(player)
	end)

	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function()
			cancelReload(player)
			local state = stateOf(player)
			state.slot = "gun1"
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
