--!strict
-- Dựng lớp game của map trận và đặt người chơi vào trận (bản giao phần 2, D-006).
-- Map đang dùng do Shared/Core/RaidMap chọn (Config/RaidMaps): map thử xám TestMap, hoặc map dựng sẵn như MAP08.
--   * Map xám: dựng cả sàn, tường rìa, vật cản, vật nấp, vòng nấp quanh trại (như chặng A).
--   * Map dựng sẵn: hình học nằm sẵn ở Workspace.<worldFolder>, KHÔNG nằm trong thư mục Map (thư mục Map bị phá
--     và dựng lại mỗi trận). Chỉ đặt điểm đánh dấu, rương, đèn treo, vòng rút; chỗ lính và rương theo tọa độ.
--   * Khu cố định: điểm rút, trại lính lớn, chỗ chừa cho khu nhiệm vụ.
--   * Khu ngẫu nhiên mỗi trận: 1 điểm vào trong 6, 3 chỗ quái trong 6, 2 trại nhỏ trong 4.
--   * Map có bảng `sites` (điểm địch theo tọa độ, phiếu DM3): mỗi điểm có mặt trong trận thành một thư mục Site_<tên>
--     với chỗ từng kẻ địch (SoldierSpot, MonsterAt), hòm của điểm và đèn treo; trại kiểu cũ không dựng.
--     Điểm có `groups` thì mỗi trận các toán bốc chỗ đứng khác nhau; hòm có `top` là ứng viên hòm xịn nhất, mỗi trận
--     bốc một phần. Hòm có `look` là khối vô hình, máy người chơi đặt hình (CrateController); thiếu mẫu thì là khối xám.
--   * Điểm vào có ghép điểm rút (`extracts`): chỉ dựng vòng và điểm đánh dấu của các điểm rút đang mở; điểm vào
--     của trận ghi lên ReplicatedStorage (Config/RaidMaps.spawnAttribute) để bản đồ ở máy người chơi vẽ theo.
--   * Map có trạm rút (`extractCamp`): không vẽ vòng xám. Trận nào cả sáu chỗ cũng có lùm đá và bụi rậm với cùng khối va
--     chạm, nên nhìn vào không biết điểm rút nào mở; máy của đội có điểm rút tự đổi lùm thành trạm (ExtractCampController).
--   * Vật cản cao che tầm nhìn, vật nấp thấp, tường rìa, cột đèn ở trại.
-- Khối xám tạm: Part trơn, không màu, không chi tiết.
-- Điểm đánh dấu cho A5 (lính, quái) và A7 (điểm rút) nằm trong Map/Markers.
-- Rương (A6) là Part gắn tag "Container", thuộc tính LootTable; ContainerService lo phần lục.
-- Vật nấp thấp gắn tag "Cover" (GĐ1.5): camera không bị vật nấp đẩy lại gần.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local CrateLook = require(ReplicatedStorage.Shared.Core.CrateLook)
local CrateLooks = require(ReplicatedStorage.Shared.Config.CrateLooks)
local CrateTiers = require(ReplicatedStorage.Shared.Core.CrateTiers)
local ExtractCamp = require(ReplicatedStorage.Shared.Core.ExtractCamp)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local MapRay = require(ReplicatedStorage.Shared.Core.MapRay)
local PvpMatch = require(ReplicatedStorage.Shared.Core.PvpMatch)
local RaidLayout = require(ReplicatedStorage.Shared.Core.RaidLayout)
local RaidMap = require(ReplicatedStorage.Shared.Core.RaidMap)
local RaidMaps = require(ReplicatedStorage.Shared.Config.RaidMaps)
local RaidPlan = require(ReplicatedStorage.Shared.Core.RaidPlan)
local Events = require(script.Parent.Events)
local Relocate = require(script.Parent.Relocate)

local WALL_GREY = Color3.fromRGB(150, 150, 150)
local COVER_GREY = Color3.fromRGB(125, 125, 125)
local FLOOR_GREY = Color3.fromRGB(105, 105, 105)
local ZONE_GREY = Color3.fromRGB(175, 175, 175)

local CRATE_GREY = Color3.fromRGB(140, 140, 140)
local COVER_TAG = "Cover"

local MapService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

