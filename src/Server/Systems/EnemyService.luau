--!strict
-- Kẻ địch (bản giao phần 4, D-008; kế hoạch A5): lính cầm súng và năm con quái (GĐ5.6).
--   * Vùng nhìn giới hạn (50 stud, nón 90°, bị vật cản che); ban đêm lính nhìn ngắn đi, quái không.
--   * Nghe tiếng súng của người chơi trong bán kính độ ồn của khẩu súng (GunDef.noise, D-022; thiếu thì
--     Config.hearRange): đi tới gần chỗ phát ra, lệch tới 10 stud. Không nghe bước chân.
--   * Chưa thấy ai: lính đi tuần quanh chỗ đứng, quái lang thang quanh chỗ của nó.
--   * Thấy người chơi: quái đánh theo cách riêng của từng con (MonsterBrain); lính đứng giữ chỗ, gọi đồng bọn trong 30 stud, rồi bắn.
--   * Mất dấu 8 giây thì quay về. Không hồi sinh. Chết để lại xác (lục ở A6).
--   * Lính không hết đạn (câu hỏi 5). Lính và quái không đánh nhau (chừa khung ở CombatService.canDamage).
-- Khối tạm: lính là rig R15 một màu, quái là khối bốn chân (MonsterRig). Thông số: Data/Enemies (từng loại), Config/Enemies (hành vi).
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
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Enemies)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local EnemySense = require(ReplicatedStorage.Shared.Systems.EnemySense)
local EnemyTactics = require(ReplicatedStorage.Shared.Systems.EnemyTactics)
local Ground = require(ReplicatedStorage.Shared.Core.Ground)
local GroundConfig = require(ReplicatedStorage.Shared.Config.Movement).ground
local GroundSkirt = require(ReplicatedStorage.Shared.Core.GroundSkirt)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LiveGuns = require(ReplicatedStorage.Shared.Core.LiveGuns)
local Fsm = require(ReplicatedStorage.Shared.Core.Fsm)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local LootRoll = require(ReplicatedStorage.Shared.Core.LootRoll)
local MapRay = require(ReplicatedStorage.Shared.Core.MapRay)
local MonsterConfig = require(ReplicatedStorage.Shared.Config.Monsters)
local MonsterTactics = require(ReplicatedStorage.Shared.Systems.MonsterTactics)
local RaidMap = require(ReplicatedStorage.Shared.Core.RaidMap)
local SoldierGear = require(ReplicatedStorage.Shared.Systems.SoldierGear)
local VisionMath = require(ReplicatedStorage.Shared.Core.VisionMath)

local CombatService = require(script.Parent.Parent.Core.CombatService)
local ContainerService = require(script.Parent.Parent.Core.ContainerService)
local DeathCase = require(script.Parent.Parent.Core.DeathCase)
local Events = require(script.Parent.Parent.Core.Events)
local HazardService = require(script.Parent.Parent.Core.HazardService)
local HealthService = require(script.Parent.Parent.Core.HealthService)
local MapService = require(script.Parent.Parent.Core.MapService)
local MonsterBrain = require(script.Parent.MonsterBrain)
local MonsterRig = require(script.Parent.MonsterRig)
local Rig = require(script.Parent.Parent.Core.Rig)
local WeaponService = require(script.Parent.Parent.Core.WeaponService)

type Brain = {
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	def: Types.EnemyDef,
	home: Vector3,
	mode: MonsterBrain.Mode,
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
	-- GĐ5.1 (CX-024): chiến thuật nấp, bọc sườn, phản ứng bắn tỉa.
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
	mind: MonsterBrain.Mind?, -- quái: trạng thái của cách đánh riêng (MonsterBrain)
}

-- Vùng khói, lửa, lựu đạn sắp nổ do lõi giữ (HazardService); ở đây chỉ đọc để địch phản ứng (CX-024: mất tầm nhìn
-- qua khói, né lửa, tản tránh nổ).
local hazards = HazardService.all()

