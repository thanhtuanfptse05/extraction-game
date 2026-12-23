--!strict
local Combat = require("../src/Shared/Config/Combat")
local Movement = require("../src/Shared/Config/Movement")
local RollGuard = require("../src/Shared/Util/RollGuard")
local Stamina = require("../src/Shared/Util/Stamina")

local config = Movement.stamina
local FRAME = 1 / 60

return function(t)
	t.test(
		"người chơi thật không bao giờ bị server chặn, kể cả lăn ngay khi vừa đủ thể lực",
		function()
			local client = Stamina.new(config)
			local guard = RollGuard.new(0, config)
			local now, last, rolls = 0, -math.huge, 0
			local ready = Movement.rollDuration + Movement.rollCooldown
			while now < 120 do
				if now - last >= ready and Stamina.tryRoll(client, Movement.rollCost, 1) then
					last = now
					rolls += 1
					t.ok(RollGuard.try(guard, now, Movement.rollCost, 0, config), `lần {rolls} lúc {now}`)
				end
				Stamina.step(client, FRAME, false, 0, 1, config)
				now += FRAME
			end
			t.ok(rolls > 10)
		end
	)

	t.test(
		"client bị sửa gọi lăn liên tục thì phần lớn thời gian không né được đòn",
		function()
			local guard = RollGuard.new(0, config)
			local now, safe = 0, 0
			while now < 60 do
				if RollGuard.try(guard, now, Movement.rollCost, Combat.rollSlack, config) then
					safe += Combat.rollInvulnerable
				end
				now += Combat.rollCooldown
			end
			t.ok(safe / 60 < 0.25, `né được {safe / 60} thời gian`)
		end
	)

	t.test("đồ hồi thể lực cộng vào, không quá mức tối đa", function()
		local guard = RollGuard.new(0, config)
		guard.value = 0
		RollGuard.add(guard, 0, 30, config)
		t.eq(guard.value, 30)
		RollGuard.add(guard, 0, 500, config)
		t.eq(guard.value, config.max)
	end)

	t.test("place không tốn thể lực (căn cứ) thì lăn không bị chặn", function()
		local guard = RollGuard.new(0, config)
		guard.value = 0
		t.ok(RollGuard.try(guard, 0, 0, 0, config))
	end)
end
