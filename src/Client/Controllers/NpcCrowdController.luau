--!strict
-- Người ngoại cảnh của căn cứ (D-217, phiếu docs/demos/GD4-npc-ngoai-canh.md): dân cư, người bán trang trí, lính gác.
--   * Chỗ đứng và tuyến: Data/NpcCrowdPlaces. Mẫu `npc_<mã>` do NpcModelService nạp; chưa có mẫu thì người đó không hiện.
--   * Mỗi máy chỉ dựng người ở gần camera (Config/NpcCrowd.view), máy cảm ứng và máy đặt đồ họa thấp dựng ít hơn.
--   * Người đi lại tính theo giờ server, nên mọi máy thấy họ ở cùng một chỗ mà không gửi gì qua mạng.
--   * Kiểu người nào tải xong ảnh bề mặt rồi mới dựng. Kiểu mới gặp lần đầu thì gần như trong suốt thêm một lúc, rồi mọi
--     người đều hiện rõ dần: để không thấy người màu xám hay thiếu đầu, thiếu tay.
--   * Chỉ để nhìn: không va chạm, không phím F.
--   * Chỗ đứng đo trên sảnh 16B đã xếp quầy theo D-213, nên chờ thấy khối NPC có TalkRange rồi mới chạy.

local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Assets = require(ReplicatedStorage.Shared.Contracts.Assets)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local NpcCrowd = require(ReplicatedStorage.Shared.Config.NpcCrowd)
local NpcCrowdParts = require(ReplicatedStorage.Shared.Models.NpcCrowdParts)
local NpcCrowdPick = require(ReplicatedStorage.Shared.Util.NpcCrowdPick)
local NpcCrowdPlaces = require(ReplicatedStorage.Shared.Data.NpcCrowdPlaces)
local NpcIdle = require(ReplicatedStorage.Shared.Util.NpcIdle)
local NpcRig = require(ReplicatedStorage.Shared.Util.NpcRig)
local NpcWalk = require(ReplicatedStorage.Shared.Util.NpcWalk)
local Npcs = require(ReplicatedStorage.Shared.Config.Npcs)

type Body = { model: Model, pieces: { NpcRig.Piece } }
type Person = {
	id: string,
	kind: string,
	position: Vector3, -- chỗ chân theo bảng; người đi lại thì cập nhật dần
	yaw: number,
	offset: number, -- giây lệch nhau giữa các người
	floor: number?, -- mặt sàn đo được
	rise: number, -- độ dốc đo được theo hướng đi, độ
	ground: number, -- cao độ chân đang đứng, đuổi dần theo mặt sàn
	slope: number, -- độ dốc đang dùng, đuổi dần theo `rise`
	probedFrom: Vector3,
	walker: NpcWalk.Walker?,
	at: NpcWalk.Place?, -- của khung hình này, khi là người đi lại
	body: Body?,
	feet: NpcWalk.Feet,
	ghost: number, -- độ trong suốt đang dùng, 0 là hiện rõ
	placed: boolean, -- đã đặt vào chỗ đứng từ lúc hiện ra
}

local NpcCrowdController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local people: { Person } = {}
local shown: { [number]: boolean } = {}
local spare: { [string]: { Body } } = {} -- người vừa khuất để dành dùng lại, khỏi chép mẫu lần nữa
local folder: Folder
local models: Instance
local groundParams = RaycastParams.new()
local pickedAt = 0
local warmed: { [string]: number } = {} -- kiểu người: đã nằm trong khung nhìn bao nhiêu giây
local clock: number? = nil -- giờ chung để tính chỗ người đi lại
local textures: { [string]: boolean } = {} -- kiểu người: false là đang tải ảnh bề mặt, true là xong

local function add(id: string, position: Vector3, yaw: number, walker: NpcWalk.Walker?)
	table.insert(people, {
		id = id,
		kind = NpcCrowd.kind(id),
		position = position,
		yaw = yaw,
		offset = #people * 1.7,
		floor = nil,
		rise = 0,
		ground = position.Y,
		slope = 0,
		probedFrom = position,
		walker = walker,
		at = nil,
		body = nil,
		feet = NpcWalk.feet(),
		ghost = 0,
		placed = false,
	})
end

local function build()
	for _, stand in NpcCrowdPlaces.stands do
		add(stand.id, Vector3.new(stand.x, stand.y, stand.z), stand.yaw, nil)
	end
	for _, walk in NpcCrowdPlaces.walks do
		local route = NpcWalk.route(walk.points, walk.speed, walk.stops, walk.rest)
		for _, who in walk.walkers do
			local walker = NpcWalk.walker(route, who.share, who.side)
			local start = NpcWalk.place(walker, 0)
			add(who.id, Vector3.new(start.x, walk.y, start.z), start.yaw, walker)
		end
		task.wait() -- đo một tuyến mất vài mili giây: chia ra nhiều khung hình
	end
