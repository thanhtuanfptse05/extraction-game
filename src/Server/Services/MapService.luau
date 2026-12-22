--!strict
-- Dựng map thử xám từ bảng Shared/Config/TestMap và đặt người chơi vào trận (bản giao phần 2, D-006).
--   * Khu cố định: điểm rút, trại lính lớn, chỗ chừa cho khu nhiệm vụ.
--   * Khu ngẫu nhiên mỗi trận: 1 điểm vào trong 6, 3 chỗ quái trong 6, 2 trại nhỏ trong 4.
--   * Vật cản cao che tầm nhìn, vật nấp thấp, tường rìa, cột đèn ở trại.
-- Khối xám tạm: Part trơn, không màu, không chi tiết.
-- Điểm đánh dấu cho A5 (lính, quái) và A7 (điểm rút) nằm trong Map/Markers.
-- Rương (A6) là Part gắn tag "Container", thuộc tính LootTable; ContainerService lo phần lục.
-- Vật nấp thấp gắn tag "Cover" (GĐ1.5): camera không bị vật nấp đẩy lại gần.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Log = require(ReplicatedStorage.Shared.Util.Log)
local RaidPlan = require(ReplicatedStorage.Shared.Util.RaidPlan)
local TestMap = require(ReplicatedStorage.Shared.Config.TestMap)

local WALL_GREY = Color3.fromRGB(150, 150, 150)
local COVER_GREY = Color3.fromRGB(125, 125, 125)
local FLOOR_GREY = Color3.fromRGB(105, 105, 105)
local ZONE_GREY = Color3.fromRGB(175, 175, 175)

local CRATE_GREY = Color3.fromRGB(140, 140, 140)
local COVER_TAG = "Cover"

local MapService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

MapService.plan = nil :: RaidPlan.Plan?
local mapFolder: Folder? = nil
local random = Random.new()
local raidListeners: { (RaidPlan.Plan, Folder) -> () } = {}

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

local function block(parent: Instance, name: string, b: TestMap.Block, color: Color3): Part
	local cframe = CFrame.new(b.x, b.h / 2, b.z) * CFrame.Angles(0, math.rad(b.turn or 0), 0)
	return part(parent, name, Vector3.new(b.w, b.h, b.d), cframe, color)
end

-- Điểm đánh dấu vô hình (không va chạm, tia không trúng).
local function marker(parent: Instance, name: string, x: number, z: number, attributes: { [string]: any }?): Part
	local p = part(parent, name, Vector3.new(2, 1, 2), CFrame.new(x, 0.5, z), ZONE_GREY)
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	if attributes then
		for key, value in attributes do
			p:SetAttribute(key, value)
		end
	end
	return p
end

local function lamp(parent: Instance, name: string, x: number, z: number)
	local pole = part(
		parent,
		name,
		Vector3.new(0.8, TestMap.lampHeight, 0.8),
		CFrame.new(x, TestMap.lampHeight / 2, z),
		WALL_GREY
	)
	local light = Instance.new("PointLight")
	light.Range = TestMap.lampRange
	light.Brightness = TestMap.lampBrightness
	light.Shadows = true
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, TestMap.lampHeight / 2 + 0.5, 0)
	attachment.Parent = pole
	light.Parent = attachment
	-- Đầu đèn tự phát sáng để nhìn từ xa biết đây là cột đèn.
	local head = part(
		parent,
		name .. "Head",
		Vector3.new(1.4, 0.6, 1.4),
		CFrame.new(x, TestMap.lampHeight + 0.3, z),
		Color3.new(1, 1, 1)
	)
	head.Material = Enum.Material.Neon
	head.CastShadow = false
end

-- Rương: khối xám có tag "Container" (A6).
local function crate(parent: Instance, x: number, z: number, loot: string)
	local size = TestMap.crateSize
	local box =
		part(parent, "Crate", Vector3.new(size, size * 0.7, size * 0.8), CFrame.new(x, size * 0.35, z), CRATE_GREY)
	box:SetAttribute("LootTable", loot)
	box:SetAttribute("TitleKey", "container.crate")
	CollectionService:AddTag(box, "Container")
	CollectionService:AddTag(box, "VisionTarget")
