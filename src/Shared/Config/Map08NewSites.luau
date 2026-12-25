--!strict
-- Chỗ đứng của lính, quái và chỗ hòm trên map Hồ Marlow mới (bản yêu cầu Tuán chốt 25/12/2026, câu 51 đến 56).
-- TỆP SINH TỪ tools/map-rework/lop-game (dat_linh.py rồi xuat_luau.py): đổi chỗ thì sửa ở đó và sinh lại, không sửa tay.
--   * P<n>: POI, trận nào cũng có lính; các toán (`squads`) bốc chỗ đứng khác nhau trong `posts`.
--   * T<n>: trại, O<n>: ổ quái, D<n>: toán lính trên đường, Q<n>: nhóm quái trong rừng; mỗi trận bốc một phần.
--   * Hòm có `top` là ứng viên hòm cấp 4 (số là trọng số bốc, POI nóng cao hơn); không trúng thì là hòm cấp 3.

local RaidLayout = require("../Util/RaidLayout")

-- Hòm có `tier` lấy đồ theo cấp, bảng `loot` chỉ để đủ trường.
local function crate(
	x: number,
	z: number,
	tier: number,
	look: string,
	turn: number,
	y: number,
	top: number?,
	topAt: RaidLayout.Point?
): RaidLayout.Crate
	return {
		x = x,
		z = z,
		tier = tier,
		look = look,
		turn = turn,
		y = y,
		loot = "loot_crate_basic",
		top = top,
		topAt = topAt,
	}
end

-- Điểm vào: khuất mắt và xa mọi chỗ địch. `extracts`: điểm rút xa nhất và tầm trung ở bờ bên kia theo đường đi bộ (D-103).
local spawns: { RaidLayout.Spawn } = {
	{ x = 1755.25, z = -619.75, lookX = 1768.5, lookZ = -654.5, extracts = { 6, 5 } }, -- V1: đi bộ 2958 và 2288 stud
	{ x = 1830.25, z = -58.75, lookX = 1816.5, lookZ = -94.5, extracts = { 5, 4 } }, -- V2: đi bộ 3028 và 2304 stud
	{ x = 2040.25, z = 838.25, lookX = 2044.5, lookZ = 824.5, extracts = { 4, 5 } }, -- V3: đi bộ 2963 và 2052 stud
	{ x = 2625.25, z = -619.75, lookX = 2631.5, lookZ = -587.5, extracts = { 3, 2 } }, -- V4: đi bộ 3032 và 1839 stud
	{ x = 2865.25, z = 64.25, lookX = 2873.5, lookZ = 41.5, extracts = { 2, 1 } }, -- V5: đi bộ 2999 và 1937 stud
	{ x = 2739.25, z = 733.25, lookX = 2705.5, lookZ = 689.5, extracts = { 1, 2 } }, -- V6: đi bộ 2978 và 1700 stud
}

local extracts: { RaidLayout.Extract } = {
	{ x = 2374.79, z = -690.9, camp = { x = 2376.25, z = -697.75, turn = 348 } }, -- R1
	{ x = 1832.62, z = -194.51, camp = { x = 1839.25, z = -196.75, turn = 288.7 } }, -- R2
	{ x = 2340.34, z = 777.8, camp = { x = 2334.25, z = 781.25, turn = 119.5 } }, -- R3
	{ x = 3030.13, z = -647.75, camp = { x = 3030.25, z = -640.75, turn = 181 } }, -- R4
	{ x = 3085.52, z = -98.2, camp = { x = 3081.25, z = -103.75, turn = 37.6 } }, -- R5
	{ x = 3050.58, z = 692.12, camp = { x = 3057.25, z = 694.25, turn = 252.3 } }, -- R6
}

-- Trạm rút (tram.py): bố cục chung cho mọi điểm rút, theo hệ của trạm.
local extractCamp: RaidLayout.ExtractCamp = {
	folder = "MapCamp",
	own = {
		{ model = "san_dat", x = 0, z = 0, turn = 0, y = 0 },
		{ model = "xe_san", x = -1, z = -11.2, turn = 0, y = 0 },
		{ model = "mai_bat", x = -3, z = -7.4, turn = 0, y = 0 },
		{ model = "ban_do_san", x = -3.4, z = -3.6, turn = 4, y = 0, solid = true },
		{ model = "jeep", x = 11.6, z = 0.6, turn = -98, y = 0 },
		{ model = "gia_da", x = -14.2, z = -2.6, turn = 38, y = 0, solid = true },
		{ model = "campfire", x = -11, z = 5, turn = 0, y = 0, solid = true },
		{ model = "noi_treo", x = -11, z = 5, turn = 0, y = 0 },
		{ model = "stool", x = -14.3, z = 6.5, turn = 20, y = 0, solid = true },
		{ model = "stool", x = -8.4, z = 1.6, turn = 70, y = 0, solid = true },
		{ model = "vong_rut", x = 0, z = 7, turn = 0, y = 0.1 },
		{ model = "den_hieu", x = 5.6, z = -0.2, turn = 0, y = 0, solid = true },
	},
	others = {
		{ model = "lum_xe", x = -1, z = -11.2, turn = 0, y = 0 },
		{ model = "lum_jeep", x = 11.6, z = 0.6, turn = -98, y = 0 },
	},
	blocks = {
		{ x = -1, z = -11.2, turn = 0, w = 16.4, d = 6.6, h = 7.6 },
		{ x = 11.6, z = 0.6, turn = -98, w = 11.4, d = 5.8, h = 4.8 },
	},
	beam = { x = 5.6, z = -0.2, y = 5.6 },
}