-- Gỡ kẹt (chạy thử MAP08 23/12: lính nặng ở P08 đứng ì hơn 20 giây trước tường nhà, đi thẳng vì không tính được
-- đường). TẠM: đứng nhích dưới STUCK_MOVE stud trong STUCK_TIME giây là kẹt: bước ngang một chút rồi tính lại đường.
local STUCK_TIME = 2
local STUCK_MOVE = 1
local SIDE_STEP_TIME = 0.8
local SIDE_STEP = 6
local HIGH_TIME = 0.3 -- TẠM: đứng trên đồ vật quá chừng này giây thì đưa về chỗ đứng dưới sàn gần nhất (để 1 giây thì địch đã đi quá xa chỗ cũ, đứng luôn trên lều)
local UP = Vector3.new(0, 1, 0)
local PATH_PROBE_UP, PATH_PROBE_DOWN = 2, 6 -- tia dò mặt đứng: từ trên điểm chừng này, xuống dưới điểm chừng này

local EnemyService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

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
	-- Linh miêu đang nấp thì chưa hiện gì, tới lúc sắp vồ mới hiện ! (D-194).
	local state: EnemyTactics.AlertState = if MonsterBrain.stays(brain)
		then "idle"
		else EnemyTactics.alertOf(brain.mode)
	if brain.alertSent ~= state then
		brain.alertSent = state
		brain.model:SetAttribute(Attributes.EnemyAlert, state)
	end
end

-- Nhân hệ số trạng thái xấu (gãy xương, StatusService đặt).
local function slowed(model: Model, speed: number): number
	local mul = model:GetAttribute(Attributes.StatusSpeedMul)
	return speed * (if type(mul) == "number" and mul > 0 then mul else 1)
end

-- Tốc độ chạy hay đi bộ lúc này.
local function speedOf(brain: Brain, run: boolean): number
	local base = if run then brain.def.runSpeed * MonsterBrain.speedMul(brain) else brain.def.walkSpeed
	return slowed(brain.model, base)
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
-- 1 đến 2 stud, đường ra cửa bị coi là nằm trên đồ vật và bị bỏ (đo ở Marlow Lake, 26/12).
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
	local angle = math.min(360, brain.def.visionAngle * brain.angleMul)
	-- Con nhìn được mọi phía (linh miêu rình) thì không có khe mù sau lưng. Quái đang đánh ai thì nghe và đánh hơi được
	-- người đó dù chạy vòng, quay lưng lại; vẫn mất dấu khi có vật cản che hoặc ra ngoài tầm.
	if
		brain.def.visionAngle >= 360
		or (brain.def.kind == "monster" and brain.mode == "combat" and brain.target == target)
	then
		angle = 360
	end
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

-- Mọi lần đổi chế độ AI đi qua đây: chỉ theo mũi tên của `EnemyTactics.modes`, rồi báo lên bus. Gọi lại đúng chế độ
-- đang có thì không tính là đổi. Trả về false khi không có mũi tên, chế độ giữ nguyên.
local function setMode(brain: Brain, to: MonsterBrain.Mode): boolean
	local from = brain.mode
	if from == to then
		return true
	end
	local change, reason = Fsm.change(EnemyTactics.modes, from, to, os.clock())
	if change == nil then
		Log.warn(`EnemyService: {brain.def.id} {reason}`)
		return false
	end
	brain.mode = to
	Events.emit(
		"StateChanged",
		{ machine = change.machine, subject = brain.model, from = from, to = to, at = change.at }
	)
	return true
end