MapService.plan = nil :: RaidPlan.Plan?
local mapFolder: Folder? = nil
local warnedCamp = false
local random = Random.new()
-- Điểm rút đang mở của trận (RaidLayout.openExtracts theo điểm vào đã bốc).
local openExtracts: { RaidLayout.Extract } = {}
-- GĐ7 (D-023): trong PvP mỗi tổ đội có tổ hợp điểm vào + điểm rút riêng, không dùng chung.
local pvpPool: { [string]: PvpMatch.SquadAssignment } = {}
local pvpOrder: { string } = {}
local pvpAssigned: { [string]: PvpMatch.SquadAssignment } = {}
local Layout: RaidLayout.Layout = RaidMap.get()
local prebuilt = RaidLayout.prebuilt(Layout)
local FLOOR = Layout.floorY
-- Chỉ trong Studio: thuộc tính số trên Workspace ép điểm vào của trận (1..số điểm vào) để thử lần lượt từng điểm.
local STUDIO_SPAWN_ATTRIBUTE = "StudioRaidSpawn"
-- Chỉ trong Studio: thuộc tính chuỗi trên Workspace ép mức độ của trận ("easy", "normal", "hard") để thử cấp hòm
-- của từng mức mà không cần đi qua bảng điều khiển ở căn cứ. Đặt ở chế độ Edit, trước Play.
local STUDIO_LEVEL_ATTRIBUTE = "StudioRaidLevel"

-- Mức độ của trận: mức trong thông tin trận (trưởng tổ đội chọn ở bảng điều khiển); không có thì là mức mặc định.
local function raidLevel(): string
	local forced = workspace:GetAttribute(STUDIO_LEVEL_ATTRIBUTE)
	if RunService:IsStudio() and type(forced) == "string" and forced ~= "" then
		return forced
	end
	return RaidMap.level() or RaidMaps.defaultPick.level
end
-- Giây chờ máy người chơi tải vùng quanh điểm vào trước khi dời nhân vật tới (map lớn bật streaming).
local STREAM_TIMEOUT = 5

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

local function block(parent: Instance, name: string, b: RaidLayout.Block, color: Color3): Part
	local cframe = CFrame.new(b.x, b.h / 2, b.z) * CFrame.Angles(0, math.rad(b.turn or 0), 0)
	return part(parent, name, Vector3.new(b.w, b.h, b.d), cframe, color)
end

-- Điểm đánh dấu vô hình (không va chạm, tia không trúng).
local function marker(parent: Instance, name: string, x: number, z: number, attributes: { [string]: any }?): Part
	local p = part(parent, name, Vector3.new(2, 1, 2), CFrame.new(x, FLOOR + 0.5, z), ZONE_GREY)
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
	if Layout.lampBrightness <= 0 then
		return -- map luôn là ban ngày
	end
	if Layout.lampPole == false then
		-- Map dựng sẵn: nguồn sáng treo trên một khối vô hình, không va chạm, tia không trúng.
		local anchor = marker(parent, name, x, z)
		anchor.Position = Vector3.new(x, FLOOR + Layout.lampHeight, z)
		local hanging = Instance.new("PointLight")
		hanging.Range = Layout.lampRange
		hanging.Brightness = Layout.lampBrightness
		hanging.Shadows = true
		hanging.Parent = anchor
		return
	end
	local pole =
		part(parent, name, Vector3.new(0.8, Layout.lampHeight, 0.8), CFrame.new(x, Layout.lampHeight / 2, z), WALL_GREY)
	local light = Instance.new("PointLight")
	light.Range = Layout.lampRange
	light.Brightness = Layout.lampBrightness
	light.Shadows = true
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, Layout.lampHeight / 2 + 0.5, 0)
	attachment.Parent = pole
	light.Parent = attachment
	-- Đầu đèn tự phát sáng để nhìn từ xa biết đây là cột đèn.
	local head = part(
		parent,
		name .. "Head",
		Vector3.new(1.4, 0.6, 1.4),
		CFrame.new(x, Layout.lampHeight + 0.3, z),
		Color3.new(1, 1, 1)
	)
	head.Material = Enum.Material.Neon
	head.CastShadow = false
end

