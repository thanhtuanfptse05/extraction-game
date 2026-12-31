--!strict
-- Kẻ địch (bản giao phần 4, D-008; kế hoạch A5): một loại lính cầm súng, một loại quái hoang cắn.
--   * Vùng nhìn giới hạn (50 stud, nón 90°, bị vật cản che); ban đêm lính nhìn ngắn đi, quái không.
--   * Nghe tiếng súng của người chơi trong bán kính độ ồn của khẩu súng (GunDef.noise, D-022; thiếu thì
--     Config.hearRange): đi tới gần chỗ phát ra, lệch tới 10 stud. Không nghe bước chân.
--   * Chưa thấy ai: lính đi tuần quanh chỗ đứng, quái lang thang quanh chỗ của nó.
--   * Thấy người chơi: quái lao vào cắn; lính đứng giữ chỗ, gọi đồng bọn trong 30 stud, rồi bắn.
--   * Mất dấu 8 giây thì quay về. Không hồi sinh. Chết để lại xác (lục ở A6).
--   * Lính không hết đạn (câu hỏi 5). Lính và quái không đánh nhau (chừa khung ở CombatService.canDamage).
-- Khối xám tạm: rig R15 một màu. Thông số: Data/Enemies (từng loại), Config/Enemies (hành vi).
-- GĐ1.2 (D-019), D-104: mỗi người lính bốc một bộ giáp và đạn lúc sinh ra (Config.soldierOutfits), cấp càng cao
-- càng hiếm, ở trại nào cũng vậy. D-105: chết thì mỗi món đang mang (súng, đạn, giáp đã mòn, đồ y tế, đồ ăn) còn
-- lại trong xác theo tỷ lệ Config.corpseKeep; đồ bán trong balo của xác bốc theo bảng loot của Data/Enemies.
-- Map lớn (phiếu DM3): chỗ địch chỉ sinh kẻ địch khi có người chơi còn sống tới gần (Config.wakeRadius), và kẻ
-- địch đang nhàn mà mọi người chơi ở xa (Config.sleepRadius) thì đứng yên, không nghĩ. Kỹ thuật, không đổi luật.
-- Quái cắn đi qua giáp như đạn, với cấp xuyên của loại quái. Trạng thái xấu (GĐ1.4) đặt hệ số tốc độ, độ lệch.

local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CombatConfig = require(ReplicatedStorage.Shared.Config.Combat)
local Config = require(ReplicatedStorage.Shared.Config.Enemies)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local EnemySense = require(ReplicatedStorage.Shared.Util.EnemySense)
local EnemyTactics = require(ReplicatedStorage.Shared.Util.EnemyTactics)
local Ground = require(ReplicatedStorage.Shared.Util.Ground)
local GroundConfig = require(ReplicatedStorage.Shared.Config.Movement).ground
local GroundSkirt = require(ReplicatedStorage.Shared.Util.GroundSkirt)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LiveGuns = require(ReplicatedStorage.Shared.Util.LiveGuns)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local LootRoll = require(ReplicatedStorage.Shared.Util.LootRoll)
local MapRay = require(ReplicatedStorage.Shared.Util.MapRay)
local RaidMap = require(ReplicatedStorage.Shared.Util.RaidMap)
local SoldierGear = require(ReplicatedStorage.Shared.Util.SoldierGear)
local VisionMath = require(ReplicatedStorage.Shared.Util.VisionMath)

local CombatService = require(script.Parent.CombatService)
local ContainerService = require(script.Parent.ContainerService)
local DeathCase = require(script.Parent.DeathCase)
local MapService = require(script.Parent.MapService)
local Rig = require(script.Parent.Rig)
local WeaponService = require(script.Parent.WeaponService)

type Mode = "idle" | "investigate" | "combat" | "return"

type Down = {
	deadline: number,
	standing: CFrame,
	colliders: { BasePart },
	rescuer: Model?,
	since: number?,
}

type Brain = {
	down: Down?,
	lootPrepared: boolean?,
	droppedWeapon: string?,
	offeredArmor: boolean?,
	offeredHelmet: boolean?,
	disarmed: boolean?,
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	def: Types.EnemyDef,
	home: Vector3,
	mode: Mode,
	modeSince: number, -- os.clock lúc bắt đầu đi tới chỗ nghe tiếng động hay đi về (Config.walkTimeout)
	target: Model?,
	lastSeen: number,
	lastSeenPos: Vector3?,
	goal: Vector3?,
	waypoints: { Vector3 },
	waypointIndex: number,
	pathToken: number,
	idleUntil: number,
	lastAttack: number,
	sawSince: number?, -- lính: lúc bắt đầu thấy mục tiêu (quay người trước khi bắn)
	rangeMul: number, -- tầm nhìn riêng của con này so với số gốc
	angleMul: number, -- góc nhìn riêng của con này so với số gốc
	stuckFrom: Vector3?, -- chỗ đứng lúc bắt đầu đếm kẹt (đang có đích mà không nhích)
	stuckSince: number,
	sideStepUntil: number, -- đang bước né sang ngang tới lúc này (gỡ kẹt)
	skirt: GroundSkirt.Skirt, -- khối chặn quanh chân: không leo lên đồ vật, như người chơi
	ground: Vector3?, -- chỗ đứng hẳn trên sàn gần nhất
	highSince: number?, -- đang ở trên đồ vật từ lúc này
	asleep: boolean, -- đang ngủ vì mọi người chơi ở xa (gốc bị neo, không nghĩ)
	-- GĐ5.1 (CX-024): chiến thuật nấp, bọc sườn, phản ứng bắn tỉa và húc thẳng của Heo bọc giáp.
	alertSent: EnemyTactics.AlertState,
	squadRole: EnemyTactics.SquadRole,
	flankSide: number, -- -1 hoặc +1
	flankAngle: number, -- 45..75 độ
	coverPos: Vector3?,
	peekPos: Vector3?,
	peekAt: number?,
	flankFrom: Vector3?,
	flankTarget: Vector3?,
	coverCheckedAt: number,
	sniperFocusUntil: number,
	lastCharge: number,
	chargingUntil: number,
}

export type HazardKind = "smoke" | "fire" | "frag"
type Hazard = {
	id: number,
	kind: HazardKind,
	pos: Vector3,
	radius: number,
	expiresAt: number,
}

local hazards: { [number]: Hazard } = {}
local nextHazardId = 0

local function pruneHazards(now: number)
	for id, h in hazards do
		if now >= h.expiresAt then
			hazards[id] = nil
		end
	end
end

-- Gỡ kẹt (chạy thử MAP08 23/12: lính nặng ở P08 đứng ì hơn 20 giây trước tường nhà, đi thẳng vì không tính được
-- đường). TẠM: đứng nhích dưới STUCK_MOVE stud trong STUCK_TIME giây là kẹt: bước ngang một chút rồi tính lại đường.
local STUCK_TIME = 2
local STUCK_MOVE = 1
local SIDE_STEP_TIME = 0.8
local SIDE_STEP = 6
local HIGH_TIME = 0.3 -- TẠM: đứng trên đồ vật quá chừng này giây thì đưa về chỗ đứng dưới sàn gần nhất (để 1 giây thì địch đã đi quá xa chỗ cũ, đứng luôn trên lều)
local UP = Vector3.new(0, 1, 0)
local FALL_REACH = 5 -- xác ngã cần chừng này stud trống
local PATH_PROBE_UP, PATH_PROBE_DOWN = 2, 6 -- tia dò mặt đứng: từ trên điểm chừng này, xuống dưới điểm chừng này

