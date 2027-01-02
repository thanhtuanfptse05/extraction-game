--!strict
-- Chỗ đặt dãy phòng và chỗ về sảnh tính từ mốc của map căn cứ, không từ tọa độ sảnh (docs/base-map.md).
local RoomPlace = require("../src/Shared/Systems/RoomPlace")

local function v(x: number, y: number, z: number): RoomPlace.Vec
	return { x = x, y = y, z = z }
end

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("ô phòng xếp dãy theo trục x từ gốc mốc, ô 1 ở đúng gốc", function()
		local row = v(120, 250, -30)
		local first = RoomPlace.slotOrigin(row, 60, 1)
		t.eq(first.x, 120)
		t.eq(first.y, 250)
		t.eq(first.z, -30)
		local third = RoomPlace.slotOrigin(row, 60, 3)
		t.eq(third.x, 240)
		t.eq(third.z, -30)
	end)

	t.test("đứng tại điểm ra sảnh: nâng lên, quay theo hướng nhìn ngang của mốc", function()
		local stand = RoomPlace.standAt(v(10, 0.5, 20), v(0.6, 0.5, 0.8), 3)
		t.eq(stand.at.x, 10)
		t.eq(stand.at.y, 3.5)
		t.eq(stand.at.z, 20)
		t.eq(stand.look.y, 0)
		t.ok(near(stand.look.x, 0.6) and near(stand.look.z, 0.8), "bỏ trục y rồi chuẩn hóa")
	end)

	t.test("mốc quay thẳng lên thì vẫn có hướng nhìn hợp lệ", function()
		local stand = RoomPlace.standAt(v(0, 0, 0), v(0, 1, 0), 3)
		t.eq(stand.look.z, 1)
	end)

	t.test(
		"không có điểm ra sảnh: đứng trước mặt khối thang máy, cách mép trước, chân ở đáy khối",
		function()
			-- Khối cao 16, sâu 12, tâm ở y = 8, mặt trước quay về +x.
			local stand = RoomPlace.inFrontOf(v(-82, 8, -45), v(1, 0, 0), 12, 16, 4, 3)
			t.ok(near(stand.at.x, -82 + 6 + 4), "cách mép trước 4 stud")
			t.ok(near(stand.at.z, -45))
			t.ok(near(stand.at.y, 3), "đáy khối (0) cộng nâng 3")
			t.eq(stand.look.x, 1)
		end
	)

	t.test(
		"xoay khối thang máy thì chỗ đứng xoay theo, không phụ thuộc chỗ khối nằm trong sảnh",
		function()
			local a = RoomPlace.inFrontOf(v(500, 8, 500), v(0, 0, -1), 12, 16, 4, 3)
			t.ok(near(a.at.x, 500) and near(a.at.z, 500 - 10))
			local b = RoomPlace.inFrontOf(v(-500, 8, 0), v(0, 0, -1), 12, 16, 4, 3)
			t.ok(near(b.at.x, -500) and near(b.at.z, -10))
		end
	)
end
