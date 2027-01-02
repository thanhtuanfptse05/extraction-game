--!strict
-- Luật thuần của đường ống máu (phiếu GĐ0.7 đợt 3). Mỗi bài so với phép tính mà các service từng tự ghi thẳng.
local Health = require("../src/Shared/Core/Health")

local function cmd(kind: Health.Kind, value: number): Health.Command
	return { kind = kind, value = value, reason = "test" }
end

return function(t)
	t.test("set: ghi đúng số, kẹp trong khoảng 0 tới máu tối đa", function()
		local state = { health = 80, max = 100 }
		t.eq(Health.resolve(state, cmd("set", 35)).health, 35)
		t.eq(Health.resolve(state, cmd("set", 0)).health, 0)
		t.eq(Health.resolve(state, cmd("set", -5)).health, 0)
		t.eq(Health.resolve(state, cmd("set", 250)).health, 100)
		t.eq(Health.resolve(state, cmd("set", 35)).max, nil)
	end)

	t.test("set bằng phép cũ của VitalsService: math.min(max, máu mang theo)", function()
		for _, case in { { 100, 40 }, { 70, 90 }, { 100, 100 }, { 55, 0.5 } } do
			local max, carried = case[1], case[2]
			t.eq(Health.resolve({ health = max, max = max }, cmd("set", carried)).health, math.min(max, carried))
		end
	end)

	t.test("heal bằng phép cũ của giường và đồ hồi máu: math.min(max, máu + lượng)", function()
		for _, case in { { 40, 100, 25 }, { 90, 100, 25 }, { 100, 100, 3 }, { 12.5, 70, 0.016 * 4 } } do
			local health, max, amount = case[1], case[2], case[3]
			t.eq(
				Health.resolve({ health = health, max = max }, cmd("heal", amount)).health,
				math.min(max, health + amount)
			)
		end
	end)

	t.test("heal: nhân vật đã hết máu thì từ chối, không hồi sinh bằng đồ hồi máu", function()
		t.eq(Health.check({ health = 0, max = 100 }, cmd("heal", 50)), "dead")
		t.eq(Health.check({ health = 1, max = 100 }, cmd("heal", 50)), nil)
	end)

	t.test("set vẫn cho đặt máu khi đang ở 0 (cứu dậy) và đặt về 0 (chết hẳn)", function()
		t.eq(Health.check({ health = 0, max = 100 }, cmd("set", 30)), nil)
		t.eq(Health.check({ health = 10, max = 100 }, cmd("set", 0)), nil)
	end)

	t.test("setMax chỉ đổi máu tối đa, không đụng máu đang có", function()
		local write = Health.resolve({ health = 100, max = 100 }, cmd("setMax", 70))
		t.eq(write.max, 70)
		t.eq(write.health, nil)
	end)

	t.test("reset đặt máu tối đa và máu đầy", function()
		local write = Health.resolve({ health = 3, max = 100 }, cmd("reset", 260))
		t.eq(write.max, 260)
		t.eq(write.health, 260)
	end)

	t.test(
		"số sai bị từ chối: không phải số, NaN, lượng hồi âm, máu tối đa không dương",
		function()
			local state = { health = 50, max = 100 }
			t.eq(Health.check(state, cmd("set", 0 / 0)), "bad_value")
			t.eq(Health.check(state, { kind = "set", value = "10" :: any, reason = "test" }), "bad_value")
			t.eq(Health.check(state, cmd("heal", -1)), "bad_value")
			t.eq(Health.check(state, cmd("setMax", 0)), "bad_value")
			t.eq(Health.check(state, cmd("reset", -10)), "bad_value")
			t.eq(Health.check(state, { kind = "boost" :: any, value = 1, reason = "test" }), "bad_kind")
		end
	)

	t.test("hồi 0 máu là lệnh hợp lệ và không đổi gì", function()
		local state = { health = 50, max = 100 }
		t.eq(Health.check(state, cmd("heal", 0)), nil)
		t.eq(Health.resolve(state, cmd("heal", 0)).health, 50)
	end)
end
