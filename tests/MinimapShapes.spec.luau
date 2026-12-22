--!strict
-- Hình trên bản đồ nhỏ (Util/MinimapShapes, GĐ2.8).

local MinimapShapes = require("../src/Shared/Util/MinimapShapes")
local TestMap = require("../src/Shared/Config/TestMap")

return function(t)
	t.test("place trận: đủ vật cản, chỗ nấp, trại lớn, khu nhiệm vụ, điểm rút", function()
		local shapes = MinimapShapes.fromTestMap(TestMap)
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
end
