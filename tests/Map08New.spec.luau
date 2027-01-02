--!strict
-- Lớp địch và hòm của map Hồ Marlow mới (Config/Map08New) và phần bốc của nó trong Shared/Core/RaidPlan: toán đổi chỗ đứng
-- mỗi trận, trại, ổ, toán trên đường, nhóm trong rừng mở một phần, hòm cấp 4 bốc trong các chỗ ứng viên.

local CrateLooks = require("../src/Shared/Config/CrateLooks")
local LootTables = require("../src/Shared/Data/LootTables")
local Map08New = require("../src/Shared/Config/Map08New")
local RaidLayout = require("../src/Shared/Core/RaidLayout")
local RaidMaps = require("../src/Shared/Config/RaidMaps")
local RaidPlan = require("../src/Shared/Core/RaidPlan")

type Point = RaidLayout.Point

local SITES = Map08New.sites :: { RaidLayout.Site }
local USED = Map08New.sitePoolUsed :: { [string]: number }
local TOP = Map08New.topCrates :: { count: number, tier: number }
local HOT = { P01 = true, P05 = true, P07 = true, P08 = true, P11 = true, P14 = true, P15 = true }

local function dist(a: Point, b: Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Số ngẫu nhiên lặp lại được, để lần chạy nào cũng cho cùng kết quả.
local function dice(seed: number): RaidPlan.RandInt
	local state = seed
	return function(min: number, max: number): number
		state = (state * 16807) % 2147483647
		return min + state % (max - min + 1)
	end
end

local function lowest(min: number, _max: number): number
	return min
end

return function(t)
	t.test("bốc toán: mỗi toán một chỗ khác nhau, toán n người đứng n điểm đầu", function()
		local posts = {
			{ { x = 1, z = 1 }, { x = 1, z = 2 }, { x = 1, z = 3 } },
			{ { x = 2, z = 1 }, { x = 2, z = 2 }, { x = 2, z = 3 } },
			{ { x = 3, z = 1 }, { x = 3, z = 2 }, { x = 3, z = 3 } },
		}
		local points = RaidPlan.pickSquads({ { squads = { 3, 2 }, posts = posts } }, lowest)
		t.eq(#points, 5)
		t.eq(points[1].x, 1)
		t.eq(points[4].x, 2)
		t.eq(points[5].z, 2)
		t.eq(#posts, 3) -- không đụng bảng gốc
		-- Nhiều toán hơn chỗ: toán thừa không có mặt.
		t.eq(#RaidPlan.pickSquads({ { squads = { 1, 1, 1, 1 }, posts = posts } }, lowest), 3)
		t.eq(#RaidPlan.pickSquads({}, lowest), 0)
	end)

	t.test("bốc theo trọng số: đủ số, không lặp, chỗ nặng hơn trúng nhiều hơn", function()
		t.eq(table.concat(RaidPlan.pickWeighted({ 1, 1, 1 }, 5, lowest), ","), "1,2,3")
		t.eq(#RaidPlan.pickWeighted({}, 2, lowest), 0)
		local roll = dice(7)
		local hits = { 0, 0, 0, 0 }
		for _ = 1, 2000 do
			local picked = RaidPlan.pickWeighted({ 2, 1, 1, 2 }, 2, roll)
			t.eq(#picked, 2)
			t.ok(picked[1] < picked[2], "trùng chỗ")
			for _, i in picked do
				hits[i] += 1
			end
		end
		t.ok(hits[1] > hits[2] * 1.3 and hits[4] > hits[3] * 1.3, table.concat(hits, ","))
	end)

	t.test("Hồ Marlow mặc định gửi layout mới, Map1 cũ vẫn tự chọn layout cũ", function()
		t.eq(RaidMaps.maps.map08_new.id, "map08_new")
		t.eq(RaidMaps.panel[1], "map08_new")
		t.eq(RaidMaps.defaultPick.map, "map08_new")
		t.eq(RaidMaps.catalog.map08_new.nameKey, "squad.map_first")
		t.eq(RaidMaps.catalog.map08_new.levels.easy.maxSquad, 2)
		t.eq(RaidMaps.catalog.map08, nil)
		t.eq(#(RaidMaps.maps.map08_walk.sites :: { any }), 0)
		local id = RaidLayout.pick(
			RaidMaps.maps,
			RaidMaps.order,
			RaidMaps.fallback,
			nil,
			function(name: string): boolean
				return name == "Map08"
			end
		)
		t.eq(id, "map08")
	end)

	t.test("map mới: số nơi, số lính mỗi POI và cấp hòm đúng bản yêu cầu", function()
		local count: { [string]: number } = {}
		local candidates = 0
		for _, site in SITES do
			local key = site.poolKey or "poi"
			count[key] = (count[key] or 0) + 1
			t.eq(site.pool == true, key ~= "poi")
			local enemies = 0
			for _, group in site.groups :: { RaidLayout.SquadGroup } do
				t.ok(#group.posts >= #group.squads, `{site.name}: ít chỗ hơn toán`)
				if key == "poi" then
					t.ok(#group.posts > #group.squads, `{site.name}: toán không có chỗ để đổi`)
				end
				for _, size in group.squads do
					enemies += size
					for _, post in group.posts do
						t.ok(#post >= size, `{site.name}: chỗ thiếu điểm đứng`)
					end
				end
			end
			local top = 0
			for _, c in site.crates or {} do
				t.ok(LootTables.byId[RaidLayout.crateLoot(c.tier, c.loot)] ~= nil, `{site.name}: bảng loot`)
				local look = CrateLooks[c.look or ""]
				t.ok(
					look ~= nil and look.tier == c.tier,
					`{site.name}: mẫu hòm {c.look} không đúng cấp {c.tier}`
				)
				if c.top then
					top += 1
					local best = CrateLooks[c.topLook or ""]
					t.ok(
						best ~= nil and best.tier == TOP.tier,
						`{site.name}: mẫu {c.topLook} không phải cấp {TOP.tier}`
					)
					t.eq(c.tier, 3)
				else
					t.ok((c.tier :: number) < TOP.tier, `{site.name}: hòm cấp 4 cố định`)
				end
			end
			candidates += top
			if key == "poi" then
				if HOT[site.name] then
					t.ok(enemies >= 13 and enemies <= 15, `{site.name}: {enemies} lính`)
					t.eq(top, 2)
				else
					t.eq(enemies, 10)
					t.eq(top, 1)
				end
			else
				t.eq(top, 0)
			end
		end
		t.eq(count.poi, 17)
		t.eq(count.camp, 8)
		t.eq(count.den, 7)
		t.eq(count.road, 8)
		t.eq(count.forest, 10)
		t.eq(candidates, 24)
	end)

	t.test("map mới: chỗ đứng không đè nhau, không đè hòm, hòm không chồng nhau", function()
		local spots: { Point } = {}
		local crates: { RaidLayout.Crate } = {}
		for _, site in SITES do
			for _, group in site.groups :: { RaidLayout.SquadGroup } do
				for _, post in group.posts do
					table.move(post, 1, #post, #spots + 1, spots)
				end
			end
			local own = site.crates or {}
			table.move(own, 1, #own, #crates + 1, crates)
		end
		local b = Map08New.bounds :: RaidLayout.Bounds
		local bad = {}
		for i, p in spots do
			if p.x < b.minX or p.x > b.minX + b.size or p.z < b.minZ or p.z > b.minZ + b.size then
				table.insert(bad, `chỗ đứng ({p.x}, {p.z}) ngoài khung`)
			end
			for j = i + 1, #spots do
				if dist(p, spots[j]) < 4 then
					table.insert(bad, `hai chỗ đứng sát nhau ({p.x}, {p.z})`)
				end
			end
			for _, c in crates do
				if dist(p, c) < 2.4 or (c.topAt and dist(p, c.topAt) < 2.4) then
					table.insert(bad, `chỗ đứng ({p.x}, {p.z}) đè hòm`)
				end
			end
		end
		for i, c in crates do
			for j = i + 1, #crates do
				if dist(c, crates[j]) < 2.6 then
					table.insert(bad, `hai hòm sát nhau ({c.x}, {c.z})`)
				end
			end
		end
		t.eq(table.concat(bad, "; "), "")
	end)

	t.test(
		"map mới: mỗi điểm vào mở hai điểm rút ở xa, điểm rút nào cũng có lúc mở, địch đứng xa",
		function()
			t.eq(#Map08New.playerSpawns, 6)
			t.eq(#Map08New.extractionPoints, 6)
			local used: { [number]: boolean } = {}
			for index, spawn in Map08New.playerSpawns do
				local open = RaidLayout.openExtracts(Map08New, index)
				t.eq(#open, 2)
				for _, e in open do
					used[e] = true
					t.ok(
						dist(spawn, Map08New.extractionPoints[e]) >= 500,
						`điểm vào {index}: điểm rút {e} quá gần`
					)
				end
			end
			for e = 1, #Map08New.extractionPoints do
				t.ok(used[e], `điểm rút {e} không bao giờ mở`)
			end
			for _, site in SITES do
				for _, group in site.groups :: { RaidLayout.SquadGroup } do
					for _, post in group.posts do
						for _, p in post do
							for index, spawn in Map08New.playerSpawns do
								t.ok(
									dist(p, spawn) >= (if site.pool then 79 else 149),
									`{site.name} gần điểm vào {index}`
								)
							end
							for e, extract in Map08New.extractionPoints do
								t.ok(
									dist(p, extract) >= (if site.pool then 79 else 109),
									`{site.name} gần điểm rút {e}`
								)
							end
						end
					end
				end
			end
		end
	)

	t.test(
		"chỗ đứng của tổ quanh điểm vào: người đầu đứng đúng điểm, không hai người nào đè nhau",
		function()
			local seats: { Point } = {}
			for index = 1, 8 do
				local x, z = RaidLayout.seat(index)
				for other, seat in seats do
					t.ok(dist(seat, { x = x, z = z }) >= 2.2, `chỗ {index} sát chỗ {other}`)
				end
				table.insert(seats, { x = x, z = z })
			end
			t.eq(seats[1].x, 0)
			t.eq(seats[1].z, 0)
		end
	)

	t.test("trạm rút: điểm rút nào cũng có trạm, vòng rút trống, lùm che đúng chỗ xe", function()
		local camp = Map08New.extractCamp :: RaidLayout.ExtractCamp
		-- Điểm (x, z) theo hệ của trạm ra tọa độ map, giống CFrame.Angles(0, rad(turn), 0) trong game.
		local function world(spot: RaidLayout.CampSpot, x: number, z: number): Point
			local a = math.rad(spot.turn)
			return { x = spot.x + math.cos(a) * x + math.sin(a) * z, z = spot.z - math.sin(a) * x + math.cos(a) * z }
		end
		local ring: RaidLayout.CampPiece? = nil
		for _, piece in camp.own do
			if piece.model == "vong_rut" then
				ring = piece
			end
		end
		assert(ring, "thiếu vòng rút")
		for index, extract in Map08New.extractionPoints do
			local spot = extract.camp
			assert(spot, `điểm rút {index} thiếu trạm`)
			-- Vòng vẽ ra phải trùng vòng server tính giờ rút.
			t.ok(dist(world(spot, ring.x, ring.z), extract) < 0.05, `điểm rút {index}: vòng lệch chỗ`)
			for _, block in camp.blocks do
				local far = dist(world(spot, block.x, block.z), extract)
				local reach = math.sqrt(block.w ^ 2 + block.d ^ 2) / 2
				t.ok(
					far > block.d / 2 + Map08New.extractionRadius or far > reach,
					`điểm rút {index}: xe lấn vòng`
				)
			end
		end
		t.eq(#camp.others, #camp.blocks)
		for i, piece in camp.others do
			t.eq(piece.x, camp.blocks[i].x)
			t.eq(piece.z, camp.blocks[i].z)
			t.eq(piece.turn, camp.blocks[i].turn)
		end
	end)

	t.test(
		"map mới: 100 trận thử đều đủ nơi, đủ địch, đúng 10 hòm cấp 4, và khác nhau",
		function()
			local roll = dice(2026)
			local last = ""
			local changed = 0
			for raid = 1, 100 do
				local spawn = Map08New.playerSpawns[raid % #Map08New.playerSpawns + 1]
				local near: { RaidPlan.Near } = {}
				local present = RaidPlan.pickSites(SITES, USED, spawn, Map08New.enemyMinDistanceFromSpawn, roll, near)
				t.eq(#present, 17 + 5 + 4 + 4 + 5)
				t.eq(#near, 0)
				local enemies = 0
				local key = {}
				for _, index in present do
					local points = RaidPlan.pickSquads(SITES[index].groups :: { RaidLayout.SquadGroup }, roll)
					enemies += #points
					table.insert(key, `{SITES[index].name}:{points[1].x}`)
				end
				t.ok(enemies >= 270 and enemies <= 285, `{enemies} địch`)
				local top = 0
				for _ in RaidPlan.pickTopCrates(SITES :: any, present, TOP.count, roll) do
					top += 1
				end
				t.eq(top, 10)
				local text = table.concat(key, ",")
				if text ~= last then
					changed += 1
				end
				last = text
			end
			t.eq(changed, 100)
		end
	)
end
