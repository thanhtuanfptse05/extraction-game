--!strict
local Stamina = require("../src/Shared/Util/Stamina")
local Movement = require("../src/Shared/Config/Movement")

local config = Movement.stamina

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("bốn mức trọng lượng theo phần trăm sức mang", function()
		local function tierAt(weight: number): string
			local _, tier = Stamina.tierFor(weight, 30, Movement.tiers)
			return tier.key
		end
		t.eq(tierAt(0), "hud.weight_tier.light")
		t.eq(tierAt(14.9), "hud.weight_tier.light")
		t.eq(tierAt(15), "hud.weight_tier.medium")
		t.eq(tierAt(24), "hud.weight_tier.heavy")
		t.eq(tierAt(30), "hud.weight_tier.heavy")
		t.eq(tierAt(30.5), "hud.weight_tier.overloaded")
	end)

	t.test("chạy nhanh tốn thể lực theo hệ số trọng lượng", function()
		local s = Stamina.new(config)
		Stamina.step(s, 1, true, 15, 1, config)
		t.ok(near(s.value, 85))
		Stamina.step(s, 1, true, 15, 2, config)
		t.ok(near(s.value, 55))
	end)

	t.test("không chạy thì hồi, càng thấp càng hồi chậm (đổi dần, không nhảy nấc)", function()
		t.ok(near(Stamina.regenRate(0, config), config.regenEmpty))
		t.ok(near(Stamina.regenRate(config.max, config), config.regenFull))
		local mid = Stamina.regenRate(config.max / 2, config)
		t.ok(near(mid, (config.regenEmpty + config.regenFull) / 2))
		local last = -1
		for value = 0, config.max, 5 do
			local rate = Stamina.regenRate(value, config)
			t.ok(rate > last)
			last = rate
		end
		local s = Stamina.new(config)
		s.value = 50
		Stamina.step(s, 1, false, 15, 1, config)
		t.ok(near(s.value, 50 + mid))
	end)

	t.test("cạn thì chỉ đi bộ tới khi hồi đủ mức chạy lại", function()
		local s = Stamina.new(config)
		s.value = 5
		Stamina.step(s, 1, true, 15, 1, config)
		t.eq(s.value, 0)
		t.ok(s.exhausted)
		t.ok(not Stamina.canSprint(s))
		-- đang cạn mà vẫn giữ chạy: không tốn, vẫn hồi
		Stamina.step(s, 1, true, 15, 1, config)
		t.ok(near(s.value, config.regenEmpty))
		t.ok(s.exhausted)
		Stamina.step(s, 3, false, 15, 1, config)
		t.ok(not s.exhausted)
		t.ok(Stamina.canSprint(s))
	end)

	t.test("lăn né trừ thể lực, không đủ thì không lăn", function()
		local s = Stamina.new(config)
		t.ok(Stamina.tryRoll(s, 30, 1))
		t.ok(near(s.value, 70))
		t.ok(Stamina.tryRoll(s, 30, 1.6))
		t.ok(near(s.value, 22))
		t.ok(not Stamina.tryRoll(s, 30, 1))
		t.ok(near(s.value, 22))
	end)

	t.test("không bao giờ hồi quá mức tối đa", function()
		local s = Stamina.new(config)
		Stamina.step(s, 10, false, 15, 1, config)
		t.eq(s.value, config.max)
	end)

	t.test(
		"thời gian chờ lăn né: tính từ lúc bắt đầu lăn, hết lăn rồi chờ thêm (GĐ1.5)",
		function()
			local d, c = Movement.rollDuration, Movement.rollCooldown
			t.ok(near(Stamina.rollReadyIn(10, 10, d, c), d + c))
			t.ok(near(Stamina.rollReadyIn(10 + d, 10, d, c), c))
			t.eq(Stamina.rollReadyIn(10 + d + c, 10, d, c), 0)
			t.eq(Stamina.rollReadyIn(100, 10, d, c), 0)
			t.eq(Stamina.rollReadyIn(0, -math.huge, d, c), 0)
			t.ok(near(Stamina.rollReadyFraction(10, 10, d, c), 0))
			t.ok(near(Stamina.rollReadyFraction(10 + (d + c) / 2, 10, d, c), 0.5))
			t.eq(Stamina.rollReadyFraction(50, 10, d, c), 1)
		end
	)

	t.test("căn cứ: chạy nhanh và lăn không tốn thể lực (Tuán 22/12); trận vẫn tốn", function()
		local base = Stamina.placeCostMul("base", Movement.staminaCostByPlace)
		local raid = Stamina.placeCostMul("raid", Movement.staminaCostByPlace)
		t.eq(base, 0)
		t.eq(raid, 1)
		local state = Stamina.new(Movement.stamina)
		for _ = 1, 600 do
			Stamina.step(state, 0.1, true, Movement.sprintCost, 1.5 * base, Movement.stamina)
		end
		t.eq(state.value, Movement.stamina.max)
		t.eq(state.exhausted, false)
		for _ = 1, 20 do
			t.eq(Stamina.tryRoll(state, Movement.rollCost, 1.5 * base), true)
		end
		t.eq(state.value, Movement.stamina.max)
		local raidState = Stamina.new(Movement.stamina)
		Stamina.step(raidState, 1, true, Movement.sprintCost, raid, Movement.stamina)
		t.eq(raidState.value < Movement.stamina.max, true)
	end)
end
