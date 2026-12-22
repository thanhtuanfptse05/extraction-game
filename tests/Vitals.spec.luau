--!strict
-- Máu, đói, khát qua lần rút (D-043, phiếu GĐ2.3): rút giữ nguyên, chết hay không có thì đầy.
local Vitals = require("../src/Shared/Util/Vitals")

local LIMITS = { maxHealth = 100, survivalMax = 100 }

return function(t)
	t.test("không có bản trong hồ sơ thì đầy", function()
		local v = Vitals.resolve(nil, LIMITS)
		t.eq(v.health, 100)
		t.eq(v.hunger, 100)
		t.eq(v.thirst, 100)
	end)

	t.test("rút với số lẻ thì lần sau đúng số đó", function()
		local saved = Vitals.snapshot(42.04, 61.26, 7, LIMITS)
		t.ok(saved ~= nil, "phải ghi")
		local v = Vitals.resolve(saved, LIMITS)
		t.eq(v.health, 42)
		t.eq(v.hunger, 61.3)
		t.eq(v.thirst, 7)
	end)

	t.test("cả ba đầy thì không ghi (hồ sơ gọn)", function()
		t.eq(Vitals.snapshot(100, 100, 100, LIMITS), nil)
		t.eq(Vitals.snapshot(120, 100, 100, LIMITS), nil, "máu vượt tối đa kẹp về tối đa")
	end)

	t.test("đã chết thì không ghi: lần sau đầy", function()
		t.eq(Vitals.snapshot(0, 20, 20, LIMITS), nil)
		t.eq(Vitals.snapshot(-5, 20, 20, LIMITS), nil)
		t.eq(Vitals.snapshot(0 / 0, 20, 20, LIMITS), nil, "NaN")
	end)

	t.test("số lạ trong hồ sơ bị kẹp, máu ít nhất 1", function()
		local v = Vitals.resolve({ health = 0, hunger = -3, thirst = 500 }, LIMITS)
		t.eq(v.health, 1)
		t.eq(v.hunger, 0)
		t.eq(v.thirst, 100)
		local odd = Vitals.resolve({ health = 0 / 0, hunger = 50, thirst = 50 }, LIMITS)
		t.eq(odd.health, 100, "NaN coi như đầy")
	end)

	t.test("so hai bản để khỏi ghi khi không đổi", function()
		t.ok(Vitals.same(nil, nil))
		t.ok(not Vitals.same(nil, { health = 50, hunger = 100, thirst = 100 }))
		t.ok(Vitals.same({ health = 50, hunger = 1, thirst = 2 }, { health = 50, hunger = 1, thirst = 2 }))
		t.ok(not Vitals.same({ health = 50, hunger = 1, thirst = 2 }, { health = 50, hunger = 1, thirst = 3 }))
	end)
end
