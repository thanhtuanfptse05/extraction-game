--!strict
-- Cách đánh của năm con quái (GĐ5.6, docs/design/GD5/quai.md): phần logic thuần và dữ liệu.

local Combat = require("../src/Shared/Config/Combat")
local Enemies = require("../src/Shared/Data/Enemies")
local LootTables = require("../src/Shared/Data/LootTables")
local Map08New = require("../src/Shared/Config/Map08New")
local MonsterLook = require("../src/Shared/Config/MonsterLook")
local Monsters = require("../src/Shared/Config/Monsters")
local MonsterTactics = require("../src/Shared/Systems/MonsterTactics")
local Movement = require("../src/Shared/Config/Movement")
local RaidLayout = require("../src/Shared/Core/RaidLayout")
local RaidPlan = require("../src/Shared/Core/RaidPlan")
local TestKit = require("./TestKit")

-- Số ngẫu nhiên lặp lại được.
local function rng(seed: number): (number, number) -> number
	local state = seed
	return function(a: number, b: number): number
		state = (state * 1103515245 + 12345) % 2147483648
		return a + math.floor(state / 65536) % (b - a + 1)
	end
end

return function(t: TestKit.T)
	t.test("cấp nào vỏ nấy: vỏ thân và cấp xuyên bằng cấp của con quái (D-192)", function()
		local levels = { wolf = 1, boar = 2, alpha = 3, lynx = 1, bear = 4 }
		for _, def in Enemies.byId do
			if def.kind ~= "monster" then
				continue
			end
			local role = def.role :: string
			t.eq(def.level, levels[role], def.id)
			t.eq(def.shellTier, def.level, `{def.id}: vỏ`)
			t.eq(def.penTier, def.level, `{def.id}: cấp xuyên`)
			t.ok(MonsterLook.shapes[role] ~= nil, `{def.id}: thiếu khối tạm`)
			levels[role] = nil
		end
		t.eq(next(levels), nil)
	end)

	t.test("bầy sói: hai con một lúc, còn ba con thì một, sau tiếng hú thì bốn", function()
		t.eq(MonsterTactics.slots(6, false, Monsters.pack), 2)
		t.eq(MonsterTactics.slots(4, false, Monsters.pack), 2)
		t.eq(MonsterTactics.slots(3, false, Monsters.pack), 1)
		t.eq(MonsterTactics.slots(1, false, Monsters.pack), 1)
		t.eq(MonsterTactics.slots(6, true, Monsters.pack), 4)
	end)

	t.test("lượt cắn: con đã lâu chưa cắn nhất, chỉ tính con đang sẵn sàng", function()
		t.eq(
			MonsterTactics.nextBiter({
				{ id = "a", ready = true, last = 5 },
				{ id = "b", ready = false, last = 1 },
				{ id = "c", ready = true, last = 3 },
			}),
			"c"
		)
		t.eq(MonsterTactics.nextBiter({ { id = "a", ready = false, last = 0 } }), nil)
	end)

	t.test("vòng vây: gần con phía trước hơn hẳn con phía sau thì đổi chiều", function()
		local ratio = Monsters.pack.gapRatio
		local near, far = math.rad(15), math.rad(90)
		t.eq(MonsterTactics.ringTurn(0, 1, {}, ratio), 1)
		t.eq(MonsterTactics.ringTurn(0, 1, { near }, ratio), -1)
		t.eq(MonsterTactics.ringTurn(0, 1, { -near }, ratio), 1)
		t.eq(MonsterTactics.ringTurn(0, 1, { near, -far }, ratio), -1)
		t.eq(MonsterTactics.ringTurn(0, 1, { near, -near }, ratio), 1) -- đều hai bên: giữ chiều cũ, không giật
		t.eq(MonsterTactics.ringTurn(math.pi - 0.1, 1, { -math.pi + 0.1 }, ratio), -1) -- qua mốc 180 độ
	end)

	t.test("vòng vây: đi 20 giây thì bầy giữ đúng bán kính và giãn ra quanh mục tiêu", function()
		local pack = Monsters.pack
		for count = 4, 6 do
			local wolves: { { x: number, z: number, turn: number, tx: number, tz: number } } = {}
			for i = 1, count do
				local angle = i / count * 1.2 -- bắt đầu dồn một phía
				local x, z = math.cos(angle) * 16, math.sin(angle) * 16
				table.insert(wolves, { x = x, z = z, turn = if i % 2 == 0 then 1 else -1, tx = x, tz = z })
			end
			local radius, gap, samples = 0, 0, 0
			for tick = 0, 20 * 20 do
				for index, wolf in wolves do
					if (tick + index) % 4 == 0 then
						local others = {}
						for other, mate in wolves do
							if other ~= index then
								table.insert(others, math.atan2(mate.z, mate.x))
							end
						end
						local angle = math.atan2(wolf.z, wolf.x)
						wolf.turn = MonsterTactics.ringTurn(angle, wolf.turn, others, pack.gapRatio)
						wolf.tx, wolf.tz = MonsterTactics.ringPoint(0, 0, angle, wolf.turn, pack.stepAngle, pack.ring)
					end
					local dx, dz = wolf.tx - wolf.x, wolf.tz - wolf.z
					local length = math.sqrt(dx * dx + dz * dz)
					if length > 0.1 then
						wolf.x += dx / length * 11 / 20
						wolf.z += dz / length * 11 / 20
					end
				end
				if tick > 120 then
					local angles = {}
					for _, wolf in wolves do
						table.insert(angles, math.atan2(wolf.z, wolf.x))
						radius += math.sqrt(wolf.x * wolf.x + wolf.z * wolf.z) / count
					end
					table.sort(angles)
					local widest = angles[1] + 2 * math.pi - angles[count]
					for i = 2, count do
						widest = math.max(widest, angles[i] - angles[i - 1])
					end
					gap += math.deg(widest)
					samples += 1
				end
			end
			t.ok(math.abs(radius / samples - pack.ring) < 1, `bán kính {radius / samples}`)
			t.ok(gap / samples < 170, `{count} con: khoảng hở {gap / samples}`)
		end
	end)

	t.test(
		"cắn lướt: đứng yên thì trúng, bước ra xa hoặc lăn kịp thì trượt, chạy vượt qua",
		function()
			local bite = Monsters.bite
			local dx, dz, length = MonsterTactics.dash(0, 0, 0, 14, bite.side, bite.past)
			t.ok(math.abs(dx * dx + dz * dz - 1) < 1e-9)
			t.ok(length > 14 + bite.past - 0.1)
			local endX, endZ = dx * length, dz * length
			t.eq(MonsterTactics.sweeps(0, 0, endX, endZ, 0, 14, bite.reach), true)
			for _, side in { -1, 1 } do
				local escaped = side * (Movement.rollDistance / 2)
				t.eq(MonsterTactics.sweeps(0, 0, endX, endZ, escaped, 14, bite.reach), false)
			end
		end
	)

	t.test("mọi đòn đều báo trước và chừa đủ thời gian để né", function()
		-- Từ lúc báo trước tới lúc chạm phải dài hơn khoảng lăn né để bấm lăn đúng lúc là thoát.
		local function warned(ready: number, distance: number, speed: number): number
			return ready + distance / speed
		end
		t.ok(warned(Monsters.bite.ready, Monsters.pack.ring, Monsters.bite.speed) >= 0.8)
		local boar = Enemies.byId[Enemies.boar]
		local range = boar.chargeRange :: { min: number, max: number }
		t.ok(warned(Monsters.charge.ready, range.min, Monsters.charge.speed) >= 1)
		t.ok(warned(Monsters.pounce.ready, Monsters.pounce.min, Monsters.pounce.speed) >= 0.8)
		t.ok(Monsters.swipe.ready >= Combat.rollInvulnerable)
		t.ok(Monsters.stomp.ready >= Combat.rollInvulnerable)
		t.ok(Monsters.toss.ready >= Combat.rollInvulnerable)
		-- Lao đủ giờ để chạy hết quãng xa nhất.
		local farBite = Monsters.pack.leaderRing + Monsters.pack.slack + Monsters.bite.past
		t.ok(Monsters.bite.maxTime * Monsters.bite.speed >= farBite)
		t.ok(Monsters.pounce.maxTime * Monsters.pounce.speed >= Monsters.pounce.max + Monsters.pounce.past)
		t.ok(Monsters.charge.maxTime * Monsters.charge.speed >= range.max + Monsters.charge.past)
	end)

	t.test("kẹt lúc lao: đang lấy đà thì không tính là kẹt, đứng ì mới tính", function()
		-- Đo trong Studio ngày 01/01: linh miêu đi 2,3 đến 2,6 stud trong 0,3 giây đầu, tức gia tốc khoảng 55.
		local first = Monsters.jam.first
		local started = 0.5 * 51 * first * first
		for _, speed in { Monsters.bite.speed, Monsters.charge.speed, Monsters.pounce.speed } do
			t.eq(MonsterTactics.jammed(started, speed, first), false)
			t.eq(MonsterTactics.jammed(0.5, speed, Monsters.jam.every), true)
		end
	end)

	t.test("tát của gấu quét 120 độ trước mặt, ra sau lưng là thoát", function()
		local s = Monsters.swipe
		t.eq(MonsterTactics.inArc(0, 0, 0, -1, 0, -7, s.reach, s.arc), true)
		t.eq(MonsterTactics.inArc(0, 0, 0, -1, 5, -5, s.reach, s.arc), true) -- lệch 45 độ
		t.eq(MonsterTactics.inArc(0, 0, 0, -1, 7, -1, s.reach, s.arc), false) -- ngang hông
		t.eq(MonsterTactics.inArc(0, 0, 0, -1, 0, 5, s.reach, s.arc), false) -- sau lưng
		t.eq(MonsterTactics.inArc(0, 0, 0, -1, 0, -9, s.reach, s.arc), false) -- ngoài tầm
		t.eq(MonsterTactics.inArc(0, 0, 0, -1, 0, 11, Monsters.stomp.radius, 360), true) -- dậm trúng cả phía sau
	end)

	t.test("sói cuối bầy bỏ chạy; đầu đàn và sói đi một mình thì không", function()
		t.eq(MonsterTactics.flees("wolf", 6, 1), true)
		t.eq(MonsterTactics.flees("wolf", 6, 2), false)
		t.eq(MonsterTactics.flees("wolf", 1, 1), false)
		t.eq(MonsterTactics.flees("alpha", 6, 1), false)
	end)

	t.test("gấu: dọa trước, lùi thì tha, lấn tới, đứng lì hay bắn nó thì đánh", function()
		local c = Monsters.bear
		local function mood(from: MonsterTactics.Mood, since: number, distance: number, now: number, shot: boolean?)
			return MonsterTactics.bearMood(from, since, distance, now, shot == true, c)
		end
		t.eq(mood("calm", 0, 45, 1), "calm")
		local m, since = mood("calm", 0, 35, 10)
		t.eq(m, "warn")
		t.eq(since, 10)
		t.eq(mood("warn", 10, 35, 14.9), "warn")
		t.eq(mood("warn", 10, 35, 15), "attack") -- đứng lại quá 5 giây
		t.eq(mood("warn", 10, 42, 12), "calm") -- lùi ra
		t.eq(mood("warn", 10, 19, 11), "attack") -- tới gần
		t.eq(mood("warn", 10, 35, 11, true), "attack") -- bị bắn
		t.eq(mood("attack", 11, 45, 20), "attack")
		t.eq(mood("attack", 11, 51, 20), "calm")
		t.eq(mood("attack", 11, 80, 20, true), "attack") -- đang bị bắn từ xa: đuổi
	end)

	t.test("Hồ Marlow: mỗi chỗ một loại, đúng 26 con, đủ cả năm loại mỗi trận", function()
		local sites = Map08New.sites :: { RaidLayout.Site }
		for seed = 1, 60 do
			local randInt = rng(seed * 7919)
			local spawnAt = Map08New.playerSpawns[randInt(1, #Map08New.playerSpawns)]
			local present = RaidPlan.pickSites(
				sites,
				Map08New.sitePoolUsed :: { [string]: number },
				spawnAt,
				Map08New.enemyMinDistanceFromSpawn,
				randInt,
				{}
			)
			local spots: { MonsterTactics.Spot } = {}
			for _, index in present do
				local s = sites[index]
				if s.enemy == "monster" then
					local points = RaidPlan.pickSquads(s.groups or {}, randInt)
					table.insert(spots, { key = s.poolKey or s.level, name = s.name, size = #points })
				end
			end
			t.eq(#spots, 9)
			local count: { [string]: number } = {}
			local total = 0
			for name, ids in MonsterTactics.deal(spots, Monsters.decks, "forest", randInt) do
				t.ok(#ids > 0, name)
				local kinds: { [string]: boolean } = {}
				for _, id in ids do
					t.ok(Enemies.byId[id] ~= nil, id)
					count[id] = (count[id] or 0) + 1
					total += 1
					kinds[if id == Enemies.alpha then Enemies.wolf else id] = true
				end
				local first = next(kinds)
				t.eq(next(kinds, first), nil, `{name}: lẫn hai loại`)
			end
			t.eq(total, 26)
			t.eq(count[Enemies.wolf], 16)
			t.eq(count[Enemies.alpha], 2)
			t.eq(count[Enemies.boar], 5)
			t.eq(count[Enemies.lynx], 2)
			t.eq(count[Enemies.bear], 1)
		end
	end)

	t.test(
		"chia quái: chỗ nhiều hơn lá bài thì chia tiếp, chỗ hẹp thì bớt con, loại lạ dùng bộ dự phòng",
		function()
			local decks = { forest = { { { enemy = "a", count = 3 } }, { { enemy = "b", count = 1 } } } }
			local dealt = MonsterTactics.deal(
				{
					{ key = "small", name = "1", size = 2 },
					{ key = "small", name = "2", size = 2 },
					{ key = "small", name = "3", size = 2 },
				},
				decks,
				"forest",
				function(_, high: number): number
					return high -- không xáo
				end
			)
			t.eq(table.concat(dealt["1"], ","), "a,a")
			t.eq(table.concat(dealt["2"], ","), "b")
			t.eq(table.concat(dealt["3"], ","), "a,a")
		end
	)

	t.test("đồ rơi: gấu đủ bốn món, kinh nghiệm theo từng con", function()
		local bear = LootTables.byId[Enemies.byId[Enemies.bear].loot]
		local seen: { [string]: boolean } = {}
		local sure: { { item: string, count: number } } = bear.guaranteed or {}
		for _, entry in sure do
			seen[entry.item] = true
		end
		for _, id in { "item_meat", "item_hide", "item_bone", "item_teeth" } do
			t.ok(seen[id], id)
		end
		t.eq(#sure + bear.rolls.min, 4)
		t.eq(#sure + bear.rolls.max, 5)
		t.eq(Enemies.byId[Enemies.wolf].rewardXp, 40)
		t.eq(Enemies.byId[Enemies.boar].rewardXp, 60)
		t.eq(Enemies.byId[Enemies.alpha].rewardXp, 90)
		t.eq(Enemies.byId[Enemies.lynx].rewardXp, 60)
		t.eq(Enemies.byId[Enemies.bear].rewardXp, 150)
	end)
end
