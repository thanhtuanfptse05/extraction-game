--!strict
-- Rương đồ rơi (GĐ1.1, D-026, D-030, D-051 G16).
local DropChest = require("../src/Shared/Util/DropChest")

local function p(x: number, z: number)
	return { x = x, y = 0, z = z }
end

return function(t)
	t.test("vứt gần rương có sẵn thì gom vào rương gần nhất trong bán kính", function()
		local chests = { { id = "a", position = p(0, 0) }, { id = "b", position = p(4, 0) } }
		local found = DropChest.nearest(chests, p(3, 0), 6)
		t.eq(found and found.id, "b")
	end)

	t.test("xa mọi rương thì tạo rương mới", function()
		local chests = { { id = "a", position = p(0, 0) } }
		t.eq(DropChest.nearest(chests, p(20, 0), 6), nil)
		t.eq(DropChest.nearest({}, p(0, 0), 6), nil)
	end)

	t.test("mở balo thấy các rương trong tầm, gần trước", function()
		local chests = {
			{ id = "far", position = p(6, 0) },
			{ id = "near", position = p(1, 0) },
			{ id = "out", position = p(30, 0) },
		}
		local list = DropChest.visible(chests, p(0, 0), 7)
		t.eq(#list, 2)
		t.eq(list[1].id, "near")
		t.eq(list[2].id, "far")
	end)

	t.test("rương lấy hết đồ thì biến mất", function()
		t.ok(DropChest.isEmpty({}))
		t.ok(not DropChest.isEmpty({ 1 }))
	end)
end