-- Lùm đá và bụi rậm cùng khối va chạm ở mọi điểm rút của map có trạm rút. Trả về false khi map không có trạm hoặc
-- place thiếu model (khi đó vẽ vòng xám).
local function extractCamps(parent: Instance): boolean
	local camp = Layout.extractCamp
	if camp == nil then
		return false
	end
	local folder = ReplicatedStorage:FindFirstChild(camp.folder)
	if folder == nil then
		if not warnedCamp then
			warnedCamp = true
			Log.warn(`MapService: thiếu ReplicatedStorage.{camp.folder}, điểm rút dùng vòng xám`)
		end
		return false
	end
	local holder = Instance.new("Folder")
	holder.Name = "ExtractCovers"
	for index, extract in Layout.extractionPoints do
		local spot = extract.camp
		if spot == nil then
			continue
		end
		local origin = ExtractCamp.origin(spot, FLOOR)
		for _, piece in camp.others do
			local look = ExtractCamp.clone(folder, piece, origin)
			if look then
				look:SetAttribute(ExtractCamp.INDEX_ATTRIBUTE, index)
				CollectionService:AddTag(look, ExtractCamp.COVER_TAG)
				look.Parent = holder
			end
		end
		for _, b in camp.blocks do
			local cframe = origin * CFrame.new(b.x, b.h / 2, b.z) * CFrame.Angles(0, math.rad(b.turn), 0)
			local solid = part(holder, "ExtractBlock", Vector3.new(b.w, b.h, b.d), cframe, WALL_GREY)
			solid.Transparency = 1
			solid.CastShadow = false
		end
	end
	holder.Parent = parent
	return true
end

-- Rương có tag "Container" (A6). `look`: mẫu trong Config/CrateLooks; server chỉ đặt khối va chạm vô hình cỡ của mẫu, hình do
-- máy người chơi dựng (CrateController). Không có mẫu, hay place thiếu thư mục mẫu, thì là khối xám.
-- `turn`: độ quanh trục đứng, `y`: độ cao đáy so với sàn. `tier`: cấp hòm, ghi vào tên và thuộc tính Tier.
local function crate(
	parent: Instance,
	x: number,
	z: number,
	loot: string,
	turn: number?,
	tier: number?,
	look: string?,
	y: number?
)
	local base = CFrame.new(x, FLOOR + (y or 0), z) * CFrame.Angles(0, math.rad(turn or 0), 0)
	local shape = if look then CrateLooks[look] else nil
	local size, center
	if shape then
		size = Vector3.new(shape.size[1], shape.size[2], shape.size[3])
		center = Vector3.new(shape.center[1], shape.center[2], shape.center[3])
	else
		size = Vector3.new(1, 0.7, 0.8) * Layout.crateSize
		center = Vector3.new(0, size.Y / 2, 0)
	end
	local box = part(parent, "Crate", size, base * CFrame.new(center), CRATE_GREY)
	if shape and CrateLook.folder() then
		box.Transparency = 1
		box.CastShadow = false
		box:SetAttribute(CrateLook.LOOK, look)
	end
	box:SetAttribute("LootTable", RaidLayout.crateLoot(tier, loot))
	box:SetAttribute("TitleKey", RaidLayout.crateTitleKey(tier))
	if tier then
		box:SetAttribute("Tier", tier)
	end
	CollectionService:AddTag(box, "Container")
	CollectionService:AddTag(box, "VisionTarget")
end

-- Trại: vòng vật nấp thấp có lối vào (chỉ map xám), đèn, chỗ đứng của lính, rương của trại.
-- `spots`, `crateAt`: chỗ lính đứng và rương theo tọa độ (map dựng sẵn); không có thì rải theo vòng.
local function camp(
	parent: Instance,
	name: string,
	center: RaidLayout.Point,
	size: number,
	soldiers: number,
	kind: string,
	spots: { RaidLayout.Point }?,
	crateAt: RaidLayout.Point?
)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	local half = size / 2
	local side = size * 0.35
	-- Bốn góc, mỗi góc hai đoạn: chừa lối vào ở giữa mỗi cạnh.
	local sides: { number } = if prebuilt then {} else { -1, 1 }
	for _, sx in sides do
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
	if spots then
		for _, spot in spots do
			marker(folder, "SoldierSpot", spot.x, spot.z, { camp = kind })
		end
		soldiers = 0
	end
	for i = 1, soldiers do
		local angle = (i / soldiers) * math.pi * 2
		local r = half * 0.55
		marker(folder, "SoldierSpot", center.x + math.cos(angle) * r, center.z + math.sin(angle) * r, { camp = kind })
	end
	local crates = if kind == "big" then Layout.bigCampCrates else Layout.smallCampCrates
	if crateAt and crates > 0 then
		crate(folder, crateAt.x, crateAt.z, Layout.campCrateLoot[kind])
		crates = 0
	end
	for i = 1, crates do
		local angle = (i / crates) * math.pi * 2 + math.pi / 4
		local r = half * 0.3
		crate(folder, center.x + math.cos(angle) * r, center.z + math.sin(angle) * r, Layout.campCrateLoot[kind])
	end
