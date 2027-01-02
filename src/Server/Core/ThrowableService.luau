--!strict
-- Dịch vụ xử lý 8 món đồ ném trong trận (GĐ4.0, D-127, docs/design/GD4/danh-muc/do-nem-can-chien.md).
-- Chạy ở place trận (`Places = { "raid" }`): kiểm túi đồ, trừ 1 quả qua TransactionService.run,
-- tính quỹ đạo ném và kích hoạt nổ / khói / choáng / lửa theo đúng luật N1..N8, K1..K5.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local ThrowMath = require(ReplicatedStorage.Shared.Core.ThrowMath)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.CombatService)
local InventoryService = require(script.Parent.InventoryService)
local RaidService = require(script.Parent.RaidService)
local TransactionService = require(script.Parent.TransactionService)

local EnemyService = require(script.Parent.Parent.Systems.EnemyService)
local StatusService = require(script.Parent.StatusService)
local ThrowableService = { Places = { "raid" } }

local STEP_DT = ThrowMath.STEP_DT
local MAX_FLIGHT = ThrowMath.MAX_FLIGHT

local function rootOf(model: Model?): BasePart?
	if model == nil then
		return nil
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- Vật nấp chắn hoàn toàn vụ nổ / choáng (N2).
local function hasLineOfSight(origin: Vector3, targetPos: Vector3, ignore: { Instance }): boolean
	local diff = targetPos - origin
	if diff.Magnitude < 0.5 then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(origin, diff, params)
	return hit == nil
end

local function collectTargets(thrower: Player, pos: Vector3, radius: number)
	local out: { { model: Model, player: Player?, dist: number } } = {}
	for _, model in CombatService.combatants() do
		local root = rootOf(model)
		local player = Players:GetPlayerFromCharacter(model)
		if
			root
			and CombatService.isTargetable(model)
			and (player == thrower or CombatService.canDamage(thrower.Character, model))
		then
			local dist = (root.Position - pos).Magnitude
			if dist <= radius then
				table.insert(out, { model = model, player = player, dist = dist })
			end
		end
	end
	return out
end

type Zone = { owner: Player, source: Model?, pos: Vector3, spec: Types.ThrowableSpec, expires: number }
type Burn = { rate: number, source: Model?, untilTime: number }
local zones: { Zone } = {}
local burning: { [Model]: Burn } = {}
local running = false
local TICK = 0.5

-- Một nhịp chung cho mọi vùng. Khi chồng nhau chỉ giữ mức cao nhất và nguồn tương ứng.
local function stepFire(now: number)
	local inside: { [Model]: Burn } = {}
	for i = #zones, 1, -1 do
		local zone = zones[i]
		if zone.expires <= now then
			table.remove(zones, i)
		else
			for _, target in collectTargets(zone.owner, zone.pos, zone.spec.radius) do
				local old = inside[target.model]
				if not old or old.rate < zone.spec.dps then
					inside[target.model] = {
						rate = zone.spec.dps,
						source = zone.source,
						untilTime = now + ThrowMath.FIRE_LINGER_SECONDS + TICK / 2,
					}
				end
			end
		end
	end
	for model, entry in inside do
		burning[model] = entry
	end
	for model, entry in burning do
		if not model.Parent or now > entry.untilTime or not CombatService.isTargetable(model) then
			burning[model] = nil
		else
			CombatService.throwDamage(
				model,
				ThrowMath.fireTickDamage(entry.rate, TICK, not inside[model]),
				entry.source
			)
		end
	end
end

local function startFire(owner: Player, pos: Vector3, spec: Types.ThrowableSpec)
	table.insert(
		zones,
		{ owner = owner, source = owner.Character, pos = pos, spec = spec, expires = os.clock() + spec.duration }
	)
	if running then
		return
	end
	running = true
	task.defer(function()
		while #zones > 0 or next(burning) do
			stepFire(os.clock())
			task.wait(TICK)
		end
		running = false
	end)
end

