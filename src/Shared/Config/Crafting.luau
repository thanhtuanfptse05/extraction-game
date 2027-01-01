--!strict
-- GĐ4.4. Quantities for upgrades follow CX-010. Build quantities and room gates are demo values.
-- Mã vật liệu -> số lượng.
type Cost = { [string]: number }

local build: Cost = { M1 = 4, M3 = 4, M4 = 2, M5 = 4 }
local common: { [number]: Cost } = { [2] = { M7 = 10, M23 = 10, M25 = 20 }, [3] = { M14 = 12, M19 = 12, M13 = 12 } }
-- Mỗi bàn: phần thêm khi lên cấp 2, rồi cấp 3.
local extras: { [string]: { Cost } } = {
	bench_basic = { { M6 = 15, M22 = 15 }, { M23 = 5, M25 = 10 } },
	bench_weapon = { { M24 = 6, M13 = 6 }, { M16 = 3, M21 = 1 } },
	bench_med = { { M6 = 15, M10 = 10 }, { M6 = 10, M18 = 2 } },
	bench_gear = { { M2 = 15, M9 = 10 }, { M17 = 4, M18 = 2 } },
	bench_food = { { M13 = 6, M22 = 10 }, { M18 = 2, M7 = 10 } },
	bench_salvage = { { M13 = 6, M24 = 6 }, { M25 = 6, M21 = 1, M23 = 6 } },
	bench_upgrade = { { M13 = 8, M24 = 6 }, { M16 = 3, M21 = 2 } }, -- khung Bàn Nâng Cấp (CX-028, TẠM)
}

return {
	stationOrder = {
		"bench_basic",
		"bench_weapon",
		"bench_med",
		"bench_gear",
		"bench_food",
		"bench_salvage",
		"bench_upgrade",
	},
	build = build,
	roomLevel = { [2] = 1, [3] = 2 },
	batchLimit = 100,
	common = common,
	extras = extras,
}
