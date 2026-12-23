--!strict
-- MAP08 (bản Map08-R8 của bên làm map, place nguồn "Map Game 1") chép vào place trận Map1 cho bản demo.
-- Hình học nằm sẵn trong place ở Workspace.Map08; bảng này chỉ là lớp game đặt lên trên (Util/RaidLayout).
-- Lớp game (điểm vào, điểm rút, điểm địch, hòm) lấy từ trang "Đặt điểm MAP08" do Tuán đặt: Config/Map08Sites
-- (phiếu DM3, thay bản giao map tạm 23/12 của phiếu DM1). TẠM, chưa khóa vào Nhật ký thiết kế.
-- Hệ tọa độ: X sang đông, -Z lên bắc, mặt sàn Y = -0,11. Giữa hồ khoảng (2360, -160).

local Map08Sites = require("./Map08Sites")
local RaidLayout = require("../Util/RaidLayout")

local Map08: RaidLayout.Layout = {
	id = "map08",
	worldFolder = "Map08",
	-- Tia nhóm MapRay đi qua khối giới hạn vô hình (nhóm MapLimits) của map, theo ma trận va chạm của place (D-094).
	rayGroup = "MapRay",
	-- Khung bản đồ toàn màn: X 1350 đến 3450, Z -950 đến 950, làm vuông.
	bounds = { minX = 1350, minZ = -1050, size = 2100 },
	-- Ảnh tổng thể nhìn từ trên xuống, phủ đúng `bounds` (nguồn: docs/design/GD3-ban-do/anh-tai-len, tải lên 23/12).
	-- Sửa map thì dựng lại ảnh bằng nguon/dung-hinh.py rồi tải ảnh mới, thay 4 mã này.
	picture = {
		perSide = 2,
		tiles = {
			"rbxassetid://94853397634677", -- trên trái
			"rbxassetid://71532983026810", -- trên phải
			"rbxassetid://137207620640904", -- dưới trái
			"rbxassetid://123935638080123", -- dưới phải
		},
	},
	floorY = -0.11,
	subtitleKey = "map.place_map08",
	dummies = false,

	-- 6 điểm vào (mỗi trận bốc 1). Mỗi điểm vào mở 2 trong 6 điểm rút: điểm xa nhất và điểm tầm trung trong các điểm
	-- Tuán ghép với nó (bờ bên kia hồ). TẠM: ở PvE điều này khác D-004, D-006 (điểm rút luôn mở), chờ Tuán chốt.
	playerSpawns = Map08Sites.spawns,
	extractionPoints = Map08Sites.extracts,
	extractionRadius = 6,

	-- Điểm địch theo tọa độ: 17 điểm lớn (mỗi POI một điểm, 10 đến 15 lính giáp nặng), 6 điểm trung (trại 6 lính,
	-- mỗi trận bốc 3), 15 điểm nhỏ (toán 3 đến 4 quái). Hòm đi theo điểm: 566 hòm cấp 1 đến 4.
	sites = Map08Sites.sites,
	sitePoolUsed = { medium = 3 }, -- số trại trung mỗi trận, theo ô "số trại bốc mỗi trận" trên trang
	-- Điểm pool gần điểm vào đã bốc hơn số này thì nhường cho điểm xa hơn (RaidPlan.pickAway).
	enemyMinDistanceFromSpawn = 150,

	-- Trại lớn, trại nhỏ, chỗ quái kiểu cũ (bản giao map tạm) không dùng nữa.
	bigCampSize = 0,
	bigCampSoldiers = 0,
	bigCampCrates = 0,
	smallCamps = {},
	smallCampsUsed = 0,
	smallCampSoldiers = 0,
	smallCampCrates = 0,
	campCrateLoot = { big = "loot_crate_camp_big", small = "loot_crate_basic" } :: { [string]: string },
	monsterSpots = {},
	monsterSpotsUsed = 0,
	questZoneSize = 20, -- trang chưa đặt khu nhiệm vụ

	-- Hòm nằm trong từng điểm địch (sites); không có hòm lẻ.
	looseCrates = {},
	looseCrateLoot = "loot_crate_basic",
	crateSize = 3,

	-- Map dựng sẵn: MapService không dựng vật cản, vật nấp, tường rìa.
	obstacles = {},
	cover = {},
	edgeWallHeight = 0,

	lampRange = 20,
	lampBrightness = 2,
	lampHeight = 9,
	lampPole = false,

	-- Đi bộ một vòng map khoảng 10 phút: kéo một vòng ngày đêm lên 30 phút (chập tối sau 11 phút, tối hẳn sau 15).
	dayCycleMinutes = 30,
	-- Một trận MAP08 dài hơn hẳn map xám (chạy thử 23/12: 16 phút, rút xong đói và khát đều cạn). Thanh đói cạn sau
	-- 30 phút, khát sau 20 phút thay cho 15 và 10.
	survivalTimeMul = 2,
	campLabels = false,

	-- Bản đồ: mặt nước (72 hình chữ nhật gộp từ lưới 20 stud quanh 3 mesh nước), 52 nhà vào được (hộp bao tường của
	-- từng nhà, lập từ danh mục mảnh của Map08 trong Map1 ngày 23/12), rồi tên 17 khu, đặt cạnh cụm nhà để chữ không
	-- đè lên nhà (bản vẽ docs/design/GD3-ban-do). Có `picture` thì nước và nhà không vẽ nữa.
	minimap = {
		{ kind = "water", x = 2510, z = -150, w = 120, d = 360, turn = 0 },
		{ kind = "water", x = 2270, z = -170, w = 80, d = 240, turn = 0 },
		{ kind = "water", x = 2370, z = -20, w = 80, d = 180, turn = 0 },
		{ kind = "water", x = 2430, z = -300, w = 40, d = 260, turn = 0 },
		{ kind = "water", x = 2360, z = -280, w = 60, d = 140, turn = 0 },
		{ kind = "water", x = 2530, z = -1000, w = 40, d = 180, turn = 0 },
		{ kind = "water", x = 2440, z = 10, w = 20, d = 360, turn = 0 },
		{ kind = "water", x = 2420, z = 30, w = 20, d = 360, turn = 0 },
		{ kind = "water", x = 2580, z = -140, w = 20, d = 340, turn = 0 },
		{ kind = "water", x = 2480, z = 940, w = 20, d = 260, turn = 0 },
		{ kind = "water", x = 2400, z = 270, w = 20, d = 240, turn = 0 },
		{ kind = "water", x = 2380, z = 290, w = 20, d = 240, turn = 0 },
		{ kind = "water", x = 1520, z = 490, w = 60, d = 80, turn = 0 },
		{ kind = "water", x = 2520, z = 730, w = 20, d = 240, turn = 0 },
		{ kind = "water", x = 2500, z = 770, w = 20, d = 240, turn = 0 },
		{ kind = "water", x = 2220, z = -160, w = 20, d = 220, turn = 0 },
		{ kind = "water", x = 2320, z = -30, w = 20, d = 200, turn = 0 },
		{ kind = "water", x = 3320, z = 870, w = 100, d = 40, turn = 0 },
		{ kind = "water", x = 3260, z = -880, w = 60, d = 60, turn = 0 },
		{ kind = "water", x = 2520, z = -580, w = 20, d = 180, turn = 0 },
		{ kind = "water", x = 2400, z = -280, w = 20, d = 180, turn = 0 },
		{ kind = "water", x = 2200, z = -160, w = 20, d = 180, turn = 0 },
		{ kind = "water", x = 2460, z = 940, w = 20, d = 180, turn = 0 },
		{ kind = "water", x = 2540, z = -570, w = 20, d = 160, turn = 0 },
		{ kind = "water", x = 2870, z = -610, w = 80, d = 40, turn = 0 },
		{ kind = "water", x = 2600, z = -190, w = 20, d = 160, turn = 0 },
		{ kind = "water", x = 2180, z = -150, w = 20, d = 160, turn = 0 },
		{ kind = "water", x = 2340, z = 450, w = 20, d = 160, turn = 0 },
		{ kind = "water", x = 2620, z = -180, w = 20, d = 140, turn = 0 },
		{ kind = "water", x = 3200, z = -870, w = 60, d = 40, turn = 0 },
		{ kind = "water", x = 2460, z = -790, w = 20, d = 120, turn = 0 },
		{ kind = "water", x = 2320, z = -250, w = 20, d = 120, turn = 0 },
		{ kind = "water", x = 1820, z = -150, w = 60, d = 40, turn = 0 },
		{ kind = "water", x = 2280, z = -30, w = 60, d = 40, turn = 0 },
		{ kind = "water", x = 2320, z = 450, w = 20, d = 120, turn = 0 },
		{ kind = "water", x = 2490, z = 620, w = 40, d = 60, turn = 0 },
		{ kind = "water", x = 2500, z = 1030, w = 20, d = 120, turn = 0 },
		{ kind = "water", x = 2420, z = 320, w = 20, d = 100, turn = 0 },
		{ kind = "water", x = 3310, z = -870, w = 40, d = 40, turn = 0 },
		{ kind = "water", x = 2440, z = -790, w = 20, d = 80, turn = 0 },
		{ kind = "water", x = 2490, z = -730, w = 40, d = 40, turn = 0 },
		{ kind = "water", x = 2510, z = -690, w = 40, d = 40, turn = 0 },
		{ kind = "water", x = 2640, z = -170, w = 20, d = 80, turn = 0 },
		{ kind = "water", x = 2290, z = 10, w = 40, d = 40, turn = 0 },
		{ kind = "water", x = 2490, z = 40, w = 80, d = 20, turn = 0 },
		{ kind = "water", x = 2460, z = 130, w = 20, d = 80, turn = 0 },
		{ kind = "water", x = 2360, z = 390, w = 20, d = 80, turn = 0 },
		{ kind = "water", x = 2360, z = 510, w = 20, d = 80, turn = 0 },
		{ kind = "water", x = 2430, z = 570, w = 40, d = 40, turn = 0 },
		{ kind = "water", x = 2440, z = 950, w = 20, d = 80, turn = 0 },
		{ kind = "water", x = 2520, z = 1050, w = 20, d = 80, turn = 0 },
		{ kind = "water", x = 2500, z = -900, w = 20, d = 60, turn = 0 },
		{ kind = "water", x = 2600, z = -20, w = 20, d = 60, turn = 0 },
		{ kind = "water", x = 2480, z = 60, w = 60, d = 20, turn = 0 },
		{ kind = "water", x = 2380, z = 540, w = 20, d = 60, turn = 0 },
		{ kind = "water", x = 2400, z = 560, w = 20, d = 60, turn = 0 },
		{ kind = "water", x = 2540, z = 780, w = 20, d = 60, turn = 0 },
		{ kind = "water", x = 2490, z = -480, w = 40, d = 20, turn = 0 },
		{ kind = "water", x = 2470, z = -460, w = 40, d = 20, turn = 0 },
		{ kind = "water", x = 2450, z = -440, w = 40, d = 20, turn = 0 },
		{ kind = "water", x = 2470, z = 80, w = 40, d = 20, turn = 0 },
		{ kind = "water", x = 1510, z = 540, w = 40, d = 20, turn = 0 },
		{ kind = "water", x = 2460, z = 590, w = 20, d = 40, turn = 0 },
		{ kind = "water", x = 2540, z = 1070, w = 20, d = 40, turn = 0 },
		{ kind = "water", x = 2520, z = -900, w = 20, d = 20, turn = 0 },
		{ kind = "water", x = 2480, z = -860, w = 20, d = 20, turn = 0 },
		{ kind = "water", x = 2560, z = -520, w = 20, d = 20, turn = 0 },
		{ kind = "water", x = 2380, z = -200, w = 20, d = 20, turn = 0 },
		{ kind = "water", x = 2300, z = 40, w = 20, d = 20, turn = 0 },
		{ kind = "water", x = 2300, z = 460, w = 20, d = 20, turn = 0 },
		{ kind = "water", x = 2440, z = 600, w = 20, d = 20, turn = 0 },
		{ kind = "water", x = 2480, z = 760, w = 20, d = 20, turn = 0 },
		{ kind = "building", x = 1495, z = 777.5, w = 14.5, d = 18, turn = -8 },
		{ kind = "building", x = 1501.5, z = 740, w = 14.5, d = 18, turn = -16 },
		{ kind = "building", x = 1514, z = -801, w = 76.5, d = 44.5, turn = 0 },
		{ kind = "building", x = 1535, z = 833.5, w = 18, d = 14.5, turn = -10 },
		{ kind = "building", x = 1536.5, z = 704, w = 18, d = 14.5, turn = -10 },
		{ kind = "building", x = 1545, z = 799, w = 18, d = 14.5, turn = 0 },
		{ kind = "building", x = 1570, z = -250, w = 30.5, d = 22.5, turn = 15 },
		{ kind = "building", x = 1577.5, z = 785, w = 19.5, d = 24.5, turn = 15 },
		{ kind = "building", x = 1580, z = 692.5, w = 18, d = 14.5, turn = 4 },
		{ kind = "building", x = 1612.5, z = 681, w = 18, d = 14.5, turn = 42 },
		{ kind = "building", x = 1625, z = 787.5, w = 14.5, d = 18, turn = 41 },
		{ kind = "building", x = 1627.5, z = -805, w = 46.5, d = 36.5, turn = 0 },
		{ kind = "building", x = 1650, z = -765.5, w = 10.5, d = 11.5, turn = 0 },
		{ kind = "building", x = 1668.5, z = 765, w = 14.5, d = 18, turn = -6 },
		{ kind = "building", x = 1917.5, z = 332.5, w = 20.5, d = 17, turn = -15 },
		{ kind = "building", x = 1933, z = 245, w = 14.5, d = 18, turn = -5 },
		{ kind = "building", x = 1940, z = 265, w = 15, d = 12.5, turn = 42 },
		{ kind = "building", x = 1971.5, z = -638.5, w = 46.5, d = 37, turn = 0 },
		{ kind = "building", x = 1973, z = 261, w = 15, d = 12.5, turn = -9 },
		{ kind = "building", x = 1977, z = 242, w = 14.5, d = 18, turn = 22 },
		{ kind = "building", x = 2076.5, z = -112.5, w = 14.5, d = 18, turn = 0 },
		{ kind = "building", x = 2102.5, z = 577.5, w = 36.5, d = 26.5, turn = 15 },
		{ kind = "building", x = 2105, z = -167.5, w = 18, d = 14.5, turn = -20 },
		{ kind = "building", x = 2134, z = 627.5, w = 18, d = 14.5, turn = 15 },
		{ kind = "building", x = 2150, z = -56, w = 30.5, d = 22.5, turn = 0 },
		{ kind = "building", x = 2162.5, z = 684, w = 11.5, d = 10.5, turn = -19 },
		{ kind = "building", x = 2183.5, z = 627.5, w = 15, d = 12.5, turn = 20 },
		{ kind = "building", x = 2204, z = 671.5, w = 14.5, d = 18, turn = 11 },
		{ kind = "building", x = 2304, z = -497.5, w = 18, d = 14.5, turn = -15 },
		{ kind = "building", x = 2334, z = -456, w = 30.5, d = 22.5, turn = 0 },
		{ kind = "building", x = 2427.5, z = 455, w = 10.5, d = 11.5, turn = 0 },
		{ kind = "building", x = 2461.5, z = 477.5, w = 30.5, d = 22.5, turn = 0 },
		{ kind = "building", x = 2667.5, z = -115, w = 15, d = 12.5, turn = -16 },
		{ kind = "building", x = 2684, z = -85, w = 12.5, d = 15, turn = 0 },
		{ kind = "building", x = 2689, z = -137, w = 12.5, d = 15, turn = -9 },
		{ kind = "building", x = 2707, z = -133, w = 15, d = 12.5, turn = 30 },
		{ kind = "building", x = 2726, z = -64, w = 14.5, d = 18, turn = 36 },
		{ kind = "building", x = 2739, z = 519, w = 46.5, d = 37, turn = 0 },
		{ kind = "building", x = 2752.5, z = -170, w = 19.5, d = 24.5, turn = 0 },
		{ kind = "building", x = 2760, z = -720, w = 18, d = 14.5, turn = -11 },
		{ kind = "building", x = 2777.5, z = 576.5, w = 14.5, d = 18, turn = 45 },
		{ kind = "building", x = 2791.5, z = -337.5, w = 16.5, d = 20.5, turn = 0 },
		{ kind = "building", x = 2795, z = -725, w = 18, d = 14.5, turn = 2 },
		{ kind = "building", x = 2831.5, z = -650, w = 14.5, d = 18, turn = -3 },
		{ kind = "building", x = 2839, z = -761, w = 24.5, d = 19.5, turn = 30 },
		{ kind = "building", x = 2874, z = -393.5, w = 18, d = 14.5, turn = -15 },
		{ kind = "building", x = 2997.5, z = -336.5, w = 18, d = 14.5, turn = 32 },
		{ kind = "building", x = 3065, z = -263.5, w = 22.5, d = 30.5, turn = 0 },
		{ kind = "building", x = 3202.5, z = 152.5, w = 76.5, d = 44.5, turn = 0 },
		{ kind = "building", x = 3290, z = -720, w = 11.5, d = 10.5, turn = 2 },
		{ kind = "building", x = 3295, z = 720, w = 46.5, d = 36.5, turn = 0 },
		{ kind = "building", x = 3320, z = -763.5, w = 46.5, d = 36.5, turn = 0 },
		{ kind = "label", x = 1551, z = -864, w = 1, d = 1, labelKey = "map.poi.p01" },
		{ kind = "label", x = 1972, z = -685, w = 1, d = 1, labelKey = "map.poi.p02" },
		{ kind = "label", x = 2334, z = -401, w = 1, d = 1, labelKey = "map.poi.p03" },
		{ kind = "label", x = 2796, z = -803, w = 1, d = 1, labelKey = "map.poi.p04" },
		{ kind = "label", x = 3308, z = -703, w = 1, d = 1, labelKey = "map.poi.p05" },
		{ kind = "label", x = 1625, z = -291, w = 1, d = 1, labelKey = "map.poi.p06" },
		{ kind = "label", x = 2100, z = -209, w = 1, d = 1, labelKey = "map.poi.p07" },
		{ kind = "label", x = 2722, z = -217, w = 1, d = 1, labelKey = "map.poi.p08" },
		{ kind = "label", x = 3000, z = -231, w = 1, d = 1, labelKey = "map.poi.p09" },
		{ kind = "label", x = 1959, z = 183, w = 1, d = 1, labelKey = "map.poi.p10" },
		{ kind = "label", x = 1557, z = 642, w = 1, d = 1, labelKey = "map.poi.p11" },
		{ kind = "label", x = 2140, z = 535, w = 1, d = 1, labelKey = "map.poi.p12" },
		{ kind = "label", x = 2741, z = 469, w = 1, d = 1, labelKey = "map.poi.p13" },
		{ kind = "label", x = 3203, z = 99, w = 1, d = 1, labelKey = "map.poi.p14" },
		{ kind = "label", x = 3296, z = 671, w = 1, d = 1, labelKey = "map.poi.p15" },
		{ kind = "label", x = 2470, z = 519, w = 1, d = 1, labelKey = "map.poi.p16" },
		{ kind = "label", x = 2850, z = -438, w = 1, d = 1, labelKey = "map.poi.p17" },
	} :: { RaidLayout.MinimapShape },
}

return Map08
