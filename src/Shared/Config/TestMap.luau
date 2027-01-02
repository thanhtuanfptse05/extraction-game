--!strict
-- Bố cục map thử xám (bản giao phần 2, D-006; kế hoạch chặng A, A3).
-- TẠM: vị trí và kích thước là thông số chỉnh khi test. Sửa bảng này là đổi map.
-- Toạ độ x, z theo stud, tâm map ở (0, 0). Map phẳng một tầng, không chỗ nào phải nhảy.

-- Cùng kiểu với các map khác (Shared/Core/RaidLayout); Config/RaidMaps chọn map cho trận. Giữ map này để thử: đặt thuộc tính
-- RaidMap = "test" trên Workspace của place (Edit, trước Play) là chơi map xám kể cả ở place đã có MAP08.

local RaidLayout = require("../Core/RaidLayout")

export type Point = RaidLayout.Point
export type Block = RaidLayout.Block

local TestMap: RaidLayout.Layout = {
	id = "test",
	size = 400,
	floorY = 0,
	edgeWallHeight = 20,

	-- Khu cố định, trận nào cũng ở nguyên chỗ.
	extractionPoints = {
		{ x = 170, z = -170 },
		{ x = -170, z = 170 },
	} :: { RaidLayout.Extract },
	extractionRadius = 6,
	bigCamp = { x = 0, z = -110 } :: Point,
	bigCampSize = 44,
	bigCampSoldiers = 5,
	questZone = { x = 120, z = 70 } :: Point, -- chỉ chừa chỗ
	questZoneSize = 20,

	-- Khu ngẫu nhiên: mỗi trận chọn từ các vị trí đặt sẵn.
	playerSpawns = {
		{ x = -180, z = -180 },
		{ x = -185, z = 0 },
		{ x = -100, z = 185 },
		{ x = 100, z = 185 },
		{ x = 185, z = 40 },
		{ x = 185, z = -70 },
	} :: { RaidLayout.Spawn },
	monsterSpots = {
		{ x = -120, z = -40 },
		{ x = -60, z = 100 },
		{ x = 40, z = 30 },
		{ x = 130, z = 130 },
		{ x = 150, z = -100 },
		{ x = -150, z = 110 },
	} :: { Point },
	monsterSpotsUsed = 3,
	smallCamps = {
		{ x = -120, z = -140 },
		{ x = 110, z = -20 },
		{ x = -40, z = 150 },
		{ x = 60, z = 110 },
	} :: { RaidLayout.Camp },
	smallCampsUsed = 2,
	smallCampSoldiers = 2,
	-- TẠM (chạy thử GĐ2 22/12): chỗ quái và trại nhỏ của trận cách điểm vào đã bốc ít nhất chừng này stud (tâm tới
	-- tâm, mặt phẳng x, z). Tầm nhìn quái 45-55 stud, chạy 16 stud/giây.
	enemyMinDistanceFromSpawn = 80,

	-- Rương (A6): mỗi trại có rương, rương trại lớn tốt hơn; thêm vài thùng rải rác.
	bigCampCrates = 3,
	smallCampCrates = 1,
	campCrateLoot = { big = "loot_crate_camp_big", small = "loot_crate_basic" } :: { [string]: string },
	looseCrateLoot = "loot_crate_basic",
	looseCrates = {
		{ x = -60, z = -52 },
		{ x = 66, z = -70 },
		{ x = -100, z = 66 },
		{ x = 25, z = 165 },
		{ x = 155, z = 75 },
		{ x = -145, z = -95 },
		{ x = 120, z = 66 },
		{ x = -30, z = 36 },
	} :: { Point },
	crateSize = 3,

	-- Vật cản: cao, chắn đường và che tầm nhìn.
	obstacles = {
		{ x = -60, z = -60, w = 30, h = 12, d = 2 },
		{ x = 60, z = -70, w = 2, h = 12, d = 30 },
		{ x = -20, z = 40, w = 24, h = 12, d = 2, turn = 30 },
		{ x = 90, z = 60, w = 2, h = 12, d = 26 },
		{ x = -100, z = 60, w = 28, h = 12, d = 2 },
		{ x = 140, z = -150, w = 20, h = 12, d = 2 },
		{ x = -150, z = -90, w = 2, h = 12, d = 30 },
		{ x = 20, z = 170, w = 30, h = 12, d = 2 },
		{ x = -170, z = 140, w = 10, h = 10, d = 10 },
		{ x = 160, z = 80, w = 12, h = 9, d = 12 },
		{ x = 30, z = -20, w = 10, h = 8, d = 10, turn = 20 },
		{ x = -80, z = 120, w = 9, h = 9, d = 9 },
		{ x = 120, z = 160, w = 10, h = 10, d = 10, turn = 45 },
		{ x = -40, z = -170, w = 12, h = 8, d = 12 },
	} :: { Block },
	-- Vật nấp: thấp cỡ nửa người, hoặc che một bên.
	cover = {
		{ x = -40, z = -30, w = 10, h = 3, d = 1.5 },
		{ x = 10, z = 70, w = 1.5, h = 3, d = 10 },
		{ x = 80, z = 20, w = 10, h = 3, d = 1.5, turn = 15 },
		{ x = -130, z = 20, w = 1.5, h = 3, d = 10 },
		{ x = 150, z = -40, w = 10, h = 3, d = 1.5 },
		{ x = -20, z = 120, w = 10, h = 3, d = 1.5 },
		{ x = 100, z = -120, w = 1.5, h = 3, d = 10 },
		{ x = -90, z = -110, w = 10, h = 3, d = 1.5 },
	} :: { Block },

	-- Nguồn sáng ở trại: đứng trong bán kính thì nhìn rõ, từ xa thấy mờ.
	lampRange = 20,
	lampBrightness = 2,
	lampHeight = 9,
}

return TestMap
