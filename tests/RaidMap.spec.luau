--!strict
-- Map trận theo bảng (Util/RaidLayout, Config/RaidMaps, Config/Map08): chọn map, và lớp game của MAP08 đặt đúng
-- bản giao map 23/12 (6 điểm vào, 4 điểm rút, trại, chỗ quái, 52 rương trong nhà).

local LootTables = require("../src/Shared/Data/LootTables")
local Map08 = require("../src/Shared/Config/Map08")
local MinimapShapes = require("../src/Shared/Util/MinimapShapes")
local RaidLayout = require("../src/Shared/Util/RaidLayout")
local RaidMaps = require("../src/Shared/Config/RaidMaps")
local RaidPlan = require("../src/Shared/Util/RaidPlan")
local Strings = require("../src/Shared/Localization/Strings")
local TestMap = require("../src/Shared/Config/TestMap")

type Point = RaidLayout.Point

local function dist(a: Point, b: Point): number
	local dx, dz = a.x - b.x, a.z - b.z
	return math.sqrt(dx * dx + dz * dz)
end

local function inside(p: Point, b: RaidLayout.Bounds): boolean
	return p.x >= b.minX and p.x <= b.minX + b.size and p.z >= b.minZ and p.z <= b.minZ + b.size
end

local function folders(names: { string }): (string) -> boolean
	local set: { [string]: boolean } = {}
	for _, name in names do
		set[name] = true
	end
	return function(name: string): boolean
		return set[name] == true
	end
end

-- Mọi chỗ địch (trại lớn, chỗ lính, chỗ quái) của một map.
local function enemyPoints(map: RaidLayout.Layout): { Point }
	local list: { Point } = { map.bigCamp }
	for _, p in map.bigCampSpots or {} do
		table.insert(list, p)
	end
	for _, c in map.smallCamps do
		table.insert(list, c)
		for _, p in c.spots or {} do
			table.insert(list, p)
		end
	end
	for _, p in map.monsterSpots do
		table.insert(list, p)
	end
	return list
end

local BRIDGES: { Point } = { { x = 2527, z = -551 }, { x = 2509, z = 752 } }