local function enterCombat(brain: Brain, target: Model, position: Vector3, now: number)
	local wasCombat = brain.mode == "combat" and brain.target == target
	if not wasCombat then
		brain.flankFrom = nil
		brain.flankTarget = nil
		brain.peekAt = nil
		brain.peekPos = nil
		brain.coverPos = nil
	end
	setMode(brain, "combat")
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
		if other == caller or other.def.kind ~= "soldier" or other.mode == "combat" then
			continue
		end
		if (other.root.Position - caller.root.Position).Magnitude <= Config.callRange then
			setMode(other, "investigate")
			other.modeSince = now
			other.target = target
			other.lastSeen = now
			other.lastSeenPos = position
			syncAlert(other)
			setGoal(other, position, true)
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
		local assigned: EnemyTactics.SquadRole = EnemyTactics.assignSquadRole(b.def.role, #squad, flankers)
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
	MonsterBrain.calm(brain)
	setMode(brain, "return")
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
		MonsterBrain.stunned(brain, true)
		brain.humanoid:MoveTo(brain.root.Position)
		return
	end
	MonsterBrain.stunned(brain, false)
	keepLow(brain, now)
	-- Server giữ quyền điều khiển kẻ địch (chạy thử MAP08: lính kẹt tường đang do máy người chơi điều khiển; gắn
	-- giáp hay đổi khớp có thể trả quyền về tự động).
	if brain.root:CanSetNetworkOwnership() and brain.root:GetNetworkOwner() ~= nil then
		brain.root:SetNetworkOwner(nil)
	end

	-- Ưu tiên thoát khỏi vùng lửa / lựu đạn nổ rơi gần chân (CX-024).
	local escapePos = checkHazardEscape(brain)
	if escapePos and not MonsterBrain.busy(brain) then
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
				if MonsterBrain.notices(brain, d, now) then
					table.insert(candidates, { id = character, dist = d, isPlayer = true })
				end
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
				MonsterBrain.rouse(brain, seen, position, now)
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
			MonsterBrain.think(
				brain,
				target,
				if seen then targetPos else brain.lastSeenPos or targetPos,
				seen ~= nil,
				now
			)
			syncAlert(brain)
			return
		end

		-- Lính: chia vai động (cover/suppress vs flank 45°–75° khi >= 2 lính, CX-024).
		assignSquadRoles(target)
		local gun = if brain.def.weapon then LiveGuns.get(brain.def.weapon) else nil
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
			setMode(brain, "idle")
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
			setMode(brain, "idle")
			syncAlert(brain)
			MonsterBrain.settle(brain)
			brain.idleUntil = now + random:NextNumber(Config.idlePause.min, Config.idlePause.max)
		end
		return
	end

	-- Đi tuần hoặc lang thang: đứng nghỉ, rồi đi tới một điểm gần chỗ của mình. Linh miêu thì nằm yên trong bụi.
	if MonsterBrain.stays(brain) then
		return
	end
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
		if brain.mode == "combat" or MonsterBrain.stays(brain) then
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
			setMode(brain, "investigate")
			brain.modeSince = now
			brain.lastSeenPos = nil
			brain.lastSeen = now
			syncAlert(brain)
			setGoal(brain, Vector3.new(x, brain.root.Position.Y, z), true)
		end
	end
end

-- Bốc điều kiện rơi trang bị mỗi NPC đúng một lần. Bảng đồ chung vẫn bốc khi có người mở.
local function prepareLoot(brain: Brain, case: Model)
	ContainerService.prepareEnemyLoot(case)
	local gear: { Types.Stack } = {}
	if brain.def.kind == "soldier" then
		local keep = Config.corpseKeep
		for _, drop in LootRoll.split(SoldierGear.corpse(brain.def, keep, rand, randInt), Items.byId) do
			local item = Items.byId[drop.id]
			if item and item.kind == "gun" then
				drop.mag = 0
			end
			table.insert(gear, drop)
		end
		local function offer(zone: Types.HitZone, chance: number)
			local stack = CombatService.wornStack(brain.model, zone)
			if stack and SoldierGear.keeps(chance, rand) then
				table.insert(gear, stack)
			end
		end
		offer("body", keep.armor)
		offer("head", keep.helmet)
	end
	if #gear > 0 then
		ContainerService.addOnOpen(case, gear, "enemy equipment")
	end
	case:SetAttribute("LootTable", brain.def.loot)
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
	MonsterBrain.died(brain, os.clock())
	local at = groundAt(brain.root.Position)
	local forward = flat(model:GetPivot().LookVector)
	local pose = if forward.Magnitude > 0.1 then CFrame.lookAt(at, at + forward) else CFrame.new(at)
	local case = DeathCase.new()
	case:PivotTo(pose)
	case:SetAttribute("TitleKey", "container.death_case")
	prepareLoot(brain, case)
	model:Destroy()
	case.Parent = folder
	CollectionService:AddTag(case, "Container")
end

-- Bụi gần chỗ này nhất để linh miêu nấp, ưu tiên bụi đủ cao để che nó; không có thì nấp tại chỗ. Bụi có va chạm thì
-- đứng sát cạnh.
local bushes: { { at: Vector3, tall: boolean } } = {}
local function bushNear(position: Vector3): Vector3
	local best, bestDist, bestTall = position, MonsterConfig.bushSearch, false
	for _, bush in bushes do
		local gap = (flat(bush.at) - flat(position)).Magnitude
		if gap > MonsterConfig.bushSearch or (bestTall and not bush.tall) then
			continue
		end
		if gap < bestDist or (bush.tall and not bestTall) then
			best, bestDist, bestTall = bush.at, gap, bush.tall
		end
	end
	return best
end

-- Bụi cây của map dựng sẵn (mesh bush_a, bush_b, dương xỉ fern), chỉ lấy bụi mọc trên mặt đi được.
local function findBushes()
	table.clear(bushes)
	local floorY = RaidMap.get().floorY
	for _, root in MapRay.folders() do
		for _, item in root:GetDescendants() do
			if item:IsA("BasePart") and (string.match(item.Name, "^bush_") or string.match(item.Name, "^fern")) then
				local at = item.Position
				if math.abs(at.Y - item.Size.Y / 2 - floorY) < 1 then
					local beside = if item.CanCollide then math.max(item.Size.X, item.Size.Z) / 2 + 1.5 else 0
					table.insert(
						bushes,
						{ at = Vector3.new(at.X + beside, 0, at.Z), tall = item.Size.Y >= MonsterConfig.bushTall }
					)
				end
			end
		end
	end
end

local function spawnEnemy(def: Types.EnemyDef, position: Vector3, pack: MonsterBrain.Pack?)
	local color = def.bodyColor or { 120, 120, 120 }
	local facing = random:NextNumber() * math.pi * 2
	local cframe = CFrame.new(position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, facing, 0)
	local paint = Color3.fromRGB(color[1], color[2], color[3])
	local model = if def.kind == "monster"
		then MonsterRig.make(def, paint, cframe)
		else Rig.make(def.id, paint, def.scale, cframe)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		model:Destroy()
		return
	end
	HealthService.reset(humanoid, def.health, "spawn")
	humanoid.WalkSpeed = def.walkSpeed
	model:SetAttribute("EnemyId", def.id)
	model:SetAttribute(Attributes.EnemyFaction, def.kind)
	model:SetAttribute(Attributes.EnemyAlert, "idle")
	local rewardTier = def.rewardTier or "normal"
	model:SetAttribute(Attributes.RewardTier, rewardTier)
	model:SetAttribute(Attributes.RewardXp, def.rewardXp or EnemyTactics.rewardXp(rewardTier, Config.rewardXp))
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
		mind = if def.kind == "monster" then MonsterBrain.newMind(pack) else nil,
	}
	MonsterBrain.settle(brains[model])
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
type Pending = { def: Types.EnemyDef, position: Vector3, pack: MonsterBrain.Pack? }
local pending: { Pending } = {}

