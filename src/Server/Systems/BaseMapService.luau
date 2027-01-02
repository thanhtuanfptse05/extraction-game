--!strict
-- Căn cứ khối xám (phiếu docs/demos/GD2.1-can-cu-khoi-xam.md; D-012, D-018, D-027, D-089). Bảng số: Config/Base.
--   * Sàn chung có tường bao, vòng đi sau trận (bãi xe, khu thương nhân, thang máy, về bãi xe), lối rẽ ra quán rượu
--     và khu tập bắn ở vòng ngoài. Mỗi khu một mặt sàn xám nhạt hơn và một biển tên; NPC là khối xám có tên.
--     Tên là khóa chuỗi trong thuộc tính "NameKey" (tag "BaseLabel"); BaseLabelController hiện chữ theo ngôn ngữ.
--   * Xe ở bãi xe thay cổng tạm của GĐ0: nhắc bấm phím của Roblox, RaidGateService lo phần bấm (vào trận một mình;
--     bảng điều khiển ở bãi xe là GĐ3.2).
--   * Sảnh khối xám chỉ là một bản dựng mẫu theo hợp đồng Contracts/BaseMarkers (docs/base-map.md): mọi hệ khác tìm
--     chỗ qua tag và thuộc tính (Shared/Systems/BaseSites), không đọc tọa độ trong Config/Base. Bảng Config/Base chỉ dùng ở đây.
--   * Khối xám: Part trơn, chỉ có các mức xám, không chi tiết (ngoại lệ của luật thiết kế trước, làm sau).
--   * Place đã có folder "BaseMap" (sảnh dựng tay trong Studio) thì không dựng gì. Dựng hay không, lúc bắt đầu đều
--     kiểm sảnh (Shared/Systems/BaseMapCheck) và ghi khối thiếu, khối sai vào Output.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseLayout = require(ReplicatedStorage.Shared.Systems.BaseLayout)
local BaseMapCheck = require(ReplicatedStorage.Shared.Systems.BaseMapCheck)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local BaseSites = require(ReplicatedStorage.Shared.Systems.BaseSites)
local Config = require(ReplicatedStorage.Shared.Config.Base)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Strings = require(ReplicatedStorage.Shared.Localization.Strings)

local FLOOR_GREY = Color3.fromRGB(105, 105, 105)
local PATH_GREY = Color3.fromRGB(135, 135, 135)
local ZONE_GREY = Color3.fromRGB(120, 120, 120)
local WALL_GREY = Color3.fromRGB(90, 90, 90)
local NPC_GREY = Color3.fromRGB(160, 160, 160)
local CAR_GREY = Color3.fromRGB(80, 80, 80)
local TARGET_GREY = Color3.fromRGB(175, 175, 175)
local Tags = BaseMarkers.Tags
local Attr = BaseMarkers.Attributes
local WALL_THICKNESS = 2
local PAD_HEIGHT = 0.1

