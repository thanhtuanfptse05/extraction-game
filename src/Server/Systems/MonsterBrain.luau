--!strict
-- Cách đánh của năm con quái Hồ Marlow (GĐ5.6, docs/design/GD5/quai.md). Không phải Service: EnemyService giữ phần nhìn,
-- nghe, tìm đường, mất dấu rồi gọi vào đây khi quái đang đánh.
--   * Sói và Sói đầu đàn: vây vòng quanh, thay phiên chạy ngang cắn một cái; đầu đàn hú cho bầy đánh dồn; con cuối bỏ chạy.
--   * Lợn rừng: húc thẳng, đâm vật cứng thì choáng; bị áp sát thì hất nanh đẩy người ra.
--   * Linh miêu: nấp trong bụi, vồ, rồi ở lại cào.
--   * Gấu: gầm dọa trước, lùi ra thì tha; tát rộng, dậm đất.
-- Mỗi đòn là một động tác (Act): đứng báo trước (ready), rồi ra đòn. Lúc lao thì từng khung hình so quãng vừa chạy với chỗ
-- người đứng, chạm mới trúng. Mỗi người chỉ dính một lần mỗi đòn, lăn né đúng lúc là qua luôn đòn đó.
-- `think` chạy theo nhịp nghĩ của EnemyService, `step` chạy mỗi khung hình khi đang làm động tác.
-- Logic thuần ở Shared/Systems/MonsterTactics, số ở Config/Monsters.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Monsters)
local EnemyTactics = require(ReplicatedStorage.Shared.Systems.EnemyTactics)
local MonsterTactics = require(ReplicatedStorage.Shared.Systems.MonsterTactics)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Shove = require(ReplicatedStorage.Shared.Core.Shove)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.Parent.Core.CombatService)
local Relocate = require(script.Parent.Parent.Core.Relocate)

-- Một bầy: các con sinh ra ở cùng một chỗ.
export type Pack = {
	total: number,
	left: number, -- còn sống, tính cả con chưa sinh vì chưa ai tới gần
	den: Vector3?, -- miệng ổ; nhóm trong rừng không có
}

type ActKind = "bite" | "charge" | "toss" | "howl" | "pounce" | "swipe" | "stomp" | "recover"
type Act = {
	kind: ActKind,
	dashing: boolean, -- false: đang đứng báo trước; true: đang lao
	endsAt: number, -- hết báo trước, hay hết giờ lao
	target: Model,
	dir: Vector3,
	length: number,
	speed: number,
	reach: number,
	from: Vector3,
	last: Vector3,
	hit: { [Model]: boolean }, -- đã qua người này, kể cả khi họ lăn né được
	struck: boolean, -- đã trúng ít nhất một người
	checkAt: number, -- lần đo kẹt kế tiếp
	checkSpan: number, -- cách lần đo trước bao lâu
	checkFrom: Vector3,
}

export type Mind = {
	pack: Pack?,
	act: Act?,
	turn: number, -- chiều đi vòng quanh mục tiêu
	turnedAt: number, -- lần đổi chiều gần nhất
	nextBite: number,
	lastBite: number,
	panicUntil: number,
	leader: Model?, -- đầu đàn vừa gọi con này
	cornered: boolean, -- con cuối bầy đã về tới ổ, hoặc không có ổ để chạy về
	nextHowl: number,
	nextToss: number,
	nextClaw: number,
	nextSwipe: number,
	nextStomp: number,
	ambush: boolean, -- linh miêu đang nấp
	mood: MonsterTactics.Mood,
	moodSince: number,
	provokedUntil: number,
}

export type Mode = "idle" | "investigate" | "combat" | "return"

-- Phần của Brain (EnemyService) mà module này dùng.
export type Body = {
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	def: Types.EnemyDef,
	home: Vector3,
	mode: Mode,
	target: Model?,
	lastCharge: number,
	mind: Mind?,
}

