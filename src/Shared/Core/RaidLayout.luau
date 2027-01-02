--!strict
-- Bố cục một map trận (bảng trong Shared/Config: TestMap là map thử xám, Map08 là MAP08 chép từ "Map Game 1").
-- Mọi Service và Controller của trận đọc map đang dùng qua Shared/Core/RaidMap, không require thẳng một bảng.
--   * Map xám (không có worldFolder): MapService tự dựng sàn, tường rìa, vật cản, vật nấp, vòng nấp quanh trại.
--   * Map dựng sẵn (có worldFolder): hình học nằm sẵn trong place, ở Workspace.<worldFolder>, ngoài thư mục
--     Workspace.Map (MapService phá thư mục đó mỗi trận). MapService chỉ đặt điểm đánh dấu, rương, đèn, vòng rút.
-- Logic thuần: dùng chung Studio và Lune, không dùng game/script.

local MapTypes = require("../Contracts/MapTypes")

export type Point = MapTypes.Point
export type CampSpot = MapTypes.CampSpot
export type CampPiece = MapTypes.CampPiece
export type CampBlock = MapTypes.CampBlock
export type ExtractCamp = MapTypes.ExtractCamp
export type Extract = MapTypes.Extract
export type Spawn = MapTypes.Spawn
export type Camp = MapTypes.Camp
export type Crate = MapTypes.Crate

-- Cấp hòm cao nhất có tên riêng trong bảng chuỗi và bảng đồ riêng (hòm 7 cấp, D-140).
local MAX_CRATE_TIER = 7
export type SiteLevel = MapTypes.SiteLevel
export type SiteEnemy = MapTypes.SiteEnemy
export type SquadGroup = MapTypes.SquadGroup
export type Site = MapTypes.Site
export type Block = MapTypes.Block
export type MinimapShape = MapTypes.MinimapShape
export type MapPicture = MapTypes.MapPicture
export type Bounds = MapTypes.Bounds
export type Layout = MapTypes.Layout

local RaidLayout = {}

-- Map dựng sẵn hay map xám.
function RaidLayout.prebuilt(layout: Layout): boolean
	return layout.worldFolder ~= nil
end

-- Vùng bản đồ toàn màn thấy.
function RaidLayout.bounds(layout: Layout): Bounds
	if layout.bounds then
		return layout.bounds
	end
	local size = layout.size or 400
	return { minX = -size / 2, minZ = -size / 2, size = size }
end

-- Tâm khung map.
function RaidLayout.center(layout: Layout): Point
	local b = RaidLayout.bounds(layout)
	return { x = b.minX + b.size / 2, z = b.minZ + b.size / 2 }
end

-- Chỗ đứng của người thứ `index` trong tổ, lệch khỏi điểm vào (dx, dz stud): người đầu đứng đúng điểm vào, người sau
-- đứng vòng quanh. Đặt cả tổ vào một chỗ thì thân đè lên nhau, có người bị đẩy đứng trên đầu người khác.
local SEAT_RADIUS = 3 -- stud, TẠM
local SEAT_TURNS = { 0, 180, 90, 270, 45, 225, 135, 315 } -- độ
function RaidLayout.seat(index: number): (number, number)
	if index <= 1 then
		return 0, 0
	end
	local angle = math.rad(SEAT_TURNS[(index - 2) % #SEAT_TURNS + 1])
	return math.cos(angle) * SEAT_RADIUS, math.sin(angle) * SEAT_RADIUS
end

-- Điểm điểm vào quay mặt về.
function RaidLayout.lookAt(layout: Layout, index: number): Point
	local spawn = layout.playerSpawns[index]
	if spawn.lookX and spawn.lookZ then
		return { x = spawn.lookX, z = spawn.lookZ }
	end
	return RaidLayout.center(layout)
end

-- Chỉ số các điểm rút mở cho trận vào ở điểm `spawnIndex`: danh sách ghép của điểm vào (bỏ chỉ số không có trong
-- map), hoặc mọi điểm rút khi điểm vào không ghép hay không biết điểm vào.
function RaidLayout.openExtracts(layout: Layout, spawnIndex: number?): { number }
	local spawn = if spawnIndex then layout.playerSpawns[spawnIndex] else nil
	local list: { number } = {}
	if spawn and spawn.extracts then
		for _, index in spawn.extracts do
			if layout.extractionPoints[index] and table.find(list, index) == nil then
				table.insert(list, index)
			end
		end
	end
	if #list == 0 then
		for index in layout.extractionPoints do
			table.insert(list, index)
		end
	end
	return list
end

-- Khóa chuỗi tên hòm: hòm có cấp trong 1..MAX_CRATE_TIER ghi cấp, còn lại là tên chung.
function RaidLayout.crateTitleKey(tier: number?): string
	if tier and tier >= 1 and tier <= MAX_CRATE_TIER and tier % 1 == 0 then
		return `container.crate_tier{tier}`
	end
	return "container.crate"
end

-- Bảng đồ của hòm: hòm có cấp thì theo cấp (D-105), không thì dùng bảng ghi ở chỗ đặt hòm.
function RaidLayout.crateLoot(tier: number?, fallback: string): string
	if tier and tier >= 1 and tier <= MAX_CRATE_TIER and tier % 1 == 0 then
		return `loot_crate_tier{tier}`
	end
	return fallback
end

-- Chọn map cho trận. Thứ tự: thuộc tính ép (`forced`, ví dụ Workspace có RaidMap = "test" để thử map xám) nếu tên
-- có trong `maps`; rồi map dựng sẵn đầu tiên trong `order` mà place có thư mục (`hasFolder`); rồi `fallback`.
-- Trả thêm một câu báo khi tên ép không có.
function RaidLayout.pick(
	maps: { [string]: Layout },
	order: { string },
	fallback: string,
	forced: any,
	hasFolder: (name: string) -> boolean
): (string, string?)
	local note: string? = nil
	if type(forced) == "string" and forced ~= "" then
		if maps[forced] then
			return forced, nil
		end
		note = `RaidMap "{forced}" không có trong Config/RaidMaps, chọn tự động`
	end
	for _, id in order do
		local layout = maps[id]
		local folder = layout and layout.worldFolder
		if folder and hasFolder(folder) then
			return id, note
		end
	end
	return fallback, note
end

return RaidLayout