local BaseMapService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function part(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Mặt sàn mỏng nằm trên sàn chung (lối đi, sàn khu): không va chạm để khỏi vấp mép.
local function pad(parent: Instance, name: string, rect: BaseLayout.Rect, color: Color3, lift: number)
	local p = part(
		parent,
		name,
		Vector3.new(rect.size.x, PAD_HEIGHT, rect.size.z),
		CFrame.new(rect.center.x, lift, rect.center.z),
		color
	)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
end

-- Điểm treo biển tên: khối trong suốt, không va chạm; chữ do máy người chơi gắn (BaseLabelController).
local function label(parent: Instance, nameKey: string, position: Vector3, kind: string)
	local anchor = part(parent, "Label", Vector3.new(1, 1, 1), CFrame.new(position), FLOOR_GREY)
	anchor.Transparency = 1
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor:SetAttribute(Attr.NameKey, nameKey)
	anchor:SetAttribute(Attr.LabelKind, kind)
	CollectionService:AddTag(anchor, Tags.Label)
end

-- Khối trong suốt, không va chạm, không chặn đạn (khối khu, khu tập bắn, điểm hiện).
local function ghost(p: BasePart)
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
end

-- Khối đánh dấu một điểm đứng (điểm hiện, chỗ ra sảnh), mặt trước quay theo hướng `toward`.
local function standMarker(parent: Instance, name: string, at: Config.Point, toward: Vector3, tag: string): Part
	local position = Vector3.new(at.x, 0.1, at.z)
	local flat = Vector3.new(toward.X, 0, toward.Z)
	local cframe = if flat.Magnitude > 0.01 then CFrame.lookAt(position, position + flat.Unit) else CFrame.new(position)
	local p = part(parent, name, Vector3.new(4, 0.2, 4), cframe, FLOOR_GREY)
	ghost(p)
	CollectionService:AddTag(p, tag)
	return p
end

-- Tường một cạnh của khu (`side`: "n" z âm, "s" z dương, "e" x dương, "w" x âm).
local function zoneWall(parent: Instance, zone: Config.Zone, side: string)
	local h = Config.zoneWallHeight
	local c, s = zone.center, zone.size
	local size: Vector3
	local position: Vector3
	if side == "n" or side == "s" then
		local z = if side == "n" then c.z - s.z / 2 else c.z + s.z / 2
		size = Vector3.new(s.x + WALL_THICKNESS, h, WALL_THICKNESS)
		position = Vector3.new(c.x, h / 2, z)
	else
		local x = if side == "w" then c.x - s.x / 2 else c.x + s.x / 2
		size = Vector3.new(WALL_THICKNESS, h, s.z + WALL_THICKNESS)
		position = Vector3.new(x, h / 2, c.z)
	end
	part(parent, `Wall_{side}`, size, CFrame.new(position), WALL_GREY)
end

-- NPC khối xám có tên, quay mặt về tâm khu.
local function npc(parent: Instance, zone: Config.Zone, def: Config.Npc)
	local size = Config.npcSize
	local position = Vector3.new(def.at.x, size.y / 2, def.at.z)
	local center = Vector3.new(zone.center.x, size.y / 2, zone.center.z)
	local cframe = if (center - position).Magnitude > 0.1
		then CFrame.lookAt(position, center)
		else CFrame.lookAt(position, position + Vector3.new(0, 0, 1))
	local body = part(parent, `Npc_{def.id}`, Vector3.new(size.x, size.y, size.z), cframe, NPC_GREY)
	body:SetAttribute("NpcId", def.id)
	body:SetAttribute(Attr.NameKey, def.nameKey)
	body:SetAttribute(Attr.LabelKind, "npc")
	local look = cframe.LookVector
	body:SetAttribute(Attr.FaceYaw, math.deg(math.atan2(-look.X, -look.Z)))
	CollectionService:AddTag(body, Tags.Label)
	if def.tag then
		CollectionService:AddTag(body, def.tag)
	end
end

local function buildRange(parent: Instance, zone: Config.Zone)
	local range = Config.range
	-- Vạch bắn: dải xám sáng ngang khu.
	pad(
		parent,
		"FiringLine",
		{ center = { x = zone.center.x, z = range.firingLine }, size = { x = zone.size.x, z = 1 } },
		TARGET_GREY,
		0.2
	)
	local t = range.targetSize
	for index, at in range.targets do
		local target =
			part(parent, `Target{index}`, Vector3.new(t.x, t.y, t.z), CFrame.new(at.x, t.y / 2, at.z), TARGET_GREY)
		CollectionService:AddTag(target, Tags.RangeTarget)
	end
	-- Khối phủ cả khu (trong suốt, không va chạm, đạn không trúng): server xét người chơi ở trong hay ngoài.
	local h = Config.zoneWallHeight
	local volume = part(
		parent,
		"RangeVolume",
		Vector3.new(zone.size.x, h, zone.size.z),
		CFrame.new(zone.center.x, h / 2, zone.center.z),
		FLOOR_GREY
	)
	ghost(volume)
	CollectionService:AddTag(volume, Tags.ShootingRange)
end

local function buildCar(parent: Instance)
	local car = Config.car
	local body = part(
		parent,
		"Car",
		Vector3.new(car.size.x, car.size.y, car.size.z),
		CFrame.new(car.at.x, car.size.y / 2, car.at.z),
		CAR_GREY
	)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "EnterRaid"
	-- Chữ do RaidGateController đặt theo ngôn ngữ người chơi (Text.get), không để Roblox dịch lần hai.
	prompt.AutoLocalize = false
	prompt.ActionText = ""
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = Enum.KeyCode.F -- cùng phím tương tác trong trận
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = car.promptDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = body
	CollectionService:AddTag(prompt, Tags.RaidGate)
end

-- Thang máy quay mặt trước về chỗ ra sảnh; mốc chỗ ra sảnh (BaseLobbyExit) đứng trước cửa, quay lưng về thang máy.
local function buildElevator(parent: Instance)
	local e = Config.elevator
	local position = Vector3.new(e.at.x, e.size.y / 2, e.at.z)
	local lobby = Config.spawns.lobby.at
	local toward = Vector3.new(lobby.x, position.Y, lobby.z)
	local cframe = if (toward - position).Magnitude > 0.1 then CFrame.lookAt(position, toward) else CFrame.new(position)
	-- Cỡ theo trục của khối sau khi xoay: rộng (x) là cạnh dọc theo mặt trước, sâu (z) là cạnh hướng về sảnh.
	local shaft = part(parent, "Elevator", Vector3.new(e.size.z, e.size.y, e.size.x), cframe, WALL_GREY)
	CollectionService:AddTag(shaft, Tags.Elevator)
	standMarker(parent, "LobbyExit", lobby, toward - position, Tags.LobbyExit)
end

-- Khối phủ một khu (trong suốt): nhãn góc trên trái theo khu người chơi đang đứng (Shared/Systems/BaseSites.zoneAt).
local function zoneVolume(parent: Instance, zone: Config.Zone)
	local h = Config.zoneWallHeight
	local volume = part(
		parent,
		"ZoneVolume",
		Vector3.new(zone.size.x, h, zone.size.z),
		CFrame.new(zone.center.x, h / 2, zone.center.z),
		FLOOR_GREY
	)
	ghost(volume)
	volume:SetAttribute(Attr.ZoneId, zone.id)
	volume:SetAttribute(Attr.NameKey, zone.nameKey)
	CollectionService:AddTag(volume, Tags.Zone)
end

-- Điểm hiện ở bãi xe và cạnh NPC khởi đầu, quay mặt về điểm `face` của Config/Base.spawns.
local function buildSpawns(parent: Instance)
	for _, kind in BaseMarkers.SpawnKinds do
		local spawn = (Config.spawns :: any)[kind]
		if spawn then
			local toward = Vector3.new(spawn.face.x - spawn.at.x, 0, spawn.face.z - spawn.at.z)
			local marker = standMarker(parent, `Spawn_{kind}`, spawn.at, toward, Tags.Spawn)
			marker:SetAttribute(Attr.SpawnKind, kind)
		end
	end
end

local function build(): Folder
	local folder = Instance.new("Folder")
	folder.Name = BaseMarkers.Folder

	-- Sàn chung và tường bao.
	local f = Config.floor
	part(folder, "Floor", Vector3.new(f.size.x, 1, f.size.z), CFrame.new(f.center.x, -0.5, f.center.z), FLOOR_GREY)
	local walls = Instance.new("Folder")
	walls.Name = "EdgeWalls"
	walls.Parent = folder
	local h = Config.edgeWallHeight
	local x0, x1 = f.center.x - f.size.x / 2, f.center.x + f.size.x / 2
	local z0, z1 = f.center.z - f.size.z / 2, f.center.z + f.size.z / 2
	part(walls, "North", Vector3.new(f.size.x, h, WALL_THICKNESS), CFrame.new(f.center.x, h / 2, z0), WALL_GREY)
	part(walls, "South", Vector3.new(f.size.x, h, WALL_THICKNESS), CFrame.new(f.center.x, h / 2, z1), WALL_GREY)
	part(walls, "West", Vector3.new(WALL_THICKNESS, h, f.size.z), CFrame.new(x0, h / 2, f.center.z), WALL_GREY)
	part(walls, "East", Vector3.new(WALL_THICKNESS, h, f.size.z), CFrame.new(x1, h / 2, f.center.z), WALL_GREY)

	-- Vòng đi sau trận và hai lối rẽ.
	local paths = Instance.new("Folder")
	paths.Name = "Paths"
	paths.Parent = folder
	for index, rect in BaseLayout.loopRects(Config.loop) do
		pad(paths, `Loop{index}`, rect, PATH_GREY, 0.05)
	end
	for index, spur in Config.spurs do
		pad(paths, `Spur{index}`, BaseLayout.pathRect(spur), PATH_GREY, 0.05)
	end

	buildSpawns(folder)

	-- Các khu.
	local zones = Instance.new("Folder")
	zones.Name = "Zones"
	zones.Parent = folder
	for _, zone in Config.zones do
		local zf = Instance.new("Folder")
		zf.Name = zone.id
		zf.Parent = zones
		pad(zf, "Pad", BaseLayout.zoneRect(zone), ZONE_GREY, 0.1)
		zoneVolume(zf, zone)
		label(zf, zone.nameKey, Vector3.new(zone.center.x, Config.zoneLabelHeight, zone.center.z), "zone")
		local sides: { string } = zone.walls or {}
		for _, side in sides do
			zoneWall(zf, zone, side)
		end
		for _, def in zone.npcs do
			npc(zf, zone, def)
		end
		if zone.id == "carpark" then
			buildCar(zf)
		elseif zone.id == "elevator" then
			buildElevator(zf)
		elseif zone.id == "range" then
			buildRange(zf, zone)
		end
	end
	return folder
end

-- Kiểm sảnh theo hợp đồng (docs/base-map.md) và ghi kết quả vào Output. Trả về số lỗi.
function BaseMapService.check(): number
	local problems = BaseMapCheck.run(BaseSites.markers(), function(key: string): boolean
		return (Strings :: any)[key] ~= nil
	end)
	for _, problem in problems do
		if problem.level == "error" then
			Log.error(`sảnh căn cứ: {problem.text}`)
		else
			Log.warn(`sảnh căn cứ: {problem.text}`)
		end
	end
	return BaseMapCheck.errors(problems)
end

function BaseMapService:Init()
	if workspace:FindFirstChild(BaseMarkers.Folder) then
		Log.info("place căn cứ: đã có BaseMap, không dựng khối xám")
	else
		local problems = BaseLayout.check(Config)
		if #problems > 0 then
			-- Test Lune chặn trước khi tới đây; vẫn dựng để chơi thử được, nhưng báo đỏ.
			Log.error(`Config/Base sai: {table.concat(problems, "; ")}`)
		end
		build().Parent = workspace
		Log.info(`place căn cứ: dựng căn cứ khối xám, {#Config.zones} khu`)
	end
	local errors = BaseMapService.check()
	if errors == 0 then
		Log.info("sảnh căn cứ: đủ khối theo hợp đồng (docs/base-map.md)")
	end
end

return BaseMapService
