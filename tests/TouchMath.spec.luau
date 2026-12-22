--!strict
-- Cần di chuyển, khóa chạy, vành tiến độ, hỗ trợ ngắm, chọn ô bằng ngón kéo (GĐ2.9, bản vẽ GĐ1.6-9b, 9c).
local Config = require("../src/Shared/Config/Touch")
local TouchMath = require("../src/Shared/Util/TouchMath")

local STICK = Config.stick
local R = 60

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("co giãn theo chiều cao màn, có sàn và trần", function()
		t.eq(TouchMath.scale(390, 390, 0.9, 1.5), 1)
		t.eq(TouchMath.scale(300, 390, 0.9, 1.5), 0.9)
		t.eq(TouchMath.scale(1200, 390, 0.9, 1.5), 1.5)
	end)

	t.test(
		"cần: trong vùng chết thì đứng yên, đẩy hết lên thì đi thẳng tốc độ đủ",
		function()
			local idle = TouchMath.stick(3, -3, R, false, STICK)
			t.eq(idle.move.x, 0)
			t.eq(idle.move.y, 0)
			local full = TouchMath.stick(0, -R, R, false, STICK)
			t.ok(near(full.move.y, 1) and near(full.move.x, 0), "lên trên là tiến")
			t.ok(not full.sprint, "mới chạm mép cần thì chưa khóa chạy")
		end
	)

	t.test("cần: ngón ra ngoài cần thì núm dừng ở mép", function()
		local out = TouchMath.stick(200, 0, R, false, STICK)
		t.ok(near(out.knob.x, R) and near(out.knob.y, 0))
		t.ok(near(out.move.x, 1))
	end)

	t.test("khóa chạy: đẩy núm lên chốt thì chạy, kéo về thấp thì thôi", function()
		local push = TouchMath.stick(0, -R * 1.3, R, false, STICK)
		t.ok(push.sprint, "đẩy qua chốt")
		t.eq(push.knob.y, -R)
		local side = TouchMath.stick(R, -R * 1.3, R, false, STICK)
		t.ok(not side.sprint, "lệch ngang quá thì không phải chốt")
		local keep = TouchMath.stick(10, -R * 0.8, R, true, STICK)
		t.ok(keep.sprint, "đang chạy, cần vẫn chếch lên thì giữ")
		local back = TouchMath.stick(0, -R * 0.3, R, true, STICK)
		t.ok(not back.sprint, "kéo về thấp thì thôi chạy")
		local stop = TouchMath.stick(0, 0, R, true, STICK)
		t.ok(not stop.sprint, "thả về giữa thì thôi chạy")
	end)

	t.test("vành tiến độ: nửa phải xong trước, nửa trái sau", function()
		local r0, l0 = TouchMath.ringRotations(0)
		t.eq(r0, 0)
		t.eq(l0, 180)
		local r1, l1 = TouchMath.ringRotations(0.25)
		t.eq(r1, 90)
		t.eq(l1, 180)
		local r2, l2 = TouchMath.ringRotations(0.75)
		t.eq(r2, 180)
		t.eq(l2, 270)
		local r3, l3 = TouchMath.ringRotations(2)
		t.eq(r3, 180)
		t.eq(l3, 360)
	end)

	t.test(
		"hỗ trợ ngắm: kéo về mục tiêu gần tâm nhất trong bán kính, ngoài bán kính thì không",
		function()
			local dx, dy = TouchMath.aimPull({ { x = 40, y = 0 }, { x = 10, y = -20 } }, 70, 2.5, 0.1)
			t.ok(near(dx, 10 * 0.25) and near(dy, -20 * 0.25))
			local nx, ny = TouchMath.aimPull({ { x = 100, y = 0 } }, 70, 2.5, 0.1)
			t.eq(nx, 0)
			t.eq(ny, 0)
			local cx = TouchMath.aimPull({ { x = 30, y = 0 } }, 70, 2.5, 1)
			t.eq(cx, 30) -- không kéo quá mục tiêu
		end
	)

	t.test("chọn ô: ô gần ngón nhất trong bán kính", function()
		local centers = { { x = 0, y = 0 }, { x = 50, y = 0 } }
		t.eq(TouchMath.pick(centers, { x = 30, y = 2 }, 34), 2)
		t.eq(TouchMath.pick(centers, { x = 25, y = 80 }, 34), nil)
	end)

	t.test("quạt cấp đạn: các ô rải trên cung phía trên bên trái nút", function()
		local points = TouchMath.fan(3, 86, 100, 190)
		t.eq(#points, 3)
		for _, point in points do
			t.ok(near(math.sqrt(point.x * point.x + point.y * point.y), 86))
			t.ok(point.x < 0, "bên trái nút")
		end
		t.ok(points[1].y < 0, "ô đầu ở phía trên")
	end)

	t.test("bảng ngăn dùng nhanh: 4 cột, ngăn 1 đến 4 ở hàng dưới", function()
		local points, width, height = TouchMath.grid(7, 4, 46, 5, 8)
		t.eq(width, 8 * 2 + 4 * 46 + 3 * 5)
		t.eq(height, 8 * 2 + 2 * 46 + 5)
		t.ok(points[1].y > points[5].y, "ngăn 1 thấp hơn ngăn 5")
		t.eq(points[1].x, points[5].x)
		t.eq(points[4].x, 8 + 3 * 51 + 23)
	end)
end