end

-- Một điểm địch theo tọa độ: chỗ từng kẻ địch (EnemyService đọc), hòm của điểm, đèn treo ở điểm có lính.
-- `squads`: chỗ đứng của các toán đã bốc cho trận này. `top`: các hòm trúng hòm xịn nhất.
local function site(
	parent: Instance,
	s: RaidLayout.Site,
	squads: { RaidLayout.Point }?,
	top: { [any]: boolean }?,
	peak: { [any]: boolean }?,
	rule: CrateTiers.Rule
)
	local folder = Instance.new("Folder")
	folder.Name = `Site_{s.name}`
	folder.Parent = parent
	folder:SetAttribute("Level", s.level)
	if s.enemy ~= "monster" then
		lamp(folder, "Lamp", s.x, s.z)
	end
	for _, list in { s.spots, squads or {} } do
		for _, spot in list do
			if s.enemy == "monster" then
				marker(folder, "MonsterAt", spot.x, spot.z, { site = s.name, key = s.poolKey or s.level })
			else
				marker(folder, "SoldierSpot", spot.x, spot.z, { camp = if s.enemy == "heavy" then "big" else "small" })
			end
		end
	end
	local crates: { RaidLayout.Crate } = s.crates or {}
	local best = Layout.topCrates
	for _, c in crates do
		local hit = best ~= nil and top ~= nil and top[c] == true
		local tier, look =
			CrateTiers.resolve(c, rule, if best then best.tier else nil, hit, peak ~= nil and peak[c] == true)
		local at = if hit then c.topAt or c else c
		crate(folder, at.x, at.z, c.loot, c.turn, tier, look, c.y)
	end
end

local function build(plan: RaidPlan.Plan): Folder
	local map = Instance.new("Folder")
	map.Name = "Map"
	local rule = CrateTiers.rule(Layout.crateLevels, plan.level)

	if not prebuilt then
		local size = Layout.size or 400
		part(map, "Floor", Vector3.new(size, 1, size), CFrame.new(0, -0.45, 0), FLOOR_GREY)

		-- Tường rìa: không đi qua được.
		local edge = Instance.new("Folder")
		edge.Name = "Edge"
		edge.Parent = map
		local h = Layout.edgeWallHeight
		local half = size / 2
		part(edge, "North", Vector3.new(size + 4, h, 2), CFrame.new(0, h / 2, -half - 1), WALL_GREY)
		part(edge, "South", Vector3.new(size + 4, h, 2), CFrame.new(0, h / 2, half + 1), WALL_GREY)
		part(edge, "West", Vector3.new(2, h, size + 4), CFrame.new(-half - 1, h / 2, 0), WALL_GREY)
		part(edge, "East", Vector3.new(2, h, size + 4), CFrame.new(half + 1, h / 2, 0), WALL_GREY)
	end

	local obstacles = Instance.new("Folder")
	obstacles.Name = "Obstacles"
	obstacles.Parent = map
	for i, b in Layout.obstacles do
		block(obstacles, `Obstacle{i}`, b, WALL_GREY)
	end
	local cover = Instance.new("Folder")
	cover.Name = "Cover"
	cover.Parent = map
	for i, b in Layout.cover do
		CollectionService:AddTag(block(cover, `Cover{i}`, b, COVER_GREY), COVER_TAG)
	end

	local markers = Instance.new("Folder")
	markers.Name = "Markers"
	markers.Parent = map

	-- Khu cố định.
	table.clear(openExtracts)
	local camps = extractCamps(map)
	for _, i in RaidLayout.openExtracts(Layout, plan.spawn) do
		local p = Layout.extractionPoints[i]
		table.insert(openExtracts, p)
		if camps or ReplicatedStorage:GetAttribute(Attributes.RaidMode) == "pvp" then
			continue -- không để lại dấu gì cho người khác biết điểm rút nào đang mở
		end
		local pad = part(
			map,
			`Extract{i}`,
			Vector3.new(0.2, Layout.extractionRadius * 2, Layout.extractionRadius * 2),
			CFrame.new(p.x, FLOOR + 0.15, p.z) * CFrame.Angles(0, 0, math.rad(90)),
			ZONE_GREY
		)
		pad.Shape = Enum.PartType.Cylinder
		pad.CanCollide = false
		pad.CanQuery = false
		marker(markers, "ExtractionPoint", p.x, p.z, { index = i, radius = Layout.extractionRadius })
	end
	local bigCamp = Layout.bigCamp
	if bigCamp then
		camp(map, "BigCamp", bigCamp, Layout.bigCampSize, Layout.bigCampSoldiers, "big", Layout.bigCampSpots)
	end
	-- Dấu nhiệm vụ chỉ vẽ riêng trên máy của người nhận (CX-030).
	-- Khu ngẫu nhiên của trận này.
	for _, index in plan.smallCamps do
		local c = Layout.smallCamps[index]
		camp(map, `SmallCamp{index}`, c, 18, Layout.smallCampSoldiers, "small", c.spots, c.crate)
	end
	for _, index in plan.monsterSpots do
		local p = Layout.monsterSpots[index]
		marker(markers, "MonsterSpot", p.x, p.z, { index = index })
	end
	local sites = Layout.sites
	if sites then
		local present: { number } = plan.sites or {}
		for _, index in present do
			site(
				map,
				sites[index],
				if plan.spots then plan.spots[index] else nil,
				plan.topCrates,
				plan.peakCrates,
				rule
			)
		end
	end

	local loose = Instance.new("Folder")
	loose.Name = "Crates"
	loose.Parent = map
	for _, p in Layout.looseCrates do
		crate(loose, p.x, p.z, Layout.looseCrateLoot)
	end
	local placed: { RaidLayout.Crate } = Layout.crates or {}
	for _, c in placed do
		crate(loose, c.x, c.z, c.loot, c.turn, CrateTiers.shifted(c.tier, rule))
	end

	map.Parent = workspace
	return map