-- Việc EnemyService làm giúp.
export type Host = {
	all: () -> { Body },
	chase: (Body, Vector3) -> (), -- chạy theo đường đã tính
	hold: (Body) -> (), -- bỏ đường đang đi, đứng lại
	goHome: (Body) -> (),
	alert: (Body, Model, Vector3, number) -> (), -- cho con này vào đánh mục tiêu, nhớ dấu tới lúc cho trước
	speed: (Body, number) -> number, -- nhân hệ số trạng thái xấu
	solid: () -> RaycastParams, -- chỉ vật cứng của map
}

local MonsterBrain = {}

local host: Host
local random = Random.new()
local frenzy: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any -- mục tiêu đang bị bầy đánh dồn tới lúc nào

function MonsterBrain.setHost(value: Host)
	host = value
end

function MonsterBrain.newMind(pack: Pack?): Mind
	return {
		pack = pack,
		act = nil,
		turn = if random:NextNumber() < 0.5 then -1 else 1,
		turnedAt = -math.huge,
		nextBite = 0,
		lastBite = -math.huge,
		panicUntil = 0,
		leader = nil,
		cornered = false,
		nextHowl = 0,
		nextToss = 0,
		nextClaw = 0,
		nextSwipe = 0,
		nextStomp = 0,
		ambush = true,
		mood = "calm",
		moodSince = 0,
		provokedUntil = 0,
	}
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function gapTo(body: Body, position: Vector3): number
	return (flat(position) - flat(body.root.Position)).Magnitude
end

local function label(body: Body, name: string?)
	if body.model:GetAttribute(Attributes.EnemyAct) ~= name then
		body.model:SetAttribute(Attributes.EnemyAct, name)
	end
end

local function isWolf(body: Body): boolean
	return body.def.role == "wolf" or body.def.role == "alpha"
end

-- Bỏ động tác đang làm dở.
function MonsterBrain.cancel(body: Body)
	local mind = body.mind
	if mind and mind.act then
		mind.act = nil
		body.humanoid:MoveTo(body.root.Position)
	end
	label(body, nil)
end

-- Đang choáng (đâm vào cây, lựu đạn choáng) hay vừa tỉnh.
function MonsterBrain.stunned(body: Body, on: boolean)
	if body.mind == nil then
		return
	end
	if on then
		if body.model:GetAttribute(Attributes.EnemyAct) ~= "stunned" then
			MonsterBrain.cancel(body)
			label(body, "stunned")
		end
	elseif body.model:GetAttribute(Attributes.EnemyAct) == "stunned" then
		label(body, nil)
	end
end

-- Đang làm động tác: EnemyService không được ra lệnh đi chỗ khác.
function MonsterBrain.busy(body: Body): boolean
	return body.mind ~= nil and body.mind.act ~= nil
end

-- Tốc độ chạy theo tình trạng của con quái (gấu nổi điên khi yếu máu).
function MonsterBrain.speedMul(body: Body): number
	if body.def.role == "bear" and body.humanoid.Health <= body.def.health * Config.bear.rageAt then
		return Config.bear.rageMul
	end
	return 1
end

-- Gấu mặc kệ người ở ngoài tầm dọa khi chưa bị chọc. Con khác thấy là biết.
function MonsterBrain.notices(body: Body, distance: number, now: number): boolean
	local mind = body.mind
	if body.def.role ~= "bear" or mind == nil then
		return true
	end
	return mind.mood == "attack" or now < mind.provokedUntil or distance <= Config.bear.warn
end

-- Những ai đòn này có thể trúng: người chơi và lính (quái không làm hại nhau).
local function victims(body: Body): { { model: Model, at: Vector3 } }
	local list = {}
	for _, model in CombatService.combatants() do
		if CombatService.isTargetable(model) and CombatService.canDamage(body.model, model) then
			local root = model:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and math.abs(root.Position.Y - body.root.Position.Y) < 6 then
				table.insert(list, { model = model, at = root.Position })
			end
		end
	end
	return list
