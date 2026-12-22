--!strict
-- Chỗ quái và trại nhỏ tránh điểm vào đã bốc (chạy thử GĐ2 22/12: quái ở chỗ 5 sinh cách điểm vào 6 chừng 45 stud,
-- cắn chết người chơi đứng yên sau 11 giây). Luật: RaidPlan bỏ chỗ gần hơn TestMap.enemyMinDistanceFromSpawn (TẠM).
local RaidPlan = require("../src/Shared/Util/RaidPlan")
local TestMap = require("../src/Shared/Config/TestMap")

local function sequence(values: { number })
	local i = 0
	return function(min: number, max: number): number
		i += 1
		local v = values[((i - 1) % #values) + 1]
		return math.clamp(v, min, max)
	end
end

local function counts()
	return {
		spawns = #TestMap.playerSpawns,
		monsterSpots = #TestMap.monsterSpots,
		monsterSpotsUsed = TestMap.monsterSpotsUsed,
		smallCamps = #TestMap.smallCamps,
		smallCampsUsed = TestMap.smallCampsUsed,
	}
end

local function layout(): RaidPlan.Layout
	return {
		spawns = TestMap.playerSpawns,
		monsterSpots = TestMap.monsterSpots,
		smallCamps = TestMap.smallCamps,
		minDistance = TestMap.enemyMinDistanceFromSpawn,
	}
end

local function has(list: { number }, value: number): boolean
	return table.find(list, value) ~= nil
end

local function distance(a: RaidPlan.Point, b: RaidPlan.Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Kế hoạch với điểm vào `spawn`, các lần bốc sau lấy toàn số `pick` (lặp lại).
local function planAt(spawn: number, pick: number): RaidPlan.Plan
	local first = true
	return RaidPlan.make(counts(), function(min: number, max: number): number
		if first then
			first = false
			return spawn
		end
		return math.clamp(pick, min, max)
	end, layout())
end

return function(t)
	t.test("điểm vào 6 không bao giờ có chỗ quái 5 (ca chết sau 11 giây)", function()
		for pick = 1, 6 do
			local plan = planAt(6, pick)
			t.eq(plan.spawn, 6)
			t.eq(has(plan.monsterSpots, 5), false, `bốc {pick}`)
			t.eq(#plan.monsterSpots, TestMap.monsterSpotsUsed)
			t.eq(#plan.near, 0)
		end
	end)

	t.test(
		"các cặp sát ngưỡng cũng bị bỏ: vào 4 / quái 4, vào 3 / trại nhỏ 3, vào 1 / trại nhỏ 1",
		function()
			for pick = 1, 6 do
				t.eq(has(planAt(4, pick).monsterSpots, 4), false, `vào 4, bốc {pick}`)
				t.eq(has(planAt(3, pick).smallCamps, 3), false, `vào 3, bốc {pick}`)
				t.eq(has(planAt(1, pick).smallCamps, 1), false, `vào 1, bốc {pick}`)
			end
		end
	)

	t.test("mọi điểm vào, mọi lần bốc: chỗ địch đủ xa, đủ số, không trùng", function()
		for spawn = 1, #TestMap.playerSpawns do
			for pick = 1, 6 do
				local plan = planAt(spawn, pick)
				local from = TestMap.playerSpawns[spawn]
				t.eq(#plan.monsterSpots, TestMap.monsterSpotsUsed)
				t.eq(#plan.smallCamps, TestMap.smallCampsUsed)
				for _, index in plan.monsterSpots do
					t.eq(distance(TestMap.monsterSpots[index], from) >= TestMap.enemyMinDistanceFromSpawn, true)
				end
				for _, index in plan.smallCamps do
					t.eq(distance(TestMap.smallCamps[index], from) >= TestMap.enemyMinDistanceFromSpawn, true)
				end
				local seen = {}
				for _, index in plan.monsterSpots do
					t.eq(seen[index], nil)
					seen[index] = true
				end
				t.eq(#plan.near, 0)
			end
		end
	end)

	t.test("không đủ chỗ xa: vẫn đủ số, lấy chỗ gần xa nhất trước và ghi vào near", function()
		local near: { RaidPlan.Near } = {}
		local spots = { { x = 10, z = 0 }, { x = 200, z = 0 }, { x = 50, z = 0 } }
		local picked = RaidPlan.pickAway(spots, 2, { x = 0, z = 0 }, 80, "monster", sequence({ 1 }), near)
		t.eq(#picked, 2)
		t.eq(picked[1], 2)
		t.eq(picked[2], 3)
		t.eq(#near, 1)
		t.eq(near[1].index, 3)
		t.eq(near[1].kind, "monster")
		t.eq(near[1].distance, 50)
	end)

	t.test("bỏ hết chỗ của một loại vẫn còn chỗ, kèm near cho log", function()
		local near: { RaidPlan.Near } = {}
		local spots = { { x = 10, z = 0 }, { x = 20, z = 0 } }
		local picked = RaidPlan.pickAway(spots, 1, { x = 0, z = 0 }, 80, "camp", sequence({ 1 }), near)
		t.eq(#picked, 1)
		t.eq(picked[1], 2)
		t.eq(#near, 1)
	end)

	t.test("không có Layout thì như cũ (bốc độc lập)", function()
		local plan = RaidPlan.make(counts(), sequence({ 6, 5, 1, 1, 1, 1 }))
		t.eq(plan.spawn, 6)
		t.eq(has(plan.monsterSpots, 5), true)
		t.eq(#plan.near, 0)
	end)
end