local EnemyService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

-- Đăng ký vùng khói / lửa / lựu đạn nổ để kẻ địch phản ứng (CX-024: mất tầm nhìn qua khói, né lửa, tản tránh nổ).
function EnemyService.registerHazard(kind: HazardKind, pos: Vector3, radius: number, duration: number): number
	nextHazardId += 1
	local id = nextHazardId
	hazards[id] = {
		id = id,
		kind = kind,
		pos = pos,
		radius = radius,
		expiresAt = os.clock() + math.max(0.1, duration),
	}
	return id
end

function EnemyService.clearHazard(id: number)
	hazards[id] = nil
end

local brains: { [Model]: Brain } = {}
local random = Random.new()
local folder: Folder? = nil

local function rand(): number
	return random:NextNumber()
end

local function randInt(a: number, b: number): number
	return random:NextInteger(a, b)
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function vec(v: Vector3): Types.Size3
	return { x = v.X, y = v.Y, z = v.Z }
end

local function syncAlert(brain: Brain)
	local state = EnemyTactics.alertOf(brain.mode)
	if brain.alertSent ~= state then
		brain.alertSent = state
		brain.model:SetAttribute(Attributes.EnemyAlert, state)
	end
end

-- Tốc độ chạy hay đi bộ, nhân hệ số trạng thái xấu (gãy xương, StatusService đặt) và nhịp húc của Heo bọc giáp.
local function speedOf(brain: Brain, run: boolean): number
	local mul = brain.model:GetAttribute(Attributes.StatusSpeedMul)
	local base = if run then brain.def.runSpeed else brain.def.walkSpeed
	if run and os.clock() < brain.chargingUntil and brain.def.chargeSpeedMul then
		base *= brain.def.chargeSpeedMul
	end
	return base * (if type(mul) == "number" and mul > 0 then mul else 1)
end

-- Tia chỉ tính vật cứng của map.
local function solidParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = MapRay.folders()
	params.RespectCanCollide = true
	return params
end

-- Độ cao thật của mặt đứng dưới từng điểm của đường. Không dùng thẳng độ cao bộ tìm đường báo: trong nhà nó báo cao hơn sàn
-- 1 đến 2 stud, đường ra cửa bị coi là nằm trên đồ vật và bị bỏ (đo ở Map Test 1, 26/12).
local function standHeights(waypoints: { PathWaypoint }): { number }
	local params = solidParams()
	local floorY = RaidMap.get().floorY
	local heights: { number } = {}
	for _, waypoint in waypoints do
		local from = waypoint.Position + Vector3.new(0, PATH_PROBE_UP, 0)
		local hit = workspace:Raycast(from, Vector3.new(0, -PATH_PROBE_UP - PATH_PROBE_DOWN, 0), params)
		table.insert(heights, if hit then hit.Position.Y else floorY)
	end
	return heights
end

-- Tìm đường bằng bộ tìm đường của Roblox (map phẳng một tầng). Chạy nền, không chặn vòng nghĩ.
local function setGoal(brain: Brain, position: Vector3, run: boolean)
	if brain.down then
		return
	end
	brain.goal = position
	brain.humanoid.WalkSpeed = speedOf(brain, run)
	brain.pathToken += 1
	local token = brain.pathToken
	brain.waypoints = { position }
	brain.waypointIndex = 1
	task.spawn(function()
		-- Đứng sát tường thì bộ tìm đường với bán kính 2 hay báo không có đường: thử lại với bán kính nhỏ hơn.
		local path: Path? = nil
		for _, radius in { 2, 1 } do
			local attempt =
				PathfindingService:CreatePath({ AgentRadius = radius, AgentHeight = 5, AgentCanJump = false })
			local ok = pcall(function()
				attempt:ComputeAsync(brain.root.Position, position)
			end)
			if brain.pathToken ~= token then
				return
			end
			if ok and attempt.Status == Enum.PathStatus.Success then
				path = attempt
				break
			end
		end
		if path == nil then
			return
		end
		local waypoints = path:GetWaypoints()
		local kept, ends = Ground.lowPath(standHeights(waypoints), RaidMap.get().floorY, GroundConfig.limit)
		local points: { Vector3 } = {}
		for _, index in kept do
			table.insert(points, waypoints[index].Position)
		end
		if not ends then
			-- Đích nằm trên một đồ vật (điểm đi tuần bốc ngẫu nhiên): dừng ở cạnh nó.
			brain.goal = if #points > 0 then points[#points] else brain.root.Position
		end
		if #points > 1 then
			table.remove(points, 1) -- điểm đầu là chỗ đang đứng
		end
		brain.waypoints = points
		brain.waypointIndex = 1
	end)
end

local function stop(brain: Brain)
	brain.goal = nil
	brain.pathToken += 1
	brain.waypoints = {}
	brain.humanoid:MoveTo(brain.root.Position)
end

-- Kẹt: bước ngang (bên trái hay phải ngẫu nhiên) so với hướng tới đích, rồi tính lại đường.
local function unstick(brain: Brain, goal: Vector3, now: number)
	local gap = flat(goal) - flat(brain.root.Position)
	local toward = if gap.Magnitude > 0.1 then gap.Unit else Vector3.zAxis
	local side = toward:Cross(Vector3.yAxis)
	local sign = if random:NextNumber() < 0.5 then -1 else 1
	brain.humanoid:MoveTo(brain.root.Position + side * sign * SIDE_STEP - toward * 2)
	brain.sideStepUntil = now + SIDE_STEP_TIME
	brain.stuckFrom = nil
	local run = brain.humanoid.WalkSpeed > speedOf(brain, false) + 0.01
	task.delay(SIDE_STEP_TIME, function()
		if brain.goal == goal then
			setGoal(brain, goal, run)
		end
	end)
end

-- Đi tiếp theo đường đã tính. Trả về true khi đã tới đích.
local function follow(brain: Brain): boolean
	local goal = brain.goal
	if goal == nil then
		return true
	end
	if (flat(brain.root.Position) - flat(goal)).Magnitude < 3 then
		stop(brain)
		return true
	end
	local now = os.clock()
	if now < brain.sideStepUntil then
		return false -- đang bước né, để Humanoid đi hết bước
	end
	local here = flat(brain.root.Position)
	local from = brain.stuckFrom
	if from == nil or (here - from).Magnitude >= STUCK_MOVE then
		brain.stuckFrom = here
		brain.stuckSince = now
	elseif now - brain.stuckSince > STUCK_TIME then
		unstick(brain, goal, now)
		return false
	end
	local point = brain.waypoints[brain.waypointIndex]
	while point and (flat(brain.root.Position) - flat(point)).Magnitude < 2.5 do
		brain.waypointIndex += 1
		point = brain.waypoints[brain.waypointIndex]
	end
	brain.humanoid:MoveTo(point or goal)
	return false
