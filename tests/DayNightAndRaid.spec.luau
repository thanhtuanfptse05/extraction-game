--!strict
local DayNightMath = require("../src/Shared/Util/DayNightMath")
local RaidPlan = require("../src/Shared/Util/RaidPlan")
local DayNight = require("../src/Shared/Config/DayNight")

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

-- Bộ sinh số cố định để test lặp lại được.
local function sequence(values: { number })
	local i = 0
	return function(min: number, max: number): number
		i += 1
		local v = values[((i - 1) % #values) + 1]
		return math.clamp(v, min, max)
	end
end

return function(t)
	t.test("ban ngày sáng, ban đêm tối, chiều và sáng sớm chuyển dần", function()
		t.eq(DayNightMath.darkness(12, DayNight), 0)
		t.eq(DayNightMath.darkness(0, DayNight), 1)
		t.eq(DayNightMath.darkness(23, DayNight), 1)
		t.ok(near(DayNightMath.darkness(18.5, DayNight), 0.5))
		t.ok(near(DayNightMath.darkness(6, DayNight), 0.5))
		t.eq(DayNightMath.darkness(36, DayNight), 0) -- 36 giờ = 12 giờ trưa
	end)

	t.test("giờ chạy theo vòng ngày đêm", function()
		t.eq(DayNightMath.clockAt(0, 8, 12), 8)
		t.ok(near(DayNightMath.clockAt(180, 8, 12), 14)) -- 3 phút = 1/4 vòng = 6 giờ
		t.ok(near(DayNightMath.clockAt(720, 8, 12), 8)) -- hết một vòng
	end)

	t.test("nội suy giữa ngày và đêm", function()
		t.eq(DayNightMath.lerp(60, 30, 0), 60)
		t.eq(DayNightMath.lerp(60, 30, 1), 30)
		t.eq(DayNightMath.lerp(60, 30, 0.5), 45)
	end)

	t.test("chọn chỗ ngẫu nhiên không trùng và đúng số lượng", function()
		local picked = RaidPlan.pickDistinct(6, 3, sequence({ 1, 1, 1 }))
		t.eq(#picked, 3)
		t.eq(picked[1], 1)
		t.eq(picked[2], 2)
		t.eq(picked[3], 3)
		local all = RaidPlan.pickDistinct(4, 10, sequence({ 2 }))
		t.eq(#all, 4)
	end)

	t.test("kế hoạch trận có 1 điểm vào, 3 chỗ quái, 2 trại nhỏ", function()
		local plan = RaidPlan.make({
			spawns = 6,
			monsterSpots = 6,
			monsterSpotsUsed = 3,
			smallCamps = 4,
			smallCampsUsed = 2,
		}, sequence({ 5, 2, 2, 2, 1, 3 }))
		t.eq(plan.spawn, 5)
		t.eq(#plan.monsterSpots, 3)
		t.eq(#plan.smallCamps, 2)
	end)
end
