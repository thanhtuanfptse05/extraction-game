--!strict
-- Dấu đồng đội gục bám mép màn (bản vẽ GĐ3.1-4).
local EdgeMark = require("../src/Shared/Util/EdgeMark")

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("trong màn thì ở đúng chỗ, không mũi tên", function()
		local m = EdgeMark.place(400, 300, 10, 1600, 900, 40)
		t.eq(m.edge, false)
		t.eq(m.x, 400)
		t.eq(m.y, 300)
	end)

	t.test("bên phải ngoài màn thì bám mép phải, mũi tên sang phải", function()
		local m = EdgeMark.place(2400, 450, 10, 1600, 900, 40)
		t.ok(m.edge)
		t.ok(near(m.x, 1560), `x = {m.x}`)
		t.ok(near(m.y, 450))
		t.ok(near(m.angle, 0))
	end)

	t.test("sát mép trong vùng chừa cũng bám mép", function()
		local m = EdgeMark.place(1590, 450, 10, 1600, 900, 40)
		t.ok(m.edge)
		t.ok(near(m.x, 1560))
	end)

	t.test(
		"sau lưng camera thì đảo phía: điểm chiếu ra bên phải nghĩa là đồng đội ở sau bên trái",
		function()
			local m = EdgeMark.place(1000, 450, -5, 1600, 900, 40)
			t.ok(m.edge)
			t.ok(near(m.x, 40), `x = {m.x}`)
			t.ok(near(math.abs(m.angle), math.pi))
		end
	)

	t.test("ngay sau lưng thì chỉ xuống dưới", function()
		local m = EdgeMark.place(800, 450, -5, 1600, 900, 40)
		t.ok(m.edge)
		t.ok(near(m.y, 860))
		t.ok(near(m.angle, math.pi / 2))
	end)

	t.test("góc chéo: chạm cạnh gần hơn, không ra ngoài khung", function()
		local m = EdgeMark.place(-800, -900, 10, 1600, 900, 40)
		t.ok(m.edge)
		t.ok(m.x >= 40 - 1e-6 and m.x <= 1560 + 1e-6)
		t.ok(m.y >= 40 - 1e-6 and m.y <= 860 + 1e-6)
		t.ok(near(m.y, 40) or near(m.x, 40))
	end)

	t.test("sau lưng thì dấu dừng trên dải HUD đáy màn", function()
		local m = EdgeMark.place(800, 450, -5, 1600, 900, 40, 225)
		t.ok(m.edge)
		t.ok(near(m.y, 675), `y = {m.y}`)
		local up = EdgeMark.place(800, -400, 10, 1600, 900, 40, 225)
		t.ok(near(up.y, 40), `y = {up.y}`)
	end)
end
