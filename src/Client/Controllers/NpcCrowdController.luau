--!strict
-- Người ngoại cảnh của căn cứ (D-217, phiếu docs/demos/GD4-npc-ngoai-canh.md): dân cư, người bán trang trí, lính gác.
--   * Chỗ đứng và tuyến: Data/NpcCrowdPlaces. Mẫu `npc_<mã>` do NpcModelService nạp; chưa có mẫu thì người đó không hiện.
--   * Mỗi máy chỉ dựng người ở gần camera (Config/NpcCrowd.view), máy cảm ứng và máy đặt đồ họa thấp dựng ít hơn.
--   * Người đi lại tính theo giờ server, nên mọi máy thấy họ ở cùng một chỗ mà không gửi gì qua mạng.
--   * Chỉ để nhìn: không va chạm, không phím F.
--   * Chỗ đứng đo trên sảnh 16B đã xếp quầy theo D-213, nên chờ thấy khối NPC có TalkRange rồi mới chạy.

local CollectionService = game:GetService("CollectionService")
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
	ground: number, -- cao độ chân đang đứng, đuổi dần theo mặt sàn
	probedAt: number,
	route: NpcWalk.Route?,
	share: number,
	side: number,
	body: Body?,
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

local function add(id: string, position: Vector3, yaw: number, route: NpcWalk.Route?, share: number, side: number)
	table.insert(people, {
		id = id,
		kind = NpcCrowd.kind(id),
		position = position,
		yaw = yaw,
		offset = #people * 1.7,
		floor = nil,
		ground = position.Y,
		probedAt = 0,
		route = route,
		share = share,
		side = side,
		body = nil,
		placed = false,
	})
end

local function build()
	for _, stand in NpcCrowdPlaces.stands do
		add(stand.id, Vector3.new(stand.x, stand.y, stand.z), stand.yaw, nil, 0, 0)
	end
	for _, walk in NpcCrowdPlaces.walks do
		local route = NpcWalk.route(walk.points, walk.speed, walk.stops, walk.rest)
		for _, walker in walk.walkers do
			local start = NpcWalk.place(route, 0, walker.share, walker.side)
			add(walker.id, Vector3.new(start.x, walk.y, start.z), start.yaw, route, walker.share, walker.side)
		end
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

-- Mặt sàn dưới chân. Chỉ nhận chỗ gần cao độ trong bảng, để không ai đứng lên thùng hàng hay mái che.
local function probe(person: Person, now: number)
	person.probedAt = now
	local slack = NpcCrowd.view.groundSlack
	local from = person.position + Vector3.new(0, slack, 0)
	local hit = Workspace:Raycast(from, Vector3.new(0, -2 * slack, 0), groundParams)
	person.floor = if hit then hit.Position.Y else person.position.Y
end

local function show(person: Person): boolean
	local stock = spare[person.id]
	local body = if stock then table.remove(stock) else nil
	if body == nil then
		local template = models:FindFirstChild(`npc_{person.id}`)
		local parts = NpcCrowdParts[person.id]
		if template == nil or not NpcRig.ready(template, parts) then
			return false
		end
		local model, pieces = NpcRig.clone(template :: Model, parts)
		body = { model = model, pieces = pieces }
	end
	person.body = body
	person.placed = false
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

local function step(dt: number)
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	local eye = camera.CFrame.Position
	local now = os.clock()
	local serverTime = Workspace:GetServerTimeNow()
	for _, person in people do
		local route = person.route
		if route then
			local at = NpcWalk.place(route, serverTime, person.share, person.side)
			person.position = Vector3.new(at.x, person.position.Y, at.z)
			person.yaw = at.yaw
		end
	end
	if now - pickedAt >= NpcCrowd.view.every then
		pickedAt = now
		pick(eye)
	end

	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	local fresh: { Model } = {}
	for index in shown do
		local person = people[index]
		if person.body == nil and (#fresh >= NpcCrowd.view.perFrame or not show(person)) then
			continue
		end
		local body = person.body :: Body
		local route = person.route
		local far = (person.position - eye).Magnitude > Npcs.animateDistance
		if person.placed and far and route == nil then
			continue
		end
		if person.floor == nil or (route ~= nil and now - person.probedAt > NpcCrowd.view.probeEvery) then
			probe(person, now)
		end
		local floor = person.floor :: number
		-- Đang đi mà lên xuống bậc thì nâng dần, không giật.
		person.ground += (floor - person.ground) * (if person.placed then math.min(1, dt * 10) else 1)

		local still = NpcCrowd.still[person.kind]
		local joints = NpcCrowdParts[person.id].joints
		local time = now + person.offset
		local pose: NpcIdle.Pose
		local drop = 0
		if route then
			local at = NpcWalk.place(route, serverTime, person.share, person.side)
			local stepPose, bob =
				NpcWalk.pose(NpcCrowd.gait[person.kind], joints.ChanT.at[2], route.speed, at.distance, at.moving, still)
			local idle = NpcIdle.pose({ Npcs.common, NpcCrowd.idle[person.kind] }, still, time, 0)
			-- Đang đi thì bớt động tác đứng.
			pose = NpcWalk.add(stepPose, idle, 1 - at.moving * 0.7)
			drop = bob
		else
			pose = NpcIdle.pose({ Npcs.common, NpcCrowd.idle[person.kind] }, still, time, 0)
		end
		local root = CFrame.new(person.position.X, person.ground + drop, person.position.Z)
			* CFrame.Angles(0, math.rad(person.yaw), 0)
		local solved = NpcRig.frames(joints, root, pose)
		if not person.placed then
			-- Đặt vào đúng chỗ trước khi cho hiện, để không thấy người đứng ở gốc bản đồ.
			person.placed = true
			for _, piece in body.pieces do
				piece.part.CFrame = solved[piece.joint] * piece.rest
			end
			table.insert(fresh, body.model)
			continue
		end
		for _, piece in body.pieces do
			table.insert(parts, piece.part)
			table.insert(cframes, solved[piece.joint] * piece.rest)
		end
	end
	for _, model in fresh do
		model.Parent = folder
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
