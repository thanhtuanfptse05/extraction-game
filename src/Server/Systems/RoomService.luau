--!strict
-- Phòng riêng ở place căn cứ (phiếu docs/demos/GD2.2-phong-rieng.md; D-012, D-013, D-018, D-089; bản vẽ GĐ2.6
-- bảng 3a, 3b, Tuán duyệt 22/12).
--   * Mỗi người vào server căn cứ được một chỗ đặt phòng (RoomSession.join); phòng là một khối xám riêng (sàn theo
--     lưới, tường, cửa thang máy, hòm nhận đồ trên tường) đặt thành dãy cao trên căn cứ (Config/Room.placement).
--   * Phòng mặc định: đặt khi `room.objects` rỗng và chưa có rương (hợp đồng GĐ2.0, không có cờ riêng).
--   * Thang máy: ElevatorOpen ở sảnh (khối tag BaseElevator) hay ở cửa phòng mình; ElevatorList gửi các phòng vào
--     được và người trong căn cứ để mời (bản vẽ 3b); ElevatorGo đưa lên phòng hay ra sảnh.
--   * Ai đứng trong phòng nào xét theo vị trí nhân vật (mọi đường vào: thang máy, điểm hiện, hồi sinh): đặt thuộc
--     tính RoomOwner lên nhân vật, gửi RoomState. Người không còn quyền vào mà còn đứng trong phòng thì về sảnh.
--   * Sắp xếp phòng (RoomMoveObject): chỉ chủ phòng đứng trong phòng mình; luật ở Shared/Systems/RoomGrid.
--   * Giường (BedRest, thuộc tính Resting): +Config/Medical máu mỗi giây; không chữa trạng thái xấu,
--     không hồi đói khát (bản vẽ 3b). Đầy máu vẫn nằm (D-100); bấm F lại, đi khỏi giường hay ra khỏi phòng thì dậy.
--     Thể lực hồi thêm ở máy người chơi (RoomController, Config/Medical).
--   * Móc cho luồng khác: RoomService.spawnCFrame (điểm hiện trong phòng khi vào game lại, nối vào
--     BaseSpawnService.setRoomSpawn nếu place có Service đó), RoomService.canUse (StashService).
-- Server không tin client: mọi Remote kiểm kiểu, tần suất (Net), khoảng cách, quyền.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local Config = require(ReplicatedStorage.Shared.Config.Room)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Medical = require(ReplicatedStorage.Shared.Systems.Medical)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local PartReach = require(ReplicatedStorage.Shared.Util.PartReach)
local Profile = require(ReplicatedStorage.Shared.Core.Profile)
local RoomGrid = require(ReplicatedStorage.Shared.Systems.RoomGrid)
local RoomObjects = require(ReplicatedStorage.Shared.Data.RoomObjects)
local RoomPlace = require(ReplicatedStorage.Shared.Systems.RoomPlace)
local RoomSession = require(ReplicatedStorage.Shared.Systems.RoomSession)
local RoomUpgrade = require(ReplicatedStorage.Shared.Systems.RoomUpgrade)
local Stash = require(ReplicatedStorage.Shared.Systems.Stash)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local Events = require(script.Parent.Parent.Core.Events)
local Relocate = require(script.Parent.Parent.Core.Relocate)
local StationHost = require(script.Parent.Parent.Core.StationHost)
local DataService = require(script.Parent.Parent.Core.DataService)
local HealthService = require(script.Parent.Parent.Core.HealthService)
local StandUp = require(script.Parent.Parent.Core.StandUp)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local Travel = require(ReplicatedStorage.Shared.Core.Travel)
local Places = require(ReplicatedStorage.Shared.Config.Places)
local craftingEnabled = Travel.isDev(Places, game.PlaceId, RunService:IsStudio())

local RoomService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local FOLDER = "Rooms"
local CONTAINER_TAG = "Container" -- tag vật chứa của ContainerService
local SLACK = Config.interactSlack -- stud cộng thêm vào khoảng bấm khi server kiểm (lệch mạng)

-- Màu xám của khối tạm (không màu riêng, không chi tiết: ngoại lệ khối xám của luật "thiết kế trước").
local FLOOR = Color3.fromRGB(200, 203, 209)
local WALL = Color3.fromRGB(160, 164, 172)
local DOOR = Color3.fromRGB(110, 115, 125)
local OBJECT = Color3.fromRGB(140, 144, 152)

type Built = {
	owner: number,
	slot: number,
	origin: Vector3,
	width: number, -- stud
	depth: number, -- stud
	model: Model,
	objects: { [string]: BasePart },
}

local session = RoomSession.new()

