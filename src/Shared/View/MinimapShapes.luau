--!strict
-- Hình trên bản đồ nhỏ (bản vẽ GĐ1.6-9a, 9b, 9d: bản đồ tròn, người chơi ở giữa), tính bằng stud theo trục x, z của
-- thế giới. UI/Minimap chỉ vẽ danh sách này nên mỗi place tự cấp hình của mình: place trận lấy từ bảng map đang dùng
-- (Shared/Core/RaidMap: Config/TestMap, Config/Map08...),
-- căn cứ lấy từ các khối khu (tag BaseZone, Contracts/BaseMarkers). Thay map hay dựng lại sảnh không phải sửa UI.
-- Logic thuần: dùng chung Studio và Lune, không dùng game/script.

-- building, water: nhà và mặt nước của map dựng sẵn; label: chỉ có tên (tên khu), không có hình; picture: một ô của
-- ảnh tổng thể nhìn từ trên xuống.
export type Kind =
	"picture"
	| "obstacle"
	| "cover"
	| "outline"
	| "quest"
	| "zone"
	| "extract"
	| "building"
	| "water"
	| "label"

export type Shape = {
	kind: Kind,
	x: number, -- tâm, stud
	z: number,
	w: number, -- bề ngang theo x, stud (điểm rút: đường kính)
	d: number, -- bề sâu theo z, stud
	turn: number?, -- độ, quanh trục đứng
	labelKey: string?, -- tên hiện trên bản đồ toàn màn (khóa chuỗi)
	labelArgs: { [string]: any }?,
	image: string?, -- mã ảnh của ô ảnh (kind "picture")
}

export type Block = { x: number, z: number, w: number, d: number, turn: number?, nameKey: string? }

-- Vùng vuông bao các hình (bản đồ toàn màn thấy cả map): góc trên trái (minX, minZ) và cạnh, stud.
export type Bounds = { minX: number, minZ: number, size: number }

local RaidLayout = require("../Core/RaidLayout")

local MinimapShapes = {}

-- Các ô ảnh tổng thể của map, phủ đúng khung map (RaidLayout.bounds).
local function pictureTiles(map: any, picture: any): { Shape }
	local bounds = RaidLayout.bounds(map)
	local perSide = picture.perSide
	local size = bounds.size / perSide
	local tiles: { Shape } = {}
	for index, image in picture.tiles do
		local column, row = (index - 1) % perSide, math.floor((index - 1) / perSide)
		table.insert(tiles, {
			kind = "picture",
			x = bounds.minX + (column + 0.5) * size,
			z = bounds.minZ + (row + 0.5) * size,
			w = size,
			d = size,
			image = image,
		})
	end
	return tiles
end

-- Bộ ô ảnh nét hơn cho mức phóng to của bản đồ toàn màn (UI/MapScreen chỉ nạp ô đang nằm trong khung); map không có
-- thì rỗng.
function MinimapShapes.detail(map: any): { Shape }
	local detail = map.picture and map.picture.detail
	return if detail then pictureTiles(map, detail) else {}
end