end

-- Gọi `callback(plan, mapFolder)` mỗi khi một trận mới dựng xong (kẻ địch, hình nộm dùng).
function MapService.onRaid(callback: (RaidPlan.Plan, Folder) -> ())
	Events.on("RaidBuilt", function(info: any)
		callback(info.plan, info.folder)
	end)
end

-- Chỗ đứng của từng người quanh điểm vào (RaidLayout.seat), người tới trước giữ chỗ trước; trận mới thì xếp lại.
local seats: { [Player]: number } = {}

local function seatOf(player: Player): number
	local known = seats[player]
	if known then
		return known
	end
	local used: { [number]: boolean } = {}
	for other, seat in seats do
		if other.Parent then
			used[seat] = true
		end
	end
	local seat = 1
	while used[seat] do
		seat += 1
	end
	seats[player] = seat
	return seat
end

-- Điểm vào trận, quay mặt về hướng của điểm (map dựng sẵn) hoặc vào giữa map.
function MapService.spawnCFrame(spawnIndex: number?): CFrame
	local plan = MapService.plan
	local index = spawnIndex or (if plan then plan.spawn else 1)
	local p = Layout.playerSpawns[index] or Layout.playerSpawns[1]
	local position = Vector3.new(p.x, FLOOR + 4, p.z)
	local look = RaidLayout.lookAt(Layout, index)
	return CFrame.lookAt(position, Vector3.new(look.x, position.Y, look.z))
end

local function pvpSquadKey(player: Player): string
	local sq = player:GetAttribute(Attributes.Squad)
	if type(sq) == "string" and sq ~= "" then
		return sq
	end
	return `solo:{player.UserId}`
end

