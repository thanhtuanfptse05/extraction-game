--!strict
-- MAP08 (bản Map08-R8 của bên làm map, place nguồn "Map Game 1") chép vào place trận Map1 cho bản demo.
-- Hình học nằm sẵn trong place ở Workspace.Map08; bảng này chỉ là lớp game đặt lên trên (Util/RaidLayout).
-- TẠM: mọi vị trí và con số lấy từ bản giao map 23/12 (trien-khai/demo-map1/ban-giao-map.md, vi-tri-map08.json),
-- tính từ lưới đi được 0,5 stud của bản R6, chưa khóa vào Nhật ký thiết kế. Lý do từng chỗ: can-quyet-dinh.md mục A.
-- Hệ tọa độ: X sang đông, -Z lên bắc, mặt sàn Y = -0,11. Giữa hồ khoảng (2360, -160).

local RaidLayout = require("../Util/RaidLayout")

local Map08: RaidLayout.Layout = {
	id = "map08",
	worldFolder = "Map08",
	-- Tia nhóm MapRay đi qua khối giới hạn vô hình (nhóm MapLimits) của map, theo ma trận va chạm của place (D-094).
	rayGroup = "MapRay",
	-- Khung bản đồ toàn màn: X 1350 đến 3450, Z -950 đến 950, làm vuông.
	bounds = { minX = 1350, minZ = -1050, size = 2100 },
	floorY = -0.11,
	subtitleKey = "map.place_raid_map08",
	dummies = false,

	playerSpawns = {
		{ x = 1440, z = -690, lookX = 1545.9, lookZ = -698.2 }, -- S1 P01
		{ x = 1445, z = -200, lookX = 1535.5, lookZ = -220.3 }, -- S2 P06
		{ x = 1499.5, z = 850, lookX = 1581.2, lookZ = 740 }, -- S3 P11
		{ x = 3392, z = -806.5, lookX = 3240.3, lookZ = -717.3 }, -- S4 P05
		{ x = 3356, z = 635.5, lookX = 3244.8, lookZ = 675.5 }, -- S5 P15
		{ x = 3320, z = 60, lookX = 3289.3, lookZ = 90.4 }, -- S6 P14
	} :: { RaidLayout.Spawn },
	extractionPoints = {
		{ x = 2233.5, z = -687, labelSide = "left" }, -- A
		{ x = 2317, z = 736, labelSide = "left" }, -- B
		{ x = 2663.5, z = -568, labelSide = "right" }, -- C
		{ x = 2651, z = 689, labelSide = "right" }, -- D
	} :: { RaidLayout.Extract },
	bigCamp = { x = 2705.5, z = -105.5 } :: RaidLayout.Point, -- P08
	bigCampSpots = {
		{ x = 2732.5, z = -105.5 },
		{ x = 2664, z = -99.5 },
		{ x = 2701, z = -147 },
		{ x = 2704.5, z = -66.5 },
		{ x = 2696, z = -113 },
	} :: { RaidLayout.Point },
	smallCamps = {
		{
			x = 2362,
			z = -432.5,
			spots = { { x = 2376, z = -432.5 }, { x = 2343, z = -426 } },
			crate = { x = 2367, z = -430 },
		}, -- C1 P03
		{
			x = 2120,
			z = -60,
			spots = { { x = 2131.5, z = -52 }, { x = 2102, z = -69 } },
			crate = { x = 2125, z = -55 },
		}, -- C2 P07
		{ x = 2430, z = 440, spots = { { x = 2444, z = 440 }, { x = 2410, z = 439 } }, crate = { x = 2435, z = 445 } }, -- C3 P16
		{
			x = 2988,
			z = -292.5,
			spots = { { x = 3002, z = -293.5 }, { x = 2968, z = -289.5 } },
			crate = { x = 2993, z = -293.5 },
		}, -- C4 P09
		{
			x = 1943.5,
			z = 223.5,
			spots = { { x = 1957.5, z = 223.5 }, { x = 1923.5, z = 226.5 } },
			crate = { x = 1948.5, z = 228.5 },
		}, -- C5 P10
		{
			x = 2150,
			z = 600,
			spots = { { x = 2164, z = 600 }, { x = 2130, z = 599 } },
			crate = { x = 2155, z = 601.5 },
		}, -- C6 P12
	} :: { RaidLayout.Camp },
	monsterSpots = {
		{ x = 1634, z = -438 }, -- M01 gần P06
		{ x = 2138, z = -526 }, -- M02 gần P03
		{ x = 2118, z = 238 }, -- M03 gần P10
		{ x = 1834, z = 454 }, -- M04 gần P10
		{ x = 1822, z = 746 }, -- M05 gần P11
		{ x = 3342, z = -586 }, -- M06 gần P05
		{ x = 2878, z = -194 }, -- M07 gần P17
		{ x = 3082, z = 458 }, -- M08 gần P14
		{ x = 2894, z = 722 }, -- M09 gần P13
		{ x = 3174, z = -90 }, -- M10 gần P09
	} :: { RaidLayout.Point },
	crates = {
		{ x = 1478, z = -821, turn = 0, loot = "loot_crate_basic" }, -- P01_01
		{ x = 1607, z = -820.5, turn = 0, loot = "loot_crate_basic" }, -- P01_02
		{ x = 1950.5, z = -654.5, turn = 0, loot = "loot_crate_basic" }, -- P02_03
		{ x = 3299.5, z = -779.5, turn = 0, loot = "loot_crate_basic" }, -- P05_04
		{ x = 2718, z = 503, turn = 0, loot = "loot_crate_basic" }, -- P13_05
		{ x = 3167, z = 133, turn = 0, loot = "loot_crate_basic" }, -- P14_06
		{ x = 3274.5, z = 704.5, turn = 0, loot = "loot_crate_basic" }, -- P15_07
		{ x = 2339.5, z = -447.5, turn = 180, loot = "loot_crate_camp_big" }, -- P03_08
		{ x = 2827.5, z = -762.5, turn = 30, loot = "loot_crate_basic" }, -- P04_09
		{ x = 1557, z = -250.5, turn = 15, loot = "loot_crate_basic" }, -- P06_10
		{ x = 2162.5, z = -52, turn = 180, loot = "loot_crate_camp_big" }, -- P07_11
		{ x = 2759.5, z = -179.5, turn = -90, loot = "loot_crate_camp_big" }, -- P08_12
		{ x = 3069.5, z = -276.5, turn = -90, loot = "loot_crate_basic" }, -- P09_13
		{ x = 1917, z = 334.5, turn = 165, loot = "loot_crate_basic" }, -- P10_14
		{ x = 1573.5, z = 796, turn = 105, loot = "loot_crate_basic" }, -- P11_15
		{ x = 2097, z = 568, turn = 15, loot = "loot_crate_basic" }, -- P12_16
		{ x = 2467, z = 486, turn = 180, loot = "loot_crate_camp_big" }, -- P16_17
		{ x = 2785.5, z = -330, turn = 90, loot = "loot_crate_camp_big" }, -- P17_18
		{ x = 1650, z = -762, turn = -90, loot = "loot_crate_basic" }, -- P01_19
		{ x = 2298.5, z = -502.5, turn = -15, loot = "loot_crate_basic" }, -- P03_20
		{ x = 2754, z = -723, turn = -11, loot = "loot_crate_basic" }, -- P04_21
		{ x = 2788.5, z = -728, turn = 2, loot = "loot_crate_basic" }, -- P04_22
		{ x = 2826, z = -644, turn = 87, loot = "loot_crate_basic" }, -- P04_23
		{ x = 3293.5, z = -717.5, turn = -178, loot = "loot_crate_basic" }, -- P05_24
		{ x = 2100.5, z = -173.5, turn = -20, loot = "loot_crate_basic" }, -- P07_25
		{ x = 2071.5, z = -106, turn = 90, loot = "loot_crate_basic" }, -- P07_26
		{ x = 2662.5, z = -116.5, turn = 74, loot = "loot_crate_camp_big" }, -- P08_27
		{ x = 2690.5, z = -142, turn = -9, loot = "loot_crate_basic" }, -- P08_28
		{ x = 2711, z = -135.5, turn = -60, loot = "loot_crate_basic" }, -- P08_29
		{ x = 2684.5, z = -80, turn = 180, loot = "loot_crate_basic" }, -- P08_30
		{ x = 2726.5, z = -56, turn = 126, loot = "loot_crate_camp_big" }, -- P08_31
		{ x = 2990, z = -336, turn = 32, loot = "loot_crate_basic" }, -- P09_32
		{ x = 1928, z = 251, turn = 85, loot = "loot_crate_basic" }, -- P10_33
		{ x = 1977.5, z = 235, turn = -68, loot = "loot_crate_basic" }, -- P10_34
		{ x = 1936.5, z = 268, turn = 132, loot = "loot_crate_basic" }, -- P10_35
		{ x = 1978, z = 262, turn = -99, loot = "loot_crate_basic" }, -- P10_36
		{ x = 1497.5, z = 745.5, turn = 74, loot = "loot_crate_basic" }, -- P11_37
		{ x = 1530.5, z = 698, turn = -10, loot = "loot_crate_basic" }, -- P11_38
		{ x = 1573, z = 688.5, turn = 4, loot = "loot_crate_basic" }, -- P11_39
		{ x = 1605, z = 682, turn = 42, loot = "loot_crate_basic" }, -- P11_40
		{ x = 1663.5, z = 770.5, turn = 84, loot = "loot_crate_basic" }, -- P11_41
		{ x = 1626.5, z = 795, turn = 131, loot = "loot_crate_basic" }, -- P11_42
		{ x = 1551.5, z = 803.5, turn = 180, loot = "loot_crate_basic" }, -- P11_43
		{ x = 1490, z = 783.5, turn = 82, loot = "loot_crate_basic" }, -- P11_44
		{ x = 1540.5, z = 839.5, turn = 170, loot = "loot_crate_basic" }, -- P11_45
		{ x = 2126.5, z = 625, turn = 15, loot = "loot_crate_basic" }, -- P12_46
		{ x = 2200.5, z = 678.5, turn = 101, loot = "loot_crate_basic" }, -- P12_47
		{ x = 2165.5, z = 685, turn = -19, loot = "loot_crate_basic" }, -- P12_48
		{ x = 2188, z = 626, turn = -70, loot = "loot_crate_basic" }, -- P12_49
		{ x = 2780.5, z = 582, turn = 135, loot = "loot_crate_basic" }, -- P13_50
		{ x = 2868.5, z = -398.5, turn = -15, loot = "loot_crate_basic" }, -- P17_51
		{ x = 2427.5, z = 451.5, turn = 90, loot = "loot_crate_basic" }, -- P16_52
	} :: { RaidLayout.Crate },
	questZone = { x = 2820, z = -342.5 } :: RaidLayout.Point, -- P17
	questZoneSize = 20, -- demo chỉ hiện khung trên bản đồ, chưa có nhiệm vụ
	extractionRadius = 6,
	bigCampSize = 100, -- chỉ để vẽ khung trên bản đồ
	bigCampSoldiers = 5, -- lính giáp nặng, đứng ở bigCampSpots
	bigCampCrates = 0, -- rương của trại lớn là rương trong nhà P08 (bảng crates)
	smallCampsUsed = 4, -- mỗi trận 4 trong 6 trại nhỏ
	smallCampSoldiers = 2,
	smallCampCrates = 1, -- rương của trại chỉ có khi trại được bốc
	campCrateLoot = { big = "loot_crate_camp_big", small = "loot_crate_basic" } :: { [string]: string },
	monsterSpotsUsed = 5, -- mỗi trận 5 trong 10 chỗ, mỗi chỗ Config/Enemies.monstersPerSpot con
	-- Không chỗ địch nào trong bảng gần điểm vào dưới 209 stud; số này chỉ chặn khi sau này thêm chỗ mới.
	enemyMinDistanceFromSpawn = 150,

	-- Mỗi nhà vào được một rương, sát tường hoặc sát đồ, xa cửa (52 nhà). Nhà đóng không có rương.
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
	-- Tên khu đã ghi chỗ trại lớn (Trại ven hồ) và khu nhiệm vụ (Đài radio).
	campLabels = false,

	-- Bản đồ: mặt nước (72 hình chữ nhật gộp từ lưới 20 stud quanh 3 mesh nước), 52 nhà vào được (hộp bao tường của
	-- từng nhà, lập từ danh mục mảnh của Map08 trong Map1 ngày 23/12), rồi tên 17 khu (tâm khu theo danh mục POI của
	-- bên làm map; Đài radio, Trạm xăng, Xưởng cưa, Trại kiểm lâm dời ra để chữ không đè nhau).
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
		{ kind = "label", x = 1583, z = -787, w = 1, d = 1, labelKey = "map.poi.p01" },
		{ kind = "label", x = 1980, z = -595, w = 1, d = 1, labelKey = "map.poi.p02" },
		{ kind = "label", x = 2319, z = -472, w = 1, d = 1, labelKey = "map.poi.p03" },
		{ kind = "label", x = 2816, z = -720, w = 1, d = 1, labelKey = "map.poi.p04" },
		{ kind = "label", x = 3316, z = -745, w = 1, d = 1, labelKey = "map.poi.p05" },
		{ kind = "label", x = 1577, z = -246, w = 1, d = 1, labelKey = "map.poi.p06" },
		{ kind = "label", x = 2118, z = -99, w = 1, d = 1, labelKey = "map.poi.p07" },
		{ kind = "label", x = 2711, z = -123, w = 1, d = 1, labelKey = "map.poi.p08" },
		{ kind = "label", x = 3080, z = -240, w = 1, d = 1, labelKey = "map.poi.p09" },
		{ kind = "label", x = 1942, z = 278, w = 1, d = 1, labelKey = "map.poi.p10" },
		{ kind = "label", x = 1572, z = 759, w = 1, d = 1, labelKey = "map.poi.p11" },
		{ kind = "label", x = 2140, z = 605, w = 1, d = 1, labelKey = "map.poi.p12" },
		{ kind = "label", x = 2759, z = 543, w = 1, d = 1, labelKey = "map.poi.p13" },
		{ kind = "label", x = 3216, z = 167, w = 1, d = 1, labelKey = "map.poi.p14" },
		{ kind = "label", x = 3304, z = 729, w = 1, d = 1, labelKey = "map.poi.p15" },
		{ kind = "label", x = 2448, z = 467, w = 1, d = 1, labelKey = "map.poi.p16" },
		{ kind = "label", x = 2800, z = -410, w = 1, d = 1, labelKey = "map.poi.p17" },
	} :: { RaidLayout.MinimapShape },
}

return Map08