-- Báo ra bus các lần đổi chỗ đứng vừa ghi trong phiên (RoomSession.places): từ sảnh vào phòng, ra sảnh, sang phòng khác.
local function announceMoves()
	for _, move in RoomSession.takeMoves(session) do
		Events.emit("StateChanged", {
			machine = RoomSession.places.name,
			subject = Players:GetPlayerByUserId(move.userId) or move.userId,
			from = move.from,
			to = move.to,
			at = os.clock(),
			owner = move.owner,
		})
	end
end
local built: { [number]: Built } = {}
local friendPairs: { [string]: boolean } = {}
local panelOpen: { [Player]: boolean } = {}
local standingIn: { [Player]: number } = {}
-- `at`: chỗ thân nằm; `back`: chỗ đứng trước khi nằm, dậy thì về đó.
local resting: { [Player]: { at: Vector3, back: CFrame, character: Model } } = {}
local folder: Folder? = nil

local function pairKey(a: number, b: number): string
	return if a < b then `{a}:{b}` else `{b}:{a}`
end

local function isFriend(a: number, b: number): boolean
	return friendPairs[pairKey(a, b)] == true
end

local function playerOf(userId: number): Player?
	return Players:GetPlayerByUserId(userId)
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character == nil or humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function near(player: Player, part: BasePart, range: number): boolean
	local root = rootOf(player)
	return root ~= nil and PartReach(part, root.Position) <= range + SLACK
end

local function roomFolder(): Folder
	local current = folder
	if current and current.Parent then
		return current
	end
	local made = Instance.new("Folder")
	made.Name = FOLDER
	made.Parent = Workspace
	folder = made
	return made
end

