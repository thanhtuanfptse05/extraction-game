--!strict
-- Căn cứ khối xám (phiếu docs/demos/GD2.1-can-cu-khoi-xam.md; D-012, D-018, D-027, D-089). Bảng số: Config/Base.
--   * Sàn chung có tường bao, vòng đi sau trận (bãi xe, khu thương nhân, thang máy, về bãi xe), lối rẽ ra quán rượu
--     và khu tập bắn ở vòng ngoài. Mỗi khu một mặt sàn xám nhạt hơn và một biển tên; NPC là khối xám có tên.
--     Tên là khóa chuỗi trong thuộc tính "NameKey" (tag "BaseLabel"); BaseLabelController hiện chữ theo ngôn ngữ.
--   * Xe ở bãi xe thay cổng tạm của GĐ0: nhắc bấm phím của Roblox mang tag Config/Places.gate.tag, RaidGateService
--     lo phần bấm (vào trận một mình; bảng điều khiển ở bãi xe là GĐ3.2).
--   * Luồng khác gắn chức năng vào khối có tag: NPC nhiệm vụ khởi đầu "StarterNpc", thang máy Config/Base.elevator.tag
--     (luồng phòng riêng); bia Config/Base.range.targetTag và khối khu tập bắn Config/Base.range.volumeTag (GĐ2.7).
--   * Khối xám: Part trơn, chỉ có các mức xám, không chi tiết (ngoại lệ của luật thiết kế trước, làm sau).
--   * Place đã có folder "BaseMap" (căn cứ thật dựng tay trong Studio) thì không dựng gì. Điểm hiện: Part tên
--     "Spawn_<tên>" trong folder đó nếu có, không thì theo Config/Base.spawns.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Base)
local BaseLayout = require(ReplicatedStorage.Shared.Util.BaseLayout)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Places = require(ReplicatedStorage.Shared.Config.Places)

local FLOOR_GREY = Color3.fromRGB(105, 105, 105)
local PATH_GREY = Color3.fromRGB(135, 135, 135)
local ZONE_GREY = Color3.fromRGB(120, 120, 120)
local WALL_GREY = Color3.fromRGB(90, 90, 90)
local NPC_GREY = Color3.fromRGB(160, 160, 160)
local CAR_GREY = Color3.fromRGB(80, 80, 80)
local TARGET_GREY = Color3.fromRGB(175, 175, 175)
local LABEL_TAG = "BaseLabel"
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
	anchor:SetAttribute("NameKey", nameKey)
	anchor:SetAttribute("LabelKind", kind)
	CollectionService:AddTag(anchor, LABEL_TAG)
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
	body:SetAttribute("NameKey", def.nameKey)
	body:SetAttribute("LabelKind", "npc")
	CollectionService:AddTag(body, LABEL_TAG)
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
		CollectionService:AddTag(target, range.targetTag)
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
	volume.Transparency = 1
	volume.CanCollide = false
	volume.CanQuery = false
	volume.CanTouch = false
	CollectionService:AddTag(volume, range.volumeTag)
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
	CollectionService:AddTag(prompt, Places.gate.tag)
end

local function buildElevator(parent: Instance)
	local e = Config.elevator
	local shaft = part(
		parent,
		"Elevator",
		Vector3.new(e.size.x, e.size.y, e.size.z),
		CFrame.new(e.at.x, e.size.y / 2, e.at.z),
		WALL_GREY
	)
	CollectionService:AddTag(shaft, e.tag)
end

local function build(): Folder
	local folder = Instance.new("Folder")
	folder.Name = "BaseMap"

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

	-- Các khu.
	local zones = Instance.new("Folder")
	zones.Name = "Zones"
	zones.Parent = folder
	for _, zone in Config.zones do
		local zf = Instance.new("Folder")
		zf.Name = zone.id
		zf.Parent = zones
		pad(zf, "Pad", BaseLayout.zoneRect(zone), ZONE_GREY, 0.1)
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

-- Chỗ nhân vật hiện ra ở căn cứ: "carpark", "starter" hoặc "lobby" (sảnh thang máy). Nhân vật quay mặt về điểm
-- `face` của Config/Base.spawns. Căn cứ dựng tay có Part "Spawn_<tên>" thì theo Part đó (mặt trước của Part).
function BaseMapService.spawnCFrame(name: string): CFrame
	local map = workspace:FindFirstChild("BaseMap")
	local custom = map and map:FindFirstChild(`Spawn_{name}`, true)
	if custom and custom:IsA("BasePart") then
		return custom.CFrame + Vector3.new(0, custom.Size.Y / 2 + 3, 0)
	end
	local spawn = (Config.spawns :: any)[name] or Config.spawns.carpark
	local at = Vector3.new(spawn.at.x, 3, spawn.at.z)
	local face = Vector3.new(spawn.face.x, 3, spawn.face.z)
	if (face - at).Magnitude < 0.1 then
		return CFrame.new(at)
	end
	return CFrame.lookAt(at, face)
end

function BaseMapService:Init()
	if workspace:FindFirstChild("BaseMap") then
		Log.info("place căn cứ: đã có BaseMap, không dựng khối xám")
		return
	end
	local problems = BaseLayout.check(Config)
	if #problems > 0 then
		-- Test Lune chặn trước khi tới đây; vẫn dựng để chơi thử được, nhưng báo đỏ.
		Log.error(`Config/Base sai: {table.concat(problems, "; ")}`)
	end
	build().Parent = workspace
	Log.info(`place căn cứ: dựng căn cứ khối xám, {#Config.zones} khu`)
end

return BaseMapService