-- Place trận: ảnh tổng thể của map (có thì thay nước và nhà), hình thêm của map (nước, nhà, tên khu), vật cản, chỗ nấp, trại lớn (khung), khu nhiệm vụ (khung cam),
-- điểm rút (tròn xanh lá). Nước vẽ trước, nhà sau, nên điểm rút luôn nằm trên.
-- `spawnIndex`: điểm vào của trận đang chơi; map ghép điểm rút theo điểm vào thì chỉ vẽ các điểm rút đang mở
-- (RaidLayout.openExtracts). Tên điểm rút (A, B...) theo thứ tự trong bảng map nên không đổi giữa các trận.
function MinimapShapes.fromRaidMap(
	map: any,
	spawnIndex: number?,
	needsZone: boolean?,
	extractIndices: { number }?
): { Shape }
	local shapes: { Shape } = if map.picture then pictureTiles(map, map.picture) else {}
	local extra = map.minimap or {}
	local extraKinds: { Kind } = if map.picture then { "label" } else { "water", "building", "label" }
	for _, kind in extraKinds do
		for _, s in extra do
			if s.kind == kind then
				table.insert(
					shapes,
					{ kind = s.kind, x = s.x, z = s.z, w = s.w, d = s.d, turn = s.turn, labelKey = s.labelKey }
				)
			end
		end
	end
	for _, b in map.obstacles do
		table.insert(shapes, { kind = "obstacle", x = b.x, z = b.z, w = b.w, d = b.d, turn = b.turn })
	end
	for _, b in map.cover do
		table.insert(shapes, { kind = "cover", x = b.x, z = b.z, w = b.w, d = b.d, turn = b.turn })
	end
	-- Map có tên khu thì khung trại và khu nhiệm vụ không ghi tên nữa (chạy thử MAP08: chữ đè nhau); chú thích bản
	-- đồ vẫn giải nghĩa hai khung.
	local campLabels = map.campLabels ~= false
	if map.bigCamp then
		table.insert(shapes, {
			kind = "outline",
			x = map.bigCamp.x,
			z = map.bigCamp.z,
			w = map.bigCampSize,
			d = map.bigCampSize,
			labelKey = if campLabels then "map.big_camp" else nil,
		})
	end
	if needsZone and map.questZone then
		table.insert(shapes, {
			kind = "quest",
			x = map.questZone.x,
			z = map.questZone.z,
			w = map.questZoneSize,
			d = map.questZoneSize,
			labelKey = if campLabels then "map.quest_zone" else nil,
		})
	end
	local open: { number } = if extractIndices then extractIndices else RaidLayout.openExtracts(map, spawnIndex)
	for _, index in open do
		local p = map.extractionPoints[index]
		if p == nil then
			continue
		end
		local size = map.extractionRadius * 2
		table.insert(shapes, {
			kind = "extract",
			x = p.x,
			z = p.z,
			w = size,
			d = size,
			labelKey = "map.extract_named",
			labelArgs = { name = string.char(64 + index) }, -- i18n-ignore: chữ cái đặt tên điểm rút A, B...
		})
	end
	return shapes
end

MinimapShapes.fromTestMap = MinimapShapes.fromRaidMap

-- Căn cứ: mỗi khối khu thành một khung. Khối to nhất vẽ trước để khu nhỏ nằm trên.
function MinimapShapes.fromZones(blocks: { Block }): { Shape }
	local sorted = table.clone(blocks)
	table.sort(sorted, function(a, b)
		return a.w * a.d > b.w * b.d
	end)
	local shapes: { Shape } = {}
	for _, b in sorted do
		table.insert(shapes, { kind = "zone", x = b.x, z = b.z, w = b.w, d = b.d, turn = b.turn, labelKey = b.nameKey })
	end
	return shapes
end

-- Các loại hình đang có: chú thích của bản đồ toàn màn chỉ liệt kê thứ có thật trên bản đồ.
function MinimapShapes.kinds(shapes: { Shape }): { [string]: boolean }
	local kinds: { [string]: boolean } = {}
	for _, shape in shapes do
		kinds[shape.kind] = true
	end
	return kinds
end

-- Vùng vuông bao mọi hình, chừa `margin` stud mỗi bên. Không có hình thì vùng 1 stud quanh gốc.
function MinimapShapes.bounds(shapes: { Shape }, margin: number): Bounds
	if #shapes == 0 then
		return { minX = -0.5, minZ = -0.5, size = 1 }
	end
	local minX, minZ, maxX, maxZ = math.huge, math.huge, -math.huge, -math.huge
	for _, shape in shapes do
		-- Hình xoay thì lấy nửa đường chéo cho chắc.
		local halfW, halfD = shape.w / 2, shape.d / 2
		if shape.turn and shape.turn % 90 ~= 0 then
			local half = math.sqrt(halfW * halfW + halfD * halfD)
			halfW, halfD = half, half
		elseif shape.turn and (shape.turn % 180) == 90 then
			halfW, halfD = halfD, halfW
		end
		minX = math.min(minX, shape.x - halfW)
		maxX = math.max(maxX, shape.x + halfW)
		minZ = math.min(minZ, shape.z - halfD)
		maxZ = math.max(maxZ, shape.z + halfD)
	end
	local size = math.max(maxX - minX, maxZ - minZ) + margin * 2
	local centerX, centerZ = (minX + maxX) / 2, (minZ + maxZ) / 2
	return { minX = centerX - size / 2, minZ = centerZ - size / 2, size = size }
end

-- Chỗ đặt gốc thế giới (0, 0) trong khung tròn bán kính `radius` px để người chơi ở (x, z) nằm giữa.
function MinimapShapes.origin(x: number, z: number, perStud: number, radius: number): (number, number)
	return radius - x * perStud, radius - z * perStud
end

return MinimapShapes