local function ensurePvpAssignment(player: Player): PvpMatch.SquadAssignment?
	if ReplicatedStorage:GetAttribute(Attributes.RaidMode) ~= "pvp" then
		return nil
	end
	local key = pvpSquadKey(player)
	local assignment = pvpAssigned[key]
	if not assignment and #pvpOrder < #Layout.playerSpawns then
		table.insert(pvpOrder, key)
		assignment = pvpPool[tostring(#pvpOrder)]
		pvpAssigned[key] = assignment
	end
	-- PlayerGui chỉ đồng bộ tới chủ sở hữu. Không công khai đường rút trên Player.
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local indices = if assignment then PvpMatch.encodeIndices(assignment.extractIndices) else nil
	if gui and gui:GetAttribute(Attributes.PvpExtractIndices) ~= indices then
		gui:SetAttribute(Attributes.PvpExtractIndices, indices)
	end
	return assignment
end

-- Các điểm rút đang mở của trận (map ghép điểm rút theo điểm vào thì chỉ là các điểm ghép với điểm vào đã bốc).
function MapService.extractionPoints(): { RaidLayout.Extract }
	return openExtracts
end

-- Điểm rút dành riêng cho một người chơi: PvE trả điểm chung của trận; PvP trả đúng điểm rút riêng của tổ đội đó (D-023).
function MapService.extractsFor(player: Player): { RaidLayout.Extract }
	local assign = ensurePvpAssignment(player)
	if assign == nil then
		return if ReplicatedStorage:GetAttribute(Attributes.RaidMode) == "pvp" then {} else openExtracts
	end
	local out: { RaidLayout.Extract } = {}
	for _, idx in assign.extractIndices do
		local ex = Layout.extractionPoints[idx]
		if ex then
			table.insert(out, ex)
		end
	end
	return out
end

-- Bảng của map đang dùng (Shared/Core/RaidLayout).
function MapService.layout(): RaidLayout.Layout
	return Layout
end

local function placeCharacter(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if root == nil then
		return
	end
	-- Đợi một nhịp để Roblox đặt nhân vật xong rồi mới dời tới điểm vào trận.
	task.wait()
	local player = Players:GetPlayerFromCharacter(character)
	local assign = if player then ensurePvpAssignment(player) else nil
	local target = MapService.spawnCFrame(if assign then assign.spawnIndex else nil)
	if player then
		local dx, dz = RaidLayout.seat(seatOf(player))
		target += Vector3.new(dx, 0, dz)
	end
	-- Camera ở máy người chơi tự quay nhân vật theo hướng camera: báo hướng của điểm vào để camera quay theo.
	local _, yaw, _ = target:ToOrientation()
	character:SetAttribute(Attributes.FaceYaw, yaw)
	-- Map lớn bật streaming: máy người chơi chưa có sàn ở điểm vào thì nhân vật rơi. Xin tải vùng đó trước
	-- (đứng yên chờ, tối đa STREAM_TIMEOUT giây); không được thì vẫn dời như cũ.
	if player and workspace.StreamingEnabled then
		local rootPart = root :: BasePart
		rootPart.Anchored = true
		local ok, err = pcall(function()
			player:RequestStreamAroundAsync(target.Position, STREAM_TIMEOUT)
		end)
		if not ok then
			Log.warn(`MapService: tải vùng quanh điểm vào lỗi: {err}`)
		end
		if character.Parent then
			Relocate.pivot(character, target)
			rootPart.Anchored = false
		end
		return
	end
	Relocate.pivot(character, target)
end

-- Dựng lại map với các khu ngẫu nhiên mới (A7 gọi khi vào trận mới).
function MapService.newRaid()
	if mapFolder then
		mapFolder:Destroy()
	end
	local function randInt(min: number, max: number): number
		return random:NextInteger(min, max)
	end
	local plan = RaidPlan.make(
		{
			spawns = #Layout.playerSpawns,
			monsterSpots = #Layout.monsterSpots,
			monsterSpotsUsed = Layout.monsterSpotsUsed,
			smallCamps = #Layout.smallCamps,
			smallCampsUsed = Layout.smallCampsUsed,
		},
		randInt,
		{
			-- Điểm vào và trại có thêm trường (hướng, chỗ đứng); RaidPlan chỉ đọc x, z.
			spawns = Layout.playerSpawns :: any,
			monsterSpots = Layout.monsterSpots,
			smallCamps = Layout.smallCamps :: any,
			minDistance = Layout.enemyMinDistanceFromSpawn,
		}
	)
	local forced = workspace:GetAttribute(STUDIO_SPAWN_ATTRIBUTE)
	if RunService:IsStudio() and type(forced) == "number" and Layout.playerSpawns[forced] then
		plan.spawn = forced
		Log.info(`Trận mới: Studio ép điểm vào {forced} ({STUDIO_SPAWN_ATTRIBUTE})`)
	end
	-- Cấp hòm theo mức độ của trận (Shared/Core/CrateTiers).
	plan.level = raidLevel()
	local levelRule = CrateTiers.rule(Layout.crateLevels, plan.level)
	Log.info(
		`Trận mới: mức {plan.level}, mọi hòm cộng {levelRule.shift} cấp, {levelRule.peak} điểm trúng thêm một cấp`
	)
	local sites = Layout.sites
	if sites then
		-- Bốc sau khi đã biết điểm vào (kể cả điểm ép trong Studio) để điểm pool tránh đúng điểm vào đó.
		plan.sites = RaidPlan.pickSites(
			sites :: any, -- Site có thêm trường (tên, chỗ đứng, hòm); RaidPlan chỉ đọc x, z, cấp, pool
			Layout.sitePoolUsed or {},
			Layout.playerSpawns[plan.spawn],
			Layout.enemyMinDistanceFromSpawn,
			randInt,
			plan.near
		)
		local present: { number } = plan.sites or {}
		local spots: { [number]: { RaidLayout.Point } } = {}
		for _, index in present do
			local groups = sites[index].groups
			if groups then
				spots[index] = RaidPlan.pickSquads(groups, randInt)
			end
		end
		plan.spots = spots
		local best = Layout.topCrates
		if best then
			local hits = RaidPlan.pickTopCrates(sites :: any, present, best.count, randInt)
			plan.topCrates = hits
			plan.peakCrates = CrateTiers.pickPeak(sites :: any, present, hits, levelRule.peak, randInt)
		end
	end
	MapService.plan = plan
	table.clear(seats)
	table.clear(pvpOrder)
	table.clear(pvpAssigned)
	local slots = {}
	for i = 1, #Layout.playerSpawns do
		slots[i] = tostring(i)
	end
	pvpPool = PvpMatch.assignSpawns(slots, Layout.playerSpawns, Layout.extractionPoints, randInt)
	local folder = build(plan)
	mapFolder = folder
	ReplicatedStorage:SetAttribute(RaidMaps.spawnAttribute, plan.spawn)
	Events.emit("RaidBuilt", { plan = plan, folder = folder })
	if sites then
		local names: { string } = {}
		local present: { number } = plan.sites or {}
		for _, index in present do
			table.insert(names, sites[index].name)
		end
		Log.info(
			`Trận mới: điểm vào {plan.spawn}, {#names} điểm địch ({table.concat(names, ",")}), điểm rút mở {table.concat(
				RaidLayout.openExtracts(Layout, plan.spawn),
				","
			)}`
		)
	else
		Log.info(
			`Trận mới: điểm vào {plan.spawn}, chỗ quái {table.concat(plan.monsterSpots, ",")}, trại nhỏ {table.concat(
				plan.smallCamps,
				","
			)}`
		)
	end
	for _, near in plan.near do
		Log.warn(
			`Trận mới: {near.kind} {near.index} chỉ cách điểm vào {math.floor(near.distance)} stud (dưới {Layout.enemyMinDistanceFromSpawn}), không đủ chỗ xa hơn`
		)
	end
end

function MapService:Init()
	-- Map dựng sẵn mà place thiếu thư mục hình học thì RaidMap đã chọn map xám; báo nhóm tia và thư mục cho client.
	if prebuilt then
		ReplicatedStorage:SetAttribute(MapRay.WORLD_ATTRIBUTE, Layout.worldFolder)
		ReplicatedStorage:SetAttribute(MapRay.GROUP_ATTRIBUTE, Layout.rayGroup)
		if Layout.rayGroup and MapRay.group() == nil then
			Log.warn(
				`Map {Layout.id}: nhóm va chạm {Layout.rayGroup} chưa đăng ký trong place, đạn sẽ chạm giới hạn vô hình`
			)
		end
	end
end

function MapService:Start()
	ReplicatedStorage:GetAttributeChangedSignal(Attributes.RaidMode):Connect(function()
		if ReplicatedStorage:GetAttribute(Attributes.RaidMode) ~= "pvp" or not mapFolder then
			return
		end
		-- Vé có thể tới sau khi dựng map xám.
		for _, partInstance in mapFolder:GetChildren() do
			if partInstance.Name:match("^Extract%d+$") then
				partInstance:Destroy()
			end
		end
		local markers = mapFolder:FindFirstChild("Markers")
		if markers then
			for _, v in markers:GetChildren() do
				if v.Name == "ExtractionPoint" then
					v:Destroy()
				end
			end
		end
	end)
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
	Players.PlayerRemoving:Connect(function(player: Player)
		seats[player] = nil
	end)
end

return MapService