end

-- Máy yếu: đang chơi cảm ứng, hoặc người chơi tự đặt đồ họa ở mấy mức thấp nhất.
local function view(): NpcCrowdPick.View
	if InputMode.touchOnly() then
		return NpcCrowd.view.light
	end
	local level = UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
	if level >= 1 and level <= NpcCrowd.view.lightQuality then
		return NpcCrowd.view.light
	end
	return NpcCrowd.view.full
end

-- Mặt sàn ở một chỗ. Chỉ nhận chỗ gần cao độ trong bảng, để không ai đứng lên thùng hàng hay mái che.
local function floorAt(at: Vector3): number?
	local slack = NpcCrowd.view.groundSlack
	local hit = Workspace:Raycast(at + Vector3.new(0, slack, 0), Vector3.new(0, -2 * slack, 0), groundParams)
	return if hit then hit.Position.Y else nil
end

local function probe(person: Person)
	person.probedFrom = person.position
	local walker, at = person.walker, person.at
	if walker == nil or at == nil then
		person.floor = floorAt(person.position) or person.position.Y
		return
	end
	-- Người nâng hạ dần nên luôn chậm hơn mặt sàn một chút: dò lệch lên trước đúng chừng đó thì vừa khớp.
	local ahead = CFrame.Angles(0, math.rad(person.yaw), 0).LookVector
	local lead = walker.route.speed * at.moving / NpcCrowd.view.settle + NpcCrowd.view.probeStep / 2
	local reach = NpcCrowd.view.probeReach
	local front = floorAt(person.position + ahead * (lead + reach))
	local back = floorAt(person.position + ahead * (lead - reach))
	if front and back then
		person.floor = (front + back) / 2
		person.rise = math.deg(math.atan2(front - back, 2 * reach))
	else
		person.floor = front or back or person.position.Y
		person.rise = 0
	end
end

-- Ảnh bề mặt của một kiểu người đã có trên máy chưa; chưa thì bắt đầu tải.
local function textured(id: string, template: Instance): boolean
	local state = textures[id]
	if state == nil then
		textures[id] = false
		task.delay(NpcCrowd.view.texturePatience, function()
			textures[id] = true
		end)
		task.spawn(function()
			ContentProvider:PreloadAsync({ template })
			textures[id] = true
		end)
	end
	return textures[id]
end

local function ghost(person: Person, body: Body, amount: number)
	person.ghost = amount
	for _, piece in body.pieces do
		piece.part.LocalTransparencyModifier = amount
	end
end

-- Cho một người hiện rõ dần, khi kiểu người đó đã được vẽ thử đủ lâu.
local function reveal(person: Person, body: Body, camera: Camera, dt: number)
	local seen = warmed[person.id] or 0
	if seen < NpcCrowd.view.warm then
		local _, inside = camera:WorldToViewportPoint(person.position + Vector3.new(0, 2, 0))
		if inside then
			warmed[person.id] = seen + dt
		end
		return
	end
	ghost(person, body, math.max(0, person.ghost - dt / NpcCrowd.view.fade))
end

local function show(person: Person): boolean
	local parts = NpcCrowdParts[person.id]
	local stock = spare[person.id]
	local body: Body
	if stock and #stock > 0 then
		body = table.remove(stock) :: Body
	else
		local template = models:FindFirstChild(`npc_{person.id}`)
		if template == nil or not NpcRig.ready(template, parts) or not textured(person.id, template) then
			return false
		end
		local model, pieces = NpcRig.clone(template :: Model, parts)
		body = { model = model, pieces = pieces }
	end
	person.body = body
	person.feet = NpcWalk.feet()
	person.placed = false
	ghost(person, body, NpcCrowd.view.warmGhost)
	return true
end

local function hide(person: Person)
	local body = person.body
	if body == nil then
		return
	end
	person.body = nil
	body.model.Parent = nil
	local stock = spare[person.id]
	if stock == nil then
		stock = {}
		spare[person.id] = stock
	end
	if #stock < NpcCrowd.view.spare then
		table.insert(stock, body)
	else
		body.model:Destroy()
	end
end

local function pick(eye: Vector3)
	local distances: { number } = {}
	for index, person in people do
		distances[index] = (person.position - eye).Magnitude
	end
	local chosen = NpcCrowdPick.pick(distances, shown, view(), NpcCrowd.view.keep)
	for index in shown do
		if not chosen[index] then
			hide(people[index])
		end
	end
	shown = chosen
end

