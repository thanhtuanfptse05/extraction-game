--!strict
-- Chọn giữa nhiều thứ lục được ở gần nhau (GĐ1.1, D-026, D-051 G17).
local LootPick = require("../src/Shared/Util/LootPick")

local function p(x: number, z: number)
	return { x = x, y = 0, z = z }
end

local LOOK = { x = 0, y = 0, z = -1 } -- nhìn về -Z
local ORIGIN = p(0, 0)

return function(t)
	t.test("thứ gần hướng nhìn nhất đứng đầu; ngoài tầm thì bỏ", function()
		local list = LootPick.order({
			{ id = "left", position = p(-3, 0) },
			{ id = "ahead", position = p(0, -4) },
			{ id = "behind", position = p(0, 3) },
			{ id = "far", position = p(0, -30) },
		}, ORIGIN, LOOK, 7, 20)
		t.eq(#list, 3)
		t.eq(list[1].id, "ahead")
		t.eq(list[2].id, "left")
		t.eq(list[3].id, "behind")
	end)

	t.test("cùng hướng thì gần hơn trước", function()
		local list = LootPick.order({
			{ id = "crate", position = p(0.5, -5) },
			{ id = "corpse", position = p(0, -2) },
		}, ORIGIN, LOOK, 7, 20)
		t.eq(list[1].id, "corpse")
		t.eq(list[2].id, "crate")
	end)

	t.test("lăn chuột hay lướt: quay vòng hai chiều", function()
		t.eq(LootPick.step(1, 3, 1), 2)
		t.eq(LootPick.step(3, 3, 1), 1)
		t.eq(LootPick.step(1, 3, -1), 3)
		t.eq(LootPick.step(1, 0, 1), 0)
	end)

	t.test("danh sách đổi thì giữ thứ đang chọn nếu còn", function()
		local list = { { id = "a", position = p(0, 0) }, { id = "b", position = p(0, 0) } }
		t.eq(LootPick.keep(list, "b"), 2)
		t.eq(LootPick.keep(list, "gone"), 1)
		t.eq(LootPick.keep({}, "a"), 0)
	end)
end