end

local function strike(
	body: Body,
	target: Model,
	damage: number,
	traits: { Types.StatusTrait }?
): CombatService.HitResult
	return CombatService.strike({
		target = target,
		source = body.model,
		baseDamage = damage,
		penTier = body.def.penTier or CombatConfig.monsterPenTier,
		zone = "body" :: Types.HitZone,
		weapon = body.def.id,
		statusTraits = traits,
	})
end

-- Đẩy lùi. Người chơi do máy của họ điều khiển nên gửi lệnh sang; lính thì đẩy ngay ở server.
local function push(target: Model, direction: Vector3)
	if not CombatService.isTargetable(target) then
		return
	end
	local player = Players:GetPlayerFromCharacter(target)
	if player then
		Relocate.mark(target, Config.toss.pushTime) -- cú hất do server ra lệnh, không phải người chơi tự chạy
		Net.event("Shove"):FireClient(player, direction, Config.toss.push, Config.toss.pushTime)
		return
	end
	local humanoid = CombatService.humanoidOf(target)
	local root = target:FindFirstChild("HumanoidRootPart")
	if humanoid and root and root:IsA("BasePart") then
		Shove.apply(humanoid, root, direction, Config.toss.push, Config.toss.pushTime)
	end
end

local function begin(body: Body, mind: Mind, kind: ActKind, ready: number, target: Model, now: number)
	host.hold(body)
	local at = body.root.Position
	mind.act = {
		kind = kind,
		dashing = false,
		endsAt = now + ready,
		target = target,
		dir = Vector3.zero,
		length = 0,
		speed = 0,
		reach = 0,
		from = at,
		last = at,
		hit = {},
		struck = false,
		checkAt = 0,
		checkSpan = 0,
		checkFrom = at,
	}
	label(body, if kind == "recover" then nil else kind .. "_ready")
end

local function recover(body: Body, mind: Mind, seconds: number, now: number)
	local act = mind.act
	if act then
		begin(body, mind, "recover", seconds, act.target, now)
	end
end

-- Quay dần về phía mục tiêu lúc đang báo trước.
local function aim(body: Body, position: Vector3, dt: number)
	local root = body.root
	local want = flat(position) - flat(root.Position)
	local look = flat(root.CFrame.LookVector)
	if want.Magnitude < 0.1 or look.Magnitude < 0.01 then
		return
	end
	local gap = MonsterTactics.angleGap(math.atan2(-look.X, -look.Z), math.atan2(-want.X, -want.Z))
	local most = math.rad(Config.turnSpeed) * dt
	if math.abs(gap) > 0.01 then
		root.CFrame *= CFrame.Angles(0, math.clamp(gap, -most, most), 0)
	end
end

local function launch(
	body: Body,
	act: Act,
	targetPos: Vector3,
	move: { speed: number, past: number, reach: number, maxTime: number },
	side: number,
	leap: number, -- phần tốc độ có ngay lúc bật đi; 0 là lấy đà từ đầu
	now: number
)
	local at = body.root.Position
	local dx, dz, length = MonsterTactics.dash(at.X, at.Z, targetPos.X, targetPos.Z, side, move.past)
	act.dashing = true
	act.dir = Vector3.new(dx, 0, dz)
	act.length = length
	act.speed = move.speed
	act.reach = move.reach
	act.endsAt = now + move.maxTime
	act.from = at
	act.last = at
	act.checkAt = now + Config.jam.first
	act.checkSpan = Config.jam.first
	act.checkFrom = at
	local speed = host.speed(body, move.speed)
	body.humanoid.WalkSpeed = speed
	body.humanoid:MoveTo(at + act.dir * 20)
	if leap > 0 then
		local rise = body.root.AssemblyLinearVelocity.Y
		body.root.AssemblyLinearVelocity = act.dir * speed * leap + Vector3.new(0, rise, 0)
	end
	label(body, act.kind)