end

-- Đuổi theo: đặt đích khi chưa có, hoặc khi đích cũ đã lệch xa chỗ cần tới.
local function chase(brain: Brain, position: Vector3)
	if (flat(brain.root.Position) - flat(position)).Magnitude < 3 then
		if brain.goal then
			stop(brain)
		end
		return -- đã tới nơi: đứng chờ, không tính đường lại mỗi lượt nghĩ
	end
	local goal = brain.goal
	if goal == nil or EnemySense.goalStale(goal.X, goal.Z, position.X, position.Z, Config.chaseDrift) then
		setGoal(brain, position, true)
	end
	follow(brain)
end

local function faceTowards(brain: Brain, position: Vector3)
	local from = brain.root.Position
	local to = Vector3.new(position.X, from.Y, position.Z)
	if (to - from).Magnitude > 0.1 then
		brain.root.CFrame = CFrame.lookAt(from, to)
	end
end

-- Tia nhìn có bị màn khói nào đang hoạt động chặn không (N5, CX-024).
local function smokeBlocks(a: Vector3, b: Vector3): boolean
	for _, h in hazards do
		if
			h.kind == "smoke"
			and EnemyTactics.segmentIntersectsSphere(a.X, a.Y, a.Z, b.X, b.Y, b.Z, h.pos.X, h.pos.Y, h.pos.Z, h.radius)
		then
			return true
		end
	end
	return false
end

-- Kẻ địch có thấy nhân vật này không: trong tầm, trong nón, không bị vật cản hay khói che (D-117: bỏ ban đêm).
local function canSee(brain: Brain, target: Model, now: number?): boolean
	local targetRoot = target:FindFirstChild("HumanoidRootPart")
	if targetRoot == nil or not targetRoot:IsA("BasePart") then
		return false
	end
	local clockNow = now or os.clock()
	local range = brain.def.visionRange * brain.rangeMul
	local angle = brain.def.visionAngle * brain.angleMul
	-- Đang phản ứng khi bị bắn tỉa từ ngoài tầm nhìn: tạm mở tầm nhìn về hướng bắn để bắn trả nếu thấy (CX-024).
	if clockNow < brain.sniperFocusUntil and brain.target == target then
		range = math.max(range, 120)
		angle = 360
	end
	local look = brain.root.CFrame.LookVector
	if not VisionMath.inCone(vec(brain.root.Position), vec(look), vec(targetRoot.Position), range, angle) then
		return false
	end
	local eye = brain.root.Position + Vector3.new(0, Config.eyeHeight, 0)
	if smokeBlocks(eye, targetRoot.Position) then
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	-- Không tính vật che là kẻ địch khác, hình nộm thử bắn, hay đồ vứt dưới đất (chúng không phải vật cản của map).
	local ignore: { Instance } = { brain.model }
	local enemiesFolder = folder
	if enemiesFolder then
		table.insert(ignore, enemiesFolder)
	end
	for _, name in { "Dummies", "GroundItems" } do
		local extra = workspace:FindFirstChild(name)
		if extra then
			table.insert(ignore, extra)
		end
	end
	params.FilterDescendantsInstances = ignore
	MapRay.apply(params) -- giới hạn vô hình của map không che tầm nhìn
	-- Tia tới gốc rồi tới đầu: núp sau vật nấp thấp vẫn bị thấy đầu (giống VisionController ở máy người chơi).
	local points: { Vector3 } = { targetRoot.Position }
	local head = target:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		table.insert(points, head.Position)
	end
	for _, point in points do
		local result = workspace:Raycast(eye, point - eye, params)
		if result == nil or result.Instance:IsDescendantOf(target) then
			return true
		end
	end
	return false
end

-- Tìm vị trí vật nấp thật trong vòng 12–20 stud chắn tia nhìn từ `threatPos` (CX-024).
local function findCoverPos(brain: Brain, threatPos: Vector3): Vector3?
	local params = solidParams()
	local origin = brain.root.Position
	local best: Vector3? = nil
	local bestDist = math.huge
	for _, dist in { Config.coverSearchMin, Config.coverSearchMax } do
		for _, angleDeg in { 90, -90, 120, -120, 150, -150, 60, -60 } do
			local cx, cz = EnemyTactics.coverProbePoint(origin.X, origin.Z, threatPos.X, threatPos.Z, angleDeg, dist)
			local candidate = Vector3.new(cx, origin.Y, cz)
			local eye = candidate + Vector3.new(0, Config.eyeHeight, 0)
			local threatEye = threatPos + Vector3.new(0, Config.eyeHeight, 0)
			-- Có vật cản chắn giữa candidate và threatPos, đồng thời đường đi thẳng từ lính không đâm tường ngay lập tức.
			local blocked = workspace:Raycast(eye, threatEye - eye, params) ~= nil
			if blocked and not workspace:Raycast(origin, candidate - origin, params) then
				local d = (flat(candidate) - flat(origin)).Magnitude
				if d < bestDist then
					best, bestDist = candidate, d
				end
			end
		end
	end
	return best
end

-- Kiểm phản ứng né vùng lửa hoặc tản chạy tránh lựu đạn nổ rơi gần chân (<10 stud, CX-024).
local function checkHazardEscape(brain: Brain): Vector3?
	local pos = brain.root.Position
	for _, h in hazards do
		local dist = (flat(pos) - flat(h.pos)).Magnitude
		if h.kind == "fire" and dist <= h.radius + Config.fireDodgeMargin then
			local ex, ez =
				EnemyTactics.escapePoint(pos.X, pos.Z, h.pos.X, h.pos.Z, h.radius + Config.fireDodgeMargin + 2)
			return Vector3.new(ex, pos.Y, ez)
		elseif h.kind == "frag" and brain.def.kind == "soldier" and dist <= Config.grenadeDodgeRadius then
			local ex, ez = EnemyTactics.escapePoint(
				pos.X,
				pos.Z,
				h.pos.X,
				h.pos.Z,
				math.max(h.radius, Config.grenadeDodgeRadius) + 3
			)
			return Vector3.new(ex, pos.Y, ez)
		end
	end
	return nil
end

local function playerTargets(): { Model }
	local result: { Model } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		-- Người gục coi như đã chết với địch (D-102, Tuán làm rõ 23/12).
		if character and CombatService.isTargetable(character) then
			table.insert(result, character)
		end
	end
	return result
end

local function enterCombat(brain: Brain, target: Model, position: Vector3, now: number)
	if brain.down then
		return
	end
	local wasCombat = brain.mode == "combat" and brain.target == target
	if not wasCombat then
		brain.flankFrom = nil
		brain.flankTarget = nil
		brain.peekAt = nil
		brain.peekPos = nil
		brain.coverPos = nil
	end
	brain.mode = "combat"
	brain.target = target
	brain.lastSeen = now
	brain.lastSeenPos = position
	if not wasCombat then
		brain.sawSince = now
	end
	syncAlert(brain)
