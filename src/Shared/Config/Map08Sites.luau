--!strict
-- Lớp game của MAP08 theo trang "Đặt điểm MAP08" (Tuán tự đặt, Claude chỉnh vị trí theo lưới đi được 0,5 stud của
-- bản Map08-R6), đọc từ trang ngày 23/12/2026. TỆP SINH TỪ DỮ LIỆU TRANG: muốn đổi vị trí thì sửa trên trang rồi
-- sinh lại, không sửa tay từng dòng. Phiếu DM3.
--   * Điểm vào V<n>, điểm rút R<n>, điểm địch L<n> (lớn), T<n> (trung), N<n> (nhỏ), hòm H<n>: đúng tên trên trang.
--   * Mỗi điểm vào mở hai điểm rút trong các điểm đã ghép: điểm xa nhất và điểm tầm trung theo đường đi bộ.
--   * Chỗ từng kẻ địch đứng (`spots`) do Claude rải quanh điểm (trang chỉ có một điểm và số con): điểm lớn rải trong
--     khu hòm, 3 chỗ đầu cạnh hòm cấp cao nhất; điểm trung trong 26 stud, điểm nhỏ trong 13 stud.
--   * TẠM: cấp hòm chưa có bảng loot riêng (cấp 1, 2 dùng loot_crate_basic; cấp 3, 4 dùng loot_crate_camp_big).

local RaidLayout = require("../Util/RaidLayout")

local BASIC = "loot_crate_basic"
local GOOD = "loot_crate_camp_big"

local spawns: { RaidLayout.Spawn } = {
	{ x = 2087, z = 66, lookX = 2087.5, lookZ = 41, extracts = { 4, 5 } }, -- V1: xa nhất R4 (2910 stud đi bộ), tầm trung R5 (2418)
	{ x = 2310.5, z = -689, lookX = 2285.5, lookZ = -686.5, extracts = { 6, 5 } }, -- V2: xa nhất R6 (2328 stud đi bộ), tầm trung R5 (1746)
	{ x = 1777.5, z = 614, lookX = 1792.5, lookZ = 634, extracts = { 4, 5 } }, -- V3: xa nhất R4 (2613 stud đi bộ), tầm trung R5 (2121)
	{ x = 2621, z = 731.5, lookX = 2597, lookZ = 739, extracts = { 3, 1 } }, -- V4: xa nhất R3 (2534 stud đi bộ), tầm trung R1 (1446)
	{ x = 2996, z = -677.5, lookX = 3016.5, lookZ = -692.5, extracts = { 2, 1 } }, -- V6: xa nhất R2 (3162 stud đi bộ), tầm trung R1 (2499)
	{ x = 3147, z = -39, lookX = 3150.5, lookZ = -14, extracts = { 1, 2 } }, -- V7: xa nhất R1 (2659 stud đi bộ), tầm trung R2 (2290)
}

local extracts: { RaidLayout.Extract } = {
	{ x = 2030, z = -161 }, -- R1
	{ x = 1796, z = 441.5 }, -- R2
	{ x = 1817.5, z = -646.5 }, -- R3
	{ x = 3177.5, z = -486 }, -- R4
	{ x = 3099, z = -22 }, -- R5
	{ x = 3163.5, z = 492.5 }, -- R6
}