end

local function endDash(body: Body, mind: Mind, act: Act, hard: boolean, now: number)
	body.humanoid:MoveTo(body.root.Position)
	if act.kind == "charge" then
		body.lastCharge = now
		if hard and not act.struck then
			-- Đâm vào cây, đá, tường: choáng tại chỗ, EnemyService ngừng nghĩ tới hết StunUntil.
			mind.act = nil
			body.model:SetAttribute("StunUntil", now + Config.charge.stun)
			label(body, "stunned")
			return
		end
		recover(body, mind, Config.charge.turn, now)
		return
	end
	if act.kind == "bite" then
		-- Chạy vượt qua rồi về vòng vây, không đứng lại.
		local rest = if body.def.role == "alpha" then Config.pack.leaderRest else Config.pack.rest
		mind.lastBite = now
		mind.nextBite = now + random:NextNumber(rest.min, rest.max)
		mind.act = nil
		label(body, nil)
		return
	end
	-- Linh miêu vồ xong thì bám đất dừng lại, không lướt đi theo đà.
	body.root.AssemblyLinearVelocity = Vector3.new(0, body.root.AssemblyLinearVelocity.Y, 0)
	recover(body, mind, 0.15, now)
end

-- Vật cứng ngay trước mũi trong quãng sắp chạy.
local function blockedAhead(body: Body, act: Act, distance: number): boolean
	local nose = body.root.Size.Z / 2
	local hit = workspace:Spherecast(body.root.Position, 0.6, act.dir * (nose + 0.6 + distance), host.solid())
	return hit ~= nil and math.abs(hit.Normal.Y) < 0.6
end

-- Đang áp sát một con quái khác hay một người: kẹt vì họ, không phải vì đâm vào cây đá.
local function touching(body: Body): boolean
	local own = body.root.Size.Z / 2
	for _, other in host.all() do
		if other ~= body and gapTo(body, other.root.Position) <= own + other.root.Size.Z / 2 + 1 then
			return true
		end
	end
	for _, one in victims(body) do
		if gapTo(body, one.at) <= own + 2 then
			return true
		end
	end
	return false
end

local function stepDash(body: Body, mind: Mind, act: Act, dt: number, now: number)
	local at = body.root.Position
	local nose = act.dir * (body.root.Size.Z / 2)
	for _, one in victims(body) do
		if
			not act.hit[one.model]
			and MonsterTactics.sweeps(
				act.last.X,
				act.last.Z,
				at.X + nose.X,
				at.Z + nose.Z,
				one.at.X,
				one.at.Z,
				act.reach
			)
		then
			act.hit[one.model] = true
			if strike(body, one.model, body.def.damage or 0, body.def.statusTraits).hit then
				act.struck = true
			end
		end
	end
	act.last = at
	local traveled = (flat(at) - flat(act.from)).Magnitude
	if blockedAhead(body, act, act.speed * dt) then
		endDash(body, mind, act, true, now)
		return
	end
	if now >= act.checkAt then
		-- Đứng ì dù đang lao: vướng một vật thấp mà tia không thấy (khúc gỗ, tảng đá).
		local moved = (flat(at) - flat(act.checkFrom)).Magnitude
		if MonsterTactics.jammed(moved, act.speed, now - act.checkAt + act.checkSpan) then
			endDash(body, mind, act, not touching(body), now)
			return
		end
		act.checkAt = now + Config.jam.every
		act.checkSpan = Config.jam.every
		act.checkFrom = at
	end
	local done = traveled >= act.length or now >= act.endsAt
	-- Lợn húc trúng hay linh miêu vồ trúng thì dừng lại ở đó; sói chạy vượt qua.
	if done or (act.kind ~= "bite" and act.struck) then
		endDash(body, mind, act, false, now)
		return
	end
	body.humanoid:MoveTo(at + act.dir * 20)
end

