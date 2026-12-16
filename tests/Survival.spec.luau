--!strict
-- Đói và khát (A8).
local Config = require("../src/Shared/Config/Survival")
local Survival = require("../src/Shared/Util/Survival")

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("vào trận đầy, giảm đều, khát cạn trước đói", function()
		local s = Survival.new(Config)
		t.eq(s.hunger, 100)
		t.eq(s.thirst, 100)
		local damage = Survival.step(s, Config.thirstEmptyAfter / 2, Config)
		t.ok(near(s.thirst, 50))
		t.ok(s.hunger > s.thirst)
		t.eq(damage, 0)
		Survival.step(s, Config.thirstEmptyAfter, Config)
		t.eq(s.thirst, 0)
		t.ok(s.hunger > 0)
	end)

	t.test("một thanh cạn: thể lực gấp đôi, chưa mất máu", function()
		t.eq(Survival.staminaMul(50, 50, Config), 1)
		t.eq(Survival.staminaMul(0, 50, Config), 2)
		t.eq(Survival.staminaMul(50, 0, Config), 2)
		t.eq(Survival.status(0, 50), "hungry")
		t.eq(Survival.status(50, 0), "thirsty")
		t.eq(Survival.status(50, 50), "ok")
		local s = { hunger = 0, thirst = 80 }
		t.eq(Survival.step(s, 1, Config), 0)
	end)

	t.test("cả hai cạn: mất máu dần", function()
		local s = { hunger = 0, thirst = 0 }
		t.eq(Survival.status(0, 0), "starving")
		t.ok(near(Survival.step(s, 2, Config), Config.starveDamagePerSecond * 2))
	end)

	t.test("đồ ăn hồi, không vượt tối đa, không âm", function()
		local s = { hunger = 70, thirst = 0 }
		Survival.restore(s, 40, 10, Config)
		t.eq(s.hunger, 100)
		t.eq(s.thirst, 10)
	end)
end