return function(t)
	t.test("chọn map: place có thư mục Map08 thì chơi MAP08, không có thì map xám", function()
		local id, note = RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, nil, folders({ "Map08" }))
		t.eq(id, "map08")
		t.eq(note, nil)
		id = RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, nil, folders({}))
		t.eq(id, "test")
	end)

	t.test("chọn map: thuộc tính RaidMap ép map, tên lạ thì báo và chọn tự động", function()
		local id = RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, "test", folders({ "Map08" }))
		t.eq(id, "test")
		local other, note =
			RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, "khong_co", folders({ "Map08" }))
		t.eq(other, "map08")
		t.ok(note ~= nil, "phải có câu báo")
		local empty = RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, "", folders({}))
		t.eq(empty, "test")
	end)

	t.test("map xám giữ như chặng A: vuông 400 quanh gốc, quay mặt vào giữa", function()
		t.eq(RaidLayout.prebuilt(TestMap), false)
		local b = RaidLayout.bounds(TestMap)
		t.eq(b.minX, -200)
		t.eq(b.minZ, -200)
		t.eq(b.size, 400)
		local look = RaidLayout.lookAt(TestMap, 1)
		t.eq(look.x, 0)
		t.eq(look.z, 0)
	end)

	t.test("MAP08: số lượng đúng bản giao", function()
		t.eq(RaidLayout.prebuilt(Map08), true)
		t.eq(Map08.worldFolder, "Map08")
		t.eq(#Map08.playerSpawns, 6)
		t.eq(#Map08.extractionPoints, 4)
		t.eq(#Map08.smallCamps, 6)
		t.eq(Map08.smallCampsUsed, 4)
		t.eq(#Map08.monsterSpots, 10)
		t.eq(Map08.monsterSpotsUsed, 5)
		t.eq(#(Map08.bigCampSpots :: { Point }), Map08.bigCampSoldiers)
		local crates = Map08.crates :: { RaidLayout.Crate }
		t.eq(#crates, 52)
		local big = 0
		for _, c in crates do
			if c.loot == "loot_crate_camp_big" then
				big += 1
			end
		end
		t.eq(big, 7)
		for _, c in Map08.smallCamps do
			t.eq(#(c.spots :: { Point }), Map08.smallCampSoldiers)
			t.ok(c.crate ~= nil, "trại nhỏ phải có rương")
		end
	end)

	t.test("MAP08: rương dùng bảng loot có thật, không chồng lên nhau", function()
		local crates = Map08.crates :: { RaidLayout.Crate }
		for _, c in crates do
			t.ok(LootTables.byId[c.loot] ~= nil, `bảng loot {c.loot}`)
		end
		for _, kind in { "big", "small" } do
			local id = Map08.campCrateLoot[kind]
			t.ok(LootTables.byId[id] ~= nil, `bảng loot trại {id}`)
		end
		for i = 1, #crates do
			for j = i + 1, #crates do
				t.ok(dist(crates[i], crates[j]) >= Map08.crateSize, `rương {i} và {j} chồng nhau`)
			end
		end
	end)

	t.test("MAP08: mọi điểm nằm trong khung bản đồ", function()
		local b = RaidLayout.bounds(Map08)
		local all: { Point } = {}
		for _, list in { Map08.playerSpawns, Map08.extractionPoints, enemyPoints(Map08), Map08.crates or {} } do
			for _, p in list :: { Point } do
				table.insert(all, p)
			end
		end
		table.insert(all, Map08.questZone)
		for _, p in all do
			t.ok(inside(p, b), `({p.x}, {p.z}) ngoài khung`)
		end
	end)

	t.test("MAP08: chỗ địch xa điểm vào, điểm rút và hai cầu", function()
		for _, e in enemyPoints(Map08) do
			for _, s in Map08.playerSpawns do
				t.ok(dist(e, s) >= Map08.enemyMinDistanceFromSpawn, `địch ({e.x}, {e.z}) gần điểm vào`)
			end
			for _, x in Map08.extractionPoints do
				t.ok(dist(e, x) >= 150, `địch ({e.x}, {e.z}) gần điểm rút`)
			end
			for _, br in BRIDGES do
				t.ok(dist(e, br) >= 150, `địch ({e.x}, {e.z}) gần cầu`)
			end
		end
		for _, c in Map08.crates or {} do
			for _, br in BRIDGES do
				t.ok(dist(c, br) >= 30, `rương ({c.x}, {c.z}) trên cầu`)
			end
		end
	end)

	t.test("MAP08: trận nào cũng đủ chỗ địch xa điểm vào (không phải lấy chỗ gần)", function()
		local counts = {
			spawns = #Map08.playerSpawns,
			monsterSpots = #Map08.monsterSpots,
			monsterSpotsUsed = Map08.monsterSpotsUsed,
			smallCamps = #Map08.smallCamps,
			smallCampsUsed = Map08.smallCampsUsed,
		}
		local layout: RaidPlan.Layout = {
			spawns = Map08.playerSpawns :: any,
			monsterSpots = Map08.monsterSpots,
			smallCamps = Map08.smallCamps :: any,
			minDistance = Map08.enemyMinDistanceFromSpawn,
		}
		for spawn = 1, #Map08.playerSpawns do
			local first = true
			local plan = RaidPlan.make(counts, function(min: number, max: number): number
				if first then
					first = false
					return spawn
				end
				return math.clamp(max, min, max)
			end, layout)
			t.eq(plan.spawn, spawn)
			t.eq(#plan.near, 0)
			t.eq(#plan.monsterSpots, 5)
			t.eq(#plan.smallCamps, 4)
		end
	end)

	t.test("MAP08: điểm vào quay mặt vào map, không quay về chính nó", function()
		for index, s in Map08.playerSpawns do
			local look = RaidLayout.lookAt(Map08, index)
			t.ok(dist(look, s) > 10, `điểm vào {index}`)
		end
	end)

	t.test("MAP08: bản đồ có 17 tên khu, 4 điểm rút; mọi khóa chuỗi có trong bảng", function()
		local shapes = MinimapShapes.fromRaidMap(Map08)
		local count: { [string]: number } = {}
		for _, shape in shapes do
			count[shape.kind] = (count[shape.kind] or 0) + 1
			if shape.labelKey then
				t.ok((Strings :: any)[shape.labelKey] ~= nil, `thiếu chuỗi {shape.labelKey}`)
			end
		end
		t.eq(count.label, 17)
		t.eq(count.building, 52) -- một hình cho mỗi nhà vào được, khớp 52 rương
		t.ok((count.water or 0) > 0, "phải có mặt nước")
		for _, shape in shapes do
			if shape.kind == "outline" or shape.kind == "quest" then
				t.eq(shape.labelKey, nil) -- tên khu đã ghi, không ghi đè "Trại lớn", "Khu nhiệm vụ"
			end
		end
		t.eq(count.extract, 4)
		t.eq(count.quest, 1)
		t.ok((Strings :: any)[Map08.subtitleKey :: string] ~= nil, "thiếu chuỗi dòng phụ")
	end)
end