-- Đòn tại chỗ: tát và hất quét trước mặt, dậm đất trúng cả vòng quanh.
local function area(
	body: Body,
	reach: number,
	arc: number,
	damage: number,
	traits: { Types.StatusTrait }?,
	shove: boolean
)
	local at = body.root.Position
	local look = body.root.CFrame.LookVector
	for _, one in victims(body) do
		if MonsterTactics.inArc(at.X, at.Z, look.X, look.Z, one.at.X, one.at.Z, reach, arc) then
			local result = strike(body, one.model, damage, traits)
			local away = flat(one.at) - flat(at)
			if shove and result.hit and not result.killed then
				push(one.model, if away.Magnitude > 0.1 then away.Unit else flat(look).Unit)
			end
		end
	end
end

local STOMP_TRAITS: { Types.StatusTrait } = { { status = "stun", chance = 1 } }

-- Gọi mọi con sói trong tầm hú tới, cho bầy đánh dồn.
local function howled(body: Body, act: Act, now: number)
	local target = act.target
	if not CombatService.isTargetable(target) then
		return
	end
	frenzy[target] = now + Config.howl.frenzy
	local position = target:GetPivot().Position
	local range = body.def.callPackRange or 0
	for _, other in host.all() do
		local mind = other.mind
		if other == body or mind == nil or other.def.role ~= "wolf" then
			continue
		end
		if gapTo(other, body.root.Position) > range then
			continue
		end
		mind.leader = body.model
		if other.mode ~= "combat" or other.target ~= target then
			-- Nhớ dấu đủ lâu để chạy tới nơi.
			host.alert(other, target, position, now + gapTo(other, position) / other.def.runSpeed)
		end
	end
end

-- Mỗi khung hình, khi đang làm động tác.
function MonsterBrain.step(body: Body, dt: number, now: number)
	local mind = body.mind
	local act = if mind then mind.act else nil
	if mind == nil or act == nil then
		return
	end
	local target = act.target
	local root = target:FindFirstChild("HumanoidRootPart")
	local alive = CombatService.isTargetable(target) and root ~= nil and root:IsA("BasePart")
	if act.dashing then
		stepDash(body, mind, act, dt, now)
		return
	end
	local targetPos = if alive then (root :: BasePart).Position else body.root.Position + body.root.CFrame.LookVector
	if act.kind ~= "recover" and act.kind ~= "stomp" then
		aim(body, targetPos, dt)
	end
	if now < act.endsAt then
		return
	end
	if act.kind == "recover" then
		mind.act = nil
		label(body, nil)
		return
	end
	local onSpot = act.kind == "stomp" or act.kind == "swipe" -- đòn quanh mình: mục tiêu mất vẫn đánh xong
	if not alive and not onSpot then
		MonsterBrain.cancel(body)
		return
	end
	if act.kind == "bite" then
		launch(body, act, targetPos, Config.bite, Config.bite.side * mind.turn, 0, now)
	elseif act.kind == "charge" then
		launch(body, act, targetPos, Config.charge, 0, 0, now)
	elseif act.kind == "pounce" then
		launch(body, act, targetPos, Config.pounce, 0, Config.pounce.leap, now)
	elseif act.kind == "toss" then
		area(body, Config.toss.reach, Config.toss.arc, Config.toss.damage, nil, true)
		mind.nextToss = now + Config.toss.cooldown
		recover(body, mind, Config.recover, now)
	elseif act.kind == "swipe" then
		area(body, Config.swipe.reach, Config.swipe.arc, body.def.damage or 0, body.def.statusTraits, false)
		mind.nextSwipe = now + (body.def.attackCooldown or 1)
		recover(body, mind, Config.recover, now)
	elseif act.kind == "stomp" then
		area(body, Config.stomp.radius, 360, Config.stomp.damage, STOMP_TRAITS, false)
		mind.nextStomp = now + Config.stomp.cooldown
		recover(body, mind, Config.recover, now)
	elseif act.kind == "howl" then
		howled(body, act, now)
		recover(body, mind, 0.2, now)
	end