end

-- Trại: vòng vật nấp thấp có lối vào, cột đèn, chỗ đứng của lính.
local function camp(parent: Instance, name: string, center: TestMap.Point, size: number, soldiers: number, kind: string)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	local half = size / 2
	local side = size * 0.35
	-- Bốn góc, mỗi góc hai đoạn: chừa lối vào ở giữa mỗi cạnh.
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local cx, cz = center.x + sx * (half - side / 2), center.z + sz * half
			local a = part(folder, "Cover", Vector3.new(side, 3, 1.5), CFrame.new(cx, 1.5, cz), COVER_GREY)
			CollectionService:AddTag(a, COVER_TAG)
			local ex, ez = center.x + sx * half, center.z + sz * (half - side / 2)
			local b = part(folder, "Cover", Vector3.new(1.5, 3, side), CFrame.new(ex, 1.5, ez), COVER_GREY)
			CollectionService:AddTag(b, COVER_TAG)
		end
	end
	lamp(folder, "Lamp", center.x, center.z)
	for i = 1, soldiers do
		local angle = (i / soldiers) * math.pi * 2
		local r = half * 0.55
		marker(folder, "SoldierSpot", center.x + math.cos(angle) * r, center.z + math.sin(angle) * r, { camp = kind })
	end
	local crates = if kind == "big" then TestMap.bigCampCrates else TestMap.smallCampCrates
	for i = 1, crates do
		local angle = (i / crates) * math.pi * 2 + math.pi / 4
		local r = half * 0.3
		crate(folder, center.x + math.cos(angle) * r, center.z + math.sin(angle) * r, TestMap.campCrateLoot[kind])
	end
end

local function build(plan: RaidPlan.Plan): Folder
	local map = Instance.new("Folder")
	map.Name = "Map"

	local size = TestMap.size
	part(map, "Floor", Vector3.new(size, 1, size), CFrame.new(0, -0.45, 0), FLOOR_GREY)

	-- Tường rìa: không đi qua được.
	local edge = Instance.new("Folder")
	edge.Name = "Edge"
	edge.Parent = map
	local h = TestMap.edgeWallHeight
	local half = size / 2
	part(edge, "North", Vector3.new(size + 4, h, 2), CFrame.new(0, h / 2, -half - 1), WALL_GREY)
	part(edge, "South", Vector3.new(size + 4, h, 2), CFrame.new(0, h / 2, half + 1), WALL_GREY)
	part(edge, "West", Vector3.new(2, h, size + 4), CFrame.new(-half - 1, h / 2, 0), WALL_GREY)
	part(edge, "East", Vector3.new(2, h, size + 4), CFrame.new(half + 1, h / 2, 0), WALL_GREY)

	local obstacles = Instance.new("Folder")
	obstacles.Name = "Obstacles"
	obstacles.Parent = map
	for i, b in TestMap.obstacles do
		block(obstacles, `Obstacle{i}`, b, WALL_GREY)
	end
	local cover = Instance.new("Folder")
	cover.Name = "Cover"
	cover.Parent = map
	for i, b in TestMap.cover do
		CollectionService:AddTag(block(cover, `Cover{i}`, b, COVER_GREY), COVER_TAG)
	end

	local markers = Instance.new("Folder")
	markers.Name = "Markers"
	markers.Parent = map

	-- Khu cố định.
	for i, p in TestMap.extractionPoints do
		local pad = part(
			map,
			`Extract{i}`,
			Vector3.new(0.2, TestMap.extractionRadius * 2, TestMap.extractionRadius * 2),
			CFrame.new(p.x, 0.15, p.z) * CFrame.Angles(0, 0, math.rad(90)),
			ZONE_GREY
		)
		pad.Shape = Enum.PartType.Cylinder
		pad.CanCollide = false
		marker(markers, "ExtractionPoint", p.x, p.z, { index = i, radius = TestMap.extractionRadius })
	end
	camp(map, "BigCamp", TestMap.bigCamp, TestMap.bigCampSize, TestMap.bigCampSoldiers, "big")
	local q = TestMap.questZone
	local quest = part(
		map,
		"QuestZone",
		Vector3.new(TestMap.questZoneSize, 0.1, TestMap.questZoneSize),
		CFrame.new(q.x, 0.1, q.z),
		ZONE_GREY
	)
	quest.CanCollide = false
	quest.Transparency = 0.5

	-- Khu ngẫu nhiên của trận này.
	for _, index in plan.smallCamps do
		camp(map, `SmallCamp{index}`, TestMap.smallCamps[index], 18, TestMap.smallCampSoldiers, "small")
	end
	for _, index in plan.monsterSpots do
		local p = TestMap.monsterSpots[index]
		marker(markers, "MonsterSpot", p.x, p.z, { index = index })
	end

	local loose = Instance.new("Folder")
	loose.Name = "Crates"
	loose.Parent = map
	for _, p in TestMap.looseCrates do
		crate(loose, p.x, p.z, TestMap.looseCrateLoot)
	end

	map.Parent = workspace
	return map
