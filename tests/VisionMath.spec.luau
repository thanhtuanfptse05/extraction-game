--!strict
local VisionMath = require("../src/Shared/Util/VisionMath")
local Vision = require("../src/Shared/Config/Vision")

local function v(x: number, z: number)
	return { x = x, y = 0, z = z }
end

return function(t)
	local origin = v(0, 0)
	local forward = v(0, -1) -- nhìn về -z như Roblox

	t.test("điểm thẳng phía trước trong tầm thì thấy rõ", function()
		t.ok(VisionMath.inCone(origin, forward, v(0, -30), 60, 70))
	end)

	t.test("điểm phía trước nhưng quá tầm thì không", function()
		t.ok(not VisionMath.inCone(origin, forward, v(0, -61), 60, 70))
	end)

	t.test("điểm lệch ngoài nửa góc nón thì không", function()
		-- lệch 45 độ, nón 70 độ (nửa góc 35)
		t.ok(not VisionMath.inCone(origin, forward, v(20, -20), 60, 70))
		-- lệch khoảng 30 độ thì trong nón
		t.ok(VisionMath.inCone(origin, forward, v(10, -17.3), 60, 70))
	end)

	t.test("sau lưng gần người vẫn thấy nhờ vòng quanh thân", function()
		local behind = v(0, 5)
		t.ok(not VisionMath.inCone(origin, forward, behind, 60, 70))
		t.ok(VisionMath.inClearZone(origin, forward, behind, Vision))
		t.ok(not VisionMath.inClearZone(origin, forward, v(0, 20), Vision))
	end)

	t.test("độ sáng ngoài vùng rõ giảm dần theo khoảng cách", function()
		t.eq(VisionMath.fadeFactor(0, 60), 1)
		t.eq(VisionMath.fadeFactor(30, 60), 0.5)
		t.eq(VisionMath.fadeFactor(90, 60), 0)
		t.eq(VisionMath.fadeFactor(10, 0), 0)
	end)

	t.test("chỉ tính trên mặt phẳng ngang", function()
		t.eq(VisionMath.flatDistance({ x = 0, y = 0, z = 0 }, { x = 3, y = 50, z = 4 }), 5)
	end)
end
