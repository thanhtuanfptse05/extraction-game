--!strict
-- Hình trên bản đồ nhỏ (Shared/View/MinimapShapes, GĐ2.8).

local MinimapShapes = require("../src/Shared/View/MinimapShapes")
local TestMap = require("../src/Shared/Config/TestMap")

return function(t)
	t.test("07.01: chỉ hiện dấu riêng của người đang làm nhiệm vụ", function()
		local map = require("../src/Shared/Config/Map08New")
		local z = require("../src/Shared/Systems/QuestZones")
		for _, active in { true, false, true, false } do
			local count = 0
			for _, s in MinimapShapes.fromRaidMap(map, 1, active) do
				if s.kind == "quest" then
					count += 1
					t.eq(z.inside(s.x + s.w / 2, s.z, map.questZone, map.questZoneSize / 2), true)
					t.eq(z.inside(s.x + s.w / 2 + 0.1, s.z, map.questZone, map.questZoneSize / 2), false)
				end
			end
			t.eq(count, if active then 1 else 0)
		end
		local held, done = z.stepVisit(0, true, 2.99, 3)
		t.eq(done, false)
		held, done = z.stepVisit(held, false, 0.1, 3)
		t.eq(held, 0)
		held, done = z.stepVisit(held, true, 3, 3)
		t.eq(done, true)
	end)
	t.test(
		"10.03: mỗi điểm vào Hồ Marlow chỉ có hai điểm rút được ghép, đúng tọa độ",
		function()
			local layout = require("../src/Shared/Config/Map08New")
			t.eq(#layout.playerSpawns, 6)
			for i, spawn in layout.playerSpawns do
				local expected = {}
				for _, index in spawn.extracts do
					local point = layout.extractionPoints[index]
					expected[point.x] = point.z
				end
				local count = 0
				for _, shape in MinimapShapes.fromRaidMap(layout, i) do
					if shape.kind == "extract" then
						count += 1
						t.eq(shape.z, expected[shape.x])
						expected[shape.x] = nil
					end
				end
				t.eq(count, 2)
				t.eq(next(expected), nil)
			end
		end
	)

	t.test("place trận: đủ vật cản, chỗ nấp, trại lớn, khu nhiệm vụ, điểm rút", function()
		local shapes = MinimapShapes.fromTestMap(TestMap, nil, true)
		local count: { [string]: number } = {}
		for _, shape in shapes do
			count[shape.kind] = (count[shape.kind] or 0) + 1
		end
		t.eq(count.obstacle, #TestMap.obstacles)
		t.eq(count.cover, #TestMap.cover)
		t.eq(count.outline, 1)
		t.eq(count.quest, 1)
		t.eq(count.extract, #TestMap.extractionPoints)
		for _, shape in shapes do
			if shape.kind == "extract" then
				t.eq(shape.w, TestMap.extractionRadius * 2)
			end
		end
	end)

	t.test("căn cứ: khu to vẽ trước, khu nhỏ nằm trên", function()
		local shapes = MinimapShapes.fromZones({
			{ x = 0, z = 0, w = 10, d = 10 },
			{ x = 5, z = 5, w = 100, d = 60, turn = 90 },
			{ x = 1, z = 1, w = 30, d = 30 },
		})
		t.eq(#shapes, 3)
		t.eq(shapes[1].w, 100)
		t.eq(shapes[1].turn, 90)
		t.eq(shapes[2].w, 30)
		t.eq(shapes[3].w, 10)
		t.eq(shapes[1].kind, "zone")
	end)

	t.test("người chơi nằm giữa khung tròn", function()
		local ox, oy = MinimapShapes.origin(20, -10, 2, 50)
		-- Người chơi ở (20, -10) vẽ tại gốc + (40, -20) = tâm (50, 50).
		t.eq(ox + 20 * 2, 50)
		t.eq(oy + -10 * 2, 50)
	end)
	t.test("điểm rút có tên A, B; khu căn cứ giữ khóa tên", function()
		local letters = {}
		for _, shape in MinimapShapes.fromTestMap(TestMap) do
			if shape.kind == "extract" then
				table.insert(letters, (shape.labelArgs :: any).name)
			end
		end
		t.eq(letters[1], "A")
		t.eq(letters[2], "B")
		local zones = MinimapShapes.fromZones({ { x = 0, z = 0, w = 4, d = 4, nameKey = "base.zone.range" } })
		t.eq(zones[1].labelKey, "base.zone.range")
	end)

	t.test("vùng bao vuông quanh mọi hình, chừa lề", function()
		local box = MinimapShapes.bounds({
			{ kind = "zone", x = 0, z = 0, w = 20, d = 10 },
			{ kind = "zone", x = 40, z = 0, w = 20, d = 10 },
		}, 5)
		-- Ngang từ -10 tới 50 (60), dọc từ -5 tới 5: cạnh 60 + 2 x 5.
		t.eq(box.size, 70)
		t.eq(box.minX, -15)
		t.eq(box.minZ, -35)
		local raid = MinimapShapes.bounds(MinimapShapes.fromTestMap(TestMap), 0)
		t.eq(raid.size <= TestMap.size, true)
	end)

	t.test("map có ảnh tổng thể: các ô phủ kín khung, thay nước và nhà, giữ tên khu", function()
		local map: any = {
			bounds = { minX = 100, minZ = -50, size = 200 },
			picture = { perSide = 2, tiles = { "a", "b", "c", "d" } },
			minimap = {
				{ kind = "water", x = 0, z = 0, w = 1, d = 1 },
				{ kind = "building", x = 0, z = 0, w = 1, d = 1 },
				{ kind = "label", x = 150, z = 0, w = 1, d = 1, labelKey = "map.title" },
			},
			obstacles = {},
			cover = {},
			extractionPoints = { { x = 120, z = 0 } },
			extractionRadius = 6,
			playerSpawns = { { x = 0, z = 0 } },
		}
		local shapes = MinimapShapes.fromRaidMap(map, 1)
		t.eq(#shapes, 6)
		-- Theo hàng: a trên trái, b trên phải, c dưới trái, d dưới phải.
		t.eq(shapes[1].image, "a")
		t.eq(shapes[1].x, 150)
		t.eq(shapes[1].z, 0)
		t.eq(shapes[2].image, "b")
		t.eq(shapes[2].x, 250)
		t.eq(shapes[2].z, 0)
		t.eq(shapes[3].image, "c")
		t.eq(shapes[3].x, 150)
		t.eq(shapes[3].z, 100)
		t.eq(shapes[4].w, 100)
		local kinds = MinimapShapes.kinds(shapes)
		t.eq(kinds.picture, true)
		t.eq(kinds.label, true)
		t.eq(kinds.extract, true)
		t.eq(kinds.water, nil)
		t.eq(kinds.building, nil)
		t.eq(kinds.quest, nil)

		-- Bộ ô nét chỉ cho mức phóng to, không nằm trong hình chung của hai bản đồ.
		t.eq(#MinimapShapes.detail(map), 0)
		map.picture.detail = { perSide = 4, tiles = table.create(16, "n") }
		local detail = MinimapShapes.detail(map)
		t.eq(#detail, 16)
		t.eq(detail[6].x, 175)
		t.eq(detail[6].z, 25)
		t.eq(detail[6].w, 50)
		t.eq(#MinimapShapes.fromRaidMap(map, 1), 6)
	end)
end