end

-- Không có tường, cây chắn giữa quái và điểm này.
local function laneClear(body: Body, position: Vector3): boolean
	local from = body.root.Position
	local to = Vector3.new(position.X, from.Y, position.Z)
	return workspace:Raycast(from, to - from, host.solid()) == nil
end

-- Đi thẳng tới một điểm gần, không tính đường.
local function walkTo(body: Body, position: Vector3, speed: number)
	host.hold(body)
	body.humanoid.WalkSpeed = host.speed(body, speed)
	body.humanoid:MoveTo(Vector3.new(position.X, body.root.Position.Y, position.Z))
end

-- Các con sói đang đánh cùng mục tiêu (không tính con đang hoảng hay đang chạy về ổ).
local function packOn(target: Model, now: number): { Body }
	local list: { Body } = {}
	for _, other in host.all() do
		local mind = other.mind
		if mind and isWolf(other) and other.mode == "combat" and other.target == target and now >= mind.panicUntil then
			table.insert(list, other)
		end
	end
	return list
end

-- Đi vòng quanh mục tiêu ở bán kính `radius`.
local function circle(body: Body, mind: Mind, targetPos: Vector3, radius: number, pack: { Body })
	local at = body.root.Position
	local distance = gapTo(body, targetPos)
	if distance > radius + Config.pack.slack + 4 then
		host.chase(body, targetPos)
		return
	end
	local angle = MonsterTactics.angleOf(targetPos.X, targetPos.Z, at.X, at.Z)
	local others: { number } = {}
	for _, other in pack do
		if other ~= body and not MonsterBrain.busy(other) then
			local p = other.root.Position
			table.insert(others, MonsterTactics.angleOf(targetPos.X, targetPos.Z, p.X, p.Z))
		end
	end
	local now = os.clock()
	if now - mind.turnedAt >= Config.pack.turnHold then
		local turn = MonsterTactics.ringTurn(angle, mind.turn, others, Config.pack.gapRatio)
		if turn ~= mind.turn then
			mind.turn = turn
			mind.turnedAt = now
		end
	end
	local x, z = MonsterTactics.ringPoint(targetPos.X, targetPos.Z, angle, mind.turn, Config.pack.stepAngle, radius)
	local point = Vector3.new(x, at.Y, z)
	if not laneClear(body, point) then
		mind.turn = -mind.turn -- vướng cây, tường: quay lại vòng chiều kia
		mind.turnedAt = now
		return
	end
	-- Lệch vòng nhiều thì chạy, đúng vòng rồi thì đi rình.
	local off = math.abs(distance - radius)
	walkTo(body, point, if off > 3 then body.def.runSpeed else body.def.walkSpeed * 1.4)
end