-- Chỗ quái của trận này: mỗi chỗ một loại (Config/Monsters.decks), mỗi con một chỗ đứng. Trả về số con.
type Lair = { key: string, points: { Vector3 } }
local function placeMonsters(lairs: { [string]: Lair }): number
	local spots: { MonsterTactics.Spot } = {}
	for name, lair in lairs do
		table.insert(spots, { key = lair.key, name = name, size = #lair.points })
	end
	local made = 0
	local looked = false
	local summary: { string } = {}
	for name, ids in MonsterTactics.deal(spots, MonsterConfig.decks, "forest", randInt) do
		local lair = lairs[name]
		local pack: MonsterBrain.Pack = {
			total = #ids,
			left = #ids,
			den = if lair.key == "den" then lair.points[1] else nil,
		}
		for index, id in ids do
			local position = lair.points[index]
			if id == Enemies.lynx then
				if not looked then
					looked = true
					findBushes()
				end
				position = bushNear(position)
			end
			table.insert(pending, { def = Enemies.byId[id], position = position, pack = pack })
			made += 1
		end
		if #ids > 0 then
			table.insert(summary, `{name} {#ids} {ids[1]}`)
		end
	end
	table.sort(summary)
	Log.info(`Quái: {table.concat(summary, ", ")}`)
	return made
end

local function spawnAll(map: Folder)
	local enemiesFolder = Rig.folder("Enemies")
	enemiesFolder:ClearAllChildren()
	folder = enemiesFolder
	table.clear(brains)
	table.clear(pending)
	HazardService.reset()
	local soldiers = 0
	local lairs: { [string]: Lair } = {}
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
			-- Map thử xám: vài chỗ đứng quanh mỗi dấu.
			local points: { Vector3 } = {}
			for i = 1, Config.monstersPerSpot do
				local angle = (i / Config.monstersPerSpot) * math.pi * 2
				table.insert(points, position + Vector3.new(math.cos(angle) * 3, 0, math.sin(angle) * 3))
			end
			lairs[`M{item:GetAttribute("index")}`] = { key = "forest", points = points }
		elseif item.Name == "MonsterAt" then
			-- Điểm địch theo tọa độ: mỗi dấu một chỗ đứng, các dấu cùng `site` là một bầy.
			local name, key = item:GetAttribute("site"), item:GetAttribute("key")
			local site = if type(name) == "string" then name else `{position.X},{position.Z}`
			local lair = lairs[site]
			if lair == nil then
				lair = { key = if type(key) == "string" then key else "forest", points = {} }
				lairs[site] = lair
			end
			table.insert(lair.points, position)
		end
	end
	local monsters = placeMonsters(lairs)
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
				spawnEnemy(spot.def, spot.position, spot.pack)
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

function EnemyService:Init()
	MonsterBrain.setHost({
		all = function(): { MonsterBrain.Body }
			local list: { MonsterBrain.Body } = {}
			for _, brain in brains do
				if brain.mind then
					table.insert(list, brain :: any)
				end
			end
			return list
		end,
		chase = function(body: MonsterBrain.Body, position: Vector3)
			chase(body :: any, position)
		end,
		hold = function(body: MonsterBrain.Body)
			stop(body :: any)
		end,
		goHome = function(body: MonsterBrain.Body)
			goHome(body :: any)
		end,
		alert = function(body: MonsterBrain.Body, target: Model, position: Vector3, seenAt: number)
			enterCombat(body :: any, target, position, seenAt)
		end,
		speed = function(body: MonsterBrain.Body, speed: number): number
			return slowed(body.model, speed)
		end,
		solid = solidParams,
	})
	MapService.onRaid(function(_, map: Folder)
		spawnAll(map)
	end)
end

function EnemyService:Start()
	WeaponService.onShot(onShot)
	-- Tiếng nổ của đồ ném: địch nghe như một phát súng ở chỗ nổ.
	Events.onStep("Explosion", function(info: { position: Vector3, source: Model?, radius: number })
		onShot(info.position, info.source, info.radius)
	end)
	-- Bị bắn từ ngoài tầm nhìn (>50 stud): lập tức chuyển !, tìm vật nấp chắn hướng đạn, gọi đồng đội 30 stud (CX-024).
	CombatService.onDamaged(function(target: Model, _amount: number, source: Model?)
		local brain = brains[target]
		if brain == nil or source == nil or not CombatService.isTargetable(source) then
			return
		end
		local now = os.clock()
		local sourcePos = source:GetPivot().Position
		local wasCombat = brain.mode == "combat"
		MonsterBrain.hurt(brain, now)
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
			MonsterBrain.rouse(brain, source, sourcePos, now)
		end
	end)
	CombatService.onHit(function(info: Types.HitInfo)
		local brain = brains[info.target]
		if brain and info.zone == "head" then
			MonsterBrain.headshot(brain, os.clock())
		end
	end)
	-- Động tác của quái (lao, báo trước, tát) chạy mỗi khung hình để chỗ chạm đúng với quãng vừa chạy.
	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		for _, brain in brains do
			if MonsterBrain.busy(brain) and CombatService.isTargetable(brain.model) then
				MonsterBrain.step(brain, dt, now)
			end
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
			HazardService.prune(now)
			local points = playerPoints()
			wakeSpots(points)
			for _, brain in brains do
				if brain.model.Parent and CombatService.isTargetable(brain.model) and not sleeping(brain, points) then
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