-- Khối xám: neo, không đổ bóng lên sàn khác.
local function block(name: string, size: Vector3, cframe: CFrame, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- Nhắc bấm F: server tạo với chữ trống, máy người chơi đặt chữ theo ngôn ngữ (RoomController).
-- userId gửi lên từ client: số nguyên dương. Trong Studio (Test > Clients and Servers) người chơi thử có id âm
-- (-1, -2...), nên chỉ ở Studio mới nhận id âm (chạy thử 22/12: mời và vào phòng không được).
local MIN_USER_ID = if RunService:IsStudio() then -(2 ^ 31) else 1
local function validUserId(value: any): boolean
	return Net.isInt(value, MIN_USER_ID, 2 ^ 53) and value ~= 0
end

local function prompt(parent: Instance, kind: string, range: number?)
	local made = Instance.new("ProximityPrompt")
	made.Name = "RoomPrompt"
	made.AutoLocalize = false
	made.ActionText = ""
	made.ObjectText = ""
	made.KeyboardKeyCode = Enum.KeyCode.F
	made.HoldDuration = 0
	made.RequiresLineOfSight = false
	made.MaxActivationDistance = range or Config.interactRange
	made:SetAttribute("RoomPrompt", kind)
	made.Parent = parent
end

-- Tâm một ô lưới (cx, cz tính bằng stud từ góc ô (1, 1)) ra tọa độ thế giới. Hàng y = 1 sát tường có cửa (z dương).
local function toWorld(room: Built, cx: number, cz: number, y: number): Vector3
	return room.origin + Vector3.new(cx - room.width / 2, y, room.depth / 2 - cz)
end

local function placeObject(room: Built, object: Profile.RoomObject)
	local def = RoomObjects.byId[object.kind]
	if def == nil then
		Log.warn(`phòng {room.owner}: món {object.uid} có loại lạ {object.kind}, không dựng`)
		return
	end
	local cell = Config.cellSize
	local height = Config.heights[def.kind] or 3
	local cx, cz, yaw = RoomGrid.center(object, def, cell)
	local position = toWorld(room, cx, cz, height / 2)
	local cframe = CFrame.new(position) * CFrame.Angles(0, math.rad(yaw), 0)
	local part: BasePart? = room.objects[object.uid]
	if part == nil then
		local size = Vector3.new(def.size.x * cell - 0.4, height, def.size.y * cell - 0.4)
		local made = block(`Object_{object.uid}`, size, cframe, OBJECT, room.model)
		made:SetAttribute("ObjectUid", object.uid)
		made:SetAttribute("ObjectKind", object.kind)
		made:SetAttribute(Attributes.RoomOwner, room.owner)
		made:SetAttribute("TitleKey", def.nameKey)
		made:SetAttribute("ContainerKind", def.kind)
		if def.kind == "chest" then
			CollectionService:AddTag(made, CONTAINER_TAG)
			CollectionService:AddTag(made, Config.tags.chest)
		elseif def.kind == "rack" then
			CollectionService:AddTag(made, CONTAINER_TAG)
			CollectionService:AddTag(made, Config.tags.rack)
		elseif def.kind == "bench" and object.kind ~= "bench_upgrade" and craftingEnabled then
			prompt(made, "craft")
		elseif def.kind == "bed" then
			CollectionService:AddTag(made, Config.tags.bed)
			prompt(made, "bed")
		end
		room.objects[object.uid] = made
	else
		part.CFrame = cframe
	end
end

-- CFrame của một mốc trên map căn cứ: khối (BasePart) hay Attachment.
local function markerCFrame(instance: Instance): CFrame?
	if instance:IsA("BasePart") then
		return instance.CFrame
	elseif instance:IsA("Attachment") then
		return instance.WorldCFrame
	end
	return nil
end

local function toVec(v: Vector3): RoomPlace.Vec
	return { x = v.X, y = v.Y, z = v.Z }
end

local function fromVec(v: RoomPlace.Vec): Vector3
	return Vector3.new(v.x, v.y, v.z)
end

local function standCFrame(stand: RoomPlace.Stand): CFrame
	local at = fromVec(stand.at)
	return CFrame.lookAt(at, at + fromVec(stand.look))
end

-- Gốc của dãy phòng: vị trí mốc dãy phòng (BaseMarkers.Tags.RoomRow) nếu map căn cứ có đặt, không thì Config/Room.
-- Đọc mỗi lần dựng phòng nên đổi mốc trên map không cần sửa code; phòng đã dựng giữ chỗ cũ tới khi dựng lại.
local function rowOrigin(): RoomPlace.Vec
	for _, instance in CollectionService:GetTagged(BaseMarkers.Tags.RoomRow) do
		local cframe = markerCFrame(instance)
		if cframe then
			return toVec(cframe.Position)
		end
	end
	local p = Config.placement
	return { x = p.originX, y = p.originY, z = p.originZ }
end

-- Dựng khối xám của một phòng từ hồ sơ.
local function build(owner: number, slot: number, data: Profile.Data): Built
	local size = RoomGrid.size(data.room.level)
	local cell = Config.cellSize
	local origin = fromVec(RoomPlace.slotOrigin(rowOrigin(), Config.placement.spacing, slot))
	local width, depth = size.width * cell, size.depth * cell
	local model = Instance.new("Model")
	model.Name = `Room_{owner}`
	model:SetAttribute(Attributes.RoomOwner, owner)
	local room: Built = {
		owner = owner,
		slot = slot,
		origin = origin,
		width = width,
		depth = depth,
		model = model,
		objects = {},
	}
	local h = Config.wallHeight
	block("Floor", Vector3.new(width + 2, 1, depth + 2), CFrame.new(origin + Vector3.new(0, -0.5, 0)), FLOOR, model)
	block(
		"WallBack",
		Vector3.new(width + 2, h, 1),
		CFrame.new(origin + Vector3.new(0, h / 2, -depth / 2 - 0.5)),
		WALL,
		model
	)
	block(
		"WallLeft",
		Vector3.new(1, h, depth),
		CFrame.new(origin + Vector3.new(-width / 2 - 0.5, h / 2, 0)),
		WALL,
		model
	)
	block(
		"WallRight",
		Vector3.new(1, h, depth),
		CFrame.new(origin + Vector3.new(width / 2 + 0.5, h / 2, 0)),
		WALL,
		model
	)
	-- Tường có cửa (z dương), chừa khe cửa trước ô cửa đầu tiên (Config/Room.doorCells).
	local door = Config.doorCells[1]
	local doorLeft = -width / 2 + (door.x - 1) * cell
	local doorRight = doorLeft + cell
	local leftWidth = doorLeft - (-width / 2 - 1)
	local rightWidth = (width / 2 + 1) - doorRight
	local wallZ = depth / 2 + 0.5
	block(
		"WallFrontLeft",
		Vector3.new(leftWidth, h, 1),
		CFrame.new(origin + Vector3.new(doorLeft - leftWidth / 2, h / 2, wallZ)),
		WALL,
		model
	)
	block(
		"WallFrontRight",
		Vector3.new(rightWidth, h, 1),
		CFrame.new(origin + Vector3.new(doorRight + rightWidth / 2, h / 2, wallZ)),
		WALL,
		model
	)
	local doorPart = block(
		"ElevatorDoor",
		Vector3.new(cell, h, 1),
		CFrame.new(origin + Vector3.new(doorLeft + cell / 2, h / 2, wallZ)),
		DOOR,
		model
	)
	doorPart:SetAttribute(Attributes.RoomOwner, owner)
	CollectionService:AddTag(doorPart, Config.tags.door)
	prompt(doorPart, "door", Config.doorPromptRange)
	-- Hòm nhận đồ gắn trên tường cạnh cửa, ngoài lưới (bản vẽ 3a chú thích 4): cao hơn mặt rương, không chặn ô nào.
	local mailbox = block(
		"Mailbox",
		Vector3.new(2.5, 2, 0.8),
		-- Góc phải của tường có cửa, xa cửa thang máy để F ở hòm không mở nhầm cửa (chạy thử 22/12).
		CFrame.new(origin + Vector3.new(width / 2 - cell / 2, 5.5, depth / 2 - 0.4)),
		DOOR,
		model
	)
	mailbox:SetAttribute(Attributes.RoomOwner, owner)
	mailbox:SetAttribute("TitleKey", "stash.mailbox")
	mailbox:SetAttribute("ContainerKind", "mailbox")
	CollectionService:AddTag(mailbox, CONTAINER_TAG)
	CollectionService:AddTag(mailbox, Config.tags.mailbox)
	for _, object in data.room.objects do
		placeObject(room, object)
	end
	model.Parent = roomFolder()
	return room
end

-- Điểm hiện khi vào phòng, quay vào trong. Tính lúc vào vì chủ phòng có thể vừa dời đồ.
local function entryCFrame(room: Built): CFrame
	local door = Config.doorCells[1]
	local owner = Players:GetPlayerByUserId(room.owner)
	local data = if owner then DataService.get(owner) else nil
	local row = if data
		then RoomGrid.entryRow(data.room, RoomObjects.byId, RoomGrid.size(data.room.level), door.x, Config.entryReach)
		else door.y
	local at = toWorld(room, (door.x - 0.5) * Config.cellSize, (row - 0.5) * Config.cellSize, 3)
	return CFrame.lookAt(at, at - Vector3.new(0, 0, 1))
end

local function inside(room: Built, position: Vector3): boolean
	local offset = position - room.origin
	return math.abs(offset.X) <= room.width / 2 + 1
		and math.abs(offset.Z) <= room.depth / 2 + 1
		and offset.Y >= -5
		and offset.Y <= Config.wallHeight + 20
end

-- Chỗ đưa người về sảnh (khách bị mời ra, chủ phòng đi thang máy xuống). Chỉ tìm qua mốc (docs/base-map.md), không
-- đoán theo tọa độ của sảnh:
--   1. mốc điểm ra sảnh (BaseMarkers.Tags.LobbyExit): đứng ở đó, quay mặt theo LookVector của mốc;
--   2. không có thì đứng trước mặt khối thang máy (LookVector của khối), cách mép khối 4 stud.
local function lobbyCFrame(): CFrame?
	for _, instance in CollectionService:GetTagged(BaseMarkers.Tags.LobbyExit) do
		local cframe = markerCFrame(instance)
		if cframe then
			return standCFrame(RoomPlace.standAt(toVec(cframe.Position), toVec(cframe.LookVector), 3))
		end
	end
	for _, instance in CollectionService:GetTagged(BaseMarkers.Tags.Elevator) do
		if instance:IsA("BasePart") then
			local cframe = instance.CFrame
			return standCFrame(
				RoomPlace.inFrontOf(
					toVec(cframe.Position),
					toVec(cframe.LookVector),
					instance.Size.Z,
					instance.Size.Y,
					4,
					3
				)
			)
		end
	end
	return nil
end

local function teleport(player: Player, cframe: CFrame?)
	local character = player.Character
	if character and cframe then
		Relocate.pivot(character, cframe)
	end
end

local function sendToLobby(player: Player)
	teleport(player, lobbyCFrame())
end

local function stateFor(viewer: Player, owner: number): any
	local ownerPlayer = playerOf(owner)
	local data = if ownerPlayer then DataService.get(ownerPlayer) else nil
	local access = RoomSession.access(session, viewer.UserId, owner, isFriend)
	if data == nil or access == nil then
		return nil
	end
	local size = RoomGrid.size(data.room.level)
	local stationLevels: { [string]: number } = { bed_basic = Medical.bedLevel(data) }
	local stations = data.room.stations
	for kind, state in (stations or {}) :: { [string]: { level: number } } do
		stationLevels[kind] = state.level
	end
	return {
		owner = owner,
		access = access,
		level = data.room.level,
		width = size.width,
		depth = size.depth,
		objects = data.room.objects,
		stationLevels = stationLevels,
		-- Chỉ chủ phòng nhận số tiền của mình: thẻ nâng phòng ở chế độ Xây dựng cần để so với phí.
		money = if viewer.UserId == owner then data.money else nil,
	}
end

local function sendState(player: Player)
	local owner = standingIn[player] or 0
	Net.event("RoomState"):FireClient(player, if owner ~= 0 then stateFor(player, owner) else nil)
end

local function sendStateToRoom(owner: number)
	for player, standing in standingIn do
		if standing == owner then
			sendState(player)
		end
	end
end

local function sendList(player: Player)
	local rooms: { Types.RoomEntry } = {}
	for _, entry in RoomSession.list(session, player.UserId, isFriend) do
		local owner = playerOf(entry.owner)
		if owner then
			table.insert(rooms, { owner = entry.owner, name = owner.DisplayName, access = entry.access })
		end
	end
	local people: { Types.RoomPerson } = {}
	for _, person in RoomSession.people(session, player.UserId, isFriend) do
		local other = playerOf(person.userId)
		if other then
			table.insert(people, { userId = person.userId, name = other.DisplayName, status = person.status })
		end
	end
	Net.event("ElevatorList"):FireClient(player, rooms, people)
end

-- Gửi lại bảng thang máy cho ai đang mở (đổi lời mời, người vào hay rời căn cứ).
local function refreshPanels()
	for player in panelOpen do
		sendList(player)
	end
end

local function standUp(player: Player)
	local rest = resting[player]
	if rest == nil then
		return
	end
	resting[player] = nil
	local character = rest.character
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		character:SetAttribute(Attributes.Resting, nil)
		return
	end
	-- Còn trên giường thì về chỗ đứng cũ; đã được đưa đi nơi khác (thang máy, về sảnh) thì chỉ dựng thẳng người.
	local onBed = (root.Position - rest.at).Magnitude <= Config.bedLeaveDistance
	if humanoid.Health > 0 then
		local place = if onBed then rest.back else CFrame.new(root.Position) * rest.back.Rotation
		StandUp.at(character, humanoid, root, place, Attributes.Resting)
	else
		root.Anchored = false
		humanoid.PlatformStand = false
		character:SetAttribute(Attributes.Resting, nil)
	end
end

-- Nằm ngửa trên mặt giường, dọc theo cạnh dài, đầu về phía trong phòng. Neo thân để nằm yên; camera vẫn xoay
-- (CameraController không xoay thân khi có thuộc tính Resting).
local function lieOn(part: BasePart, character: Model, humanoid: Humanoid, root: BasePart): Vector3
	local head = if part.Size.Z >= part.Size.X then part.CFrame.LookVector else part.CFrame.RightVector
	local at = part.Position + Vector3.new(0, part.Size.Y / 2 + root.Size.Z / 2 + 0.1, 0)
	humanoid.PlatformStand = true
	root.Anchored = true
	Relocate.pivot(character, CFrame.lookAt(at, at + Vector3.yAxis, head))
	return at
end

-- Người chơi đứng gần thang máy ở sảnh hay cửa thang máy của phòng đang đứng trong.
local function atElevator(player: Player): boolean
	for _, instance in CollectionService:GetTagged(BaseMarkers.Tags.Elevator) do
		if instance:IsA("BasePart") and near(player, instance, Config.interactRange) then
			return true
		end
	end
	local standing = standingIn[player]
	local room = if standing then built[standing] else nil
	if room then
		local door = room.model:FindFirstChild("ElevatorDoor")
		if door and door:IsA("BasePart") and near(player, door, Config.interactRange) then
			return true
		end
	end
	return false
end

-- Xét lại ai đang đứng trong phòng nào.
local function check()
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		local now = 0
		if root then
			for owner, room in built do
				if inside(room, root.Position) then
					now = owner
					break
				end
			end
		end
		local before = standingIn[player] or 0
		if now ~= before then
			standUp(player)
			if now ~= 0 and RoomSession.enter(session, player.UserId, now, isFriend) == nil then
				-- Không còn quyền vào (thôi mời, chủ phòng rời): về sảnh, lần xét sau sẽ thấy đã ra.
				sendToLobby(player)
				now = 0
			end
			if now == 0 then
				RoomSession.exit(session, player.UserId)
			end
			announceMoves()
			if now ~= 0 then
				standingIn[player] = now
			else
				standingIn[player] = nil
			end
			local character = player.Character
			if character then
				character:SetAttribute(Attributes.RoomOwner, if now ~= 0 then now else nil)
			end
			sendState(player)
		end
		local rest = resting[player]
		if rest and root and (root.Position - rest.at).Magnitude > Config.bedLeaveDistance then
			standUp(player)
		end
	end
end

local function heal(dt: number)
	for player in resting do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid == nil or humanoid.Health <= 0 then
			standUp(player)
		else
			local data = DataService.get(player)
			local level = if data then Medical.bedLevel(data) else 1
			local rate = Medical.bedStats(level).healthPerSecond
			-- D-100: đầy máu vẫn nằm tới khi người chơi dậy (F, di chuyển, ra khỏi phòng).
			HealthService.heal(humanoid, rate * dt, "bed")
		end
	end
end

local function newUid(): string
	return HttpService:GenerateGUID(false)
end

-- Phòng mặc định, và mỗi rương trên lưới có bản ghi rương trong hồ sơ.
local function prepare(player: Player, data: Profile.Data)
	if #data.room.objects == 0 and next(data.chests) == nil then
		local added = RoomGrid.seed(data.room, RoomObjects.byId, Config.defaults, newUid)
		Log.info(`{player.Name}: đặt phòng mặc định ({#added} món)`)
	end
	for _, object in data.room.objects do
		local def = RoomObjects.byId[object.kind]
		if def and def.kind == "chest" and data.chests[object.uid] == nil then
			DataService.update(player, "room_chest", function(profile)
				profile.chests[object.uid] = Stash.new(object.kind)
			end)
		end
	end
	local problems = RoomGrid.validate(data.room, RoomObjects.byId)
	if #problems > 0 then
		-- Không tự sửa: hồ sơ giữ nguyên để xem lỗi (bug P1).
		Log.error(`{player.Name}: phòng sai: {table.concat(problems, "; ")}`)
	end
end

local FRIEND_TRIES = 3 -- số lần hỏi Roblox hai người có là bạn không
local FRIEND_RETRY = 2 -- giây giữa hai lần hỏi

local function learnFriends(player: Player)
	for _, other in Players:GetPlayers() do
		if other ~= player then
			local key = pairKey(player.UserId, other.UserId)
			if friendPairs[key] == nil then
				-- Roblox lỗi thì thử lại; vẫn lỗi thì để trống (lần sau hỏi lại), không ghi thành "không phải bạn".
				for try = 1, FRIEND_TRIES do
					local ok, result = pcall(function()
						return player:IsFriendsWithAsync(other.UserId)
					end)
					if player.Parent ~= Players then
						return
					end
					if ok then
						if other.Parent == Players then
							friendPairs[key] = result == true
						end
						break
					elseif try < FRIEND_TRIES then
						task.wait(FRIEND_RETRY)
					end
				end
			end
		end
	end
end

-- Dựng phòng của người chơi nếu hồ sơ đã mở mà phòng chưa có. Gọi từ lúc vào server và từ móc điểm hiện (hai
-- Service cùng chờ hồ sơ, không biết bên nào chạy trước).
local function ensureRoom(player: Player): Built?
	local room = built[player.UserId]
	if room then
		return room
	end
	local data = DataService.get(player)
	if data == nil or player.Parent ~= Players then
		return nil
	end
	local slot = RoomSession.join(session, player.UserId)
	prepare(player, data)
	local made = build(player.UserId, slot, data)
	built[player.UserId] = made
	return made
end

local function onJoin(player: Player)
	if DataService.waitFor(player) == nil or ensureRoom(player) == nil then
		return
	end
	-- Hỏi Roblox ai là bạn bè (gọi mạng, có thể chậm): sau khi phòng đã dựng.
	learnFriends(player)
	refreshPanels()
end

local function onLeave(player: Player)
	panelOpen[player] = nil
	standUp(player)
	standingIn[player] = nil
	local guests = RoomSession.leave(session, player.UserId)
	announceMoves()
	for _, guest in guests do
		local other = playerOf(guest)
		if other then
			sendToLobby(other)
		end
	end
	local room = built[player.UserId]
	built[player.UserId] = nil
	if room then
		room.model:Destroy()
	end
	for key in friendPairs do
		local a, b = string.match(key, "^(-?%d+):(-?%d+)$")
		if tonumber(a) == player.UserId or tonumber(b) == player.UserId then
			friendPairs[key] = nil
		end
	end
	refreshPanels()
end

-- Điểm hiện trong phòng của người chơi (vào game lại, D-089). nil khi hồ sơ chưa mở.
function RoomService.spawnCFrame(player: Player): CFrame?
	local room = ensureRoom(player)
	return if room then entryCFrame(room) else nil
end

-- Người chơi đang đứng trong phòng của chính mình (mới được dùng rương, giá, giường, sắp xếp; D-012).
function RoomService.canUse(player: Player): boolean
	return standingIn[player] == player.UserId and RoomSession.canUse(session, player.UserId)
end

-- Chủ phòng mà người chơi đang đứng trong (0: không ở phòng nào).
function RoomService.stationPart(player: Player, uid: string): BasePart?
	local room = built[player.UserId]
	return if room then room.objects[uid] else nil
end

function RoomService.stationChanged(player: Player)
	sendStateToRoom(player.UserId)
end

function RoomService.stationAdded(player: Player, object: Profile.RoomObject)
	local room = built[player.UserId]
	if room then
		placeObject(room, object)
		sendStateToRoom(player.UserId)
	end
end

function RoomService.standingIn(player: Player): number
	return standingIn[player] or 0
end

function RoomService:Init()
	-- Phòng riêng là nơi đặt trạm: các tính năng trạm hỏi qua StationHost của lõi, không require thẳng tệp này.
	StationHost.provide({
		canUse = RoomService.canUse,
		part = RoomService.stationPart,
		changed = RoomService.stationChanged,
		added = RoomService.stationAdded,
	})
	for _, name in { "ElevatorList", "RoomState" } do
		Net.event(name)
	end
	-- Móc điểm hiện của luồng căn cứ (PR GĐ2.1): có Service đó thì nối, không có thì thôi.
	local spawnModule = script.Parent:FindFirstChild("BaseSpawnService")
	if spawnModule and spawnModule:IsA("ModuleScript") then
		local ok, spawnService = pcall(require, spawnModule)
		if ok and type(spawnService) == "table" and type((spawnService :: any).setRoomSpawn) == "function" then
			(spawnService :: any).setRoomSpawn(RoomService.spawnCFrame)
		end
	end
end

function RoomService:Start()
	-- Tiền của chủ phòng đổi (chế, sửa, mua...) khi đang đứng trong phòng mình: gửi lại trạng thái để thẻ nâng phòng
	-- không hiện số cũ.
	TransactionService.onCommit(function(player: Player, entry)
		if entry.money ~= 0 and standingIn[player] == player.UserId then
			sendState(player)
		end
	end)
	-- Nhắc bấm F ở thang máy của sảnh (khối do luồng căn cứ dựng).
	-- Nhắc bấm đặt ở mặt trước khối (LookVector, docs/base-map.md), sát mặt đất: khối thang máy to thì người đứng
	-- trước mặt vẫn trong tầm bấm (chạy thử 22/12: nhắc gắn ở tâm khối chỉ hiện khi đứng cạnh hông).
	local function addElevatorPrompt(instance: Instance)
		if instance:IsA("BasePart") and instance:FindFirstChild("RoomPromptPoint") == nil then
			local point = Instance.new("Attachment")
			point.Name = "RoomPromptPoint"
			point.Position = Vector3.new(0, -instance.Size.Y / 2 + 3, -instance.Size.Z / 2)
			point.Parent = instance
			prompt(point, "elevator")
		end
	end
	for _, instance in CollectionService:GetTagged(BaseMarkers.Tags.Elevator) do
		addElevatorPrompt(instance)
	end
	CollectionService:GetInstanceAddedSignal(BaseMarkers.Tags.Elevator):Connect(addElevatorPrompt)

	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(onJoin, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(onJoin, player)
	end
	Players.PlayerRemoving:Connect(onLeave)

	Net.on("ElevatorOpen", function(player: Player)
		if built[player.UserId] == nil then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.loading" })
			return
		end
		if not atElevator(player) then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.far" })
			return
		end
		panelOpen[player] = true
		sendList(player)
	end)

	Net.on("ElevatorGo", function(player: Player, owner: any)
		if owner ~= nil and not validUserId(owner) then
			return
		end
		if not atElevator(player) then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.far" })
			return
		end
		panelOpen[player] = nil
		Net.event("ElevatorList"):FireClient(player, nil)
		if owner == nil then
			sendToLobby(player)
			return
		end
		local room = built[owner :: number]
		if room == nil or RoomSession.access(session, player.UserId, owner :: number, isFriend) == nil then
			Net.event("Notice"):FireClient(player, { key = "room.notice.no_access" })
			return
		end
		teleport(player, entryCFrame(room))
	end)

	Net.on("RoomInvite", function(player: Player, target: any)
		if not validUserId(target) or target == player.UserId then
			return
		end
		if RoomSession.invite(session, player.UserId, target :: number) then
			refreshPanels()
		end
	end)

	Net.on("RoomUninvite", function(player: Player, target: any)
		if not validUserId(target) then
			return
		end
		local removed, sendBack = RoomSession.uninvite(session, player.UserId, target :: number, isFriend)
		announceMoves()
		if sendBack then
			local guest = playerOf(target :: number)
			if guest then
				sendToLobby(guest)
			end
		end
		if removed then
			refreshPanels()
		end
	end)

	Net.on("RoomMoveObject", function(player: Player, uid: any, x: any, y: any, turn: any)
		if type(uid) ~= "string" or #uid > 64 or not RoomService.canUse(player) then
			return
		end
		local data = DataService.get(player)
		local room = built[player.UserId]
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if data == nil or room == nil or not humanoid or humanoid.Health <= 0 or DataService.isTraveling(player) then
			return
		end
		local size = RoomGrid.size(data.room.level)
		local ok, reason = RoomGrid.move(data.room, RoomObjects.byId, size, uid, x, y, turn)
		if ok then
			local object = RoomGrid.find(data.room, uid)
			if object then
				placeObject(room, object)
			end
		else
			-- Máy chủ phòng đã kiểm trước bằng cùng luật; tới đây là lệch dữ liệu hay gửi bừa.
			Log.warn(`{player.Name}: dời món {uid} không được ({reason})`)
		end
		-- Gửi lại cho mọi người trong phòng (không hợp lệ thì máy chủ phòng đưa món về chỗ cũ theo bản này).
		sendStateToRoom(player.UserId)
	end)

	-- Mảng 2 (D-018, CX-028 A1): nâng cấp Phòng riêng 5 bậc bằng Tiền, giữ nguyên đồ đã đặt.
	Net.on("RoomUpgrade", function(player: Player)
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if
			not humanoid
			or humanoid.Health <= 0
			or not RoomService.canUse(player)
			or DataService.isTraveling(player)
			or resting[player]
		then
			return
		end
		local data = DataService.get(player)
		local oldRoom = built[player.UserId]
		if data == nil or oldRoom == nil then
			return
		end
		local ok, reason, nextLv, price = RoomUpgrade.canUpgrade(data.room.level, data.money)
		if not ok or nextLv == nil or price == nil then
			if reason == "max_level" then
				Net.event("Notice"):FireClient(player, { key = "room.upgrade_max" })
			elseif reason == "no_money" and price then
				Net.event("Notice"):FireClient(player, { key = "room.upgrade_no_money", args = { cost = price } })
			end
			return
		end
		local committed = TransactionService.run(player, "room_upgrade", {}, function(tx)
			if data.money < price then
				return false, "funds"
			end
			data.money -= price
			tx:money(-price, `nâng cấp phòng riêng lên bậc {nextLv}`)
			return true, nil
		end, data)
		if not committed then
			return
		end
		DataService.update(player, "room_level", function(profile)
			profile.room.level = nextLv
		end)
		oldRoom.model:Destroy()
		local newRoom = build(player.UserId, oldRoom.slot, data)
		built[player.UserId] = newRoom
		-- Lưới tính từ góc cửa nên phòng rộng ra thì đồ dời theo góc đó. Người trong phòng dời cùng một quãng, không thì
		-- có thể đứng lọt vào giữa món đồ.
		local shift = toWorld(newRoom, 0, 0, 0) - toWorld(oldRoom, 0, 0, 0)
		for guest, owner in standingIn do
			local character = guest.Character
			if owner == player.UserId and character then
				Relocate.pivot(character, character:GetPivot() + shift)
			end
		end
		local newSize = RoomGrid.size(nextLv)
		sendStateToRoom(player.UserId)
		Net.event("Notice"):FireClient(player, {
			key = "room.upgraded",
			args = { level = nextLv, w = newSize.width, d = newSize.depth },
		})
		Log.info(
			`{player.Name}: nâng cấp phòng lên bậc {nextLv} ({newSize.width}x{newSize.depth}), phí {price}`
		)
	end)

	Net.on("BedRest", function(player: Player, on: any)
		if type(on) ~= "boolean" then
			return
		end
		if not on then
			standUp(player)
			return
		end
		if resting[player] then
			return
		end
		if not RoomService.canUse(player) then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.unavailable" })
			return
		end
		local room = built[player.UserId]
		local root = rootOf(player)
		if room == nil or root == nil then
			return
		end
		local character = player.Character :: Model
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid == nil or humanoid.Health <= 0 or character:GetAttribute(Attributes.Resting) == true then
			return -- chết, hay đang đứng dậy dở
		end
		-- D-100 (Tuán 23/12): F luôn cho nằm, kể cả khi đầy máu.
		local data = DataService.get(player)
		local level = if data then Medical.bedLevel(data) else 1
		for _, part in room.objects do
			if part:GetAttribute("ContainerKind") == "bed" and near(player, part, Config.interactRange) then
				local back = root.CFrame
				character:SetAttribute("BedLevel", level)
				character:SetAttribute(Attributes.Resting, true)
				local at = lieOn(part, character, humanoid, root)
				resting[player] = { at = at, back = back, character = character }
				return
			end
		end
		Net.event("Notice"):FireClient(player, { key = "interact.notice.far" })
	end)

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		heal(dt)
		elapsed += dt
		if elapsed >= Config.checkInterval then
			elapsed = 0
			check()
		end
	end)
end

return RoomService
