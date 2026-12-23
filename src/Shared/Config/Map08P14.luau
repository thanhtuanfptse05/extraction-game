--!strict
-- Bản thử một POI trên MAP08 (phiếu DM2): chỉ P14 Xưởng máy có địch và hòm, đặt đúng như trang "Đặt điểm MAP08"
-- ngày 23/12 (điểm lớn L15: 15 lính, 33 hòm cấp 1 đến 4). Dùng để Tuán xem mật độ địch và chỗ đặt hòm trong game
-- rồi chỉnh trên trang. Chọn bằng thuộc tính RaidMap = "map08_p14" trên Workspace (Config/RaidMaps); không ép thì
-- trận vẫn là MAP08 thường (Config/Map08).
-- TẠM, chưa khóa vào Nhật ký thiết kế:
--   * Chỗ từng lính đứng do Claude rải trong khu (trang chỉ có một điểm và số lính): 3 chỗ quanh nhà có hòm cấp 4,
--     còn lại rải đều ngoài trời, cách nhau ít nhất 16 stud, cách hòm ít nhất 5 stud.
--   * Cấp hòm chưa có bảng loot riêng: cấp 1, 2 dùng loot_crate_basic, cấp 3, 4 dùng loot_crate_camp_big.
--   * Lính, quái, hòm dùng chung hình đang có (Tuán 23/12: "demo thì giáp, quái, hòm, dùng chung 1 model").
--   * Một điểm vào (V7 trên trang) và một điểm rút cạnh đó (R5) để vào xem nhanh; luật mỗi điểm vào rút ở điểm xa
--     nhất và điểm tầm trung chưa làm.

local Map08 = require("./Map08")
local RaidLayout = require("../Util/RaidLayout")

local soldierSpots: { RaidLayout.Point } = {
	{ x = 3188, z = 180 },
	{ x = 3160, z = 152 },
	{ x = 3176, z = 180 },
	{ x = 3246, z = 138 },
	{ x = 3246, z = 198 },
	{ x = 3116, z = 194 },
	{ x = 3184, z = 240 },
	{ x = 3268, z = 254 },
	{ x = 3124, z = 254 },
	{ x = 3214, z = 292 },
	{ x = 3106, z = 144 },
	{ x = 3286, z = 168 },
	{ x = 3160, z = 294 },
	{ x = 3228, z = 238 },
	{ x = 3286, z = 210 },
}

-- Số sau "H" là số của hòm trên trang.
local crates: { RaidLayout.Crate } = {
	{ x = 3187.5, z = 153, turn = 0, loot = "loot_crate_camp_big", tier = 4 }, -- H333 trong nhà P14_06
	{ x = 3168.5, z = 133, turn = 5, loot = "loot_crate_camp_big", tier = 3 }, -- H76 trong nhà P14_06
	{ x = 3168, z = 172.5, turn = -5, loot = "loot_crate_camp_big", tier = 3 }, -- H77 trong nhà P14_06
	{ x = 3198.5, z = 152.5, turn = 0, loot = "loot_crate_camp_big", tier = 3 }, -- H78 trong nhà P14_06
	{ x = 3228, z = 139, turn = 0, loot = "loot_crate_camp_big", tier = 3 }, -- H79 trong nhà P14_06
	{ x = 3225, z = 172, turn = 0, loot = "loot_crate_camp_big", tier = 3 }, -- H80 trong nhà P14_06
	{ x = 3167, z = 230, turn = 60, loot = "loot_crate_basic", tier = 2 }, -- H81
	{ x = 3237, z = 239, turn = 0, loot = "loot_crate_basic", tier = 2 }, -- H82
	{ x = 3158.5, z = 178, turn = 0, loot = "loot_crate_basic", tier = 2 }, -- H83
	{ x = 3237, z = 215, turn = -75, loot = "loot_crate_basic", tier = 2 }, -- H84
	{ x = 3182.5, z = 266, turn = -30, loot = "loot_crate_basic", tier = 2 }, -- H156
	{ x = 3221, z = 283.5, turn = 0, loot = "loot_crate_basic", tier = 2 }, -- H157
	{ x = 3280.5, z = 163.5, turn = 60, loot = "loot_crate_basic", tier = 2 }, -- H158
	{ x = 3254, z = 172, turn = 90, loot = "loot_crate_basic", tier = 2 }, -- H159
	{ x = 3156, z = 207, turn = -85, loot = "loot_crate_basic", tier = 2 }, -- H160
	{ x = 3271.5, z = 199.5, turn = 50, loot = "loot_crate_basic", tier = 1 }, -- H276
	{ x = 3219.5, z = 208, turn = -5, loot = "loot_crate_basic", tier = 1 }, -- H277
	{ x = 3209, z = 220.5, turn = 45, loot = "loot_crate_basic", tier = 1 }, -- H278
	{ x = 3190.5, z = 204, turn = -40, loot = "loot_crate_basic", tier = 1 }, -- H279
	{ x = 3130.5, z = 201, turn = 15, loot = "loot_crate_basic", tier = 1 }, -- H280
	{ x = 3127.5, z = 219, turn = -85, loot = "loot_crate_basic", tier = 1 }, -- H281
	{ x = 3140, z = 234, turn = 0, loot = "loot_crate_basic", tier = 1 }, -- H282
	{ x = 3161, z = 253, turn = 90, loot = "loot_crate_basic", tier = 1 }, -- H283
	{ x = 3168, z = 281.5, turn = -75, loot = "loot_crate_basic", tier = 1 }, -- H284
	{ x = 3178.5, z = 292.5, turn = 10, loot = "loot_crate_basic", tier = 1 }, -- H285
	{ x = 3233.5, z = 270, turn = 55, loot = "loot_crate_basic", tier = 1 }, -- H286
	{ x = 3219.5, z = 260.5, turn = 90, loot = "loot_crate_basic", tier = 1 }, -- H287
	{ x = 3209, z = 245, turn = -75, loot = "loot_crate_basic", tier = 1 }, -- H288
	{ x = 3258.5, z = 254.5, turn = 45, loot = "loot_crate_basic", tier = 1 }, -- H289
	{ x = 3260, z = 233.5, turn = 90, loot = "loot_crate_basic", tier = 1 }, -- H290
	{ x = 3284, z = 221, turn = 0, loot = "loot_crate_basic", tier = 1 }, -- H291
	{ x = 3108, z = 189.5, turn = 85, loot = "loot_crate_basic", tier = 1 }, -- H292
	{ x = 3158.5, z = 157, turn = 0, loot = "loot_crate_basic", tier = 1 }, -- H293
}

local Map08P14: RaidLayout.Layout = table.clone(Map08)
Map08P14.id = "map08_p14"

Map08P14.playerSpawns = { { x = 3147, z = -39, lookX = 3208, lookZ = 190 } } -- V7, quay mặt về P14
Map08P14.extractionPoints = { { x = 3099, z = -22, labelSide = "right" } } -- R5

Map08P14.bigCamp = { x = 3208, z = 190 } -- L15
Map08P14.bigCampSoldiers = #soldierSpots
Map08P14.bigCampSpots = soldierSpots
Map08P14.bigCampSize = 200 -- khung trên bản đồ: khu hòm rộng 176 x 160 stud
Map08P14.bigCampCrates = 0
Map08P14.smallCamps = {}
Map08P14.smallCampsUsed = 0
Map08P14.monsterSpots = {}
Map08P14.monsterSpotsUsed = 0
Map08P14.crates = crates

return Map08P14