-- Giờ server đôi lúc được chỉnh lại một chút; đuổi dần để người đi lại không nhảy.
local function tick(dt: number): number
	local server = Workspace:GetServerTimeNow()
	local now = if clock then clock + dt else server
	local off = server - now
	if math.abs(off) <= NpcCrowd.view.clockSlack then
		local most = NpcCrowd.view.clockRate * dt
		now += math.clamp(off, -most, most)
	else
		now = server
	end
	clock = now
	return now
end

local function step(dt: number)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	local eye = camera.CFrame.Position
	local now = os.clock()
	local serverTime = tick(dt)
	local picking = now - pickedAt >= NpcCrowd.view.every
	for index, person in people do
		local walker = person.walker
		if walker and (picking or shown[index]) then
			local at = NpcWalk.place(walker, serverTime)
			person.at = at
			person.position = Vector3.new(at.x, person.position.Y, at.z)
			person.yaw = at.yaw
		end
	end
	if picking then
		pickedAt = now
		pick(eye)
	end

	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	local fresh: { Body } = {}
	for index in shown do
		local person = people[index]
		if person.body == nil and (#fresh >= NpcCrowd.view.perFrame or not show(person)) then
			continue
		end
		local body = person.body :: Body
		if person.placed and person.ghost > 0 then
			reveal(person, body, camera, dt)
		end
		local walker, at = person.walker, person.at
		local far = (person.position - eye).Magnitude > Npcs.animateDistance
		if person.placed and far and walker == nil then
			continue
		end
		if
			person.floor == nil
			or not person.placed
			or (person.position - person.probedFrom).Magnitude > NpcCrowd.view.probeStep
		then
			probe(person)
		end
		-- Đang đi mà lên xuống bậc thì nâng dần, không giật.
		local follow = if person.placed then 1 - math.exp(-dt * NpcCrowd.view.settle) else 1
		person.ground += (person.floor :: number - person.ground) * follow
		person.slope += (person.rise - person.slope) * follow

		local still = NpcCrowd.still[person.kind]
		local joints = NpcCrowdParts[person.id].joints
		local time = now + person.offset
		local pose: NpcIdle.Pose
		local drop = 0
		if walker and at then
			local slope = person.slope * at.moving -- đứng lại thì chân thẳng
			local stepPose, _, stride = NpcWalk.pose(
				NpcCrowd.gait[person.kind],
				joints.ChanT.at[2],
				walker.route.speed,
				at.along,
				at.stretch,
				slope,
				still
			)
			local hips = { ChanT = joints.ChanT.at, ChanP = joints.ChanP.at }
			drop = NpcWalk.plant(person.feet, stepPose, stride, at, hips, joints.ChanT.at[2], slope, dt)
			local idle = NpcIdle.pose({ Npcs.common, NpcCrowd.idle[person.kind] }, still, time, 0)
			-- Đang đi thì bớt động tác đứng.
			pose = NpcWalk.add(stepPose, idle, 1 - at.moving * 0.7)
		else
			pose = NpcIdle.pose({ Npcs.common, NpcCrowd.idle[person.kind] }, still, time, 0)
		end
		local root = CFrame.new(person.position.X, person.ground + drop, person.position.Z)
			* CFrame.Angles(0, math.rad(person.yaw), 0)
		local solved = NpcRig.frames(joints, root, pose)
		if not person.placed then
			-- Đặt vào đúng chỗ trước khi đưa vào cảnh, để không thấy người đứng ở gốc bản đồ.
			person.placed = true
			for _, piece in body.pieces do
				piece.part.CFrame = solved[piece.joint] * piece.rest
			end
			table.insert(fresh, body)
			continue
		end
		for _, piece in body.pieces do
			table.insert(parts, piece.part)
			table.insert(cframes, solved[piece.joint] * piece.rest)
		end
	end
	for _, body in fresh do
		body.model.Parent = folder
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function placedHall(): boolean
	for _, marker in CollectionService:GetTagged(BaseMarkers.Tags.Label) do
		if marker:GetAttribute(BaseMarkers.Attributes.TalkRange) ~= nil then
			return true
		end
	end
	return false
end

function NpcCrowdController:Start()
	if not NpcCrowd.enabled then
		return
	end
	while not placedHall() do
		CollectionService:GetInstanceAddedSignal(BaseMarkers.Tags.Label):Wait()
		task.wait() -- thuộc tính của khối tới cùng lượt
	end
	models = ReplicatedStorage:WaitForChild(Assets.FOLDER)
	groundParams.FilterType = Enum.RaycastFilterType.Include
	groundParams.FilterDescendantsInstances = { Workspace:WaitForChild("BaseMap") }
	folder = Instance.new("Folder")
	folder.Name = "NpcCrowd"
	folder.Parent = Workspace
	build()
	RunService.PreRender:Connect(step)
end

return NpcCrowdController
