--!strict
-- Đèn pin cầm tay và mũ có đèn (GĐ1.5; D-014, D-020, D-057, D-083).
local Config = require("../src/Shared/Config/Light")
local Light = require("../src/Shared/Util/Light")

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("chỉ bật được khi còn độ bền", function()
		t.ok(Light.canTurnOn(10))
		t.ok(not Light.canTurnOn(0))
		t.ok(not Light.canTurnOn(nil))
	end)

	t.test("bật thì hao độ bền đều; hết thì báo một lần và dừng ở 0", function()
		local durability, emptied = Light.drain(10, 4, 1, Config)
		t.ok(near(durability, 10 - 4 * 1))
		t.ok(not emptied)
		durability, emptied = Light.drain(durability, 100, 1, Config)
		t.eq(durability, 0)
		t.ok(emptied)
		durability, emptied = Light.drain(durability, 1, 1, Config)
		t.eq(durability, 0)
		t.ok(not emptied)
	end)

	t.test("tốc độ hao theo món; drainTestMul chỉ để thử", function()
		t.ok(near(Light.drain(100, 10, 3, Config), 70))
		local fast = table.clone(Config) :: any
		fast.drainTestMul = 30
		t.ok(near(Light.drain(1000, 1, 1, fast), 970))
	end)

	t.test("phần độ bền còn lại cho HUD", function()
		t.eq(Light.fraction(300, 600), 0.5)
		t.eq(Light.fraction(nil, 600), 0)
		t.eq(Light.fraction(700, 600), 1)
	end)

	t.test("đèn bật thì vùng nhìn rõ không ngắn hơn chùm đèn", function()
		t.eq(Light.coneRange(30, true, 40), 40)
		t.eq(Light.coneRange(30, false, 40), 30)
		t.eq(Light.coneRange(60, true, 40), 60)
	end)

	t.test("bật đèn lộ vị trí: tối hẳn thì địch thấy xa hơn, ban ngày không đổi", function()
		t.eq(Light.detectRange(40, true, 0, Config), 40)
		t.ok(near(Light.detectRange(40, true, 1, Config), 40 * Config.revealRangeMul))
		t.ok(near(Light.detectRange(40, true, 0.5, Config), 40 * (1 + (Config.revealRangeMul - 1) * 0.5)))
		t.eq(Light.detectRange(40, false, 1, Config), 40)
	end)
end
