--!strict
local AimView = require("../src/Shared/Util/AimView")
local Crouch = require("../src/Shared/Util/Crouch")
local Movement = require("../src/Shared/Config/Movement")

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("gập chân: cổ chân ở ngay dưới hông và cao lên đúng bằng phần hạ người", function()
		for _, case in { { 1, 1, 0.6 }, { 0.9, 1.1, 0.8 }, { 1.2, 0.9, 0.3 } } do
			local upper, lower, drop = case[1], case[2], case[3]
			local b = Crouch.bend(upper, lower, drop)
			-- Góc của đùi và ống chân so với phương thẳng đứng, dương là đưa ra trước.
			local thigh, shin = b.hip, b.hip + b.knee
			t.ok(near(upper * math.sin(thigh) + lower * math.sin(shin), 0), "cổ chân không lệch trước sau")
			t.ok(near(upper * math.cos(thigh) + lower * math.cos(shin), upper + lower - drop), "chiều cao")
			t.ok(near(b.hip + b.knee + b.ankle, 0), "bàn chân phẳng")
			t.ok(b.hip > 0, "gối đưa ra trước")
		end
	end)

	t.test("không hạ thì không gập; hạ quá chiều dài chân vẫn ra số hợp lệ", function()
		t.eq(Crouch.bend(1, 1, 0).hip, 0)
		local b = Crouch.bend(1, 1, 5)
		t.ok(b.hip == b.hip and b.knee == b.knee, "không phải NaN")
	end)

	t.test("chuyển tư thế trong đúng số giây, không vượt 0 và 1", function()
		t.ok(near(Crouch.step(0, true, 0.1, 0.2), 0.5))
		t.eq(Crouch.step(0.9, true, 0.1, 0.2), 1)
		t.eq(Crouch.step(0.1, false, 0.1, 0.2), 0)
	end)

	t.test("vừa ngồi vừa ngắm lấy số chậm hơn, không nhân dồn", function()
		t.eq(Crouch.walkMul(false, 0.5, false, 0.6), 1)
		t.eq(Crouch.walkMul(true, 0.5, false, 0.6), 0.5)
		t.eq(Crouch.walkMul(false, 0.5, true, 0.6), 0.6)
		t.eq(Crouch.walkMul(true, 0.5, true, 0.6), 0.5)
	end)

	t.test("ngồi có lợi khi bắn và chậm hơn khi đi (D-106)", function()
		t.ok(Movement.crouch.spreadMul < 1 and Movement.crouch.spreadMul > 0)
		t.ok(Movement.crouch.walkMul < 1 and Movement.crouch.walkMul > 0)
		t.ok(Movement.crouch.drop > 0)
	end)

	t.test("súng khi ngắm: đỉnh súng dưới tâm màn, cả khẩu ở trước camera", function()
		local config = Movement.aimView
		local top, back = 0.3, 3.2
		local x, y, z = AimView.muzzle(top, back, 1, config)
		t.eq(x, 0)
		t.ok(near(y + top, -config.gap), "đỉnh súng thấp hơn tâm màn")
		t.ok(near(z + back, -config.rear), "đuôi súng ở trước camera")
		local _, low = AimView.muzzle(top, back, 0, config)
		t.ok(low < y, "lúc mới đưa lên thì thấp hơn")
	end)
end