end

-- Gọi `callback(plan, mapFolder)` mỗi khi một trận mới dựng xong (kẻ địch, hình nộm dùng).
function MapService.onRaid(callback: (RaidPlan.Plan, Folder) -> ())
	table.insert(raidListeners, callback)
end

local function spawnPosition(): Vector3
	local plan = MapService.plan
	local index = if plan then plan.spawn else 1
	local p = TestMap.playerSpawns[index]
	return Vector3.new(p.x, 4, p.z)
end

-- Điểm vào trận, quay mặt vào giữa map.
function MapService.spawnCFrame(): CFrame
	local position = spawnPosition()
	return CFrame.lookAt(position, Vector3.new(0, position.Y, 0))
end

local function placeCharacter(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if root == nil then
		return
	end
	-- Đợi một nhịp để Roblox đặt nhân vật xong rồi mới dời tới điểm vào trận.
	task.wait()
	character:PivotTo(MapService.spawnCFrame())
end

-- Dựng lại map với các khu ngẫu nhiên mới (A7 gọi khi vào trận mới).
function MapService.newRaid()
	if mapFolder then
		mapFolder:Destroy()
	end
	local plan = RaidPlan.make({
		spawns = #TestMap.playerSpawns,
		monsterSpots = #TestMap.monsterSpots,
		monsterSpotsUsed = TestMap.monsterSpotsUsed,
		smallCamps = #TestMap.smallCamps,
		smallCampsUsed = TestMap.smallCampsUsed,
	}, function(min: number, max: number): number
		return random:NextInteger(min, max)
	end, {
		spawns = TestMap.playerSpawns,
		monsterSpots = TestMap.monsterSpots,
		smallCamps = TestMap.smallCamps,
		minDistance = TestMap.enemyMinDistanceFromSpawn,
	})
	MapService.plan = plan
	local folder = build(plan)
	mapFolder = folder
	for _, callback in raidListeners do
		task.spawn(callback, plan, folder)
	end
	Log.info(
		`Trận mới: điểm vào {plan.spawn}, chỗ quái {table.concat(plan.monsterSpots, ",")}, trại nhỏ {table.concat(
			plan.smallCamps,
			","
		)}`
	)
	for _, near in plan.near do
		Log.warn(
			`Trận mới: {near.kind} {near.index} chỉ cách điểm vào {math.floor(near.distance)} stud (dưới {TestMap.enemyMinDistanceFromSpawn}), không đủ chỗ xa hơn`
		)
	end
end

function MapService:Start()
	MapService.newRaid()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(placeCharacter)
		if player.Character then
			task.spawn(placeCharacter, player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
end

return MapService