local function triggerEffect(thrower: Player, spec: Types.ThrowableSpec, pos: Vector3)
	local sourceChar = thrower.Character

	if spec.effect == "frag" then
		EnemyService.explosion(pos, sourceChar, ThrowMath.EXPLOSION_NOISE_RANGE)
		require(script.Parent.Parent.Presentation.CombatFeedbackService).sound(
			pos,
			sourceChar,
			ThrowMath.EXPLOSION_NOISE_RANGE,
			"explosion"
		)
		Net.event("ThrowEffect"):FireAllClients("frag", pos, spec.radius, 0, nil)
		for _, target in collectTargets(thrower, pos, spec.radius) do
			local root = rootOf(target.model)
			if root and hasLineOfSight(pos + Vector3.new(0, 0.5, 0), root.Position, { target.model }) then
				local dmg =
					ThrowMath.blastDamage(spec.damage, target.dist, spec.radius, CombatService.bodyTier(target.model))
				CombatService.throwDamage(target.model, dmg, sourceChar)
			end
		end
	elseif spec.effect == "smoke" then
		EnemyService.registerHazard("smoke", pos, spec.radius, spec.duration)
		Net.event("ThrowEffect"):FireAllClients("smoke", pos, spec.radius, spec.duration, nil)
	elseif spec.effect == "stun" then
		for _, target in collectTargets(thrower, pos, spec.radius) do
			local root = rootOf(target.model)
			if root and hasLineOfSight(pos + Vector3.new(0, 0.5, 0), root.Position, { target.model }) then
				local toGrenade = if target.dist > 0 then (pos - root.Position).Unit else root.CFrame.LookVector
				local dot = root.CFrame.LookVector:Dot(toGrenade)
				local stunSec = ThrowMath.stunDuration(spec.stun, target.dist, spec.radius, dot)
				if stunSec > 0 then
					target.model:SetAttribute(
						"StunUntil",
						math.max((target.model:GetAttribute("StunUntil") :: number?) or 0, os.clock() + stunSec)
					)
					StatusService.inflict(target.model, { "stun" }, stunSec)
					if target.player then
						Net.event("ThrowEffect"):FireClient(target.player, "stun", pos, spec.radius, stunSec, stunSec)
					end
				end
			end
		end
		Net.event("ThrowEffect"):FireAllClients("stun_flash", pos, spec.radius, 0.5, nil)
	elseif spec.effect == "fire" then
		Net.event("ThrowEffect"):FireAllClients("fire", pos, spec.radius, spec.duration, nil)
		EnemyService.registerHazard("fire", pos, spec.radius, spec.duration)
		startFire(thrower, pos, spec)
	end
end

local function simulateThrow(thrower: Player, spec: Types.ThrowableSpec, origin: Vector3, dir: Vector3)
	local unitDir = if dir.Magnitude > 0.01 then dir.Unit else Vector3.new(0, 0, -1)
	local velocity = unitDir * ThrowMath.DEFAULT_SPEED + Vector3.new(0, ThrowMath.LIFT, 0)

	local part = Instance.new("Part")
	part.Name = "ThrownProjectile"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(0.6, 0.6, 0.6)
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Color = Color3.fromRGB(60, 68, 76)
	part.Position = origin
	part.Parent = workspace

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { part }
	if thrower.Character then
		table.insert(exclude, thrower.Character)
	end
	params.FilterDescendantsInstances = exclude

	local pos = origin
	local elapsed = 0
	local landed = false
	local warning: number? = nil
	while elapsed < MAX_FLIGHT do
		if spec.fuse > 0 and elapsed >= spec.fuse then
			break
		end
		if not landed then
			local nextPos = pos + velocity * STEP_DT
			velocity += Vector3.new(0, -ThrowMath.GRAVITY * STEP_DT, 0)
			local hit = workspace:Raycast(pos, nextPos - pos, params)
			if hit then
				pos = hit.Position + hit.Normal * 0.3
				part.Position = pos
				if spec.fuse <= 0 then
					break
				end
				-- Nảy nhẹ rồi nằm yên chờ hết fuse
				velocity = Vector3.zero
				landed = true
				if spec.effect == "frag" then
					warning = EnemyService.registerHazard("frag", pos, spec.radius, MAX_FLIGHT)
				end
			else
				pos = nextPos
				part.Position = pos
			end
		end
		task.wait(STEP_DT)
		elapsed += STEP_DT
	end

	if warning then
		EnemyService.clearHazard(warning)
	end
	part:Destroy()
	triggerEffect(thrower, spec, pos)
end

function ThrowableService:Init()
	Net.event("ThrowItem")
	Net.event("ThrowEffect")
end

function ThrowableService:Start()
	Net.on("ThrowItem", function(player: Player, from: any, key: any, direction: any)
		if RaidService.status(player) ~= "in_raid" then
			Net.event("Notice"):FireClient(player, { key = "throw.base_blocked" })
			return
		end
		if
			(from ~= "quick" and from ~= "cell")
			or not Net.isInt(key, 1, 10000)
			or not Net.isVector(direction)
			or direction.Magnitude < 0.01
			or direction.Magnitude > 2
		then
			return
		end
		local char = player.Character
		local root = rootOf(char)
		if char == nil or root == nil or not CombatService.isTargetable(char) then
			return
		end
		local inv = InventoryService.get(player)
		if inv == nil then
			return
		end
		local list: { [number]: Types.Stack } = if from == "quick" then inv.quick else inv.cells
		local stack = list[key]
		local def = stack and Items.byId[stack.id]
		if stack == nil or def == nil or def.kind ~= "throwable" or def.throwable == nil then
			Net.event("Notice"):FireClient(player, { key = "throw.none" })
			return
		end

		local spec = def.throwable
		local itemId = def.id
		local committed = TransactionService.run(
			player,
			"throw_item",
			{ TransactionService.body(player, inv) },
			function(tx)
				local cur = list[key]
				if cur == nil or cur.id ~= itemId or cur.count < 1 then
					return false
				end
				if cur.count == 1 then
					list[key] = nil
				else
					cur.count -= 1
				end
				tx:destroy(itemId, 1, "throw")
				return true
			end
		)
		if not committed then
			return
		end
		InventoryService.changed(player)
		local origin = root.Position + Vector3.new(0, 1.5, 0)
		task.spawn(simulateThrow, player, spec, origin, direction)
	end)
end

return ThrowableService