local sites: { RaidLayout.Site } = {
	{
		name = "L1", -- P08
		level = "large",
		enemy = "heavy",
		x = 2703.5,
		z = -94.5,
		spots = {
			{ x = 2692, z = -112 },
			{ x = 2704, z = -112 },
			{ x = 2686, z = -100 },
			{ x = 2742, z = -64 },
			{ x = 2764, z = -120 },
			{ x = 2728, z = -168 },
			{ x = 2662, z = -164 },
			{ x = 2654, z = -62 },
			{ x = 2642, z = -120 },
			{ x = 2698, z = -62 },
			{ x = 2696, z = -150 },
			{ x = 2768, z = -160 },
		},
		crates = {
			{ x = 2695, z = -108.5, turn = 20, loot = GOOD, tier = 4 }, -- H331
			{ x = 2671.5, z = -118, turn = -10, loot = GOOD, tier = 3 }, -- H99
			{ x = 2684.5, z = -81, turn = 80, loot = GOOD, tier = 3 }, -- H100
			{ x = 2726.5, z = -69.5, turn = -65, loot = GOOD, tier = 3 }, -- H101
			{ x = 2690, z = -141, turn = 90, loot = GOOD, tier = 3 }, -- H102
			{ x = 2711.5, z = -135, turn = 65, loot = GOOD, tier = 3 }, -- H103
			{ x = 2755.5, z = -172.5, turn = 30, loot = GOOD, tier = 3 }, -- H104
			{ x = 2764, z = -165.5, turn = 90, loot = GOOD, tier = 3 }, -- H105
			{ x = 2654, z = -78.5, turn = -65, loot = BASIC, tier = 2 }, -- H149
			{ x = 2666, z = -65, turn = 5, loot = BASIC, tier = 2 }, -- H150
			{ x = 2708, z = -84, turn = 30, loot = BASIC, tier = 2 }, -- H151
			{ x = 2645, z = -104.5, turn = 75, loot = BASIC, tier = 2 }, -- H152
			{ x = 2733, z = -94.5, turn = 15, loot = BASIC, tier = 2 }, -- H153
			{ x = 2735.5, z = -116.5, turn = 70, loot = BASIC, tier = 2 }, -- H154
			{ x = 2702, z = -107.5, turn = -60, loot = BASIC, tier = 2 }, -- H155
			{ x = 2686, z = -168.5, turn = -60, loot = BASIC, tier = 1 }, -- H334
			{ x = 2711, z = -162.5, turn = 70, loot = BASIC, tier = 1 }, -- H335
			{ x = 2789, z = -156.5, turn = -15, loot = BASIC, tier = 1 }, -- H336
			{ x = 2742.5, z = -149.5, turn = 90, loot = BASIC, tier = 1 }, -- H337
			{ x = 2702, z = -58.5, turn = -60, loot = BASIC, tier = 1 }, -- H338
			{ x = 2732, z = -44, turn = -80, loot = BASIC, tier = 1 }, -- H339
			{ x = 2639.5, z = -59.5, turn = -35, loot = BASIC, tier = 1 }, -- H340
			{ x = 2668, z = -96, turn = 90, loot = BASIC, tier = 1 }, -- H341
			{ x = 2755, z = -92, turn = 85, loot = BASIC, tier = 1 }, -- H342
			{ x = 2669, z = -157, turn = -15, loot = BASIC, tier = 1 }, -- H343
			{ x = 2682, z = -54, turn = 55, loot = BASIC, tier = 1 }, -- H344
			{ x = 2747.5, z = -131, turn = 90, loot = BASIC, tier = 1 }, -- H345
			{ x = 2632.5, z = -91, turn = -35, loot = BASIC, tier = 1 }, -- H346
			{ x = 2730, z = -136, turn = -15, loot = BASIC, tier = 1 }, -- H347
			{ x = 2741, z = -183, turn = 60, loot = BASIC, tier = 1 }, -- H348
			{ x = 2740.5, z = -166, turn = 90, loot = BASIC, tier = 1 }, -- H349
			{ x = 2719.5, z = -119, turn = 85, loot = BASIC, tier = 1 }, -- H350
			{ x = 2638, z = -75.5, turn = 20, loot = BASIC, tier = 1 }, -- H351
			{ x = 2739, z = -59.5, turn = 60, loot = BASIC, tier = 1 }, -- H352
			{ x = 2702, z = -123, turn = -45, loot = BASIC, tier = 1 }, -- H353
		},
	},
	{
		name = "L2", -- P05
		level = "large",
		enemy = "heavy",
		x = 3311.5,
		z = -750,
		spots = {
			{ x = 3328, z = -740 },
			{ x = 3316, z = -740 },
			{ x = 3340, z = -740 },
			{ x = 3268, z = -776 },
			{ x = 3260, z = -716 },
			{ x = 3210, z = -758 },
			{ x = 3296, z = -672 },
			{ x = 3204, z = -694 },
			{ x = 3250, z = -672 },
			{ x = 3318, z = -702 },
			{ x = 3282, z = -744 },
			{ x = 3246, z = -748 },
			{ x = 3186, z = -728 },
		},
		crates = {
			{ x = 3327.5, z = -755.5, turn = 0, loot = GOOD, tier = 4 }, -- H329
			{ x = 3300.5, z = -779.5, turn = 10, loot = GOOD, tier = 3 }, -- H111
			{ x = 3302, z = -758.5, turn = 35, loot = GOOD, tier = 3 }, -- H112
			{ x = 3317.5, z = -766, turn = 90, loot = GOOD, tier = 3 }, -- H113
			{ x = 3337.5, z = -755, turn = -5, loot = GOOD, tier = 3 }, -- H114
			{ x = 3293.5, z = -717.5, turn = 30, loot = GOOD, tier = 3 }, -- H115
			{ x = 3309.5, z = -725, turn = -25, loot = BASIC, tier = 2 }, -- H129
			{ x = 3298.5, z = -700, turn = 20, loot = BASIC, tier = 2 }, -- H130
			{ x = 3274, z = -748, turn = 35, loot = BASIC, tier = 2 }, -- H131
			{ x = 3282.5, z = -776, turn = 90, loot = BASIC, tier = 2 }, -- H132
			{ x = 3244.5, z = -760, turn = 10, loot = BASIC, tier = 2 }, -- H133
			{ x = 3232.5, z = -747, turn = 0, loot = BASIC, tier = 2 }, -- H134
			{ x = 3188.5, z = -748, turn = -70, loot = BASIC, tier = 2 }, -- H135
			{ x = 3233.5, z = -676, turn = 15, loot = BASIC, tier = 2 }, -- H136
			{ x = 3201, z = -699.5, turn = -85, loot = BASIC, tier = 2 }, -- H137
			{ x = 3294.5, z = -806.5, turn = -55, loot = BASIC, tier = 1 }, -- H354
			{ x = 3266, z = -796.5, turn = -85, loot = BASIC, tier = 1 }, -- H355
			{ x = 3237, z = -786.5, turn = -45, loot = BASIC, tier = 1 }, -- H356
			{ x = 3336.5, z = -784, turn = 0, loot = BASIC, tier = 1 }, -- H357
			{ x = 3195.5, z = -774.5, turn = 85, loot = BASIC, tier = 1 }, -- H358
			{ x = 3169.5, z = -766, turn = -80, loot = BASIC, tier = 1 }, -- H359
			{ x = 3360.75, z = -765, turn = 20, loot = BASIC, tier = 1 }, -- H360
			{ x = 3221.5, z = -716, turn = 0, loot = BASIC, tier = 1 }, -- H361
			{ x = 3261, z = -677, turn = 0, loot = BASIC, tier = 1 }, -- H362
			{ x = 3248, z = -654, turn = 85, loot = BASIC, tier = 1 }, -- H363
			{ x = 3263, z = -724.5, turn = 0, loot = BASIC, tier = 1 }, -- H364
			{ x = 3323, z = -697, turn = -35, loot = BASIC, tier = 1 }, -- H365
			{ x = 3219.75, z = -769.25, turn = -30, loot = BASIC, tier = 1 }, -- H366
			{ x = 3333.5, z = -719, turn = 90, loot = BASIC, tier = 1 }, -- H367
			{ x = 3274.5, z = -698, turn = -85, loot = BASIC, tier = 1 }, -- H368
			{ x = 3210.5, z = -738, turn = 5, loot = BASIC, tier = 1 }, -- H369
			{ x = 3357, z = -742, turn = 25, loot = BASIC, tier = 1 }, -- H370
			{ x = 3222, z = -694.5, turn = 85, loot = BASIC, tier = 1 }, -- H371
			{ x = 3168, z = -744, turn = -85, loot = BASIC, tier = 1 }, -- H372
			{ x = 3258.5, z = -778.5, turn = -10, loot = BASIC, tier = 1 }, -- H373
		},
	},
	{
		name = "L3", -- P04
		level = "large",
		enemy = "heavy",
		x = 2799.5,
		z = -686.5,
		spots = {
			{ x = 2822, z = -758 },
			{ x = 2844, z = -748 },
			{ x = 2828, z = -746 },
			{ x = 2800, z = -686 },
			{ x = 2764, z = -734 },
			{ x = 2744, z = -664 },
			{ x = 2860, z = -684 },
			{ x = 2824, z = -634 },
			{ x = 2782, z = -644 },
			{ x = 2868, z = -642 },
			{ x = 2764, z = -696 },
			{ x = 2830, z = -708 },
			{ x = 2830, z = -668 },
			{ x = 2868, z = -720 },
		},
		crates = {
			{ x = 2834.5, z = -763, turn = 30, loot = GOOD, tier = 4 }, -- H327
			{ x = 2836, z = -654.5, turn = -85, loot = GOOD, tier = 3 }, -- H116
			{ x = 2800.5, z = -722, turn = -15, loot = GOOD, tier = 3 }, -- H117
			{ x = 2755.5, z = -722.5, turn = -20, loot = GOOD, tier = 3 }, -- H118
			{ x = 2835.5, z = -751, turn = 25, loot = GOOD, tier = 3 }, -- H119
			{ x = 2841, z = -766, turn = 25, loot = GOOD, tier = 3 }, -- H120
			{ x = 2844, z = -715, turn = 15, loot = BASIC, tier = 2 }, -- H121
			{ x = 2797, z = -701, turn = 0, loot = BASIC, tier = 2 }, -- H122
			{ x = 2769.5, z = -693.5, turn = -30, loot = BASIC, tier = 2 }, -- H123
			{ x = 2743.5, z = -681, turn = 0, loot = BASIC, tier = 2 }, -- H124
			{ x = 2759.5, z = -655, turn = 85, loot = BASIC, tier = 2 }, -- H125
			{ x = 2811, z = -636.5, turn = 10, loot = BASIC, tier = 2 }, -- H126
			{ x = 2865.5, z = -662, turn = 65, loot = BASIC, tier = 2 }, -- H127
			{ x = 2848.5, z = -695, turn = 5, loot = BASIC, tier = 2 }, -- H128
			{ x = 2851, z = -791.5, turn = -85, loot = BASIC, tier = 1 }, -- H374
			{ x = 2808, z = -754, turn = -25, loot = BASIC, tier = 1 }, -- H375
			{ x = 2863, z = -752, turn = -10, loot = BASIC, tier = 1 }, -- H376
			{ x = 2744.5, z = -747.5, turn = -45, loot = BASIC, tier = 1 }, -- H377
			{ x = 2776.5, z = -738, turn = 55, loot = BASIC, tier = 1 }, -- H378
			{ x = 2730.25, z = -716.75, turn = 45, loot = BASIC, tier = 1 }, -- H379
			{ x = 2821.5, z = -692, turn = 10, loot = BASIC, tier = 1 }, -- H380
			{ x = 2890, z = -673.5, turn = 85, loot = BASIC, tier = 1 }, -- H381
			{ x = 2717.5, z = -672, turn = -5, loot = BASIC, tier = 1 }, -- H382
			{ x = 2733.5, z = -649.5, turn = 25, loot = BASIC, tier = 1 }, -- H383
			{ x = 2776.5, z = -635, turn = 0, loot = BASIC, tier = 1 }, -- H384
			{ x = 2795.5, z = -615, turn = 0, loot = BASIC, tier = 1 }, -- H385
			{ x = 2780.5, z = -670, turn = -85, loot = BASIC, tier = 1 }, -- H386
			{ x = 2867.5, z = -709, turn = -55, loot = BASIC, tier = 1 }, -- H387
			{ x = 2831, z = -627.5, turn = 85, loot = BASIC, tier = 1 }, -- H388
			{ x = 2869, z = -687, turn = 55, loot = BASIC, tier = 1 }, -- H389
			{ x = 2890.5, z = -651.5, turn = 5, loot = BASIC, tier = 1 }, -- H390
			{ x = 2866, z = -776.75, turn = 30, loot = BASIC, tier = 1 }, -- H391
		},
	},
	{
		name = "L4", -- P03
		level = "large",
		enemy = "heavy",
		x = 2347.5,
		z = -439.5,
		spots = {
			{ x = 2334, z = -472 },
			{ x = 2346, z = -472 },
			{ x = 2354, z = -462 },
			{ x = 2402, z = -426 },
			{ x = 2410, z = -486 },
			{ x = 2306, z = -426 },
			{ x = 2372, z = -502 },
			{ x = 2370, z = -432 },
			{ x = 2388, z = -460 },
			{ x = 2302, z = -486 },
			{ x = 2426, z = -454 },
		},
		crates = {
			{ x = 2335, z = -461.5, turn = -85, loot = GOOD, tier = 4 }, -- H328
			{ x = 2323.5, z = -452, turn = 5, loot = GOOD, tier = 3 }, -- H17
			{ x = 2344.75, z = -464.75, turn = 60, loot = GOOD, tier = 3 }, -- H18
			{ x = 2346.5, z = -453, turn = 65, loot = GOOD, tier = 3 }, -- H19
			{ x = 2305.5, z = -498.5, turn = -20, loot = GOOD, tier = 3 }, -- H20
			{ x = 2307.5, z = -491.5, turn = -10, loot = GOOD, tier = 3 }, -- H21
			{ x = 2370.5, z = -492, turn = 50, loot = BASIC, tier = 2 }, -- H22
			{ x = 2374, z = -446, turn = -10, loot = BASIC, tier = 2 }, -- H23
			{ x = 2340.5, z = -487.5, turn = -80, loot = BASIC, tier = 2 }, -- H24
			{ x = 2365, z = -429.5, turn = -15, loot = BASIC, tier = 2 }, -- H204
			{ x = 2393, z = -459, turn = 35, loot = BASIC, tier = 2 }, -- H205
			{ x = 2422, z = -477.5, turn = 60, loot = BASIC, tier = 2 }, -- H206
			{ x = 2394, z = -505, turn = 45, loot = BASIC, tier = 1 }, -- H392
			{ x = 2279, z = -499, turn = 45, loot = BASIC, tier = 1 }, -- H393
			{ x = 2449, z = -474, turn = 10, loot = BASIC, tier = 1 }, -- H394
			{ x = 2413.5, z = -443, turn = 90, loot = BASIC, tier = 1 }, -- H395
			{ x = 2299.5, z = -442, turn = 55, loot = BASIC, tier = 1 }, -- H396
			{ x = 2330.5, z = -426.75, turn = -55, loot = BASIC, tier = 1 }, -- H397
			{ x = 2389.5, z = -420.5, turn = -55, loot = BASIC, tier = 1 }, -- H398
			{ x = 2349.5, z = -408.5, turn = 85, loot = BASIC, tier = 1 }, -- H399
			{ x = 2350, z = -508, turn = -10, loot = BASIC, tier = 1 }, -- H400
			{ x = 2415.5, z = -499, turn = -5, loot = BASIC, tier = 1 }, -- H401
			{ x = 2371.5, z = -407.5, turn = 30, loot = BASIC, tier = 1 }, -- H402
			{ x = 2316, z = -472, turn = -15, loot = BASIC, tier = 1 }, -- H403
			{ x = 2325.5, z = -500.5, turn = 25, loot = BASIC, tier = 1 }, -- H404
			{ x = 2411.5, z = -462, turn = 0, loot = BASIC, tier = 1 }, -- H405
			{ x = 2395.5, z = -438.5, turn = 90, loot = BASIC, tier = 1 }, -- H406
		},
	},
	{
		name = "L5", -- P02
		level = "large",
		enemy = "heavy",
		x = 1986.5,
		z = -613,
		spots = {
			{ x = 1966, z = -616 },
			{ x = 1956, z = -608 },
			{ x = 1978, z = -616 },
			{ x = 2034, z = -594 },
			{ x = 1986, z = -556 },
			{ x = 2028, z = -654 },
			{ x = 2050, z = -536 },
			{ x = 2070, z = -630 },
			{ x = 2012, z = -622 },
			{ x = 2000, z = -590 },
			{ x = 1952, z = -570 },
			{ x = 2070, z = -584 },
		},
		crates = {
			{ x = 1955.5, z = -639, turn = 90, loot = GOOD, tier = 4 }, -- H325
			{ x = 1985.5, z = -647.75, turn = -65, loot = GOOD, tier = 3 }, -- H14
			{ x = 1955.5, z = -654.5, turn = 0, loot = GOOD, tier = 3 }, -- H15
			{ x = 1991.5, z = -623, turn = 25, loot = GOOD, tier = 3 }, -- H16
			{ x = 1954.5, z = -556, turn = 0, loot = BASIC, tier = 2 }, -- H11
			{ x = 1967, z = -591, turn = 0, loot = BASIC, tier = 2 }, -- H12
			{ x = 2042, z = -625, turn = 15, loot = BASIC, tier = 2 }, -- H13
			{ x = 2006, z = -574, turn = -5, loot = BASIC, tier = 2 }, -- H200
			{ x = 1990, z = -540, turn = 0, loot = BASIC, tier = 2 }, -- H201
			{ x = 2066.5, z = -590.5, turn = -20, loot = BASIC, tier = 2 }, -- H202
			{ x = 1996.5, z = -605, turn = -15, loot = BASIC, tier = 2 }, -- H203
			{ x = 1972.5, z = -674.5, turn = 0, loot = BASIC, tier = 1 }, -- H407
			{ x = 1999, z = -671.5, turn = 75, loot = BASIC, tier = 1 }, -- H408
			{ x = 1928, z = -658.5, turn = 0, loot = BASIC, tier = 1 }, -- H409
			{ x = 2044.5, z = -652.5, turn = -75, loot = BASIC, tier = 1 }, -- H410
			{ x = 2012, z = -647, turn = 0, loot = BASIC, tier = 1 }, -- H411
			{ x = 1931, z = -630, turn = 30, loot = BASIC, tier = 1 }, -- H412
			{ x = 2070, z = -625, turn = 60, loot = BASIC, tier = 1 }, -- H413
			{ x = 1949.5, z = -610.5, turn = -25, loot = BASIC, tier = 1 }, -- H414
			{ x = 2022.5, z = -601, turn = -15, loot = BASIC, tier = 1 }, -- H415
			{ x = 2032.5, z = -577, turn = 0, loot = BASIC, tier = 1 }, -- H416
			{ x = 1935.5, z = -574, turn = -25, loot = BASIC, tier = 1 }, -- H417
			{ x = 2078, z = -567, turn = 90, loot = BASIC, tier = 1 }, -- H418
			{ x = 1929.5, z = -547.5, turn = 10, loot = BASIC, tier = 1 }, -- H419
			{ x = 2015, z = -532, turn = 0, loot = BASIC, tier = 1 }, -- H420
		},
	},
	{
		name = "L6", -- P01
		level = "large",
		enemy = "heavy",
		x = 1547,
		z = -758,
		spots = {
			{ x = 1502, z = -774 },
			{ x = 1490, z = -774 },
			{ x = 1514, z = -774 },
			{ x = 1570, z = -752 },
			{ x = 1522, z = -714 },
			{ x = 1566, z = -812 },
			{ x = 1622, z = -782 },
			{ x = 1618, z = -716 },
			{ x = 1462, z = -720 },
			{ x = 1456, z = -824 },
			{ x = 1442, z = -766 },
			{ x = 1654, z = -746 },
			{ x = 1562, z = -714 },
			{ x = 1536, z = -746 },
		},
		crates = {
			{ x = 1501.5, z = -799.5, turn = 0, loot = GOOD, tier = 4 }, -- H326
			{ x = 1516.5, z = -781.5, turn = 0, loot = GOOD, tier = 3 }, -- H1
			{ x = 1626, z = -806, turn = 90, loot = GOOD, tier = 3 }, -- H2
			{ x = 1650, z = -768, turn = -80, loot = GOOD, tier = 3 }, -- H3
			{ x = 1631, z = -789.5, turn = 0, loot = GOOD, tier = 3 }, -- H4
			{ x = 1521.5, z = -804.5, turn = 0, loot = GOOD, tier = 3 }, -- H5
			{ x = 1487.5, z = -821, turn = 0, loot = GOOD, tier = 3 }, -- H6
			{ x = 1612, z = -712, turn = 0, loot = BASIC, tier = 2 }, -- H7
			{ x = 1502.5, z = -740, turn = 55, loot = BASIC, tier = 2 }, -- H8
			{ x = 1579, z = -767, turn = 35, loot = BASIC, tier = 2 }, -- H9
			{ x = 1460, z = -782, turn = 5, loot = BASIC, tier = 2 }, -- H10
			{ x = 1446, z = -712, turn = 0, loot = BASIC, tier = 2 }, -- H196
			{ x = 1481, z = -712, turn = 0, loot = BASIC, tier = 2 }, -- H197
			{ x = 1580, z = -712, turn = 0, loot = BASIC, tier = 2 }, -- H198
			{ x = 1590, z = -744, turn = 90, loot = BASIC, tier = 2 }, -- H199
			{ x = 1563, z = -732, turn = 0, loot = BASIC, tier = 1 }, -- H294
			{ x = 1514.5, z = -718.5, turn = 90, loot = BASIC, tier = 1 }, -- H295
			{ x = 1498, z = -701.5, turn = 90, loot = BASIC, tier = 1 }, -- H296
			{ x = 1520, z = -704, turn = 85, loot = BASIC, tier = 1 }, -- H297
			{ x = 1572, z = -696, turn = 0, loot = BASIC, tier = 1 }, -- H298
			{ x = 1611, z = -696, turn = 0, loot = BASIC, tier = 1 }, -- H299
			{ x = 1607, z = -682.5, turn = -10, loot = BASIC, tier = 1 }, -- H300
			{ x = 1635, z = -682.5, turn = 0, loot = BASIC, tier = 1 }, -- H301
			{ x = 1659, z = -686.5, turn = 15, loot = BASIC, tier = 1 }, -- H302
			{ x = 1593, z = -770, turn = -5, loot = BASIC, tier = 1 }, -- H303
			{ x = 1563.5, z = -782.5, turn = 90, loot = BASIC, tier = 1 }, -- H304
			{ x = 1491.5, z = -761, turn = -25, loot = BASIC, tier = 1 }, -- H305
			{ x = 1518, z = -760, turn = -75, loot = BASIC, tier = 1 }, -- H306
			{ x = 1561, z = -814.5, turn = 0, loot = BASIC, tier = 1 }, -- H307
			{ x = 1591, z = -816, turn = 10, loot = BASIC, tier = 1 }, -- H308
			{ x = 1464, z = -744.5, turn = -15, loot = BASIC, tier = 1 }, -- H309
			{ x = 1629, z = -763.5, turn = 90, loot = BASIC, tier = 1 }, -- H310
			{ x = 1671, z = -742.5, turn = 80, loot = BASIC, tier = 1 }, -- H311
			{ x = 1605.5, z = -738.5, turn = -5, loot = BASIC, tier = 1 }, -- H312
			{ x = 1627.5, z = -726.5, turn = -10, loot = BASIC, tier = 1 }, -- H313
			{ x = 1441, z = -725.5, turn = 90, loot = BASIC, tier = 1 }, -- H314
		},
	},
	{
		name = "L7", -- P06
		level = "large",
		enemy = "heavy",
		x = 1586,
		z = -190.5,
		spots = {
			{ x = 1626, z = -212 },
			{ x = 1622, z = -224 },
			{ x = 1614, z = -214 },
			{ x = 1568, z = -174 },
			{ x = 1552, z = -232 },
			{ x = 1624, z = -152 },
			{ x = 1508, z = -188 },
			{ x = 1528, z = -136 },
			{ x = 1498, z = -244 },
			{ x = 1590, z = -260 },
			{ x = 1478, z = -148 },
			{ x = 1586, z = -136 },
			{ x = 1650, z = -256 },
			{ x = 1598, z = -186 },
		},
		crates = {
			{ x = 1626, z = -216.5, turn = -35, loot = GOOD, tier = 4 }, -- H324
			{ x = 1626.5, z = -200.5, turn = 0, loot = GOOD, tier = 3 }, -- H25
			{ x = 1557, z = -250, turn = 80, loot = GOOD, tier = 3 }, -- H27
			{ x = 1573, z = -256, turn = -25, loot = GOOD, tier = 3 }, -- H28
			{ x = 1620, z = -200.5, turn = 0, loot = BASIC, tier = 2 }, -- H26
			{ x = 1561, z = -238, turn = 10, loot = BASIC, tier = 2 }, -- H29
			{ x = 1641, z = -179.5, turn = 5, loot = BASIC, tier = 2 }, -- H30
			{ x = 1524, z = -170, turn = 60, loot = BASIC, tier = 2 }, -- H31
			{ x = 1516, z = -211, turn = 75, loot = BASIC, tier = 2 }, -- H188
			{ x = 1482.5, z = -180, turn = 80, loot = BASIC, tier = 2 }, -- H189
			{ x = 1481.5, z = -143.5, turn = 0, loot = BASIC, tier = 2 }, -- H190
			{ x = 1609.5, z = -138.5, turn = -30, loot = BASIC, tier = 2 }, -- H191
			{ x = 1647.5, z = -152, turn = -35, loot = BASIC, tier = 2 }, -- H192
			{ x = 1590, z = -170.5, turn = -70, loot = BASIC, tier = 2 }, -- H193
			{ x = 1615, z = -225.5, turn = -15, loot = BASIC, tier = 2 }, -- H194
			{ x = 1574.5, z = -209.5, turn = 70, loot = BASIC, tier = 2 }, -- H195
			{ x = 1599, z = -251, turn = 0, loot = BASIC, tier = 1 }, -- H421
			{ x = 1625, z = -251, turn = 0, loot = BASIC, tier = 1 }, -- H422
			{ x = 1519, z = -238.5, turn = 90, loot = BASIC, tier = 1 }, -- H423
			{ x = 1647.5, z = -231.5, turn = 55, loot = BASIC, tier = 1 }, -- H424
			{ x = 1491, z = -222, turn = -85, loot = BASIC, tier = 1 }, -- H425
			{ x = 1661, z = -196.5, turn = 85, loot = BASIC, tier = 1 }, -- H426
			{ x = 1558.5, z = -189, turn = -70, loot = BASIC, tier = 1 }, -- H427
			{ x = 1667, z = -171, turn = 90, loot = BASIC, tier = 1 }, -- H428
			{ x = 1616.5, z = -166, turn = 10, loot = BASIC, tier = 1 }, -- H429
			{ x = 1461, z = -165, turn = 85, loot = BASIC, tier = 1 }, -- H430
			{ x = 1566, z = -160, turn = 85, loot = BASIC, tier = 1 }, -- H431
			{ x = 1507, z = -150, turn = 5, loot = BASIC, tier = 1 }, -- H432
			{ x = 1466, z = -200, turn = -20, loot = BASIC, tier = 1 }, -- H433
			{ x = 1500.5, z = -125.5, turn = 55, loot = BASIC, tier = 1 }, -- H434
			{ x = 1530.5, z = -143, turn = -10, loot = BASIC, tier = 1 }, -- H435
			{ x = 1598, z = -208.5, turn = 0, loot = BASIC, tier = 1 }, -- H436
			{ x = 1632, z = -134.5, turn = 55, loot = BASIC, tier = 1 }, -- H437
			{ x = 1580.25, z = -233.5, turn = -10, loot = BASIC, tier = 1 }, -- H438
			{ x = 1553, z = -216.5, turn = 85, loot = BASIC, tier = 1 }, -- H439
			{ x = 1583.5, z = -146.5, turn = 55, loot = BASIC, tier = 1 }, -- H440
		},
	},
	{
		name = "L8", -- P07
		level = "large",
		enemy = "heavy",
		x = 2097.5,
		z = -103.5,
		spots = {
			{ x = 2196, z = -126 },
			{ x = 2184, z = -124 },
			{ x = 2172, z = -124 },
			{ x = 2096, z = -104 },
			{ x = 2126, z = -52 },
			{ x = 2118, z = -160 },
			{ x = 2186, z = -64 },
			{ x = 2082, z = -62 },
			{ x = 2078, z = -144 },
			{ x = 2146, z = -90 },
			{ x = 2162, z = -168 },
			{ x = 2130, z = -124 },
		},
		crates = {
			{ x = 2196.5, z = -121.5, turn = 0, loot = GOOD, tier = 4 }, -- H37
			{ x = 2139, z = -51.5, turn = 0, loot = GOOD, tier = 3 }, -- H32
			{ x = 2162, z = -65, turn = -30, loot = GOOD, tier = 3 }, -- H33
			{ x = 2081.5, z = -118, turn = -85, loot = GOOD, tier = 3 }, -- H34
			{ x = 2109.5, z = -161, turn = 35, loot = GOOD, tier = 3 }, -- H35
			{ x = 2098, z = -165, turn = -35, loot = GOOD, tier = 3 }, -- H36
			{ x = 2193, z = -93, turn = 0, loot = GOOD, tier = 3 }, -- H38
			{ x = 2136, z = -118, turn = 50, loot = BASIC, tier = 2 }, -- H39
			{ x = 2108.5, z = -66, turn = 0, loot = BASIC, tier = 2 }, -- H40
			{ x = 2160.5, z = -133, turn = 20, loot = BASIC, tier = 2 }, -- H184
			{ x = 2142, z = -161, turn = 0, loot = BASIC, tier = 2 }, -- H185
			{ x = 2084.5, z = -143, turn = 15, loot = BASIC, tier = 2 }, -- H186
			{ x = 2116.5, z = -141.5, turn = 0, loot = BASIC, tier = 2 }, -- H187
			{ x = 2101.5, z = -192.5, turn = -55, loot = BASIC, tier = 1 }, -- H441
			{ x = 2135.5, z = -188, turn = 80, loot = BASIC, tier = 1 }, -- H442
			{ x = 2072, z = -166, turn = 75, loot = BASIC, tier = 1 }, -- H443
			{ x = 2106, z = -109, turn = -5, loot = BASIC, tier = 1 }, -- H444
			{ x = 2058, z = -105, turn = -15, loot = BASIC, tier = 1 }, -- H445
			{ x = 2158, z = -104, turn = 0, loot = BASIC, tier = 1 }, -- H446
			{ x = 2130.5, z = -80, turn = 5, loot = BASIC, tier = 1 }, -- H447
			{ x = 2084.5, z = -78, turn = -25, loot = BASIC, tier = 1 }, -- H448
			{ x = 2087, z = -51, turn = 65, loot = BASIC, tier = 1 }, -- H449
			{ x = 2119, z = -34.5, turn = 55, loot = BASIC, tier = 1 }, -- H450
			{ x = 2152.5, z = -29, turn = 80, loot = BASIC, tier = 1 }, -- H451
			{ x = 2104, z = -87.5, turn = 5, loot = BASIC, tier = 1 }, -- H453
			{ x = 2167, z = -44.5, turn = 65, loot = BASIC, tier = 1 }, -- H454
			{ x = 2060, z = -150, turn = -40, loot = BASIC, tier = 1 }, -- H455
			{ x = 2139, z = -98, turn = 45, loot = BASIC, tier = 1 }, -- H456
			{ x = 2176.5, z = -122, turn = -35, loot = BASIC, tier = 1 }, -- H457
		},
	},
	{
		name = "L9", -- P10
		level = "large",
		enemy = "heavy",
		x = 1932.5,
		z = 273,
		spots = {
			{ x = 1960, z = 254 },
			{ x = 1960, z = 266 },
			{ x = 1964, z = 242 },
			{ x = 1916, z = 308 },
			{ x = 1976, z = 324 },
			{ x = 1916, z = 210 },
			{ x = 1920, z = 256 },
			{ x = 1936, z = 284 },
			{ x = 1982, z = 210 },
			{ x = 1934, z = 338 },
		},
		crates = {
			{ x = 1964.5, z = 255, turn = 75, loot = GOOD, tier = 4 }, -- H323
			{ x = 1976.75, z = 235.25, turn = 80, loot = GOOD, tier = 3 }, -- H43
			{ x = 1976, z = 249, turn = 85, loot = GOOD, tier = 3 }, -- H44
			{ x = 1976.5, z = 262, turn = -5, loot = GOOD, tier = 3 }, -- H45
			{ x = 1937.5, z = 262.5, turn = -75, loot = GOOD, tier = 3 }, -- H46
			{ x = 1937, z = 240, turn = 60, loot = GOOD, tier = 3 }, -- H47
			{ x = 1919.5, z = 335.5, turn = -15, loot = GOOD, tier = 3 }, -- H48
			{ x = 1963, z = 297.5, turn = 90, loot = BASIC, tier = 2 }, -- H49
			{ x = 1977, z = 214, turn = -35, loot = BASIC, tier = 2 }, -- H50
			{ x = 1936.5, z = 218.5, turn = -20, loot = BASIC, tier = 2 }, -- H183
			{ x = 1941, z = 191, turn = -15, loot = BASIC, tier = 1 }, -- H458
			{ x = 1909, z = 217.5, turn = 0, loot = BASIC, tier = 1 }, -- H459
			{ x = 2005.5, z = 233.5, turn = 5, loot = BASIC, tier = 1 }, -- H460
			{ x = 1911, z = 243.5, turn = -60, loot = BASIC, tier = 1 }, -- H461
			{ x = 2002.5, z = 264, turn = 0, loot = BASIC, tier = 1 }, -- H462
			{ x = 1911, z = 271, turn = 15, loot = BASIC, tier = 1 }, -- H463
			{ x = 1987.5, z = 285.5, turn = 5, loot = BASIC, tier = 1 }, -- H464
			{ x = 1934, z = 289, turn = 80, loot = BASIC, tier = 1 }, -- H465
			{ x = 1909.5, z = 310, turn = 0, loot = BASIC, tier = 1 }, -- H466
			{ x = 1935.5, z = 315, turn = 0, loot = BASIC, tier = 1 }, -- H467
			{ x = 1979.5, z = 318, turn = -35, loot = BASIC, tier = 1 }, -- H468
			{ x = 1893.5, z = 340.5, turn = 45, loot = BASIC, tier = 1 }, -- H469
			{ x = 1942, z = 336, turn = 35, loot = BASIC, tier = 1 }, -- H470
		},
	},
	{
		name = "L10", -- P12
		level = "large",
		enemy = "heavy",
		x = 2136,
		z = 641,
		spots = {
			{ x = 2108, z = 594 },
			{ x = 2096, z = 598 },
			{ x = 2120, z = 592 },
			{ x = 2142, z = 648 },
			{ x = 2084, z = 664 },
			{ x = 2190, z = 612 },
			{ x = 2136, z = 708 },
			{ x = 2194, z = 682 },
			{ x = 2222, z = 564 },
			{ x = 2082, z = 718 },
			{ x = 2222, z = 646 },
			{ x = 2152, z = 612 },
			{ x = 2108, z = 632 },
		},
		crates = {
			{ x = 2103, z = 581, turn = 5, loot = GOOD, tier = 4 }, -- H321
			{ x = 2108.5, z = 566.5, turn = 80, loot = GOOD, tier = 3 }, -- H60
			{ x = 2127.25, z = 626.25, turn = -40, loot = GOOD, tier = 3 }, -- H61
			{ x = 2188.5, z = 626, turn = -80, loot = GOOD, tier = 3 }, -- H62
			{ x = 2207.5, z = 665, turn = -65, loot = GOOD, tier = 3 }, -- H63
			{ x = 2165, z = 685, turn = 25, loot = GOOD, tier = 3 }, -- H64
			{ x = 2086, z = 578.5, turn = -70, loot = GOOD, tier = 3 }, -- H65
			{ x = 2122, z = 664.5, turn = 80, loot = BASIC, tier = 2 }, -- H66
			{ x = 2208.5, z = 715.5, turn = 15, loot = BASIC, tier = 2 }, -- H174
			{ x = 2219.5, z = 688.5, turn = 90, loot = BASIC, tier = 2 }, -- H175
			{ x = 2177, z = 658, turn = -75, loot = BASIC, tier = 2 }, -- H176
			{ x = 2108.5, z = 639, turn = -75, loot = BASIC, tier = 2 }, -- H177
			{ x = 2132, z = 679.5, turn = -20, loot = BASIC, tier = 2 }, -- H178
			{ x = 2133.5, z = 555.5, turn = 45, loot = BASIC, tier = 1 }, -- H471
			{ x = 2180, z = 600, turn = 75, loot = BASIC, tier = 1 }, -- H472
			{ x = 2140.5, z = 602.5, turn = 0, loot = BASIC, tier = 1 }, -- H473
			{ x = 2101, z = 613, turn = 5, loot = BASIC, tier = 1 }, -- H474
			{ x = 2214, z = 619, turn = 5, loot = BASIC, tier = 1 }, -- H475
			{ x = 2162, z = 620, turn = 30, loot = BASIC, tier = 1 }, -- H476
			{ x = 2082, z = 640, turn = 40, loot = BASIC, tier = 1 }, -- H477
			{ x = 2153, z = 645.5, turn = -25, loot = BASIC, tier = 1 }, -- H478
			{ x = 2245, z = 682.5, turn = -20, loot = BASIC, tier = 1 }, -- H479
			{ x = 2191, z = 686, turn = 5, loot = BASIC, tier = 1 }, -- H480
			{ x = 2181.5, z = 710.5, turn = -5, loot = BASIC, tier = 1 }, -- H481
			{ x = 2073.5, z = 599, turn = 75, loot = BASIC, tier = 1 }, -- H482
			{ x = 2095, z = 660.5, turn = 35, loot = BASIC, tier = 1 }, -- H483
			{ x = 2147, z = 701, turn = -55, loot = BASIC, tier = 1 }, -- H484
			{ x = 2217, z = 643, turn = -40, loot = BASIC, tier = 1 }, -- H485
			{ x = 2125.5, z = 585, turn = 90, loot = BASIC, tier = 1 }, -- H486
			{ x = 2195.5, z = 646.5, turn = -50, loot = BASIC, tier = 1 }, -- H487
		},
	},
	{
		name = "L11", -- P11
		level = "large",
		enemy = "heavy",
		x = 1558.5,
		z = 755,
		spots = {
			{ x = 1572, z = 768 },
			{ x = 1560, z = 778 },
			{ x = 1564, z = 790 },
			{ x = 1528, z = 726 },
			{ x = 1590, z = 710 },
			{ x = 1500, z = 792 },
			{ x = 1632, z = 754 },
			{ x = 1622, z = 814 },
			{ x = 1650, z = 696 },
			{ x = 1674, z = 792 },
			{ x = 1548, z = 840 },
			{ x = 1502, z = 680 },
			{ x = 1552, z = 690 },
			{ x = 1502, z = 838 },
			{ x = 1674, z = 736 },
		},
		crates = {
			{ x = 1573, z = 780, turn = -75, loot = GOOD, tier = 4 }, -- H322
			{ x = 1581.5, z = 790.5, turn = 5, loot = GOOD, tier = 3 }, -- H51
			{ x = 1540, z = 837.5, turn = -65, loot = GOOD, tier = 3 }, -- H52
			{ x = 1632, z = 790.5, turn = 50, loot = GOOD, tier = 3 }, -- H53
			{ x = 1671.5, z = 762.5, turn = 30, loot = GOOD, tier = 3 }, -- H54
			{ x = 1499.5, z = 771, turn = -5, loot = GOOD, tier = 3 }, -- H55
			{ x = 1507, z = 738, turn = 75, loot = GOOD, tier = 3 }, -- H56
			{ x = 1538.5, z = 709, turn = -10, loot = GOOD, tier = 3 }, -- H57
			{ x = 1583.5, z = 697.5, turn = 0, loot = GOOD, tier = 3 }, -- H58
			{ x = 1612.5, z = 682.5, turn = 30, loot = GOOD, tier = 3 }, -- H59
			{ x = 1542, z = 797, turn = -80, loot = GOOD, tier = 3 }, -- H182
			{ x = 1525.5, z = 746.5, turn = 30, loot = BASIC, tier = 2 }, -- H179
			{ x = 1654.5, z = 715.5, turn = 35, loot = BASIC, tier = 2 }, -- H180
			{ x = 1611.5, z = 808, turn = 0, loot = BASIC, tier = 2 }, -- H181
			{ x = 1607, z = 655.5, turn = 85, loot = BASIC, tier = 1 }, -- H488
			{ x = 1570.5, z = 674, turn = 0, loot = BASIC, tier = 1 }, -- H489
			{ x = 1529.5, z = 683, turn = 25, loot = BASIC, tier = 1 }, -- H490
			{ x = 1634.5, z = 696.5, turn = -70, loot = BASIC, tier = 1 }, -- H491
			{ x = 1511, z = 706.5, turn = 5, loot = BASIC, tier = 1 }, -- H492
			{ x = 1564, z = 715, turn = 15, loot = BASIC, tier = 1 }, -- H493
			{ x = 1486.5, z = 721.5, turn = 0, loot = BASIC, tier = 1 }, -- H494
			{ x = 1628, z = 723, turn = -25, loot = BASIC, tier = 1 }, -- H495
			{ x = 1651, z = 746, turn = -10, loot = BASIC, tier = 1 }, -- H496
			{ x = 1551.5, z = 746.5, turn = -25, loot = BASIC, tier = 1 }, -- H497
			{ x = 1693, z = 747, turn = 70, loot = BASIC, tier = 1 }, -- H498
			{ x = 1579.5, z = 753.5, turn = 80, loot = BASIC, tier = 1 }, -- H499
			{ x = 1525.5, z = 774, turn = -25, loot = BASIC, tier = 1 }, -- H500
			{ x = 1603.5, z = 775.5, turn = 55, loot = BASIC, tier = 1 }, -- H501
			{ x = 1659, z = 785.5, turn = -60, loot = BASIC, tier = 1 }, -- H502
			{ x = 1499, z = 797, turn = 80, loot = BASIC, tier = 1 }, -- H503
			{ x = 1523, z = 815, turn = 0, loot = BASIC, tier = 1 }, -- H504
			{ x = 1598, z = 830.5, turn = 80, loot = BASIC, tier = 1 }, -- H505
		},
	},
	{
		name = "L12", -- P16
		level = "large",
		enemy = "heavy",
		x = 2448,
		z = 460,
		spots = {
			{ x = 2442, z = 482 },
			{ x = 2460, z = 462 },
			{ x = 2448, z = 462 },
			{ x = 2426, z = 406 },
			{ x = 2388, z = 454 },
			{ x = 2476, z = 414 },
			{ x = 2378, z = 408 },
			{ x = 2420, z = 440 },
			{ x = 2366, z = 484 },
			{ x = 2410, z = 478 },
			{ x = 2450, z = 430 },
		},
		crates = {
			{ x = 2457, z = 481, turn = 0, loot = GOOD, tier = 4 }, -- H320
			{ x = 2472.5, z = 481.5, turn = -10, loot = GOOD, tier = 3 }, -- H85
			{ x = 2427, z = 457, turn = 90, loot = GOOD, tier = 3 }, -- H86
			{ x = 2471, z = 470.5, turn = 75, loot = GOOD, tier = 3 }, -- H87
			{ x = 2363.5, z = 433, turn = 0, loot = GOOD, tier = 3 }, -- H88
			{ x = 2411.5, z = 443, turn = -55, loot = GOOD, tier = 3 }, -- H92
			{ x = 2455.5, z = 412.5, turn = -35, loot = BASIC, tier = 2 }, -- H89
			{ x = 2433, z = 402, turn = 15, loot = BASIC, tier = 2 }, -- H90
			{ x = 2422.5, z = 425, turn = -80, loot = BASIC, tier = 2 }, -- H91
			{ x = 2401.5, z = 431.5, turn = 25, loot = BASIC, tier = 2 }, -- H171
			{ x = 2470, z = 430.5, turn = -25, loot = BASIC, tier = 2 }, -- H172
			{ x = 2472, z = 445, turn = -15, loot = BASIC, tier = 2 }, -- H173
			{ x = 2420.5, z = 378, turn = 0, loot = BASIC, tier = 1 }, -- H506
			{ x = 2451.5, z = 383.5, turn = 85, loot = BASIC, tier = 1 }, -- H507
			{ x = 2476, z = 396, turn = -65, loot = BASIC, tier = 1 }, -- H508
			{ x = 2382.5, z = 451, turn = 25, loot = BASIC, tier = 1 }, -- H509
			{ x = 2500, z = 485, turn = 80, loot = BASIC, tier = 1 }, -- H510
			{ x = 2480, z = 506.5, turn = -75, loot = BASIC, tier = 1 }, -- H511
			{ x = 2388, z = 411, turn = 35, loot = BASIC, tier = 1 }, -- H512
			{ x = 2451, z = 457, turn = -70, loot = BASIC, tier = 1 }, -- H513
			{ x = 2402, z = 464, turn = 10, loot = BASIC, tier = 1 }, -- H514
			{ x = 2409, z = 409, turn = 10, loot = BASIC, tier = 1 }, -- H515
			{ x = 2486.5, z = 459, turn = -85, loot = BASIC, tier = 1 }, -- H516
			{ x = 2383.5, z = 433, turn = 5, loot = BASIC, tier = 1 }, -- H517
			{ x = 2440, z = 421.5, turn = -10, loot = BASIC, tier = 1 }, -- H518
			{ x = 2417, z = 395, turn = -35, loot = BASIC, tier = 1 }, -- H519
			{ x = 2444, z = 471.5, turn = 90, loot = BASIC, tier = 1 }, -- H520
		},
	},
	{
		name = "L13", -- P13
		level = "large",
		enemy = "heavy",
		x = 2728,
		z = 562,
		spots = {
			{ x = 2742, z = 542 },
			{ x = 2754, z = 542 },
			{ x = 2766, z = 526 },
			{ x = 2702, z = 588 },
			{ x = 2766, z = 602 },
			{ x = 2682, z = 530 },
			{ x = 2654, z = 572 },
			{ x = 2790, z = 566 },
			{ x = 2710, z = 500 },
			{ x = 2738, z = 578 },
			{ x = 2710, z = 544 },
			{ x = 2662, z = 500 },
			{ x = 2790, z = 500 },
			{ x = 2662, z = 602 },
		},
		crates = {
			{ x = 2741.5, z = 526, turn = 0, loot = GOOD, tier = 4 }, -- H319
			{ x = 2719, z = 503, turn = 10, loot = GOOD, tier = 3 }, -- H93
			{ x = 2724, z = 535, turn = 0, loot = GOOD, tier = 3 }, -- H94
			{ x = 2759.5, z = 534.5, turn = 45, loot = GOOD, tier = 3 }, -- H95
			{ x = 2757, z = 514, turn = 0, loot = GOOD, tier = 3 }, -- H96
			{ x = 2739.5, z = 507.5, turn = 0, loot = GOOD, tier = 3 }, -- H97
			{ x = 2782, z = 578, turn = 35, loot = GOOD, tier = 3 }, -- H98
			{ x = 2685, z = 524, turn = -45, loot = BASIC, tier = 2 }, -- H163
			{ x = 2698.5, z = 560, turn = 10, loot = BASIC, tier = 2 }, -- H164
			{ x = 2693, z = 575.5, turn = -5, loot = BASIC, tier = 2 }, -- H165
			{ x = 2727, z = 586.5, turn = 0, loot = BASIC, tier = 2 }, -- H166
			{ x = 2749.5, z = 582, turn = 0, loot = BASIC, tier = 2 }, -- H167
			{ x = 2787.5, z = 551, turn = 0, loot = BASIC, tier = 2 }, -- H168
			{ x = 2780, z = 599.5, turn = -50, loot = BASIC, tier = 2 }, -- H169
			{ x = 2657, z = 561.5, turn = 90, loot = BASIC, tier = 2 }, -- H170
			{ x = 2698, z = 487, turn = 0, loot = BASIC, tier = 1 }, -- H521
			{ x = 2769.5, z = 490.5, turn = 80, loot = BASIC, tier = 1 }, -- H522
			{ x = 2675, z = 500, turn = 10, loot = BASIC, tier = 1 }, -- H523
			{ x = 2784, z = 512.5, turn = -55, loot = BASIC, tier = 1 }, -- H524
			{ x = 2657.5, z = 521.5, turn = 0, loot = BASIC, tier = 1 }, -- H525
			{ x = 2743.5, z = 555, turn = 35, loot = BASIC, tier = 1 }, -- H526
			{ x = 2810, z = 564.5, turn = 90, loot = BASIC, tier = 1 }, -- H527
			{ x = 2638.5, z = 580, turn = 90, loot = BASIC, tier = 1 }, -- H528
			{ x = 2664.5, z = 586.5, turn = 20, loot = BASIC, tier = 1 }, -- H529
			{ x = 2806, z = 599, turn = -25, loot = BASIC, tier = 1 }, -- H530
			{ x = 2742.5, z = 607.5, turn = 0, loot = BASIC, tier = 1 }, -- H531
			{ x = 2714, z = 609.5, turn = 35, loot = BASIC, tier = 1 }, -- H532
			{ x = 2764, z = 620.5, turn = -65, loot = BASIC, tier = 1 }, -- H533
			{ x = 2802.5, z = 529, turn = 25, loot = BASIC, tier = 1 }, -- H534
			{ x = 2677.5, z = 552, turn = -25, loot = BASIC, tier = 1 }, -- H535
			{ x = 2684.25, z = 596, turn = 30, loot = BASIC, tier = 1 }, -- H536
			{ x = 2760.5, z = 600, turn = -25, loot = BASIC, tier = 1 }, -- H537
			{ x = 2703.5, z = 593.5, turn = 15, loot = BASIC, tier = 1 }, -- H538
			{ x = 2713.5, z = 520.5, turn = 90, loot = BASIC, tier = 1 }, -- H540
		},
	},
	{
		name = "L14", -- P15
		level = "large",
		enemy = "heavy",
		x = 3266,
		z = 767.5,
		spots = {
			{ x = 3304, z = 744 },
			{ x = 3292, z = 744 },
			{ x = 3316, z = 744 },
			{ x = 3244, z = 780 },
			{ x = 3236, z = 720 },
			{ x = 3188, z = 758 },
			{ x = 3172, z = 700 },
			{ x = 3336, z = 794 },
			{ x = 3292, z = 790 },
			{ x = 3330, z = 700 },
			{ x = 3258, z = 748 },
			{ x = 3268, z = 700 },
		},
		crates = {
			{ x = 3303.5, z = 728, turn = 0, loot = GOOD, tier = 4 }, -- H318
			{ x = 3276.5, z = 704, turn = 0, loot = GOOD, tier = 3 }, -- H67
			{ x = 3314, z = 735.5, turn = 5, loot = GOOD, tier = 3 }, -- H68
			{ x = 3289.5, z = 718.5, turn = 90, loot = GOOD, tier = 3 }, -- H69
			{ x = 3309, z = 712.5, turn = -85, loot = GOOD, tier = 3 }, -- H70
			{ x = 3220.5, z = 715, turn = 15, loot = BASIC, tier = 2 }, -- H71
			{ x = 3250.5, z = 791.5, turn = 10, loot = BASIC, tier = 2 }, -- H72
			{ x = 3216.5, z = 744.5, turn = 20, loot = BASIC, tier = 2 }, -- H73
			{ x = 3332.5, z = 755, turn = 0, loot = BASIC, tier = 2 }, -- H74
			{ x = 3286.5, z = 791.5, turn = -10, loot = BASIC, tier = 2 }, -- H75
			{ x = 3235.5, z = 748, turn = 55, loot = BASIC, tier = 2 }, -- H161
			{ x = 3170.5, z = 789.5, turn = -15, loot = BASIC, tier = 2 }, -- H162
			{ x = 3278.5, z = 676.5, turn = -50, loot = BASIC, tier = 1 }, -- H541
			{ x = 3216.5, z = 687.5, turn = -75, loot = BASIC, tier = 1 }, -- H542
			{ x = 3328.5, z = 695, turn = 0, loot = BASIC, tier = 1 }, -- H543
			{ x = 3246, z = 705, turn = 35, loot = BASIC, tier = 1 }, -- H544
			{ x = 3194, z = 708, turn = 0, loot = BASIC, tier = 1 }, -- H545
			{ x = 3269.5, z = 735.5, turn = 90, loot = BASIC, tier = 1 }, -- H546
			{ x = 3358.5, z = 755.5, turn = -35, loot = BASIC, tier = 1 }, -- H547
			{ x = 3298, z = 756, turn = 10, loot = BASIC, tier = 1 }, -- H548
			{ x = 3198, z = 763, turn = 45, loot = BASIC, tier = 1 }, -- H549
			{ x = 3159.5, z = 764.5, turn = -75, loot = BASIC, tier = 1 }, -- H550
			{ x = 3228, z = 774, turn = 5, loot = BASIC, tier = 1 }, -- H551
			{ x = 3323.5, z = 779.5, turn = 90, loot = BASIC, tier = 1 }, -- H552
			{ x = 3196, z = 796, turn = -20, loot = BASIC, tier = 1 }, -- H553
			{ x = 3307, z = 808, turn = -60, loot = BASIC, tier = 1 }, -- H554
			{ x = 3267.5, z = 811.5, turn = 0, loot = BASIC, tier = 1 }, -- H555
		},
	},
	{
		name = "L15", -- P14
		level = "large",
		enemy = "heavy",
		x = 3208,
		z = 190,
		spots = {
			{ x = 3188, z = 180 },
			{ x = 3160, z = 152 },
			{ x = 3176, z = 180 },
			{ x = 3244, z = 202 },
			{ x = 3196, z = 240 },
			{ x = 3246, z = 142 },
			{ x = 3252, z = 266 },
			{ x = 3152, z = 282 },
			{ x = 3284, z = 174 },
			{ x = 3284, z = 230 },
			{ x = 3152, z = 230 },
			{ x = 3210, z = 286 },
			{ x = 3208, z = 208 },
			{ x = 3232, z = 236 },
			{ x = 3284, z = 130 },
		},
		crates = {
			{ x = 3187.5, z = 153, turn = 0, loot = GOOD, tier = 4 }, -- H333
			{ x = 3168.5, z = 133, turn = 5, loot = GOOD, tier = 3 }, -- H76
			{ x = 3168, z = 172.5, turn = -5, loot = GOOD, tier = 3 }, -- H77
			{ x = 3198.5, z = 152.5, turn = 0, loot = GOOD, tier = 3 }, -- H78
			{ x = 3228, z = 139, turn = 0, loot = GOOD, tier = 3 }, -- H79
			{ x = 3225, z = 172, turn = 0, loot = GOOD, tier = 3 }, -- H80
			{ x = 3167, z = 230, turn = 60, loot = BASIC, tier = 2 }, -- H81
			{ x = 3237, z = 239, turn = 0, loot = BASIC, tier = 2 }, -- H82
			{ x = 3158.5, z = 178, turn = 0, loot = BASIC, tier = 2 }, -- H83
			{ x = 3237, z = 215, turn = -75, loot = BASIC, tier = 2 }, -- H84
			{ x = 3182.5, z = 266, turn = -30, loot = BASIC, tier = 2 }, -- H156
			{ x = 3221, z = 283.5, turn = 0, loot = BASIC, tier = 2 }, -- H157
			{ x = 3280.5, z = 163.5, turn = 60, loot = BASIC, tier = 2 }, -- H158
			{ x = 3254, z = 172, turn = 90, loot = BASIC, tier = 2 }, -- H159
			{ x = 3156, z = 207, turn = -85, loot = BASIC, tier = 2 }, -- H160
			{ x = 3271.5, z = 199.5, turn = 50, loot = BASIC, tier = 1 }, -- H276
			{ x = 3219.5, z = 208, turn = -5, loot = BASIC, tier = 1 }, -- H277
			{ x = 3209, z = 220.5, turn = 45, loot = BASIC, tier = 1 }, -- H278
			{ x = 3190.5, z = 204, turn = -40, loot = BASIC, tier = 1 }, -- H279
			{ x = 3130.5, z = 201, turn = 15, loot = BASIC, tier = 1 }, -- H280
			{ x = 3127.5, z = 219, turn = -85, loot = BASIC, tier = 1 }, -- H281
			{ x = 3140, z = 234, turn = 0, loot = BASIC, tier = 1 }, -- H282
			{ x = 3161, z = 253, turn = 90, loot = BASIC, tier = 1 }, -- H283
			{ x = 3168, z = 281.5, turn = -75, loot = BASIC, tier = 1 }, -- H284
			{ x = 3178.5, z = 292.5, turn = 10, loot = BASIC, tier = 1 }, -- H285
			{ x = 3233.5, z = 270, turn = 55, loot = BASIC, tier = 1 }, -- H286
			{ x = 3219.5, z = 260.5, turn = 90, loot = BASIC, tier = 1 }, -- H287
			{ x = 3209, z = 245, turn = -75, loot = BASIC, tier = 1 }, -- H288
			{ x = 3258.5, z = 254.5, turn = 45, loot = BASIC, tier = 1 }, -- H289
			{ x = 3260, z = 233.5, turn = 90, loot = BASIC, tier = 1 }, -- H290
			{ x = 3284, z = 221, turn = 0, loot = BASIC, tier = 1 }, -- H291
			{ x = 3108, z = 189.5, turn = 85, loot = BASIC, tier = 1 }, -- H292
			{ x = 3158.5, z = 157, turn = 0, loot = BASIC, tier = 1 }, -- H293
		},
	},
	{
		name = "L16", -- P09
		level = "large",
		enemy = "heavy",
		x = 3013.5,
		z = -264.5,
		spots = {
			{ x = 3062, z = -284 },
			{ x = 3048, z = -274 },
			{ x = 3048, z = -262 },
			{ x = 2994, z = -300 },
			{ x = 2994, z = -244 },
			{ x = 3040, z = -340 },
			{ x = 3014, z = -272 },
			{ x = 3036, z = -306 },
			{ x = 3070, z = -320 },
			{ x = 3008, z = -328 },
			{ x = 3028, z = -244 },
		},
		crates = {
			{ x = 3059.5, z = -273, turn = 0, loot = GOOD, tier = 4 }, -- H332
			{ x = 2997.5, z = -337.5, turn = 30, loot = GOOD, tier = 3 }, -- H108
			{ x = 3067, z = -272, turn = -10, loot = GOOD, tier = 3 }, -- H109
			{ x = 3058, z = -250.5, turn = 0, loot = GOOD, tier = 3 }, -- H110
			{ x = 3010.5, z = -287, turn = 90, loot = BASIC, tier = 2 }, -- H138
			{ x = 3052.5, z = -317.5, turn = 70, loot = BASIC, tier = 2 }, -- H139
			{ x = 3061, z = -327.5, turn = 55, loot = BASIC, tier = 2 }, -- H140
			{ x = 3035, z = -276, turn = -10, loot = BASIC, tier = 2 }, -- H141
			{ x = 3037, z = -249.5, turn = -65, loot = BASIC, tier = 2 }, -- H142
			{ x = 3022, z = -247, turn = 0, loot = BASIC, tier = 2 }, -- H143
			{ x = 3008.5, z = -263, turn = -25, loot = BASIC, tier = 2 }, -- H144
			{ x = 3071.5, z = -352.5, turn = 90, loot = BASIC, tier = 1 }, -- H556
			{ x = 2971, z = -330, turn = 0, loot = BASIC, tier = 1 }, -- H557
			{ x = 3026.5, z = -319, turn = 55, loot = BASIC, tier = 1 }, -- H558
			{ x = 2993, z = -311.5, turn = 90, loot = BASIC, tier = 1 }, -- H559
			{ x = 3073, z = -301.5, turn = -75, loot = BASIC, tier = 1 }, -- H560
			{ x = 2985, z = -279, turn = 50, loot = BASIC, tier = 1 }, -- H561
			{ x = 3084.5, z = -245, turn = 25, loot = BASIC, tier = 1 }, -- H562
			{ x = 3053.5, z = -224.5, turn = 45, loot = BASIC, tier = 1 }, -- H563
			{ x = 3030, z = -225, turn = -30, loot = BASIC, tier = 1 }, -- H564
			{ x = 3049.5, z = -294, turn = -15, loot = BASIC, tier = 1 }, -- H565
			{ x = 3028.5, z = -298, turn = 5, loot = BASIC, tier = 1 }, -- H566
			{ x = 2988.5, z = -259, turn = -20, loot = BASIC, tier = 1 }, -- H567
			{ x = 3069, z = -235, turn = 60, loot = BASIC, tier = 1 }, -- H568
			{ x = 3008.5, z = -320, turn = -10, loot = BASIC, tier = 1 }, -- H569
		},
	},
	{
		name = "L17", -- P17
		level = "large",
		enemy = "heavy",
		x = 2842,
		z = -343.5,
		spots = {
			{ x = 2852, z = -354 },
			{ x = 2852, z = -366 },
			{ x = 2864, z = -358 },
			{ x = 2802, z = -320 },
			{ x = 2794, z = -380 },
			{ x = 2890, z = -320 },
			{ x = 2890, z = -394 },
			{ x = 2822, z = -344 },
			{ x = 2828, z = -390 },
			{ x = 2860, z = -324 },
		},
		crates = {
			{ x = 2852, z = -358.5, turn = 85, loot = GOOD, tier = 4 }, -- H330
			{ x = 2797, z = -330, turn = 45, loot = GOOD, tier = 3 }, -- H106
			{ x = 2878.5, z = -390.5, turn = -30, loot = GOOD, tier = 3 }, -- H107
			{ x = 2824.5, z = -375, turn = 30, loot = BASIC, tier = 2 }, -- H145
			{ x = 2849, z = -374, turn = 5, loot = BASIC, tier = 2 }, -- H146
			{ x = 2886, z = -349, turn = 0, loot = BASIC, tier = 2 }, -- H147
			{ x = 2848, z = -323.5, turn = 5, loot = BASIC, tier = 2 }, -- H148
			{ x = 2867.75, z = -414.25, turn = 50, loot = BASIC, tier = 1 }, -- H570
			{ x = 2902.5, z = -400.5, turn = -25, loot = BASIC, tier = 1 }, -- H571
			{ x = 2798.5, z = -383, turn = -50, loot = BASIC, tier = 1 }, -- H572
			{ x = 2899, z = -374.5, turn = -80, loot = BASIC, tier = 1 }, -- H573
			{ x = 2795.5, z = -357, turn = 90, loot = BASIC, tier = 1 }, -- H574
			{ x = 2825, z = -349, turn = 60, loot = BASIC, tier = 1 }, -- H575
			{ x = 2880, z = -323.5, turn = 90, loot = BASIC, tier = 1 }, -- H576
			{ x = 2827, z = -326.5, turn = 80, loot = BASIC, tier = 1 }, -- H577
		},
	},
	{
		name = "T2", -- P10
		level = "medium",
		enemy = "soldier",
		x = 2111,
		z = 267.5,
		pool = true,
		spots = {
			{ x = 2112, z = 268 },
			{ x = 2104, z = 262 },
			{ x = 2104, z = 274 },
			{ x = 2114, z = 258 },
			{ x = 2114, z = 278 },
			{ x = 2122, z = 268 },
		},
		crates = {
			{ x = 2120, z = 279, turn = 5, loot = GOOD, tier = 3 }, -- H240
			{ x = 2133.5, z = 277, turn = 0, loot = BASIC, tier = 2 }, -- H41
			{ x = 2104.5, z = 290, turn = 0, loot = BASIC, tier = 2 }, -- H42
		},
	},
	{
		name = "T3", -- P12
		level = "medium",
		enemy = "soldier",
		x = 1935.5,
		z = 690.5,
		pool = true,
		spots = {
			{ x = 1936, z = 690 },
			{ x = 1928, z = 696 },
			{ x = 1928, z = 684 },
			{ x = 1944, z = 696 },
			{ x = 1942, z = 682 },
			{ x = 1934, z = 676 },
		},
		crates = {
			{ x = 1919, z = 695.5, turn = -55, loot = GOOD, tier = 3 }, -- H239
			{ x = 1918, z = 685.5, turn = 0, loot = BASIC, tier = 2 }, -- H210
			{ x = 1950.5, z = 706.5, turn = -25, loot = BASIC, tier = 2 }, -- H211
		},
	},
	{
		name = "T4", -- P02
		level = "medium",
		enemy = "soldier",
		x = 2146.5,
		z = -694.5,
		pool = true,
		spots = {
			{ x = 2146, z = -694 },
			{ x = 2152, z = -702 },
			{ x = 2156, z = -692 },
			{ x = 2140, z = -702 },
			{ x = 2146, z = -684 },
			{ x = 2136, z = -692 },
		},
		crates = {
			{ x = 2133.5, z = -702.5, turn = 0, loot = GOOD, tier = 3 }, -- H241
			{ x = 2125.5, z = -694, turn = 0, loot = BASIC, tier = 2 }, -- H214
			{ x = 2139, z = -711.5, turn = 0, loot = BASIC, tier = 2 }, -- H216
		},
	},
	{
		name = "T5", -- P05
		level = "medium",
		enemy = "soldier",
		x = 3282.5,
		z = -611,
		pool = true,
		spots = {
			{ x = 3282, z = -612 },
			{ x = 3288, z = -604 },
			{ x = 3276, z = -604 },
			{ x = 3290, z = -618 },
			{ x = 3272, z = -614 },
			{ x = 3280, z = -622 },
		},
		crates = {
			{ x = 3294.5, z = -613.5, turn = 0, loot = GOOD, tier = 3 }, -- H242
			{ x = 3299, z = -621.5, turn = -65, loot = BASIC, tier = 2 }, -- H218
			{ x = 3296.5, z = -607, turn = 0, loot = BASIC, tier = 2 }, -- H219
		},
	},
	{
		name = "T6", -- P13
		level = "medium",
		enemy = "soldier",
		x = 2798,
		z = 658,
		pool = true,
		spots = {
			{ x = 2798, z = 658 },
			{ x = 2804, z = 650 },
			{ x = 2806, z = 664 },
			{ x = 2788, z = 654 },
			{ x = 2812, z = 656 },
			{ x = 2798, z = 642 },
		},
		crates = {
			{ x = 2779.5, z = 638, turn = 0, loot = GOOD, tier = 3 }, -- H238
			{ x = 2763, z = 646, turn = 0, loot = BASIC, tier = 2 }, -- H207
			{ x = 2797, z = 647, turn = -45, loot = BASIC, tier = 2 }, -- H208
			{ x = 2797, z = 614.5, turn = -35, loot = BASIC, tier = 1 }, -- H539
		},
	},
	{
		name = "T7", -- P08
		level = "medium",
		enemy = "soldier",
		x = 2900.5,
		z = -113.5,
		pool = true,
		spots = {
			{ x = 2900, z = -114 },
			{ x = 2906, z = -106 },
			{ x = 2910, z = -116 },
			{ x = 2900, z = -124 },
			{ x = 2896, z = -104 },
			{ x = 2890, z = -112 },
		},
		crates = {
			{ x = 2894.5, z = -108.5, turn = 0, loot = GOOD, tier = 3 }, -- H315
			{ x = 2910.5, z = -109, turn = 0, loot = BASIC, tier = 2 }, -- H316
			{ x = 2888.5, z = -117.5, turn = 0, loot = BASIC, tier = 2 }, -- H317
		},
	},
	{
		name = "N1", -- P01
		level = "small",
		enemy = "monster",
		x = 1670,
		z = -600.5,
		spots = {
			{ x = 1670, z = -602 },
			{ x = 1674, z = -598 },
			{ x = 1664, z = -600 },
		},
		crates = {
			{ x = 1654, z = -593.5, turn = 35, loot = BASIC, tier = 2 }, -- H237
			{ x = 1668, z = -596, turn = 65, loot = BASIC, tier = 1 }, -- H249
			{ x = 1675, z = -616.5, turn = -35, loot = BASIC, tier = 1 }, -- H250
		},
	},
	{
		name = "N2", -- P06
		level = "small",
		enemy = "monster",
		x = 1633,
		z = -445,
		spots = {
			{ x = 1632, z = -444 },
			{ x = 1638, z = -446 },
			{ x = 1628, z = -448 },
		},
		crates = {
			{ x = 1634, z = -448.5, turn = 50, loot = BASIC, tier = 2 }, -- H252
			{ x = 1637, z = -431.5, turn = 20, loot = BASIC, tier = 1 }, -- H251
			{ x = 1639, z = -440.5, turn = 0, loot = BASIC, tier = 1 }, -- H253
		},
	},
	{
		name = "N3", -- P06
		level = "small",
		enemy = "monster",
		x = 1638.5,
		z = -327.5,
		spots = {
			{ x = 1638, z = -328 },
			{ x = 1642, z = -324 },
			{ x = 1642, z = -332 },
		},
		crates = {
			{ x = 1623.5, z = -321.5, turn = 0, loot = BASIC, tier = 2 }, -- H235
			{ x = 1627.5, z = -334.5, turn = 55, loot = BASIC, tier = 1 }, -- H254
			{ x = 1636, z = -323.5, turn = 0, loot = BASIC, tier = 1 }, -- H255
		},
	},
	{
		name = "N4", -- P06
		level = "small",
		enemy = "monster",
		x = 1746,
		z = -181,
		spots = {
			{ x = 1746, z = -182 },
			{ x = 1742, z = -178 },
			{ x = 1750, z = -178 },
		},
		crates = {
			{ x = 1740.5, z = -193, turn = 0, loot = BASIC, tier = 2 }, -- H236
			{ x = 1754, z = -185.5, turn = 0, loot = BASIC, tier = 1 }, -- H256
			{ x = 1759.5, z = -173, turn = -20, loot = BASIC, tier = 1 }, -- H257
		},
	},
	{
		name = "N5", -- P07
		level = "small",
		enemy = "monster",
		x = 2170,
		z = -188,
		spots = {
			{ x = 2170, z = -186 },
			{ x = 2166, z = -190 },
			{ x = 2164, z = -184 },
		},
		crates = {
			{ x = 2162.5, z = -198.5, turn = -35, loot = BASIC, tier = 2 }, -- H234
			{ x = 2170, z = -195, turn = 35, loot = BASIC, tier = 1 }, -- H258
			{ x = 2171, z = -191, turn = -10, loot = BASIC, tier = 1 }, -- H259
			{ x = 2159, z = -180.5, turn = 0, loot = BASIC, tier = 1 }, -- H452
		},
	},
	{
		name = "N7", -- P10
		level = "small",
		enemy = "monster",
		x = 1804.5,
		z = 363,
		spots = {
			{ x = 1804, z = 362 },
			{ x = 1808, z = 366 },
			{ x = 1802, z = 368 },
		},
		crates = {
			{ x = 1797.5, z = 365.5, turn = 0, loot = BASIC, tier = 2 }, -- H233
			{ x = 1806, z = 357.5, turn = 35, loot = BASIC, tier = 1 }, -- H260
			{ x = 1799, z = 358, turn = 0, loot = BASIC, tier = 1 }, -- H261
		},
	},
	{
		name = "N8", -- P10
		level = "small",
		enemy = "monster",
		x = 1869,
		z = 478,
		spots = {
			{ x = 1868, z = 478 },
			{ x = 1872, z = 474 },
			{ x = 1874, z = 480 },
		},
		crates = {
			{ x = 1873.5, z = 484.5, turn = 0, loot = BASIC, tier = 2 }, -- H231
			{ x = 1879, z = 478, turn = 0, loot = BASIC, tier = 1 }, -- H262
			{ x = 1864.5, z = 481, turn = 25, loot = BASIC, tier = 1 }, -- H263
		},
	},
	{
		name = "N9", -- P12
		level = "small",
		enemy = "monster",
		x = 2018.5,
		z = 766,
		spots = {
			{ x = 2018, z = 766 },
			{ x = 2022, z = 762 },
			{ x = 2022, z = 770 },
		},
		crates = {
			{ x = 2005, z = 773, turn = 0, loot = BASIC, tier = 2 }, -- H230
			{ x = 2008.5, z = 758, turn = -35, loot = BASIC, tier = 1 }, -- H264
			{ x = 2023, z = 775, turn = 0, loot = BASIC, tier = 1 }, -- H265
		},
	},
	{
		name = "N11", -- P12
		level = "small",
		enemy = "monster",
		x = 2422,
		z = 796,
		spots = {
			{ x = 2422, z = 796 },
			{ x = 2426, z = 792 },
			{ x = 2418, z = 800 },
		},
		crates = {
			{ x = 2411.5, z = 800, turn = -25, loot = BASIC, tier = 2 }, -- H229
			{ x = 2419, z = 789, turn = 0, loot = BASIC, tier = 1 }, -- H266
			{ x = 2430.5, z = 801.5, turn = -60, loot = BASIC, tier = 1 }, -- H267
		},
	},
	{
		name = "N13", -- P13
		level = "small",
		enemy = "monster",
		x = 2921.5,
		z = 714.5,
		spots = {
			{ x = 2922, z = 714 },
			{ x = 2918, z = 718 },
			{ x = 2926, z = 710 },
		},
		crates = {
			{ x = 2925, z = 718.5, turn = 0, loot = BASIC, tier = 2 }, -- H228
			{ x = 2939, z = 724.5, turn = 30, loot = BASIC, tier = 1 }, -- H268
			{ x = 2929.5, z = 705.5, turn = -5, loot = BASIC, tier = 1 }, -- H269
		},
	},
	{
		name = "N14", -- P15
		level = "small",
		enemy = "monster",
		x = 3269,
		z = 624,
		spots = {
			{ x = 3268, z = 624 },
			{ x = 3268, z = 630 },
			{ x = 3274, z = 620 },
		},
		crates = {
			{ x = 3278, z = 623.5, turn = 0, loot = BASIC, tier = 2 }, -- H227
			{ x = 3268, z = 619, turn = -80, loot = BASIC, tier = 1 }, -- H270
			{ x = 3274.5, z = 627.5, turn = 0, loot = BASIC, tier = 1 }, -- H271
		},
	},
	{
		name = "N15", -- P14
		level = "small",
		enemy = "monster",
		x = 3105.5,
		z = 459.5,
		spots = {
			{ x = 3106, z = 460 },
			{ x = 3102, z = 456 },
			{ x = 3110, z = 456 },
		},
		crates = {
			{ x = 3095.5, z = 464.5, turn = 0, loot = BASIC, tier = 2 }, -- H226
			{ x = 3106, z = 452, turn = -15, loot = BASIC, tier = 1 }, -- H272
			{ x = 3097, z = 459.5, turn = 0, loot = BASIC, tier = 1 }, -- H273
		},
	},
	{
		name = "N16", -- P14
		level = "small",
		enemy = "monster",
		x = 3246,
		z = 343,
		spots = {
			{ x = 3246, z = 342 },
			{ x = 3242, z = 346 },
			{ x = 3242, z = 338 },
		},
		crates = {
			{ x = 3255.5, z = 346.5, turn = -45, loot = BASIC, tier = 2 }, -- H225
			{ x = 3256, z = 340.5, turn = 55, loot = BASIC, tier = 1 }, -- H274
			{ x = 3249.5, z = 346.5, turn = 0, loot = BASIC, tier = 1 }, -- H275
		},
	},
	{
		name = "N17", -- P14
		level = "small",
		enemy = "monster",
		x = 2984.5,
		z = 40,
		spots = {
			{ x = 2984, z = 40 },
			{ x = 2988, z = 36 },
			{ x = 2988, z = 44 },
			{ x = 2980, z = 36 },
		},
		crates = {
			{ x = 2970, z = 35, turn = 0, loot = BASIC, tier = 2 }, -- H222
			{ x = 3006, z = 43, turn = 0, loot = BASIC, tier = 1 }, -- H243
			{ x = 2976, z = 49, turn = 85, loot = BASIC, tier = 1 }, -- H244
		},
	},
	{
		name = "N18", -- P09
		level = "small",
		enemy = "monster",
		x = 3038,
		z = -154,
		spots = {
			{ x = 3038, z = -154 },
			{ x = 3034, z = -158 },
			{ x = 3034, z = -150 },
		},
		crates = {
			{ x = 3046, z = -151.5, turn = 5, loot = BASIC, tier = 2 }, -- H223
			{ x = 3029.5, z = -153.5, turn = -80, loot = BASIC, tier = 1 }, -- H245
			{ x = 3040, z = -127, turn = 0, loot = BASIC, tier = 1 }, -- H246
		},
	},
}

return { spawns = spawns, extracts = extracts, sites = sites }
