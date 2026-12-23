--!strict
local EnemySense = require("../src/Shared/Util/EnemySense")
local Enemies = require("../src/Shared/Data/Enemies")

local soldier = Enemies.byId[Enemies.soldier]
local monster = Enemies.byId[Enemies.monster]

return function(t)
	t.test("ban đêm lính nhìn ngắn đi 40%, quái không đổi", function()
		t.eq(EnemySense.visionRange(soldier, 0, 0.6), 50)
		t.eq(EnemySense.visionRange(soldier, 1, 0.6), 30)
		t.eq(EnemySense.visionRange(monster, 1, 0.6), 50)
	end)

	t.test("điểm nghe tiếng súng lệch không quá bán kính", function()
		for i = 0, 10 do
			local x, z = EnemySense.offsetPoint(100, 50, 10, i / 10, (i * 3 % 10) / 10)
			t.ok((x - 100) ^ 2 + (z - 50) ^ 2 <= 100 + 1e-6)
		end
	end)

	t.test("nghe trong 80 stud, mất dấu sau 8 giây", function()
		t.ok(EnemySense.hears(60, 50, 80))
		t.ok(not EnemySense.hears(60, 60, 80))
		t.ok(not EnemySense.lostTrack(10, 3, 8))
		t.ok(EnemySense.lostTrack(11, 3, 8))
	end)
	t.test(
		"đang đuổi: người chơi đi xa khỏi đích cũ thì tính lại đường, nhích ít thì giữ",
		function()
			t.ok(not EnemySense.goalStale(0, 0, 5, 5, 8))
			t.ok(EnemySense.goalStale(0, 0, 6, 6, 8))
		end
	)
	t.test("mỗi con nhìn lệch trong khoảng cho phép", function()
		t.eq(EnemySense.variance(0.1, 0.5), 1)
		t.ok(math.abs(EnemySense.variance(0.1, 0) - 0.9) < 1e-9)
		for i = 0, 99 do
			local mul = EnemySense.variance(0.1, i / 100)
			t.ok(mul >= 0.9 and mul < 1.1)
		end
	end)

	t.test(
		"gần một điểm nào đó: tính trên mặt phẳng ngang, đúng bằng bán kính vẫn tính là gần",
		function()
			local points = { { x = 0, z = 0 }, { x = 1000, z = 0 } }
			t.eq(EnemySense.nearAny(300, 0, points, 350), true)
			t.eq(EnemySense.nearAny(350, 0, points, 350), true)
			t.eq(EnemySense.nearAny(500, 0, points, 350), false)
			t.eq(EnemySense.nearAny(700, 0, points, 350), true)
			t.eq(EnemySense.nearAny(0, 0, {}, 350), false)
		end
	)
end