local sites: { RaidLayout.Site } = {
	{
		name = "P01", -- Ga hàng
		level = "large",
		enemy = "heavy",
		x = 1582,
		z = -790.7,
		spots = {},
		groups = {
			{
				squads = { 3, 3 },
				posts = {
					{ -- Kho ga tây
						{ x = 1491.75, z = -797.25 },
						{ x = 1503.25, z = -794.25 },
						{ x = 1492.25, z = -790.25 },
					},
					{ -- Kho ga đông
						{ x = 1517.75, z = -797.25 },
						{ x = 1522.75, z = -802.75 },
						{ x = 1512.25, z = -801.25 },
					},
					{ -- Nhà ga, phòng chờ
						{ x = 1641.75, z = -794.25 },
						{ x = 1637.25, z = -788.75 },
						{ x = 1637.25, z = -798.25 },
					},
					{ -- Nhà ga, phòng điều độ
						{ x = 1657.75, z = -790.25 },
						{ x = 1659.25, z = -797.25 },
						{ x = 1655.25, z = -786.25 },
					},
				},
			},
			{
				squads = { 3, 3, 2 },
				posts = {
					{ -- Gác sân ga
						{ x = 1547.75, z = -830.25 },
						{ x = 1589.75, z = -830.25 },
						{ x = 1619.75, z = -832.25 },
					},
					{ -- Tuần bãi container
						{ x = 1593.25, z = -708.75 },
						{ x = 1625.75, z = -700.25 },
						{ x = 1597.25, z = -686.25 },
					},
					{ -- Gác bãi xe tải
						{ x = 1483.75, z = -738.25 },
						{ x = 1511.75, z = -734.25 },
						{ x = 1507.75, z = -709.25 },
					},
					{ -- Góc sân ga
						{ x = 1683.25, z = -851.75 },
						{ x = 1688.25, z = -846.75 },
						{ x = 1679.25, z = -843.75 },
					},
					{ -- Góc kho ga
						{ x = 1461.75, z = -816.75 },
						{ x = 1466.25, z = -822.25 },
						{ x = 1473.25, z = -822.25 },
					},
					{ -- Góc nhà ga
						{ x = 1669.75, z = -804.75 },
						{ x = 1669.25, z = -797.75 },
						{ x = 1663.25, z = -807.25 },
					},
				},
			},
		},
		crates = {
			crate(1604, -829, 3, "loot_crate_mil", 0, 0),
			crate(1524, -828.5, 2, "loot_chest", 180, 0),
			crate(1636, -829, 1, "loot_toolbox", 0, 0),
			crate(1510, -805.45, 3, "loot_cabinet", 0, 0.35),
			crate(1485, -805.7, 3, "loot_cabinet", 0, 0.35, 2),
			crate(1503, -786.52, 3, "loot_crate_mil", 180, 0.35),
			crate(1498, -775, 2, "loot_ammo", 180, 0),
			crate(1637.5, -782.3, 2, "loot_locker", 180, 0.4),
			crate(1662, -782.4, 3, "loot_cabinet", 180, 0.4, 2),
			crate(1661.5, -801.6, 1, "loot_drawer", 0, 0.4),
			crate(1604, -798, 2, "loot_chest", 0, 0),
			crate(1576, -700, 3, "loot_crate_mil", 90, 0.82),
			crate(1624.5, -692, 2, "loot_chest", 270, 0),
			crate(1598, -712, 2, "loot_locker", 0, 0),
			crate(1596, -672, 1, "loot_toolbox", 180, 0),
			crate(1650, -682, 2, "loot_ammo", 0, 0),
			crate(1484, -733, 1, "loot_toolbox", 90, 0),
			crate(1488, -708, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "P02", -- Xưởng cưa
		level = "large",
		enemy = "heavy",
		x = 1991.8,
		z = -647.2,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Xưởng xẻ tây
						{ x = 1973.75, z = -665.25 },
						{ x = 1973.75, z = -658.25 },
						{ x = 1980.75, z = -658.75 },
					},
					{ -- Xưởng xẻ đông
						{ x = 1989.75, z = -662.25 },
						{ x = 2001.75, z = -666.25 },
						{ x = 1990.75, z = -669.25 },
					},
					{ -- Văn phòng xưởng, văn phòng
						{ x = 1985.75, z = -617.25 },
						{ x = 1981.25, z = -611.75 },
						{ x = 1981.25, z = -621.25 },
					},
					{ -- Văn phòng xưởng, phòng thợ
						{ x = 2001.75, z = -614.25 },
						{ x = 2002.75, z = -620.75 },
						{ x = 2004.25, z = -609.75 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Tuần sân phơi
						{ x = 2041.75, z = -674.25 },
						{ x = 2059.75, z = -658.25 },
						{ x = 2039.75, z = -636.25 },
					},
					{ -- Gác bãi gỗ
						{ x = 1917.25, z = -676.25 },
						{ x = 1940.75, z = -676.25 },
						{ x = 1925.75, z = -662.25 },
					},
					{ -- Gác bãi xe
						{ x = 1901.75, z = -558.25 },
						{ x = 1939.75, z = -556.25 },
						{ x = 1932.75, z = -555.75 },
					},
					{ -- Góc xưởng xẻ
						{ x = 1992.25, z = -686.75 },
						{ x = 1999.25, z = -686.75 },
						{ x = 1989.75, z = -680.25 },
					},
					{ -- Góc sân phơi ván
						{ x = 2079.75, z = -703.75 },
						{ x = 2078.25, z = -696.75 },
						{ x = 2072.75, z = -692.25 },
					},
				},
			},
		},
		crates = {
			crate(1989, -654.55, 3, "loot_cabinet", 180, 0.35),
			crate(2005, -673.7, 2, "loot_locker", 0, 0.35),
			crate(1992, -646, 1, "loot_toolbox", 180, 0),
			crate(1922, -676, 2, "loot_chest", 0, 0),
			crate(1921, -669, 3, "loot_crate_mil", 90, 0),
			crate(2042, -688, 2, "loot_chest", 0, 0),
			crate(2064, -676, 2, "loot_ammo", 0, 0),
			crate(2054, -632, 1, "loot_toolbox", 0, 0),
			crate(1989.5, -606.4, 3, "loot_cabinet", 180, 0.4, 1),
			crate(1981.5, -625.6, 1, "loot_drawer", 0, 0.4),
			crate(2006, -625.7, 2, "loot_locker", 0, 0.4),
			crate(1920, -556, 2, "loot_chest", 0, 0),
			crate(1896, -556, 1, "loot_toolbox", 0, 0),
			crate(1896, -540, 3, "loot_crate_mil", 0, 0),
		},
	},
	{
		name = "P03", -- Tháp nước
		level = "large",
		enemy = "heavy",
		x = 2329,
		z = -465.7,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Nhà trực, phòng trực
						{ x = 2322.75, z = -493.25 },
						{ x = 2317.25, z = -488.75 },
						{ x = 2324.75, z = -497.75 },
					},
					{ -- Nhà trực, phòng máy
						{ x = 2337.75, z = -490.25 },
						{ x = 2333.25, z = -493.75 },
						{ x = 2339.25, z = -497.25 },
					},
					{ -- Kho ống
						{ x = 2302.75, z = -443.25 },
						{ x = 2302.75, z = -450.25 },
						{ x = 2295.75, z = -450.25 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác chân tháp
						{ x = 2331.75, z = -448.25 },
						{ x = 2357.75, z = -454.25 },
						{ x = 2347.75, z = -428.25 },
					},
					{ -- Gác đầu đường
						{ x = 2383.75, z = -490.25 },
						{ x = 2397.75, z = -492.25 },
						{ x = 2397.75, z = -485.25 },
					},
					{ -- Tuần bãi bồn
						{ x = 2333.75, z = -412.25 },
						{ x = 2349.75, z = -394.25 },
						{ x = 2365.75, z = -396.25 },
					},
					{ -- Góc nhà trực
						{ x = 2299.75, z = -514.75 },
						{ x = 2294.75, z = -509.75 },
						{ x = 2299.25, z = -504.25 },
					},
					{ -- Góc kho ống
						{ x = 2283.75, z = -453.25 },
						{ x = 2288.75, z = -448.25 },
						{ x = 2288.75, z = -441.25 },
					},
				},
			},
		},
		crates = {
			crate(2360, -430, 1, "loot_toolbox", 180, 0),
			crate(2338, -430, 2, "loot_chest", 180, 0),
			crate(2325, -501.6, 1, "loot_drawer", 0, 0.4),
			crate(2343.2, -482.4, 1, "loot_toolbox", 180, 0.4),
			crate(2342.4, -501.45, 3, "loot_cabinet", 0, 0.4, 1),
			crate(2294.3, -438, 2, "loot_locker", 90, 0.4),
			crate(2312, -434.52, 2, "loot_chest", 180, 0.4),
			crate(2350, -404, 3, "loot_crate_mil", 90, 0),
			crate(2334, -402, 2, "loot_ammo", 90, 0),
			crate(2366, -406, 1, "loot_toolbox", 90, 0),
			crate(2389, -471, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "P04", -- Nông trại
		level = "large",
		enemy = "heavy",
		x = 2807.4,
		z = -731,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Nhà chính, phòng khách
						{ x = 2747.75, z = -720.25 },
						{ x = 2740.25, z = -720.25 },
						{ x = 2751.75, z = -717.75 },
					},
					{ -- Nhà chính, phòng ngủ
						{ x = 2744.75, z = -736.25 },
						{ x = 2751.25, z = -738.75 },
						{ x = 2740.75, z = -740.75 },
					},
					{ -- Chuồng
						{ x = 2847.75, z = -763.25 },
						{ x = 2863.75, z = -763.25 },
						{ x = 2860.75, z = -769.75 },
					},
					{ -- Chòi bơm
						{ x = 2832.75, z = -635.25 },
						{ x = 2828.25, z = -635.25 },
						{ x = 2823.25, z = -635.25 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác sân giữa
						{ x = 2793.75, z = -722.25 },
						{ x = 2811.75, z = -722.25 },
						{ x = 2801.75, z = -706.25 },
					},
					{ -- Tuần ruộng
						{ x = 2865.75, z = -740.25 },
						{ x = 2899.75, z = -725.25 },
						{ x = 2929.75, z = -725.25 },
					},
					{ -- Gác silo
						{ x = 2808.75, z = -748.25 },
						{ x = 2808.25, z = -741.25 },
						{ x = 2813.75, z = -736.75 },
					},
					{ -- Góc nhà chính
						{ x = 2724.75, z = -751.75 },
						{ x = 2731.75, z = -751.75 },
						{ x = 2737.25, z = -747.25 },
					},
					{ -- Góc chuồng và kho rơm
						{ x = 2839.25, z = -781.25 },
						{ x = 2846.25, z = -781.25 },
						{ x = 2853.25, z = -781.25 },
					},
				},
			},
		},
		crates = {
			crate(2812, -704, 1, "loot_toolbox", 0, 0),
			crate(2794, -704, 2, "loot_chest", 0, 0),
			crate(2736.4, -721.5, 1, "loot_drawer", 90, 0.4),
			crate(2755.6, -715.5, 3, "loot_crate_mil", 270, 0.4, 1, { x = 2755.6, z = -715 }),
			crate(2755.45, -739.5, 3, "loot_cabinet", 270, 0.4),
			crate(2856, -756.3, 2, "loot_locker", 180, 0.4),
			crate(2826, -748, 2, "loot_chest", 0, 0),
			crate(2799, -750, 3, "loot_crate_mil", 90, 0),
			crate(2814.5, -647, 2, "loot_ammo", 0, 0),
			crate(2890, -722, 1, "loot_bag", 0, 0.5),
			crate(2824.5, -631.75, 1, "loot_toolbox", 180, 0.4),
			crate(2831, -631.75, 1, "loot_toolbox", 180, 0.4),
		},
	},
	{
		name = "P05", -- Trạm bơm
		level = "large",
		enemy = "heavy",
		x = 3294.9,
		z = -765,
		spots = {},
		groups = {
			{
				squads = { 3, 2 },
				posts = {
					{ -- Nhà bơm tây
						{ x = 3303.75, z = -768.25 },
						{ x = 3317.25, z = -772.25 },
						{ x = 3300.75, z = -774.75 },
					},
					{ -- Nhà bơm đông
						{ x = 3331.75, z = -768.25 },
						{ x = 3325.75, z = -764.75 },
						{ x = 3337.75, z = -764.75 },
					},
					{ -- Nhà điều khiển, phòng điều khiển
						{ x = 3303.75, z = -724.25 },
						{ x = 3303.75, z = -716.75 },
						{ x = 3302.75, z = -728.75 },
					},
					{ -- Nhà điều khiển, phòng nghỉ
						{ x = 3319.75, z = -721.25 },
						{ x = 3324.75, z = -726.25 },
						{ x = 3324.75, z = -717.75 },
					},
				},
			},
			{
				squads = { 3, 3, 2 },
				posts = {
					{ -- Gác sân bồn
						{ x = 3225.75, z = -760.25 },
						{ x = 3257.75, z = -780.25 },
						{ x = 3203.75, z = -784.25 },
					},
					{ -- Tuần bến hút
						{ x = 3215.75, z = -826.25 },
						{ x = 3253.75, z = -822.25 },
						{ x = 3285.75, z = -824.25 },
					},
					{ -- Gác ngã rẽ
						{ x = 3245.75, z = -712.25 },
						{ x = 3227.75, z = -684.25 },
						{ x = 3237.25, z = -710.25 },
					},
					{ -- Góc nhà bơm
						{ x = 3347.75, z = -799.25 },
						{ x = 3351.25, z = -793.75 },
						{ x = 3345.75, z = -786.25 },
					},
					{ -- Góc nhà điều khiển
						{ x = 3295.25, z = -738.25 },
						{ x = 3302.25, z = -738.25 },
						{ x = 3292.75, z = -731.75 },
					},
					{ -- Góc bến hút
						{ x = 3322.25, z = -838.75 },
						{ x = 3325.75, z = -832.75 },
						{ x = 3315.75, z = -840.25 },
					},
				},
			},
		},
		crates = {
			crate(3336, -760.55, 3, "loot_cabinet", 180, 0.35),
			crate(3337, -779.7, 3, "loot_cabinet", 0, 0.35, 2),
			crate(3310, -752, 1, "loot_toolbox", 180, 0),
			crate(3228, -766, 3, "loot_crate_mil", 90, 0),
			crate(3252, -770, 2, "loot_chest", 90, 0),
			crate(3254, -834, 2, "loot_chest", 0, 0),
			crate(3296, -822, 2, "loot_ammo", 180, 0),
			crate(3300, -732.6, 3, "loot_cabinet", 0, 0.4, 2),
			crate(3323.5, -732.7, 3, "loot_cabinet", 0, 0.4),
			crate(3218, -696, 1, "loot_toolbox", 0, 0),
			crate(3227.5, -700, 3, "loot_crate_mil", 180, 0),
		},
	},
	{
		name = "P06", -- Bãi xe
		level = "large",
		enemy = "heavy",
		x = 1602.2,
		z = -241.2,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Xưởng sửa xe tây
						{ x = 1621.75, z = -267.25 },
						{ x = 1616.25, z = -271.25 },
						{ x = 1613.25, z = -264.75 },
					},
					{ -- Xưởng sửa xe đông
						{ x = 1637.75, z = -264.25 },
						{ x = 1649.75, z = -268.25 },
						{ x = 1643.25, z = -271.25 },
					},
					{ -- Nhà bảo vệ
						{ x = 1571.75, z = -262.25 },
						{ x = 1571.75, z = -269.25 },
						{ x = 1578.75, z = -269.75 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác cổng
						{ x = 1559.75, z = -248.25 },
						{ x = 1577.75, z = -240.25 },
						{ x = 1566.75, z = -248.75 },
					},
					{ -- Tuần dãy xe
						{ x = 1599.75, z = -210.25 },
						{ x = 1639.75, z = -212.25 },
						{ x = 1604.75, z = -215.25 },
					},
					{ -- Gác phế liệu
						{ x = 1485.75, z = -194.25 },
						{ x = 1473.75, z = -174.25 },
						{ x = 1497.75, z = -186.25 },
					},
					{ -- Góc dãy xe
						{ x = 1686.25, z = -204.75 },
						{ x = 1685.25, z = -197.75 },
						{ x = 1687.75, z = -191.25 },
					},
					{ -- Góc xưởng sửa xe
						{ x = 1630.25, z = -291.75 },
						{ x = 1629.25, z = -284.75 },
						{ x = 1623.25, z = -281.25 },
					},
				},
			},
		},
		crates = {
			crate(1616, -202, 2, "loot_chest", 0, 0),
			crate(1597, -176, 1, "loot_toolbox", 0, 0),
			crate(1634, -210, 2, "loot_ammo", 0, 0),
			crate(1666, -178, 3, "loot_crate_mil", 0, 0),
			crate(1644, -275.45, 3, "loot_cabinet", 0, 0.35),
			crate(1652, -256.3, 2, "loot_locker", 180, 0.35),
			crate(1655.5, -285, 1, "loot_toolbox", 180, 0),
			crate(1575.5, -273.6, 1, "loot_drawer", 0, 0.4),
			crate(1581.5, -273.6, 3, "loot_cabinet", 0, 0.4, 1),
			crate(1583.7, -264, 2, "loot_locker", 270, 0.4),
			crate(1476, -204, 2, "loot_chest", 90, 0),
			crate(1460, -166, 3, "loot_crate_mil", 90, 0.82),
			crate(1492, -216, 1, "loot_toolbox", 0, 0),
			crate(1474.5, -178, 2, "loot_ammo", 0, 0),
		},
	},
	{
		name = "P07", -- Bến cá
		level = "large",
		enemy = "heavy",
		x = 2109.2,
		z = -114.5,
		spots = {},
		groups = {
			{
				squads = { 3, 2 },
				posts = {
					{ -- Kho cá
						{ x = 2129.75, z = -57.25 },
						{ x = 2145.75, z = -55.25 },
						{ x = 2133.25, z = -51.25 },
					},
					{ -- Nhà chài bắc
						{ x = 2072.75, z = -172.25 },
						{ x = 2065.75, z = -173.25 },
						{ x = 2069.25, z = -179.25 },
					},
					{ -- Nhà chài nam
						{ x = 2065.25, z = -100.75 },
						{ x = 2067.75, z = -93.75 },
						{ x = 2069.25, z = -98.25 },
					},
				},
			},
			{
				squads = { 3, 3, 2 },
				posts = {
					{ -- Gác cầu tàu
						{ x = 2145.75, z = -118.25 },
						{ x = 2171.75, z = -125.25 },
						{ x = 2171.75, z = -99.25 },
					},
					{ -- Tuần sân phơi lưới
						{ x = 2119.75, z = -180.25 },
						{ x = 2133.75, z = -166.25 },
						{ x = 2105.75, z = -168.25 },
					},
					{ -- Gác đầu xóm
						{ x = 2085.75, z = -118.25 },
						{ x = 2101.75, z = -108.25 },
						{ x = 2095.75, z = -98.25 },
					},
					{ -- Góc kho cá
						{ x = 2118.75, z = -64.75 },
						{ x = 2118.75, z = -71.75 },
						{ x = 2111.75, z = -72.25 },
					},
					{ -- Góc xóm chài
						{ x = 2049.75, z = -193.75 },
						{ x = 2051.25, z = -187.25 },
						{ x = 2058.25, z = -187.25 },
					},
					{ -- Góc kho cá
						{ x = 2166.75, z = -54.25 },
						{ x = 2164.25, z = -47.75 },
						{ x = 2157.25, z = -47.75 },
					},
				},
			},
		},
		crates = {
			crate(2228, -98, 3, "loot_crate_mil", 90, 0.4),
			crate(2228, -126, 2, "loot_chest", 90, 0.4),
			crate(2136, -178, 1, "loot_toolbox", 0, 0),
			crate(2119, -168, 3, "loot_crate_mil", 0, 0),
			crate(2150, -46.55, 3, "loot_cabinet", 180, 0.4, 2),
			crate(2126.5, -65.7, 3, "loot_cabinet", 0, 0.4),
			crate(2134, -38, 2, "loot_chest", 0, 0),
			crate(2063.59, -166.42, 1, "loot_drawer", 100, 0.4),
			crate(2074.27, -184.15, 3, "loot_crate_mil", 10, 0.4, 2),
			crate(2078.88, -108.55, 3, "loot_cabinet", 352, 0.4),
			crate(2070, -118, 1, "loot_bag", 0, 0),
		},
	},
	{
		name = "P08", -- Trại ven hồ
		level = "large",
		enemy = "heavy",
		x = 2696.5,
		z = -128.6,
		spots = {},
		groups = {
			{
				squads = { 3, 2, 2 },
				posts = {
					{ -- Nhà chỉ huy, phòng họp
						{ x = 2681.75, z = -156.25 },
						{ x = 2677.75, z = -161.75 },
						{ x = 2677.25, z = -150.75 },
					},
					{ -- Nhà chỉ huy, phòng chỉ huy
						{ x = 2697.75, z = -157.25 },
						{ x = 2697.75, z = -150.25 },
						{ x = 2693.25, z = -161.75 },
					},
					{ -- Nhà ngủ tây
						{ x = 2647.75, z = -66.25 },
						{ x = 2642.25, z = -62.25 },
						{ x = 2641.75, z = -66.75 },
					},
					{ -- Nhà ngủ đông
						{ x = 2693.75, z = -68.25 },
						{ x = 2699.75, z = -64.75 },
						{ x = 2689.25, z = -71.75 },
					},
					{ -- Kho đạn
						{ x = 2764.25, z = -168.75 },
						{ x = 2757.25, z = -170.25 },
						{ x = 2762.75, z = -161.75 },
					},
				},
			},
			{
				squads = { 3, 2, 2 },
				posts = {
					{ -- Gác cổng đông
						{ x = 2762.75, z = -121.75 },
						{ x = 2761.75, z = -136.25 },
						{ x = 2751.75, z = -146.25 },
					},
					{ -- Tập ở bãi
						{ x = 2683.75, z = -120.25 },
						{ x = 2699.75, z = -104.25 },
						{ x = 2679.75, z = -104.25 },
					},
					{ -- Tuần dãy lều
						{ x = 2651.75, z = -128.75 },
						{ x = 2658.75, z = -128.75 },
						{ x = 2665.25, z = -131.25 },
					},
					{ -- Góc nhà chỉ huy
						{ x = 2674.75, z = -175.75 },
						{ x = 2680.25, z = -171.25 },
						{ x = 2687.25, z = -171.25 },
					},
					{ -- Góc nhà ngủ
						{ x = 2628.75, z = -89.75 },
						{ x = 2633.75, z = -84.75 },
						{ x = 2627.25, z = -82.25 },
					},
					{ -- Góc cổng đông và kho đạn
						{ x = 2771.75, z = -176.75 },
						{ x = 2771.25, z = -169.75 },
						{ x = 2771.25, z = -162.75 },
					},
				},
			},
		},
		crates = {
			crate(2677.6, -146.3, 2, "loot_locker", 180, 0.4),
			crate(2702, -146.4, 3, "loot_cabinet", 180, 0.4, 2),
			crate(2694, -165.77, 2, "loot_ammo", 0, 0.4),
			crate(2692, -100, 3, "loot_crate_mil", 0, 0),
			crate(2638, -56.3, 2, "loot_locker", 180, 0.4),
			crate(2645, -56.3, 2, "loot_locker", 180, 0.4),
			crate(2701, -56.55, 3, "loot_cabinet", 180, 0.4, 2),
			crate(2688, -75.7, 3, "loot_cabinet", 0, 0.4),
			crate(2671, -61, 1, "loot_toolbox", 90, 0),
			crate(2656, -143.5, 2, "loot_chest", 90, 0),
			crate(2654, -163, 1, "loot_bag", 0, 0),
			crate(2631, -99, 2, "loot_ammo", 0, 0),
			crate(2749, -173.7, 3, "loot_crate_mil", 0, 0.4),
			crate(2763, -173.7, 3, "loot_crate_mil", 0, 0.4),
			crate(2746.23, -166, 2, "loot_ammo", 90, 0.4),
		},
	},
	{
		name = "P09", -- Trạm xăng
		level = "large",
		enemy = "heavy",
		x = 3025.8,
		z = -288.1,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Cửa hàng tây
						{ x = 3028.75, z = -298.25 },
						{ x = 3023.75, z = -303.25 },
						{ x = 3032.75, z = -294.25 },
					},
					{ -- Cửa hàng đông
						{ x = 3030.75, z = -310.25 },
						{ x = 3024.75, z = -313.75 },
						{ x = 3024.75, z = -309.25 },
					},
					{ -- Xưởng rửa xe tây
						{ x = 3033.75, z = -248.25 },
						{ x = 3035.25, z = -242.75 },
						{ x = 3027.25, z = -239.25 },
					},
					{ -- Xưởng rửa xe đông
						{ x = 3047.75, z = -247.25 },
						{ x = 3046.75, z = -254.25 },
						{ x = 3040.75, z = -246.75 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác sân bơm
						{ x = 3057.75, z = -284.25 },
						{ x = 3078.25, z = -290.75 },
						{ x = 3053.75, z = -314.25 },
					},
					{ -- Tuần quanh sân bồn
						{ x = 2965.75, z = -290.25 },
						{ x = 2987.75, z = -298.75 },
						{ x = 3005.75, z = -286.25 },
					},
					{ -- Góc xưởng rửa xe
						{ x = 3076.25, z = -249.25 },
						{ x = 3069.25, z = -248.75 },
						{ x = 3069.25, z = -255.75 },
					},
					{ -- Góc sân bồn sau
						{ x = 2958.25, z = -331.75 },
						{ x = 2952.25, z = -328.25 },
						{ x = 2952.25, z = -322.25 },
					},
					{ -- Góc cửa hàng
						{ x = 3017.25, z = -323.25 },
						{ x = 3024.25, z = -323.25 },
						{ x = 3031.25, z = -323.25 },
					},
				},
			},
		},
		crates = {
			crate(3070, -281, 1, "loot_toolbox", 0, 0),
			crate(3037, -317.45, 3, "loot_cabinet", 0, 0.4),
			crate(3020.4, -316.5, 3, "loot_crate_mil", 90, 0.4, 1, { x = 3020.4, z = -317 }),
			crate(3039.6, -292, 1, "loot_drawer", 270, 0.4),
			crate(3052, -238.3, 2, "loot_locker", 180, 0.4),
			crate(3052.5, -257.48, 2, "loot_chest", 0, 0.4),
			crate(3074, -228, 2, "loot_ammo", 0, 0),
			crate(2967.5, -310, 3, "loot_crate_mil", 90, 0),
			crate(2982, -270, 2, "loot_chest", 0, 0),
			crate(2966, -296, 1, "loot_toolbox", 0, 0),
		},
	},
	{
		name = "P10", -- Chợ đồi
		level = "large",
		enemy = "heavy",
		x = 1924.5,
		z = 251.6,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Kho chợ
						{ x = 1891.75, z = 212.75 },
						{ x = 1903.75, z = 209.75 },
						{ x = 1891.75, z = 205.75 },
					},
					{ -- Ban quản lý chợ, phòng thu
						{ x = 1941.75, z = 212.75 },
						{ x = 1942.25, z = 206.75 },
						{ x = 1940.25, z = 217.75 },
					},
					{ -- Ban quản lý chợ, phòng sổ sách
						{ x = 1957.75, z = 210.75 },
						{ x = 1960.25, z = 217.25 },
						{ x = 1962.75, z = 206.75 },
					},
					{ -- Quán ăn
						{ x = 1893.75, z = 313.75 },
						{ x = 1886.75, z = 313.75 },
						{ x = 1883.25, z = 319.75 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác cổng chợ
						{ x = 1991.75, z = 251.75 },
						{ x = 1989.75, z = 267.75 },
						{ x = 1996.75, z = 267.25 },
					},
					{ -- Tuần phố chợ
						{ x = 1889.75, z = 253.75 },
						{ x = 1935.75, z = 265.75 },
						{ x = 1965.75, z = 255.75 },
					},
					{ -- Góc kho chợ và ban quản lý
						{ x = 1874.75, z = 186.25 },
						{ x = 1868.75, z = 189.75 },
						{ x = 1878.25, z = 196.75 },
					},
					{ -- Góc quán ăn
						{ x = 1873.75, z = 293.75 },
						{ x = 1880.75, z = 293.75 },
						{ x = 1880.75, z = 300.75 },
					},
					{ -- Góc sân hàng nam
						{ x = 1961.25, z = 301.25 },
						{ x = 1958.75, z = 307.75 },
						{ x = 1959.25, z = 314.75 },
					},
				},
			},
		},
		crates = {
			crate(1929, 252, 2, "loot_chest", 0, 0),
			crate(1958, 278, 1, "loot_toolbox", 0, 0),
			crate(1884, 260, 3, "loot_crate_mil", 90, 0),
			crate(1908.4, 202.55, 3, "loot_cabinet", 0, 0.4),
			crate(1908, 221.7, 2, "loot_locker", 180, 0.4),
			crate(1937.6, 221.6, 1, "loot_drawer", 180, 0.4),
			crate(1962, 221.6, 3, "loot_cabinet", 180, 0.4, 1),
			crate(1984, 226, 2, "loot_ammo", 0, 0),
			crate(1908, 325.45, 3, "loot_cabinet", 180, 0.4),
			crate(1900, 306.4, 1, "loot_drawer", 0, 0.4),
			crate(1964, 297, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "P11", -- Làng tre
		level = "large",
		enemy = "heavy",
		x = 1570.9,
		z = 759,
		spots = {},
		groups = {
			{
				squads = { 3, 3, 2 },
				posts = {
					{ -- Nhà trưởng làng
						{ x = 1573.75, z = 707.75 },
						{ x = 1566.75, z = 704.75 },
						{ x = 1571.25, z = 700.75 },
					},
					{ -- Nhà bắc
						{ x = 1538.25, z = 704.75 },
						{ x = 1531.25, z = 706.25 },
						{ x = 1540.75, z = 711.25 },
					},
					{ -- Nhà đông bắc
						{ x = 1604.75, z = 698.25 },
						{ x = 1597.75, z = 697.75 },
						{ x = 1611.75, z = 698.25 },
					},
					{ -- Nhà tây
						{ x = 1506.75, z = 763.75 },
						{ x = 1500.75, z = 761.75 },
						{ x = 1507.75, z = 768.75 },
					},
					{ -- Nhà tây nam
						{ x = 1511.25, z = 804.25 },
						{ x = 1516.75, z = 808.75 },
						{ x = 1514.25, z = 815.25 },
					},
					{ -- Nhà nam
						{ x = 1568.75, z = 822.25 },
						{ x = 1573.75, z = 827.25 },
						{ x = 1563.25, z = 818.75 },
					},
					{ -- Kho thóc
						{ x = 1617.75, z = 815.75 },
						{ x = 1623.75, z = 819.75 },
						{ x = 1626.75, z = 814.75 },
					},
					{ -- Nhà đông
						{ x = 1638.25, z = 763.75 },
						{ x = 1644.75, z = 765.75 },
						{ x = 1635.25, z = 760.25 },
					},
				},
			},
			{
				squads = { 3, 2, 2 },
				posts = {
					{ -- Gác giếng
						{ x = 1561.75, z = 771.75 },
						{ x = 1579.75, z = 769.75 },
						{ x = 1565.75, z = 749.75 },
					},
					{ -- Gác đầu ngõ
						{ x = 1609.75, z = 736.25 },
						{ x = 1599.75, z = 753.75 },
						{ x = 1592.75, z = 753.25 },
					},
					{ -- Tuần quanh làng
						{ x = 1545.75, z = 789.75 },
						{ x = 1585.75, z = 795.75 },
						{ x = 1599.75, z = 787.75 },
					},
					{ -- Góc xóm bắc
						{ x = 1548.75, z = 684.25 },
						{ x = 1555.25, z = 684.25 },
						{ x = 1554.75, z = 691.25 },
					},
					{ -- Góc xóm tây
						{ x = 1482.25, z = 742.75 },
						{ x = 1482.75, z = 749.75 },
						{ x = 1489.75, z = 750.75 },
					},
					{ -- Góc xóm nam
						{ x = 1644.25, z = 799.75 },
						{ x = 1651.25, z = 800.25 },
						{ x = 1641.75, z = 806.25 },
					},
				},
			},
		},
		crates = {
			crate(1572, 758, 2, "loot_chest", 0, 0),
			crate(1569.5, 696.55, 3, "loot_cabinet", 0, 0.4),
			crate(1577, 715.6, 3, "loot_cabinet", 180, 0.4, 2),
			crate(1536.85, 701.15, 1, "loot_drawer", 12, 0.4),
			crate(1598.5, 688.3, 2, "loot_locker", 0, 0.4),
			crate(1548, 700, 1, "loot_bag", 0, 0),
			crate(1496.52, 764, 3, "loot_crate_mil", 90, 0.4),
			crate(1519.62, 805.14, 3, "loot_cabinet", 350, 0.4),
			crate(1510, 790, 1, "loot_toolbox", 0, 0),
			crate(1579, 831.6, 1, "loot_drawer", 180, 0.4),
			crate(1630.97, 826.27, 3, "loot_crate_mil", 190, 0.4, 2),
			crate(1632.17, 821.28, 3, "loot_cabinet", 280, 0.4),
			crate(1602, 800, 2, "loot_chest", 0, 0),
			crate(1635.5, 756.3, 2, "loot_locker", 0, 0.4),
			crate(1656, 748, 2, "loot_ammo", 0, 0),
		},
	},
	{
		name = "P12", -- Trại kiểm lâm
		level = "large",
		enemy = "heavy",
		x = 2145.8,
		z = 614.3,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Nhà trạm, phòng trực
						{ x = 2106.75, z = 619.75 },
						{ x = 2103.25, z = 625.25 },
						{ x = 2103.25, z = 614.75 },
					},
					{ -- Nhà trạm, phòng đài
						{ x = 2123.75, z = 618.75 },
						{ x = 2123.25, z = 625.75 },
						{ x = 2125.75, z = 614.25 },
					},
					{ -- Nhà ngủ
						{ x = 2173.75, z = 607.75 },
						{ x = 2181.75, z = 604.75 },
						{ x = 2182.75, z = 611.75 },
					},
					{ -- Kho dụng cụ
						{ x = 2192.75, z = 646.75 },
						{ x = 2194.25, z = 641.25 },
						{ x = 2190.25, z = 650.75 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác chòi
						{ x = 2057.75, z = 619.75 },
						{ x = 2073.75, z = 611.75 },
						{ x = 2050.75, z = 620.25 },
					},
					{ -- Tuần bãi gỗ
						{ x = 2111.75, z = 661.75 },
						{ x = 2154.25, z = 664.75 },
						{ x = 2135.75, z = 651.75 },
					},
					{ -- Gác trại dưới rừng
						{ x = 2175.75, z = 565.75 },
						{ x = 2164.75, z = 570.25 },
						{ x = 2175.25, z = 558.75 },
					},
					{ -- Góc nhà trạm
						{ x = 2135.25, z = 598.75 },
						{ x = 2142.25, z = 598.25 },
						{ x = 2131.75, z = 604.75 },
					},
					{ -- Góc nhà ngủ và kho
						{ x = 2212.25, z = 592.25 },
						{ x = 2205.25, z = 590.75 },
						{ x = 2208.25, z = 594.75 },
					},
				},
			},
		},
		crates = {
			crate(2111.5, 610.3, 2, "loot_locker", 0, 0.4),
			crate(2127, 629.45, 3, "loot_cabinet", 180, 0.4),
			crate(2128.5, 610.4, 3, "loot_crate_mil", 0, 0.4, 1),
			crate(2185, 596.3, 2, "loot_locker", 0, 0.4),
			crate(2186, 615.48, 2, "loot_chest", 180, 0.4),
			crate(2194, 652.25, 1, "loot_toolbox", 180, 0.4),
			crate(2166, 646, 2, "loot_ammo", 0, 0),
			crate(2064, 626, 3, "loot_crate_mil", 0, 0),
			crate(2137, 660, 2, "loot_chest", 345, 0),
			crate(2096, 660, 1, "loot_toolbox", 0, 0),
			crate(2172, 566, 1, "loot_bag", 0, 0),
			crate(2172, 554, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "P13", -- Cối xay
		level = "large",
		enemy = "heavy",
		x = 2751.1,
		z = 523.2,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Nhà xay, phòng xay
						{ x = 2743.75, z = 525.75 },
						{ x = 2744.25, z = 532.25 },
						{ x = 2744.75, z = 520.25 },
					},
					{ -- Nhà xay, phòng chủ
						{ x = 2761.25, z = 523.75 },
						{ x = 2764.25, z = 534.25 },
						{ x = 2759.75, z = 529.75 },
					},
					{ -- Kho bao
						{ x = 2789.75, z = 553.75 },
						{ x = 2789.75, z = 546.75 },
						{ x = 2784.25, z = 543.25 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác cối xay
						{ x = 2709.75, z = 535.75 },
						{ x = 2689.75, z = 535.75 },
						{ x = 2713.75, z = 509.75 },
					},
					{ -- Gác bãi silo
						{ x = 2711.75, z = 575.75 },
						{ x = 2725.75, z = 581.75 },
						{ x = 2732.75, z = 581.75 },
					},
					{ -- Tuần ruộng
						{ x = 2725.75, z = 495.75 },
						{ x = 2769.75, z = 495.75 },
						{ x = 2732.75, z = 494.25 },
					},
					{ -- Góc nhà xay và kho bao
						{ x = 2790.25, z = 531.25 },
						{ x = 2784.75, z = 535.75 },
						{ x = 2778.25, z = 533.25 },
					},
					{ -- Góc ruộng bắc
						{ x = 2759.75, z = 441.75 },
						{ x = 2757.25, z = 448.25 },
						{ x = 2763.75, z = 450.25 },
					},
				},
			},
		},
		crates = {
			crate(2700, 514, 2, "loot_chest", 180, 0),
			crate(2747.5, 516.3, 2, "loot_locker", 0, 0.4),
			crate(2762, 516.4, 3, "loot_cabinet", 0, 0.4, 1),
			crate(2790, 542.52, 2, "loot_chest", 0, 0.4),
			crate(2799.45, 560, 3, "loot_cabinet", 270, 0.4),
			crate(2780.3, 544.6, 3, "loot_crate_mil", 90, 0.4),
			crate(2758, 548, 1, "loot_toolbox", 0, 0),
			crate(2754, 470, 1, "loot_bag", 0, 0),
			crate(2685, 588, 2, "loot_chest", 0, 0),
			crate(2722, 600, 2, "loot_ammo", 0, 0),
		},
	},
	{
		name = "P14", -- Xưởng máy
		level = "large",
		enemy = "heavy",
		x = 3203.9,
		z = 187.9,
		spots = {},
		groups = {
			{
				squads = { 3, 3, 2 },
				posts = {
					{ -- Nhà xưởng, kho
						{ x = 3170.25, z = 138.75 },
						{ x = 3175.25, z = 133.75 },
						{ x = 3170.75, z = 134.25 },
					},
					{ -- Nhà xưởng, sảnh sau
						{ x = 3199.75, z = 141.75 },
						{ x = 3197.25, z = 134.25 },
						{ x = 3193.75, z = 146.25 },
					},
					{ -- Nhà xưởng, văn phòng
						{ x = 3223.75, z = 141.75 },
						{ x = 3230.25, z = 139.75 },
						{ x = 3226.75, z = 133.75 },
					},
					{ -- Nhà xưởng, gian máy
						{ x = 3179.75, z = 163.75 },
						{ x = 3199.25, z = 162.75 },
						{ x = 3196.75, z = 169.25 },
					},
					{ -- Nhà xưởng, gian máy
						{ x = 3221.75, z = 164.75 },
						{ x = 3227.25, z = 169.25 },
						{ x = 3216.25, z = 159.75 },
					},
					{ -- Nhà điều hành, phòng khách
						{ x = 3245.75, z = 237.75 },
						{ x = 3241.75, z = 231.75 },
						{ x = 3243.75, z = 242.75 },
					},
					{ -- Nhà điều hành, phòng nghỉ
						{ x = 3261.75, z = 232.75 },
						{ x = 3264.75, z = 236.25 },
						{ x = 3261.25, z = 239.25 },
					},
					{ -- Nhà bảo vệ
						{ x = 3145.75, z = 261.75 },
						{ x = 3150.25, z = 267.25 },
						{ x = 3145.25, z = 266.75 },
					},
				},
			},
			{
				squads = { 3, 2, 2 },
				posts = {
					{ -- Gác bãi bốc hàng
						{ x = 3257.75, z = 153.75 },
						{ x = 3275.75, z = 145.75 },
						{ x = 3259.75, z = 167.25 },
					},
					{ -- Tuần bãi container
						{ x = 3233.75, z = 211.75 },
						{ x = 3264.25, z = 209.75 },
						{ x = 3271.75, z = 225.75 },
					},
					{ -- Gác cổng
						{ x = 3161.75, z = 231.75 },
						{ x = 3165.75, z = 241.75 },
						{ x = 3129.75, z = 239.75 },
					},
					{ -- Góc nhà xưởng
						{ x = 3162.75, z = 124.25 },
						{ x = 3169.75, z = 124.75 },
						{ x = 3176.75, z = 124.75 },
					},
					{ -- Góc bãi bồn
						{ x = 3128.75, z = 150.75 },
						{ x = 3126.25, z = 157.25 },
						{ x = 3126.75, z = 164.25 },
					},
					{ -- Góc bãi container
						{ x = 3214.75, z = 255.75 },
						{ x = 3221.75, z = 255.75 },
						{ x = 3228.75, z = 255.75 },
					},
				},
			},
		},
		crates = {
			crate(3166.55, 135, 3, "loot_cabinet", 90, 0.35),
			crate(3183.5, 149.48, 2, "loot_chest", 180, 0.35),
			crate(3192, 130.3, 2, "loot_locker", 0, 0.35),
			crate(3198.5, 130.3, 2, "loot_locker", 0, 0.35),
			crate(3233.6, 136, 3, "loot_cabinet", 270, 0.35, 2),
			crate(3232, 149.6, 1, "loot_drawer", 180, 0.35),
			crate(3230, 173.45, 3, "loot_cabinet", 180, 0.35),
			crate(3208.5, 173, 1, "loot_toolbox", 180, 3.95),
			crate(3258, 148, 3, "loot_crate_mil", 0, 0),
			crate(3262, 160, 2, "loot_chest", 90, 0),
			crate(3150, 164, 1, "loot_toolbox", 0, 0),
			crate(3248.2, 247.6, 1, "loot_drawer", 180, 0.4),
			crate(3263.5, 228.55, 3, "loot_cabinet", 0, 0.4),
			crate(3242, 205, 3, "loot_crate_mil", 90, 0.82),
			crate(3216, 220, 2, "loot_chest", 0, 0),
			crate(3234, 266, 2, "loot_ammo", 90, 0),
			crate(3278, 244, 1, "loot_toolbox", 0, 0),
			crate(3142.3, 258, 3, "loot_cabinet", 90, 0.4, 2),
			crate(3140, 239.5, 2, "loot_chest", 0, 0),
			crate(3114, 237, 1, "loot_toolbox", 0, 0),
			crate(3140, 216, 2, "loot_ammo", 0, 0),
		},
	},
	{
		name = "P15", -- Mỏ đá
		level = "large",
		enemy = "heavy",
		x = 3273.8,
		z = 766.8,
		spots = {},
		groups = {
			{
				squads = { 3, 2 },
				posts = {
					{ -- Nhà điều hành, phòng họp
						{ x = 3215.75, z = 802.75 },
						{ x = 3212.25, z = 808.75 },
						{ x = 3211.25, z = 798.75 },
					},
					{ -- Nhà điều hành, phòng mỏ trưởng
						{ x = 3231.75, z = 805.75 },
						{ x = 3232.25, z = 798.25 },
						{ x = 3234.75, z = 809.25 },
					},
					{ -- Kho máy
						{ x = 3289.75, z = 819.75 },
						{ x = 3301.75, z = 820.75 },
						{ x = 3289.75, z = 827.25 },
					},
				},
			},
			{
				squads = { 3, 3, 2 },
				posts = {
					{ -- Gác hố mỏ
						{ x = 3317.75, z = 705.75 },
						{ x = 3333.75, z = 719.75 },
						{ x = 3303.75, z = 697.75 },
					},
					{ -- Tuần sân nghiền
						{ x = 3293.75, z = 775.75 },
						{ x = 3315.75, z = 777.75 },
						{ x = 3333.75, z = 755.75 },
					},
					{ -- Gác bãi đá
						{ x = 3207.75, z = 727.75 },
						{ x = 3223.75, z = 747.75 },
						{ x = 3203.75, z = 743.75 },
					},
					{ -- Góc hố mỏ
						{ x = 3345.25, z = 674.75 },
						{ x = 3338.25, z = 674.75 },
						{ x = 3331.25, z = 674.75 },
					},
					{ -- Góc sân nghiền
						{ x = 3363.25, z = 795.75 },
						{ x = 3360.75, z = 800.25 },
						{ x = 3353.75, z = 790.75 },
					},
					{ -- Góc nhà điều hành
						{ x = 3180.75, z = 783.25 },
						{ x = 3183.75, z = 789.75 },
						{ x = 3182.75, z = 776.25 },
					},
				},
			},
		},
		crates = {
			crate(3334, 682, 3, "loot_crate_mil", 0, 0),
			crate(3332, 706, 1, "loot_toolbox", 0, 0),
			crate(3310, 780, 2, "loot_chest", 0, 0),
			crate(3324, 758, 2, "loot_ammo", 0, 0),
			crate(3211.6, 794.3, 2, "loot_locker", 0, 0.4),
			crate(3236, 794.4, 3, "loot_cabinet", 0, 0.4, 2),
			crate(3236, 813.45, 3, "loot_cabinet", 180, 0.4),
			crate(3232, 783, 1, "loot_toolbox", 0, 0),
			crate(3305, 831.7, 3, "loot_crate_mil", 180, 0.4, 2),
			crate(3308, 812.3, 3, "loot_cabinet", 0, 0.4),
			crate(3208, 732, 3, "loot_crate_mil", 0, 0),
			crate(3202, 748, 1, "loot_bag", 0, 0),
		},
	},
	{
		name = "P16", -- Đập cũ
		level = "large",
		enemy = "heavy",
		x = 2420.3,
		z = 463.1,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Nhà vận hành, phòng máy
						{ x = 2427.75, z = 468.75 },
						{ x = 2427.75, z = 476.25 },
						{ x = 2426.25, z = 464.25 },
					},
					{ -- Nhà vận hành, phòng trực đập
						{ x = 2443.75, z = 471.75 },
						{ x = 2448.75, z = 466.75 },
						{ x = 2448.75, z = 475.25 },
					},
					{ -- Xưởng nước cũ
						{ x = 2386.75, z = 488.75 },
						{ x = 2384.75, z = 482.25 },
						{ x = 2379.25, z = 479.25 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác đầu đập
						{ x = 2391.75, z = 435.75 },
						{ x = 2383.75, z = 445.75 },
						{ x = 2383.75, z = 452.75 },
					},
					{ -- Tuần biến thế
						{ x = 2415.75, z = 403.75 },
						{ x = 2435.75, z = 407.75 },
						{ x = 2435.25, z = 400.75 },
					},
					{ -- Gác đầu đường
						{ x = 2475.75, z = 445.75 },
						{ x = 2489.75, z = 473.75 },
						{ x = 2503.75, z = 459.75 },
					},
					{ -- Góc nhà vận hành
						{ x = 2425.25, z = 485.25 },
						{ x = 2432.25, z = 485.25 },
						{ x = 2423.25, z = 492.25 },
					},
					{ -- Góc xưởng nước cũ
						{ x = 2372.75, z = 491.25 },
						{ x = 2372.75, z = 484.25 },
						{ x = 2372.75, z = 477.25 },
					},
				},
			},
		},
		crates = {
			crate(2384, 456, 1, "loot_toolbox", 0, 0),
			crate(2423.6, 460.3, 2, "loot_locker", 0, 0.4),
			crate(2448, 460.4, 3, "loot_cabinet", 0, 0.4, 1),
			crate(2448, 479.45, 3, "loot_cabinet", 180, 0.4),
			crate(2422, 398, 3, "loot_crate_mil", 0, 0),
			crate(2438, 390, 2, "loot_ammo", 0, 0),
			crate(2430, 408, 2, "loot_chest", 0, 0),
			crate(2388, 478.52, 2, "loot_chest", 0, 0.4),
			crate(2395, 478.4, 1, "loot_drawer", 0, 0.4),
			crate(2480, 476, 2, "loot_chest", 180, 0),
			crate(2494, 462, 1, "loot_toolbox", 0, 0),
		},
	},
	{
		name = "P17", -- Đài radio
		level = "large",
		enemy = "heavy",
		x = 2820.5,
		z = -348.5,
		spots = {},
		groups = {
			{
				squads = { 2, 2 },
				posts = {
					{ -- Nhà phát sóng, phòng thu
						{ x = 2773.75, z = -330.25 },
						{ x = 2768.75, z = -325.25 },
						{ x = 2778.75, z = -325.25 },
					},
					{ -- Nhà phát sóng, phòng máy phát sóng
						{ x = 2771.75, z = -346.25 },
						{ x = 2780.25, z = -346.25 },
						{ x = 2780.25, z = -341.75 },
					},
					{ -- Nhà máy phát
						{ x = 2865.75, z = -389.25 },
						{ x = 2859.25, z = -391.75 },
						{ x = 2864.75, z = -396.75 },
					},
				},
			},
			{
				squads = { 3, 3 },
				posts = {
					{ -- Gác chân cột
						{ x = 2812.75, z = -350.25 },
						{ x = 2835.75, z = -352.25 },
						{ x = 2828.75, z = -351.75 },
					},
					{ -- Tuần sân chảo
						{ x = 2883.75, z = -348.25 },
						{ x = 2879.75, z = -326.25 },
						{ x = 2855.75, z = -330.25 },
					},
					{ -- Gác đầu đường
						{ x = 2887.75, z = -370.25 },
						{ x = 2869.75, z = -368.25 },
						{ x = 2869.75, z = -361.25 },
					},
					{ -- Góc nhà phát sóng
						{ x = 2761.25, z = -357.25 },
						{ x = 2768.25, z = -357.25 },
						{ x = 2758.75, z = -350.75 },
					},
					{ -- Góc sân nam
						{ x = 2806.25, z = -313.25 },
						{ x = 2812.25, z = -316.75 },
						{ x = 2819.25, z = -316.75 },
					},
				},
			},
		},
		crates = {
			crate(2830, -372, 1, "loot_toolbox", 270, 0),
			crate(2764.3, -333.5, 2, "loot_locker", 90, 0.4),
			crate(2764.4, -350, 3, "loot_cabinet", 90, 0.4, 1),
			crate(2874.4, -401.77, 2, "loot_ammo", 0, 0.4),
			crate(2856.55, -387, 3, "loot_cabinet", 90, 0.4),
			crate(2886, -328, 3, "loot_crate_mil", 0, 0),
			crate(2862, -346, 2, "loot_chest", 0, 0),
			crate(2806, -318, 2, "loot_chest", 0, 0),
			crate(2826, -318, 1, "loot_bag", 0, 0),
		},
	},
	{
		name = "T1", -- Trại đèo gỗ
		level = "medium",
		enemy = "soldier",
		x = 2090.4,
		z = -501.1,
		pool = true,
		poolKey = "camp",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Quanh lửa trại
						{ x = 2091.75, z = -494.25 },
						{ x = 2092.25, z = -505.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Gác hai lối
						{ x = 2074.25, z = -491.25 },
						{ x = 2110.75, z = -512.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Tuần quanh trại
						{ x = 2087.75, z = -511.25 },
						{ x = 2085.75, z = -491.25 },
					},
				},
			},
		},
		crates = {
			crate(2097.18, -493.53, 3, "loot_crate_mil", 207.65, 0),
			crate(2082.42, -489.45, 2, "loot_chest", 297.65, 0),
			crate(2103.12, -509.69, 2, "loot_ammo", 207.65, 0),
			crate(2086, -516.52, 1, "loot_toolbox", 207.65, 0),
		},
	},
	{
		name = "T2", -- Trại ao tây
		level = "medium",
		enemy = "soldier",
		x = 1742.1,
		z = -163.6,
		pool = true,
		poolKey = "camp",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Quanh lửa trại
						{ x = 1745.75, z = -168.75 },
						{ x = 1734.75, z = -161.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Gác hai lối
						{ x = 1760.25, z = -159.75 },
						{ x = 1719.25, z = -168.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Tuần quanh trại
						{ x = 1736.75, z = -153.75 },
						{ x = 1755.75, z = -168.75 },
					},
				},
			},
		},
		crates = {
			crate(1742.34, -172.69, 3, "loot_crate_mil", 344.9, 0),
			crate(1727.6, -175.13, 2, "loot_chest", 74.9, 0),
			crate(1751.77, -158.72, 2, "loot_ammo", 344.9, 0),
			crate(1736.54, -148.33, 1, "loot_toolbox", 344.9, 0),
		},
	},
	{
		name = "T3", -- Trại rừng đông hồ
		level = "medium",
		enemy = "soldier",
		x = 2942.1,
		z = -193.8,
		pool = true,
		poolKey = "camp",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Quanh lửa trại
						{ x = 2944.75, z = -199.75 },
						{ x = 2937.75, z = -190.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Gác hai lối
						{ x = 2960.75, z = -192.75 },
						{ x = 2918.75, z = -195.25 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Tuần quanh trại
						{ x = 2938.75, z = -183.75 },
						{ x = 2951.75, z = -200.75 },
					},
				},
			},
		},
		crates = {
			crate(2939.91, -203.45, 3, "loot_crate_mil", 354.19, 0),
			crate(2955.73, -199.94, 2, "loot_chest", 84.19, 0),
			crate(2926.76, -193.33, 2, "loot_ammo", 354.19, 0),
			crate(2937.29, -178.19, 1, "loot_toolbox", 354.19, 0),
		},
	},
	{
		name = "T4", -- Trại sườn đồi hồ
		level = "medium",
		enemy = "soldier",
		x = 2096.4,
		z = 251.8,
		pool = true,
		poolKey = "camp",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Quanh lửa trại
						{ x = 2101.25, z = 255.25 },
						{ x = 2095.25, z = 244.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Gác hai lối
						{ x = 2091.25, z = 269.75 },
						{ x = 2103.25, z = 229.25 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Tuần quanh trại
						{ x = 2086.75, z = 245.75 },
						{ x = 2100.75, z = 265.75 },
					},
				},
			},
		},
		crates = {
			crate(2105.99, 253.5, 3, "loot_crate_mil", 250.56, 0),
			crate(2109.04, 237.52, 2, "loot_chest", 340.56, 0),
			crate(2090.84, 261.26, 2, "loot_ammo", 250.56, 0),
			crate(2081.64, 245.29, 1, "loot_toolbox", 250.56, 0),
		},
	},
	{
		name = "T5", -- Trại đông bắc
		level = "medium",
		enemy = "soldier",
		x = 3092.6,
		z = -797.8,
		pool = true,
		poolKey = "camp",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Quanh lửa trại
						{ x = 3094.25, z = -804.75 },
						{ x = 3086.75, z = -791.25 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Gác hai lối
						{ x = 3111.75, z = -802.25 },
						{ x = 3070.75, z = -793.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Tuần quanh trại
						{ x = 3091.75, z = -787.75 },
						{ x = 3100.25, z = -807.25 },
					},
				},
			},
		},
		crates = {
			crate(3089.12, -807.39, 3, "loot_crate_mil", 8.82, 0),
			crate(3104.6, -807.71, 2, "loot_chest", 98.82, 0),
			crate(3078.61, -794.04, 2, "loot_ammo", 8.82, 0),
			crate(3092.62, -782.05, 1, "loot_toolbox", 8.82, 0),
		},
	},
	{
		name = "T6", -- Trại dốc xưởng
		level = "medium",
		enemy = "soldier",
		x = 3248,
		z = 371.2,
		pool = true,
		poolKey = "camp",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Quanh lửa trại
						{ x = 3253.75, z = 373.25 },
						{ x = 3244.75, z = 364.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Gác hai lối
						{ x = 3248.75, z = 389.75 },
						{ x = 3246.75, z = 347.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Tuần quanh trại
						{ x = 3237.25, z = 368.75 },
						{ x = 3256.75, z = 382.75 },
					},
				},
			},
		},
		crates = {
			crate(3257.5, 369.5, 3, "loot_crate_mil", 270, 0),
			crate(3255.5, 354, 2, "loot_chest", 0, 0),
			crate(3246, 382, 2, "loot_ammo", 270, 0),
			crate(3232, 370, 1, "loot_toolbox", 270, 0),
		},
	},
	{
		name = "T7", -- Trại đầu mỏ
		level = "medium",
		enemy = "soldier",
		x = 3064.5,
		z = 788,
		pool = true,
		poolKey = "camp",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Quanh lửa trại
						{ x = 3060.25, z = 792.75 },
						{ x = 3069.25, z = 786.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Gác hai lối
						{ x = 3047.25, z = 780.75 },
						{ x = 3085.75, z = 797.75 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Tuần quanh trại
						{ x = 3071.25, z = 779.75 },
						{ x = 3053.25, z = 790.25 },
					},
				},
			},
		},
		crates = {
			crate(3062.48, 798.05, 3, "loot_crate_mil", 153.43, 0),
			crate(3049.51, 788.95, 2, "loot_chest", 243.43, 0),
			crate(3078.97, 793.13, 2, "loot_ammo", 153.43, 0),
			crate(3074.5, 775.24, 1, "loot_toolbox", 153.43, 0),
		},
	},
	{
		name = "T8", -- Trại đông cầu bắc
		level = "medium",
		enemy = "soldier",
		x = 2645.5,
		z = -531.5,
		pool = true,
		poolKey = "camp",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Quanh lửa trại
						{ x = 2644.25, z = -525.75 },
						{ x = 2651.75, z = -536.25 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Gác hai lối
						{ x = 2627.25, z = -527.75 },
						{ x = 2668.25, z = -536.25 },
					},
				},
			},
			{
				squads = { 2 },
				posts = {
					{ -- Tuần quanh trại
						{ x = 2646.25, z = -542.25 },
						{ x = 2635.25, z = -520.75 },
					},
				},
			},
		},
		crates = {
			crate(2648.38, -522.61, 3, "loot_crate_mil", 188.84, 0),
			crate(2664.05, -526.9, 2, "loot_chest", 278.84, 0),
			crate(2634.69, -531.97, 2, "loot_ammo", 188.84, 0),
			crate(2644.4, -547.64, 1, "loot_toolbox", 188.84, 0),
		},
	},
	{
		name = "O1", -- Hang sau đồi gỗ
		level = "medium",
		enemy = "monster",
		x = 1840.2,
		z = -715.3,
		pool = true,
		poolKey = "den",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trước miệng hang
						{ x = 1844.25, z = -723.25 },
						{ x = 1837.75, z = -721.75 },
						{ x = 1845.75, z = -717.75 },
					},
				},
			},
			{
				squads = { 3 },
				posts = {
					{ -- Lảng vảng quanh ổ
						{ x = 1827.75, z = -715.25 },
						{ x = 1847.25, z = -703.75 },
						{ x = 1838.75, z = -710.25 },
					},
				},
			},
		},
		crates = {
			crate(1839.92, -726.4, 3, "loot_crate_mil", 345.12, 0),
			crate(1844.26, -707.66, 1, "loot_bag", 345.12, 0),
			crate(1825.31, -722.01, 2, "loot_chest", 75.12, 0),
		},
	},
	{
		name = "O2", -- Hang bãi xe
		level = "medium",
		enemy = "monster",
		x = 1595.6,
		z = -47.5,
		pool = true,
		poolKey = "den",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trước miệng hang
						{ x = 1593.25, z = -39.25 },
						{ x = 1599.25, z = -41.75 },
						{ x = 1590.75, z = -44.25 },
					},
				},
			},
			{
				squads = { 3 },
				posts = {
					{ -- Lảng vảng quanh ổ
						{ x = 1607.25, z = -49.25 },
						{ x = 1586.75, z = -57.75 },
						{ x = 1596.25, z = -52.75 },
					},
				},
			},
		},
		crates = {
			crate(1598.04, -36.78, 3, "loot_crate_mil", 175.03, 0),
			crate(1590.54, -54.5, 1, "loot_bag", 175.03, 0),
			crate(1611.68, -43.63, 2, "loot_chest", 265.03, 0),
		},
	},
	{
		name = "O3", -- Hang đèo hồ
		level = "medium",
		enemy = "monster",
		x = 2769.3,
		z = 35.8,
		pool = true,
		poolKey = "den",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trước miệng hang
						{ x = 2760.75, z = 36.25 },
						{ x = 2765.25, z = 41.25 },
						{ x = 2764.75, z = 32.25 },
					},
				},
			},
			{
				squads = { 3 },
				posts = {
					{ -- Lảng vảng quanh ổ
						{ x = 2774.25, z = 46.25 },
						{ x = 2776.25, z = 24.25 },
						{ x = 2774.75, z = 34.75 },
					},
				},
			},
		},
		crates = {
			crate(2760, 41.47, 3, "loot_crate_mil", 103.43, 0),
			crate(2774.44, 28.77, 1, "loot_bag", 103.43, 0),
			crate(2770.8, 52.26, 2, "loot_chest", 193.43, 0),
		},
	},
	{
		name = "O4", -- Hang đông bắc
		level = "medium",
		enemy = "monster",
		x = 3324.2,
		z = -591.1,
		pool = true,
		poolKey = "den",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trước miệng hang
						{ x = 3332.75, z = -589.25 },
						{ x = 3329.75, z = -595.25 },
						{ x = 3327.75, z = -586.25 },
					},
				},
			},
			{
				squads = { 3 },
				posts = {
					{ -- Lảng vảng quanh ổ
						{ x = 3321.75, z = -603.25 },
						{ x = 3314.75, z = -581.25 },
						{ x = 3318.75, z = -591.25 },
					},
				},
			},
		},
		crates = {
			crate(3335, -594, 3, "loot_crate_mil", 270, 0),
			crate(3318, -585, 1, "loot_bag", 270, 0),
			crate(3327, -607, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "O5", -- Hang nam xưởng
		level = "medium",
		enemy = "monster",
		x = 3090.2,
		z = 504.7,
		pool = true,
		poolKey = "den",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trước miệng hang
						{ x = 3083.25, z = 500.75 },
						{ x = 3084.75, z = 507.25 },
						{ x = 3087.75, z = 499.25 },
					},
				},
			},
			{
				squads = { 3 },
				posts = {
					{ -- Lảng vảng quanh ổ
						{ x = 3089.25, z = 516.75 },
						{ x = 3101.25, z = 497.75 },
						{ x = 3094.75, z = 506.25 },
					},
				},
			},
		},
		crates = {
			crate(3081.1, 506.33, 3, "loot_crate_mil", 73.91, 0),
			crate(3097.43, 500.9, 1, "loot_bag", 73.91, 0),
			crate(3082.68, 519.54, 2, "loot_chest", 163.91, 0),
		},
	},
	{
		name = "O6", -- Hang rừng nam
		level = "medium",
		enemy = "monster",
		x = 1960.1,
		z = 739.2,
		pool = true,
		poolKey = "den",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trước miệng hang
						{ x = 1962.25, z = 730.75 },
						{ x = 1955.75, z = 733.75 },
						{ x = 1964.75, z = 735.75 },
					},
				},
			},
			{
				squads = { 3 },
				posts = {
					{ -- Lảng vảng quanh ổ
						{ x = 1948.25, z = 741.75 },
						{ x = 1969.75, z = 748.75 },
						{ x = 1959.75, z = 744.75 },
					},
				},
			},
		},
		crates = {
			crate(1957, 729, 3, "loot_crate_mil", 0, 0),
			crate(1966, 746, 1, "loot_bag", 0, 0),
			crate(1944, 737, 2, "loot_chest", 90, 0),
		},
	},
	{
		name = "O7", -- Hang cầu nam
		level = "medium",
		enemy = "monster",
		x = 2234.8,
		z = 794.4,
		pool = true,
		poolKey = "den",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trước miệng hang
						{ x = 2232.75, z = 802.75 },
						{ x = 2238.75, z = 800.25 },
						{ x = 2229.75, z = 797.75 },
					},
				},
			},
			{
				squads = { 3 },
				posts = {
					{ -- Lảng vảng quanh ổ
						{ x = 2247.25, z = 791.75 },
						{ x = 2225.25, z = 784.75 },
						{ x = 2235.25, z = 789.25 },
					},
				},
			},
		},
		crates = {
			crate(2237.52, 805.12, 3, "loot_crate_mil", 177.51, 0),
			crate(2229.27, 787.75, 1, "loot_bag", 177.51, 0),
			crate(2250.85, 797.69, 2, "loot_chest", 267.51, 0),
		},
	},
	{
		name = "D1", -- Toán trên đường 1
		level = "small",
		enemy = "soldier",
		x = 1741.8,
		z = 545.8,
		pool = true,
		poolKey = "road",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Ven đường
						{ x = 1741.25, z = 549.25 },
						{ x = 1741.75, z = 542.25 },
					},
				},
			},
		},
	},
	{
		name = "D2", -- Toán trên đường 2
		level = "small",
		enemy = "soldier",
		x = 1570.8,
		z = -505.8,
		pool = true,
		poolKey = "road",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Ven đường
						{ x = 1570.25, z = -504.75 },
						{ x = 1563.75, z = -502.25 },
						{ x = 1557.25, z = -499.75 },
					},
				},
			},
		},
	},
	{
		name = "D3", -- Toán trên đường 3
		level = "small",
		enemy = "soldier",
		x = 2277.2,
		z = -697.8,
		pool = true,
		poolKey = "road",
		spots = {},
		groups = {
			{
				squads = { 4 },
				posts = {
					{ -- Ven đường
						{ x = 2282.25, z = -697.75 },
						{ x = 2289.25, z = -698.75 },
						{ x = 2277.75, z = -697.75 },
						{ x = 2273.25, z = -710.75 },
					},
				},
			},
		},
	},
	{
		name = "D4", -- Toán trên đường 4
		level = "small",
		enemy = "soldier",
		x = 3135.2,
		z = -21.2,
		pool = true,
		poolKey = "road",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Ven đường
						{ x = 3137.25, z = -16.75 },
						{ x = 3140.75, z = -10.75 },
						{ x = 3133.75, z = -22.25 },
					},
				},
			},
		},
	},
	{
		name = "D5", -- Toán trên đường 5
		level = "small",
		enemy = "soldier",
		x = 3141.2,
		z = -474.2,
		pool = true,
		poolKey = "road",
		spots = {},
		groups = {
			{
				squads = { 2 },
				posts = {
					{ -- Ven đường
						{ x = 3140.25, z = -472.75 },
						{ x = 3135.75, z = -466.75 },
					},
				},
			},
		},
	},
	{
		name = "D6", -- Toán trên đường 6
		level = "small",
		enemy = "soldier",
		x = 2926.8,
		z = 640.2,
		pool = true,
		poolKey = "road",
		spots = {},
		groups = {
			{
				squads = { 4 },
				posts = {
					{ -- Ven đường
						{ x = 2926.75, z = 645.25 },
						{ x = 2930.25, z = 651.25 },
						{ x = 2933.75, z = 656.25 },
						{ x = 2937.75, z = 634.25 },
					},
				},
			},
		},
	},
	{
		name = "D7", -- Toán trên đường 7
		level = "small",
		enemy = "soldier",
		x = 1924.8,
		z = -129.2,
		pool = true,
		poolKey = "road",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Ven đường
						{ x = 1926.75, z = -130.75 },
						{ x = 1920.75, z = -127.25 },
						{ x = 1915.25, z = -130.75 },
					},
				},
			},
		},
	},
	{
		name = "D8", -- Toán trên đường 8
		level = "small",
		enemy = "soldier",
		x = 2580.2,
		z = 505.2,
		pool = true,
		poolKey = "road",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Ven đường
						{ x = 2579.75, z = 504.75 },
						{ x = 2584.75, z = 499.75 },
						{ x = 2583.25, z = 492.75 },
					},
				},
			},
		},
	},
	{
		name = "Q1", -- Nhóm quái trong rừng 1
		level = "small",
		enemy = "monster",
		x = 2649.2,
		z = 776.8,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 2654.25, z = 776.25 },
						{ x = 2657.75, z = 770.25 },
						{ x = 2663.25, z = 774.75 },
					},
				},
			},
		},
		crates = {
			crate(2650.25, 780.25, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "Q2", -- Nhóm quái trong rừng 2
		level = "small",
		enemy = "monster",
		x = 2464.8,
		z = -622.8,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 2459.25, z = -620.75 },
						{ x = 2452.75, z = -623.75 },
						{ x = 2445.75, z = -624.75 },
					},
				},
			},
		},
		crates = {
			crate(2457.25, -615.75, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "Q3", -- Nhóm quái trong rừng 3
		level = "small",
		enemy = "monster",
		x = 3270.2,
		z = 574.2,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 3267.25, z = 579.25 },
						{ x = 3259.75, z = 587.25 },
						{ x = 3253.25, z = 586.75 },
					},
				},
			},
		},
		crates = {
			crate(3260.25, 592.25, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "Q4", -- Nhóm quái trong rừng 4
		level = "small",
		enemy = "monster",
		x = 2131.8,
		z = 68.8,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 2129.75, z = 63.25 },
						{ x = 2126.25, z = 57.25 },
						{ x = 2120.25, z = 60.75 },
					},
				},
			},
		},
		crates = {
			crate(2119.75, 68.75, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "Q5", -- Nhóm quái trong rừng 5
		level = "small",
		enemy = "monster",
		x = 1878.2,
		z = 448.2,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 1876.25, z = 453.75 },
						{ x = 1879.25, z = 460.25 },
						{ x = 1874.25, z = 465.25 },
					},
				},
			},
		},
		crates = {
			crate(1872.25, 457.25, 2, "loot_chest", 45, 0),
		},
	},
	{
		name = "Q6", -- Nhóm quái trong rừng 6
		level = "small",
		enemy = "monster",
		x = 2997.2,
		z = 79.2,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 2993.75, z = 74.75 },
						{ x = 2993.25, z = 67.75 },
						{ x = 2986.75, z = 75.75 },
					},
				},
			},
		},
		crates = {
			crate(3009.25, 76.25, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "Q7", -- Nhóm quái trong rừng 7
		level = "small",
		enemy = "monster",
		x = 2688.2,
		z = -288.2,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 2692.75, z = -284.75 },
						{ x = 2698.75, z = -278.75 },
						{ x = 2697.75, z = -271.75 },
					},
				},
			},
		},
		crates = {
			crate(2703.75, -277.75, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "Q8", -- Nhóm quái trong rừng 8
		level = "small",
		enemy = "monster",
		x = 3334.8,
		z = 58.2,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 3338.75, z = 61.25 },
						{ x = 3332.75, z = 64.75 },
						{ x = 3325.75, z = 65.25 },
					},
				},
			},
		},
		crates = {
			crate(3334.25, 58.25, 2, "loot_chest", 0, 0),
		},
	},
	{
		name = "Q9", -- Nhóm quái trong rừng 9
		level = "small",
		enemy = "monster",
		x = 3171.2,
		z = -627.2,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 3176.75, z = -626.25 },
						{ x = 3182.75, z = -622.75 },
						{ x = 3189.25, z = -624.25 },
					},
				},
			},
		},
		crates = {
			crate(3181.75, -627.75, 2, "loot_chest", 45, 0),
		},
	},
	{
		name = "Q10", -- Nhóm quái trong rừng 10
		level = "small",
		enemy = "monster",
		x = 1569.2,
		z = -358.8,
		pool = true,
		poolKey = "forest",
		spots = {},
		groups = {
			{
				squads = { 3 },
				posts = {
					{ -- Trong rừng
						{ x = 1567.25, z = -353.25 },
						{ x = 1565.75, z = -345.25 },
						{ x = 1560.75, z = -340.25 },
					},
				},
			},
		},
		crates = {
			crate(1554.75, -361.25, 2, "loot_chest", 0, 0),
		},
	},
}

return {
	spawns = spawns,
	extracts = extracts,
	extractCamp = extractCamp,
	sites = sites,
	sitePoolUsed = { camp = 5, den = 4, road = 4, forest = 5 },
	topCrates = { count = 10, tier = 4, look = "loot_safe" },
}