end

-- Lính gọi đồng bọn gần đó tới chỗ thấy mục tiêu; đồng thời phân vai nấp/bọc sườn động.
local function callAllies(caller: Brain, target: Model, position: Vector3, now: number)
	for _, other in brains do
		if other == caller or other.def.kind ~= "soldier" or other.down or other.mode == "combat" then
			continue
		end
		if (other.root.Position - caller.root.Position).Magnitude <= Config.callRange then
			other.mode = "investigate"
			other.modeSince = now
			other.target = target
			other.lastSeen = now
			other.lastSeenPos = position
			syncAlert(other)
			setGoal(other, position, true)
		end
	end
end

-- Thú đầu đàn (alpha) gọi bầy quái gần đó (30 stud, TẠM) cùng lao vào chiến đấu (CX-024).
local function callPack(caller: Brain, target: Model, position: Vector3, now: number)
	local packRange = caller.def.callPackRange
	if packRange == nil or packRange <= 0 then
		return
	end
	for _, other in brains do
		if other == caller or other.def.kind ~= "monster" or other.mode == "combat" then
			continue
		end
		if (other.root.Position - caller.root.Position).Magnitude <= packRange then
			enterCombat(other, target, position, now)
		end
	end
end

local function assignSquadRoles(target: Model)
	local squad: { Brain } = {}
	for _, b in brains do
		if b.def.kind == "soldier" and b.mode == "combat" and b.target == target then
			table.insert(squad, b)
		end
	end
	-- CX-024: ưu tiên trinh sát trước khi phân vai, không phụ thuộc thứ tự duyệt brains.
	table.sort(squad, function(a, b)
		return a.def.role == "scout" and b.def.role ~= "scout"
	end)
	local flankers = 0
	for _, b in squad do
		local assigned = EnemyTactics.assignSquadRole(b.def.role, #squad, flankers)
		if b.squadRole ~= assigned then
			b.flankFrom = nil
			b.peekAt = nil
			b.peekPos = nil
		end
		b.squadRole = assigned
		if assigned == "flank" then
			b.coverPos = nil
			flankers += 1
		end
	end
end

local function goHome(brain: Brain)
	brain.mode = "return"
	brain.modeSince = os.clock()
	brain.target = nil
	brain.sawSince = nil
	brain.coverPos = nil
	brain.squadRole = "cover"
	syncAlert(brain)
	setGoal(brain, brain.home, false)
end

local function wanderPoint(brain: Brain): Vector3
	local radius = if brain.def.kind == "monster" then Config.wanderRadius else Config.patrolRadius
	local x, z = EnemySense.offsetPoint(brain.home.X, brain.home.Z, radius, random:NextNumber(), random:NextNumber())
	return Vector3.new(x, brain.home.Y, z)
end

-- Bị đẩy lên trên đồ vật (đồng bọn chen, mép dốc): quá HIGH_TIME giây thì về chỗ đứng dưới sàn gần nhất.
local function keepLow(brain: Brain, now: number)
	local root = brain.root
	local at = root.Position
	local feet = Ground.feet(at.Y, root.Size.Y, brain.humanoid.HipHeight, RaidMap.get().floorY)
	if feet <= GroundConfig.limit then
		brain.highSince = nil
		if feet <= GroundConfig.step then
			brain.ground = at
		end
		return
	end
	local since = brain.highSince or now
	brain.highSince = since
	local ground = brain.ground
	if ground and now - since > HIGH_TIME and (flat(at) - flat(ground)).Magnitude <= GroundConfig.teleport then
		root.CFrame = root.CFrame.Rotation + ground
		root.AssemblyLinearVelocity = Vector3.zero
		brain.highSince = nil
		-- Đừng đi tiếp vào đúng chỗ vừa trèo lên, nếu không cứ lên rồi bị kéo về (thấy như giật): đang đi tuần thì nghỉ rồi
		-- chọn điểm khác, đang có việc thì bước né rồi tính lại đường.
		local goal = brain.goal
		if goal and brain.mode == "idle" then
			stop(brain)
			brain.idleUntil = now + random:NextNumber(Config.idlePause.min, Config.idlePause.max)
		elseif goal then
			unstick(brain, goal, now)
		end
	end
end

-- Khi khuất sau vật nấp, quay về chỗ vừa nhìn thấy mục tiêu để ló bắn.
local function useCover(brain: Brain, now: number)
	local cover = brain.coverPos
	if not cover then
		return
	end
	local peek = brain.peekPos
	if peek and not brain.peekAt and (flat(brain.root.Position) - flat(cover)).Magnitude < 3 then
		brain.peekAt = now + Config.coverRest
	end
	local at = brain.peekAt
	if peek and at and now >= at then
		if now < at + Config.coverPeekBurst then
			chase(brain, peek)
			return
		end
		brain.peekAt = nil
	end
	chase(brain, cover)
end

local function think(brain: Brain, now: number)
	if (brain.model:GetAttribute("StunUntil") or 0) > now then
		brain.humanoid:MoveTo(brain.root.Position)
		return
	end
	keepLow(brain, now)
	-- Server giữ quyền điều khiển kẻ địch (chạy thử MAP08: lính kẹt tường đang do máy người chơi điều khiển; gắn
	-- giáp hay đổi khớp có thể trả quyền về tự động).
	if brain.root:CanSetNetworkOwnership() and brain.root:GetNetworkOwner() ~= nil then
		brain.root:SetNetworkOwner(nil)
	end

	-- Ưu tiên thoát khỏi vùng lửa / lựu đạn nổ rơi gần chân (CX-024).
	local escapePos = checkHazardEscape(brain)
	if escapePos then
		setGoal(brain, escapePos, true)
		follow(brain)
		return
	end

	-- Luật Lính–Quái (CX-024): nếu đang giao chiến với phe địch khác còn sống & còn theo dấu, đánh xong trước;
	-- khi chọn mục tiêu mới luôn ưu tiên người chơi.
	local currentTarget = brain.target
	local currentIsOpposing = currentTarget ~= nil
		and CombatService.sideOf(currentTarget) == "enemy"
		and currentTarget:GetAttribute(Attributes.EnemyFaction) ~= brain.def.kind
	local finishDuel = EnemyTactics.shouldFinishCurrentDuel(
		brain.mode == "combat" and currentTarget ~= nil,
		currentTarget ~= nil and CombatService.isTargetable(currentTarget),
		currentIsOpposing,
		not EnemySense.lostTrack(now, brain.lastSeen, Config.loseTrackTime)
	)

	local seen: Model? = nil
	if finishDuel and currentTarget then
		if canSee(brain, currentTarget, now) then
			seen = currentTarget
		end
	else
		local candidates: { EnemyTactics.TargetCandidate } = {}
		for _, character in playerTargets() do
			if canSee(brain, character, now) then
				local d = (character:GetPivot().Position - brain.root.Position).Magnitude
				table.insert(candidates, { id = character, dist = d, isPlayer = true })
			end
		end
		-- Lính & Quái đánh nhau hạn chế ở cự ly gần (factionAggroRange) khi không thấy người chơi.
		if #candidates == 0 then
			for otherModel, otherBrain in brains do
				if otherBrain.def.kind ~= brain.def.kind and CombatService.isTargetable(otherModel) then
					local d = (otherBrain.root.Position - brain.root.Position).Magnitude
					if d <= Config.factionAggroRange and canSee(brain, otherModel, now) then
						table.insert(candidates, { id = otherModel, dist = d, isPlayer = false })
					end
				end
			end
		end
		local chosen = EnemyTactics.pickTarget(candidates, Config.factionAggroRange)
		if chosen then
			seen = chosen.id :: Model
		end
	end

	if seen then
		local position = seen:GetPivot().Position
		local first = brain.mode ~= "combat"
		enterCombat(brain, seen, position, now)
		if first then
			if brain.def.kind == "soldier" then
				stop(brain)
				callAllies(brain, seen, position, now)
				assignSquadRoles(seen)
			elseif brain.def.kind == "monster" then
				callPack(brain, seen, position, now)
			end
		end
	end

	if brain.mode == "combat" then
		local target = brain.target
		if target == nil or not CombatService.isTargetable(target) then
			goHome(brain)
			return
		end
		if EnemySense.lostTrack(now, brain.lastSeen, Config.loseTrackTime) then
			goHome(brain)
			return
		end
		local targetPos = target:GetPivot().Position
		if brain.def.kind == "monster" then
			local chasePoint = if seen then targetPos else brain.lastSeenPos or targetPos
			local distance = (flat(targetPos) - flat(brain.root.Position)).Magnitude
			-- Heo rừng bọc giáp: lao húc thẳng ở cự ly 12–18 stud (CX-024).
			local cr = brain.def.chargeRange
			if
				seen
				and cr
				and EnemyTactics.canCharge(
					distance,
					cr.min,
					cr.max,
					now,
					brain.lastCharge,
					brain.def.chargeCooldown or 6
				)
			then
				brain.lastCharge = now
				brain.chargingUntil = now + 1.5
				brain.humanoid.WalkSpeed = speedOf(brain, true)
				brain.humanoid:MoveTo(targetPos)
			elseif seen and distance <= brain.def.attackRange * 2 then
				brain.humanoid.WalkSpeed = speedOf(brain, true)
				brain.goal = nil
				brain.pathToken += 1
				brain.humanoid:MoveTo(chasePoint)
			else
				chase(brain, chasePoint)
			end
			if seen and distance <= brain.def.attackRange then
				if now - brain.lastAttack >= (brain.def.attackCooldown or 1) then
					brain.lastAttack = now
					CombatService.strike({
						target = target,
						source = brain.model,
						baseDamage = brain.def.damage or 0,
						penTier = brain.def.penTier or CombatConfig.monsterPenTier,
						zone = "body" :: Types.HitZone,
						weapon = brain.def.id,
						statusTraits = brain.def.statusTraits,
					})
				end
			end
			return
		end

		-- Lính: chia vai động (cover/suppress vs flank 45°–75° khi >= 2 lính, CX-024).
		assignSquadRoles(target)
		local gun = if brain.def.weapon and not brain.disarmed then LiveGuns.get(brain.def.weapon) else nil
		if seen and gun then
			-- Đổi CFrame sau MoveTo sẽ ngắt lệnh di chuyển của Humanoid.
			faceTowards(brain, targetPos)
			local distance = (targetPos - brain.root.Position).Magnitude
			if brain.squadRole == "flank" and distance > 12 then
				-- Giữ hướng tiếp cận ban đầu để không chạy vòng tròn quanh mục tiêu đứng yên.
				if
					not brain.flankFrom
					or not brain.flankTarget
					or (brain.flankTarget - targetPos).Magnitude > Config.chaseDrift
				then
					brain.flankTarget = targetPos
					brain.flankFrom = brain.root.Position
				end
				local origin = brain.flankFrom or brain.root.Position
				local fx, fz = EnemyTactics.flankPoint(
					origin.X,
					origin.Z,
					targetPos.X,
					targetPos.Z,
					brain.flankSide,
					brain.flankAngle,
					math.min(Config.flankStandOff, brain.def.attackRange * 0.75)
				)
				chase(brain, Vector3.new(fx, brain.root.Position.Y, fz))
			elseif distance > brain.def.attackRange then
				chase(brain, targetPos)
				return
			else
				-- Tìm vật nấp thật gần nhất (12–20 stud) mỗi 4 giây nếu chưa có vật nấp.
				if brain.coverPos == nil and now - brain.coverCheckedAt >= 4 then
					brain.coverCheckedAt = now
					brain.coverPos = findCoverPos(brain, targetPos)
					brain.peekPos = brain.root.Position
					brain.peekAt = nil
					if brain.coverPos then
						setGoal(brain, brain.coverPos, true)
					end
				end
				if brain.coverPos then
					useCover(brain, now)
				else
					stop(brain)
				end
			end
			local ready = now - (brain.sawSince or now) >= Config.soldierFaceTime
			if ready and now - brain.lastAttack >= (brain.def.fireInterval or 0.3) then
				brain.lastAttack = now
				local head = brain.model:FindFirstChild("Head")
				local eye = if head and head:IsA("BasePart") then head.Position else brain.root.Position
				local muzzle = eye + brain.root.CFrame.LookVector
				local origin = if WeaponService.wallBetween(eye, muzzle) then eye else muzzle
				local aimPart = target:FindFirstChild("UpperTorso") or target:FindFirstChild("HumanoidRootPart")
				local aimAt = if aimPart and aimPart:IsA("BasePart") then aimPart.Position else targetPos
				WeaponService.enemyFire(
					brain.model,
					origin,
					aimAt - origin,
					gun,
					brain.def.spreadExtra or 0,
					brain.def.ammo
				)
			end
		elseif brain.coverPos and brain.peekPos then
			useCover(brain, now)
		elseif brain.coverPos and now < brain.sniperFocusUntil then
			-- Đang nấp sau khi bị bắn tỉa từ xa: giữ vật nấp và hướng quan sát về nguồn bắn (CX-024).
			if (flat(brain.root.Position) - flat(brain.coverPos)).Magnitude > 3 then
				follow(brain)
			else
				stop(brain)
				if brain.lastSeenPos then
					faceTowards(brain, brain.lastSeenPos)
				end
			end
		elseif brain.lastSeenPos then
			chase(brain, brain.lastSeenPos :: Vector3)
		end
		return
	end

	if brain.mode == "investigate" then
		if follow(brain) then
			brain.mode = "idle"
			syncAlert(brain)
			brain.idleUntil = now + random:NextNumber(Config.idlePause.min, Config.idlePause.max)
		end
		if
			(brain.lastSeenPos and EnemySense.lostTrack(now, brain.lastSeen, Config.loseTrackTime))
			or (brain.mode == "investigate" and EnemySense.lostTrack(now, brain.modeSince, Config.walkTimeout))
		then
			goHome(brain)
		end
		return
	end

	if brain.mode == "return" then
		local tired = EnemySense.lostTrack(now, brain.modeSince, Config.walkTimeout)
		if tired then
			stop(brain) -- không về được tới chỗ: đứng nghỉ tại đây, lần đi tuần sau lại hướng về chỗ của mình
		end
		if tired or follow(brain) then
			brain.mode = "idle"
			syncAlert(brain)
			brain.idleUntil = now + random:NextNumber(Config.idlePause.min, Config.idlePause.max)
		end
		return
	end

	-- Đi tuần hoặc lang thang: đứng nghỉ, rồi đi tới một điểm gần chỗ của mình.
	if brain.goal then
		if follow(brain) then
			brain.idleUntil = now + random:NextNumber(Config.idlePause.min, Config.idlePause.max)
		end
	elseif now >= brain.idleUntil then
		setGoal(brain, wanderPoint(brain), false)
	end
end

-- Nghe tiếng súng của người chơi.
local function onShot(position: Vector3, shooter: Model?, noise: number?)
	if CombatService.sideOf(shooter) ~= "player" then
		return
	end
	local now = os.clock()
	for _, brain in brains do
		if brain.down or brain.mode == "combat" then
			continue
		end
		local dx, dz = position.X - brain.root.Position.X, position.Z - brain.root.Position.Z
		if EnemySense.hears(dx, dz, if noise and noise > 0 then noise else Config.hearRange) then
			local x, z = EnemySense.offsetPoint(
				position.X,
				position.Z,
				Config.hearOffset,
				random:NextNumber(),
				random:NextNumber()
			)
			brain.mode = "investigate"
			brain.modeSince = now
			brain.lastSeenPos = nil
			brain.lastSeen = now
			syncAlert(brain)
			setGoal(brain, Vector3.new(x, brain.root.Position.Y, z), true)
		end
	end
end

-- Hướng trống nhất quanh xác để ngã (phẳng, dài 1), và khoảng trống theo hướng đó.
local function fallWay(root: BasePart): (Vector3, number)
	local params = solidParams()
	local back = -flat(root.CFrame.LookVector)
	back = if back.Magnitude > 0.1 then back.Unit else Vector3.zAxis
	local side = back:Cross(Vector3.yAxis)
	local best, room = back, -1
	for _, way in { back, side, -side, -back } do
		local hit = workspace:Raycast(root.Position, way * FALL_REACH, params)
		local free = if hit then hit.Distance else FALL_REACH
		if free > room then
			best, room = way, free
		end
	end
	return best, room
end

-- Xác vẫn đứng (chết lúc còn giữ thăng bằng, tựa tường): đặt nằm ngửa trên mặt đất, đầu về hướng `way`.
local function layDown(model: Model, root: BasePart, way: Vector3, room: number)
	local at = root.Position
	local hit = workspace:Raycast(at, Vector3.new(0, -PATH_PROBE_DOWN, 0), solidParams())
	local ground = if hit then hit.Position.Y else RaidMap.get().floorY
	local center = at + way * math.clamp(room - 3, 0, 2)
	local offset = root.CFrame:ToObjectSpace(model:GetPivot())
	model:PivotTo(
		CFrame.fromMatrix(Vector3.new(center.X, ground + root.Size.Z / 2, center.Z), UP:Cross(way), way, -Vector3.yAxis)
			* offset
	)
end

-- Bốc điều kiện rơi trang bị mỗi NPC đúng một lần. Bảng đồ chung vẫn bốc khi có người mở.
local function prepareLoot(brain: Brain)
	if brain.lootPrepared then
		return
	end
	brain.lootPrepared = true
	local model = brain.model
	ContainerService.prepareEnemyLoot(model)
	local gear: { Types.Stack } = {}
	if brain.def.kind == "soldier" then
		local keep = Config.corpseKeep
		for _, drop in LootRoll.split(SoldierGear.corpse(brain.def, keep, rand, randInt), Items.byId) do
			local item = Items.byId[drop.id]
			if item and item.kind == "gun" then
				drop.mag = 0
				brain.droppedWeapon = drop.uid
			end
			table.insert(gear, drop)
		end
		local function offer(zone: Types.HitZone, chance: number)
			local stack = CombatService.wornStack(model, zone)
			if stack and SoldierGear.keeps(chance, rand) then
				table.insert(gear, stack)
				if zone == "body" then
					brain.offeredArmor = true
				else
					brain.offeredHelmet = true
				end
			end
		end
		offer("body", keep.armor)
		offer("head", keep.helmet)
	end
	if #gear > 0 then
		ContainerService.addOnOpen(model, gear, "enemy equipment")
	end
	model:SetAttribute("LootTable", brain.def.loot)
	model:SetAttribute(
		"TitleKey",
		if brain.def.kind == "soldier" then "container.soldier_body" else "container.monster_body"
	)
end

local function updateLootWear(brain: Brain)
	local items = ContainerService.enemyLootItems(brain.model)
	if not items then
		return
	end
	for _, zone in { "body" :: Types.HitZone, "head" :: Types.HitZone } do
		local worn = CombatService.wornStack(brain.model, zone)
		if worn then
			for _, item in items do
				if item.uid == worn.uid then
					item.durability = worn.durability
				end
			end
		end
	end
end

local function groundAt(at: Vector3): Vector3
	local hit = workspace:Raycast(at + UP * PATH_PROBE_UP, -UP * (PATH_PROBE_UP + PATH_PROBE_DOWN), solidParams())
	return Vector3.new(at.X, if hit then hit.Position.Y else RaidMap.get().floorY, at.Z)
end

local function makeCase(brain: Brain)
	local model = brain.model
	if brains[model] ~= brain then
		return
	end
	brains[model] = nil
	prepareLoot(brain)
	updateLootWear(brain)
	local standing = if brain.down then brain.down.standing else model:GetPivot()
	local at = groundAt(brain.root.Position)
	local forward = flat(standing.LookVector)
	local pose = if forward.Magnitude > 0.1 then CFrame.lookAt(at, at + forward) else CFrame.new(at)
	local case = DeathCase.new()
	case:PivotTo(pose)
	case:SetAttribute("TitleKey", "container.death_case")
	ContainerService.moveEnemyLoot(model, case)
	model:Destroy()
	case.Parent = folder
	CollectionService:AddTag(case, "Container")
end

local function allyDistance(brain: Brain, ally: Brain): number
	if
		ally == brain
		or ally.def.kind ~= brain.def.kind
		or not CombatService.isTargetable(ally.model)
		or (brain.home - ally.home).Magnitude > Config.rescue.allyRange
	then
		return math.huge
	end
	local delta = brain.root.Position - ally.root.Position
	if math.abs(delta.Y) > Config.rescue.reach then
		return math.huge
	end
	return flat(delta).Magnitude
end

local function canBeRescued(brain: Brain): boolean
	for _, ally in brains do
		if allyDistance(brain, ally) <= Config.rescue.allyRange then
			return true
		end
	end
	return false
end

local function tryDown(model: Model): boolean
	local brain = brains[model]
	if not brain or brain.down or not canBeRescued(brain) then
		return false
	end
	stop(brain)
	prepareLoot(brain)
	updateLootWear(brain)
	local colliders: { BasePart } = {}
	local standing = model:GetPivot()
	local way, room = fallWay(brain.root)
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") and item.CanCollide then
			table.insert(colliders, item)
			item.CanCollide = false
		end
	end
	brain.root.Anchored = true
	layDown(model, brain.root, way, room)
	brain.down = { deadline = os.clock() + Config.rescue.downSeconds, standing = standing, colliders = colliders }
	model:SetAttribute(Attributes.Downed, true)
	CollectionService:AddTag(model, "Container")
	return true
end

local function findStack(items: { Types.Stack }, uid: string): Types.Stack?
	for _, item in items do
		if item.uid == uid then
			return item
		end
	end
	return nil
end

local function recover(brain: Brain, down: Down)
	ContainerService.suspendEnemyLoot(brain.model)
	local items = ContainerService.enemyLootItems(brain.model)
	if items then
		for _, zone in { "body" :: Types.HitZone, "head" :: Types.HitZone } do
			local worn = CombatService.wornStack(brain.model, zone)
			local offered = if zone == "body" then brain.offeredArmor else brain.offeredHelmet
			if worn and offered and not findStack(items, worn.uid) then
				CombatService.wear(brain.model, zone, nil)
			end
		end
		local uid = brain.droppedWeapon
		if uid and not findStack(items, uid) then
			brain.disarmed = true
		end
	end
	local ground = groundAt(brain.root.Position)
	local height = brain.humanoid.HipHeight + brain.root.Size.Y / 2
	brain.model:PivotTo(CFrame.new(ground + UP * height) * down.standing.Rotation)
	for _, part in down.colliders do
		if part.Parent then
			part.CanCollide = true
		end
	end
	brain.down = nil
	brain.asleep = false
	brain.humanoid.Health = math.max(1, brain.humanoid.MaxHealth * Config.rescue.healthFraction)
	brain.model:SetAttribute(Attributes.Downed, nil)
	brain.root.Anchored = false
	brain.root:SetNetworkOwner(nil)
end

local function updateRescues(now: number): { [Model]: boolean }
	local assigned: { [Model]: boolean } = {}
	for _, brain in brains do
		local down = brain.down
		if not down then
			continue
		end
		if now >= down.deadline then
			makeCase(brain)
			continue
		end
		local helper = if down.rescuer then brains[down.rescuer] else nil
		if helper and (assigned[helper.model] or allyDistance(brain, helper) > Config.rescue.allyRange) then
			helper = nil
		end
		if not helper then
			local nearest = Config.rescue.allyRange
			for _, ally in brains do
				local distance = allyDistance(brain, ally)
				if not assigned[ally.model] and distance <= nearest then
					helper, nearest = ally, distance
				end
			end
		end
		local chosen = if helper then helper.model else nil
		if chosen ~= down.rescuer then
			down.rescuer = chosen
			down.since = nil
		end
		if helper then
			assigned[helper.model] = true
			if helper.asleep then
				helper.asleep = false
				helper.root.Anchored = false
				helper.root:SetNetworkOwner(nil)
			end
			local delta = brain.root.Position - helper.root.Position
			if
				allyDistance(brain, helper) <= Config.rescue.reach
				and workspace:Raycast(helper.root.Position, delta, solidParams()) == nil
			then
				stop(helper)
				down.since = down.since or now
				if now - down.since >= Config.rescue.holdSeconds then
					recover(brain, down)
				end
			else
				down.since = nil
				chase(helper, brain.root.Position)
			end
		end
	end
	return assigned
end

local function spawnEnemy(def: Types.EnemyDef, position: Vector3)
	local color = def.bodyColor or { 120, 120, 120 }
	local facing = random:NextNumber() * math.pi * 2
	local cframe = CFrame.new(position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, facing, 0)
	local model = Rig.make(def.id, Color3.fromRGB(color[1], color[2], color[3]), def.scale, cframe)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		model:Destroy()
		return
	end
	humanoid.MaxHealth = def.health
	humanoid.Health = def.health
	humanoid.WalkSpeed = def.walkSpeed
	model:SetAttribute("EnemyId", def.id)
	model:SetAttribute(Attributes.EnemyFaction, def.kind)
	model:SetAttribute(Attributes.EnemyAlert, "idle")
	local rewardTier = def.rewardTier or "normal"
	model:SetAttribute(Attributes.RewardTier, rewardTier)
	model:SetAttribute(Attributes.RewardXp, EnemyTactics.rewardXp(rewardTier, Config.rewardXp))
	if def.isBoss then
		model:SetAttribute(Attributes.IsBoss, true)
	end
	CombatService.register(model, "enemy")
	-- Giáp của lính (bản ghi mới, độ bền đầy) và lớp vỏ thân vĩnh viễn của quái (D-019, CX-024).
	local gear: { { zone: Types.HitZone, id: string? } } = {
		{ zone = "body" :: Types.HitZone, id = def.armor },
		{ zone = "head" :: Types.HitZone, id = def.helmet },
	}
	for _, entry in gear do
		local item = if entry.id then Items.byId[entry.id] else nil
		if item then
			CombatService.wear(model, entry.zone, Inventory.newStack(item, 1))
			if entry.zone == "body" and item.rank then
				model:SetAttribute(Attributes.EnemyArmorTier, item.rank)
			end
		end
	end
	if def.shellTier and def.shellTier > 0 then
		CombatService.wearShell(model, def.shellTier, def.id)
		model:SetAttribute(Attributes.EnemyShellTier, def.shellTier)
	elseif def.hide then
		CombatService.wearHide(model, def.hide, def.id)
		model:SetAttribute(Attributes.EnemyShellTier, def.hide.tier)
	end
	model.Parent = folder
	local skirt = GroundSkirt.new(model, root)
	GroundSkirt.fit(skirt, root, humanoid.HipHeight, GroundConfig.step)
	root:SetNetworkOwner(nil)
	brains[model] = {
		model = model,
		humanoid = humanoid,
		root = root,
		def = def,
		home = position,
		mode = "idle",
		modeSince = 0,
		target = nil,
		lastSeen = -math.huge,
		lastSeenPos = nil,
		goal = nil,
		waypoints = {},
		waypointIndex = 1,
		pathToken = 0,
		idleUntil = os.clock() + random:NextNumber(0, Config.idlePause.max),
		lastAttack = -math.huge,
		sawSince = nil,
		rangeMul = EnemySense.variance(Config.visionRangeSpread, random:NextNumber()),
		angleMul = EnemySense.variance(Config.visionAngleSpread, random:NextNumber()),
		stuckFrom = nil,
		stuckSince = 0,
		sideStepUntil = 0,
		skirt = skirt,
		ground = nil,
		highSince = nil,
		asleep = false,
		alertSent = "idle",
		squadRole = "cover",
		flankSide = if random:NextNumber() < 0.5 then -1 else 1,
		flankAngle = random:NextNumber(Config.flankAngleMin, Config.flankAngleMax),
		coverPos = nil,
		coverCheckedAt = -math.huge,
		sniperFocusUntil = 0,
		lastCharge = -math.huge,
		chargingUntil = 0,
	}
	model:SetAttribute("VisionRangeMul", brains[model].rangeMul)
	model:SetAttribute("VisionAngleMul", brains[model].angleMul)
	humanoid.Died:Connect(function()
		local brain = brains[model]
		if brain then
			makeCase(brain)
		end
	end)
end

-- Chỗ địch chưa sinh kẻ địch (chờ người chơi tới gần).
type Pending = { def: Types.EnemyDef, position: Vector3 }
local pending: { Pending } = {}

local function pickMonsterDef(): Types.EnemyDef
	local total = 0
	for _, entry in Config.monsterWeights do
		total += entry.weight
	end
	local left = rand() * total
	for _, entry in Config.monsterWeights do
		left -= entry.weight
		if left < 0 then
			return Enemies.byId[entry.enemy]
		end
	end
	return Enemies.byId[Enemies.monster]
end

local function spawnAll(map: Folder)
	local enemiesFolder = Rig.folder("Enemies")
	enemiesFolder:ClearAllChildren()
	folder = enemiesFolder
	table.clear(brains)
	table.clear(pending)
	table.clear(hazards)
	local soldiers, monsters = 0, 0
	local worn: { [string]: number } = {} -- giáp thân đã bốc, chỉ để ghi log
	for _, item in map:GetDescendants() do
		if not item:IsA("BasePart") then
			continue
		end
		local position = Vector3.new(item.Position.X, 0, item.Position.Z)
		if item.Name == "SoldierSpot" then
			local outfit = SoldierGear.pick(Config.soldierOutfits, rand)
			local def: Types.EnemyDef
			if outfit.armor == "gear_armor_t1" and rand() < Config.scoutSwapChance then
				def = Enemies.byId[Enemies.scoutSoldier]
			else
				def = SoldierGear.dress(Enemies.byId[outfit.enemy], outfit)
			end
			table.insert(pending, { def = def, position = position })
			soldiers += 1
			local armor = outfit.armor or "không giáp"
			worn[armor] = (worn[armor] or 0) + 1
		elseif item.Name == "MonsterSpot" then
			for i = 1, Config.monstersPerSpot do
				local angle = (i / Config.monstersPerSpot) * math.pi * 2
				local offset = Vector3.new(math.cos(angle) * 3, 0, math.sin(angle) * 3)
				table.insert(pending, { def = pickMonsterDef(), position = position + offset })
				monsters += 1
			end
		elseif item.Name == "MonsterAt" then
			-- Điểm địch theo tọa độ: mỗi điểm đánh dấu một con quái.
			table.insert(pending, { def = pickMonsterDef(), position = position })
			monsters += 1
		end
	end
	local counts: { string } = {}
	for _, outfit in Config.soldierOutfits do
		local armor = outfit.armor or "không giáp"
		table.insert(counts, `{armor} {worn[armor] or 0}`)
	end
	Log.info(
		`Kẻ địch: {soldiers} lính ({table.concat(counts, ", ")}), {monsters} quái (sinh khi người chơi tới gần {Config.wakeRadius} stud)`
	)
end

-- Vị trí (x, z) của các người chơi còn sống.
local function playerPoints(): { { x: number, z: number } }
	local points: { { x: number, z: number } } = {}
	for _, character in playerTargets() do
		local position = character:GetPivot().Position
		table.insert(points, { x = position.X, z = position.Z })
	end
	return points
end

-- Sinh kẻ địch ở các chỗ đang có người chơi tới gần, mỗi nhịp nhiều nhất Config.wakePerTick con.
local function wakeSpots(points: { { x: number, z: number } })
	if #pending == 0 or #points == 0 then
		return
	end
	local made = 0
	for index = #pending, 1, -1 do
		local spot = pending[index]
		if EnemySense.nearAny(spot.position.X, spot.position.Z, points, Config.wakeRadius) then
			table.remove(pending, index)
			-- Một con dựng lỗi không được làm dừng vòng nghĩ của mọi con khác.
			local ok, err = pcall(function()
				spawnEnemy(spot.def, spot.position)
			end)
			if not ok then
				Log.warn(`EnemyService: không dựng được {spot.def.id}: {err}`)
			end
			made += 1
			if made >= Config.wakePerTick then
				return
			end
		end
	end
end

-- Kẻ địch đang nhàn mà mọi người chơi ở xa thì ngủ: đứng yên (neo gốc), không nghĩ. Trả về true khi đang ngủ.
local function sleeping(brain: Brain, points: { { x: number, z: number } }): boolean
	local position = brain.root.Position
	local far = brain.mode == "idle" and not EnemySense.nearAny(position.X, position.Z, points, Config.sleepRadius)
	if far ~= brain.asleep then
		brain.asleep = far
		if far then
			stop(brain)
		end
		brain.root.Anchored = far
	end
	return far
end

function EnemyService.explosion(pos: Vector3, source: Model?, radius: number)
	onShot(pos, source, radius)
end

function EnemyService:Init()
	MapService.onRaid(function(_, map: Folder)
		spawnAll(map)
	end)
end

function EnemyService:Start()
	CombatService.setEnemyLethalGuard(tryDown)
	WeaponService.onShot(onShot)
	-- Bị bắn từ ngoài tầm nhìn (>50 stud): lập tức chuyển !, tìm vật nấp chắn hướng đạn, gọi đồng đội 30 stud (CX-024).
	CombatService.onDamaged(function(target: Model, _amount: number, source: Model?)
		local brain = brains[target]
		if brain == nil or source == nil or not CombatService.isTargetable(source) then
			return
		end
		local now = os.clock()
		local sourcePos = source:GetPivot().Position
		local wasCombat = brain.mode == "combat"
		enterCombat(brain, source, sourcePos, now)
		brain.sniperFocusUntil = now + Config.sniperFocusTime
		if brain.def.kind == "soldier" then
			if not wasCombat then
				callAllies(brain, source, sourcePos, now)
				assignSquadRoles(source)
			end
			local cover = findCoverPos(brain, sourcePos)
			if cover then
				brain.coverPos = cover
				brain.peekPos = nil
				brain.peekAt = nil
				brain.coverCheckedAt = now
				setGoal(brain, cover, true)
			end
		elseif brain.def.kind == "monster" and not wasCombat then
			callPack(brain, source, sourcePos, now)
		end
	end)
	CombatService.onKilled(function(model: Model)
		local brain = brains[model]
		if brain then
			makeCase(brain)
		end
	end)
	task.spawn(function()
		while true do
			local now = os.clock()
			pruneHazards(now)
			local points = playerPoints()
			wakeSpots(points)
			local rescuing = updateRescues(now)
			for _, brain in brains do
				if
					brain.model.Parent
					and CombatService.isTargetable(brain.model)
					and not rescuing[brain.model]
					and not sleeping(brain, points)
				then
					local ok, err = pcall(function()
						think(brain, now)
					end)
					if not ok then
						Log.warn(`EnemyService: {brain.model.Name} lỗi khi nghĩ: {err}`)
					end
				end
			end
			task.wait(Config.thinkInterval)
		end
	end)
end

return EnemyService