local function thinkWolf(body: Body, mind: Mind, target: Model, targetPos: Vector3, seen: boolean, now: number)
	local leader = body.def.role == "alpha"
	local pack = mind.pack
	if now < mind.panicUntil then
		-- Đầu đàn vừa chết: lùi ra xa, không lao vào.
		local away = flat(body.root.Position) - flat(targetPos)
		local left = Config.pack.panicRing - away.Magnitude
		if left > 2 then
			local straight = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
			for _, turn in Config.pack.panicTurns do
				local out = body.root.Position + CFrame.Angles(0, math.rad(turn), 0) * straight * math.min(left, 12)
				if laneClear(body, out) then
					walkTo(body, out, body.def.runSpeed)
					return
				end
			end
		end
		host.hold(body)
		return
	end
	if pack and not mind.cornered and MonsterTactics.flees(body.def.role, pack.total, pack.left) then
		local den = pack.den
		if den and gapTo(body, den) > Config.pack.denReach then
			label(body, "flee")
			host.chase(body, den)
			return
		end
		mind.cornered = true -- về tới ổ, hoặc không có ổ: quay lại đánh
		label(body, nil)
	end
	if not seen then
		host.chase(body, targetPos)
		return
	end
	local mates = packOn(target, now)
	if leader and now >= mind.nextHowl and #mates > 1 then
		mind.nextHowl = now + Config.howl.cooldown
		begin(body, mind, "howl", Config.howl.time, target, now)
		return
	end
	local ring = if leader and #mates > 1 then Config.pack.leaderRing else Config.pack.ring
	local biters: { MonsterTactics.Biter } = {}
	local active = 0
	for _, other in mates do
		local theirs = other.mind :: Mind
		if theirs.act and theirs.act.kind == "bite" then
			active += 1
		end
		local theirRing = if other.def.role == "alpha" and #mates > 1 then Config.pack.leaderRing else Config.pack.ring
		table.insert(biters, {
			id = other.model,
			ready = theirs.act == nil
				and now >= theirs.nextBite
				and gapTo(other, targetPos) <= theirRing + Config.pack.slack,
			last = theirs.lastBite,
		})
	end
	local slots = MonsterTactics.slots(#mates, (frenzy[target] or 0) > now, Config.pack)
	if active < slots and MonsterTactics.nextBiter(biters) == body.model then
		if laneClear(body, targetPos) then
			begin(body, mind, "bite", Config.bite.ready, target, now)
			return
		end
		mind.nextBite = now + 0.6 -- vướng: nhường lượt con khác
	end
	circle(body, mind, targetPos, ring, mates)
end

local function thinkBoar(body: Body, mind: Mind, target: Model, targetPos: Vector3, seen: boolean, now: number)
	local distance = gapTo(body, targetPos)
	if seen and distance <= Config.toss.range and now >= mind.nextToss then
		begin(body, mind, "toss", Config.toss.ready, target, now)
		return
	end
	local range = body.def.chargeRange
	if
		seen
		and range
		and EnemyTactics.canCharge(distance, range.min, range.max, now, body.lastCharge, body.def.chargeCooldown or 5)
		and laneClear(body, targetPos)
	then
		begin(body, mind, "charge", Config.charge.ready, target, now)
		return
	end
	host.chase(body, targetPos)
end

local function thinkLynx(body: Body, mind: Mind, target: Model, targetPos: Vector3, seen: boolean, now: number)
	local distance = gapTo(body, targetPos)
	if mind.ambush then
		if not seen or distance > Config.pounce.max then
			host.hold(body) -- nằm yên trong bụi chờ tới gần
			label(body, "hide")
			return
		end
		mind.ambush = false
		label(body, nil)
		if distance >= Config.pounce.min and laneClear(body, targetPos) then
			begin(body, mind, "pounce", Config.pounce.ready, target, now)
			return
		end
	end
	if seen and distance <= Config.claw.reach and now >= mind.nextClaw then
		mind.nextClaw = now + Config.claw.every
		strike(body, target, Config.claw.damage, nil)
	end
	if distance > Config.claw.reach * 0.7 then
		if distance < 10 and laneClear(body, targetPos) then
			walkTo(body, targetPos, body.def.runSpeed)
		else
			host.chase(body, targetPos)
		end
	else
		host.hold(body)
	end
end

local function thinkBear(body: Body, mind: Mind, target: Model, targetPos: Vector3, seen: boolean, now: number)
	-- Dọa hay tha tính theo chỗ người đang đứng thật, không theo chỗ thấy lần cuối: lùi khuất sau cây cũng là lùi ra.
	local distance = gapTo(body, target:GetPivot().Position)
	mind.mood, mind.moodSince =
		MonsterTactics.bearMood(mind.mood, mind.moodSince, distance, now, now < mind.provokedUntil, Config.bear)
	if mind.mood == "calm" then
		label(body, nil)
		host.goHome(body)
		return
	end
	if mind.mood == "warn" then
		label(body, "warn")
		host.hold(body)
		local at = body.root.Position
		if distance > 0.5 then
			body.root.CFrame = CFrame.lookAt(at, Vector3.new(targetPos.X, at.Y, targetPos.Z))
		end
		return
	end
	label(body, nil)
	if seen and distance <= Config.stomp.range and now >= mind.nextStomp then
		begin(body, mind, "stomp", Config.stomp.ready, target, now)
	elseif seen and distance <= Config.swipe.range then
		if now >= mind.nextSwipe then
			begin(body, mind, "swipe", Config.swipe.ready, target, now)
		else
			host.hold(body)
		end
	else
		host.chase(body, targetPos)
	end
end

-- Một lượt nghĩ khi đang đánh. `targetPos`: chỗ mục tiêu, hoặc chỗ thấy lần cuối khi `seen` là false.
function MonsterBrain.think(body: Body, target: Model, targetPos: Vector3, seen: boolean, now: number)
	local mind = body.mind
	if mind == nil or mind.act then
		return -- đang dở động tác: step lo
	end
	local role = body.def.role
	if role == "wolf" or role == "alpha" then
		thinkWolf(body, mind, target, targetPos, seen, now)
	elseif role == "boar" then
		thinkBoar(body, mind, target, targetPos, seen, now)
	elseif role == "lynx" then
		thinkLynx(body, mind, target, targetPos, seen, now)
	elseif role == "bear" then
		thinkBear(body, mind, target, targetPos, seen, now)
	end
end

-- Hết đánh: linh miêu về tới chỗ thì lại nấp.
function MonsterBrain.calm(body: Body)
	local mind = body.mind
	if mind == nil then
		return
	end
	MonsterBrain.cancel(body)
	mind.mood = "calm"
	mind.leader = nil
end

-- Linh miêu đang nấp thì nằm yên ở chỗ của nó, không đi lang thang, không đi xem tiếng súng.
function MonsterBrain.stays(body: Body): boolean
	return body.def.role == "lynx" and body.mind ~= nil and body.mind.ambush
end

function MonsterBrain.settle(body: Body)
	local mind = body.mind
	if mind and body.def.role == "lynx" then
		mind.ambush = true
		label(body, "hide")
	end
end

-- Vừa thấy mục tiêu hay vừa bị bắn: cả nhóm cùng chỗ vào đánh.
function MonsterBrain.rouse(body: Body, target: Model, position: Vector3, now: number)
	local mind = body.mind
	local pack = if mind then mind.pack else nil
	if pack == nil then
		return
	end
	for _, other in host.all() do
		if other ~= body and other.mind and other.mind.pack == pack and other.mode ~= "combat" then
			host.alert(other, target, position, now)
		end
	end
end

-- Bị thương.
function MonsterBrain.hurt(body: Body, now: number)
	local mind = body.mind
	if mind then
		mind.ambush = false
		mind.provokedUntil = now + Config.bear.provoked
	end
end

-- Trúng đầu lúc đang hú: ngắt tiếng hú.
function MonsterBrain.headshot(body: Body, now: number)
	local mind = body.mind
	if mind and mind.act and mind.act.kind == "howl" then
		recover(body, mind, Config.recover, now)
	end
end

-- Một con chết: bầy bớt một; đầu đàn chết thì các con còn lại hoảng lùi ra.
function MonsterBrain.died(body: Body, now: number)
	local mind = body.mind
	if mind == nil then
		return
	end
	local pack = mind.pack
	if pack then
		pack.left -= 1
	end
	if body.def.role ~= "alpha" then
		return
	end
	for _, other in host.all() do
		local theirs = other.mind
		if
			other ~= body
			and theirs
			and other.def.role == "wolf"
			and ((pack and theirs.pack == pack) or theirs.leader == body.model)
		then
			theirs.panicUntil = now + Config.pack.panicTime
			if theirs.act then
				MonsterBrain.cancel(other)
			end
		end
	end
	local target = body.target
	if target then
		frenzy[target] = nil
	end
end

return MonsterBrain
