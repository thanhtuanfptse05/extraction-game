--!strict
-- Map trận theo bảng (Shared/Core/RaidLayout, Config/RaidMaps, Config/Map08): chọn map, và lớp game của MAP08 đặt đúng
-- trang đặt điểm ngày 23/12 (phiếu DM3: 6 điểm vào ghép điểm rút, 38 điểm địch ba cấp, 566 hòm cấp 1 đến 4).

local LootTables = require("../src/Shared/Data/LootTables")
local Map08 = require("../src/Shared/Config/Map08")
local MinimapShapes = require("../src/Shared/View/MinimapShapes")
local RaidLayout = require("../src/Shared/Core/RaidLayout")
local RaidMaps = require("../src/Shared/Config/RaidMaps")
local RaidPlan = require("../src/Shared/Core/RaidPlan")
local Strings = require("../src/Shared/Localization/Strings")
local TestMap = require("../src/Shared/Config/TestMap")

type Point = RaidLayout.Point

local function dist(a: Point, b: Point): number
	local dx, dz = a.x - b.x, a.z - b.z
	return math.sqrt(dx * dx + dz * dz)
end

local function inside(p: Point, b: RaidLayout.Bounds): boolean
	return p.x >= b.minX and p.x <= b.minX + b.size and p.z >= b.minZ and p.z <= b.minZ + b.size
end

local function folders(names: { string }): (string) -> boolean
	local set: { [string]: boolean } = {}
	for _, name in names do
		set[name] = true
	end
	return function(name: string): boolean
		return set[name] == true
	end
end

-- Luật Tuán đặt cho từng cấp điểm địch (23/12): số con, và đúng một hòm cấp cao nhất của cấp đó.
local RULE: { [string]: { min: number, max: number, top: number } } = {
	large = { min = 10, max = 15, top = 4 },
	medium = { min = 5, max = 8, top = 3 },
	small = { min = 2, max = 4, top = 2 },
}

local SITES = Map08.sites :: { RaidLayout.Site }

local function allCrates(): { RaidLayout.Crate }
	local list: { RaidLayout.Crate } = {}
	for _, site in SITES do
		for _, c in site.crates or {} do
			table.insert(list, c)
		end
	end
	return list
end

local BRIDGES: { Point } = { { x = 2527, z = -551 }, { x = 2509, z = 752 } }

return function(t)
	t.test(
		"bản đi thử vỏ map: chỉ có khi ép bằng thuộc tính, không địch, giờ cố định, không đụng Map08",
		function()
			local walk = RaidMaps.maps.map08_walk
			t.eq(
				RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, "map08_walk", folders({ "Map08" })),
				"map08_walk"
			)
			t.eq(RaidMaps.catalog.map08_walk, nil)
			t.eq(#(walk.sites :: { any }), 0)
			t.eq(walk.fixedClock, 14)
			t.eq(#walk.playerSpawns, #Map08.playerSpawns)
			t.eq(walk.worldFolder, Map08.worldFolder)
			t.eq(Map08.fixedClock, nil)
			t.eq(#(walk.minimap :: { any }), 17)
			for _, shape in walk.minimap :: { any } do
				t.ok(inside(shape, walk.bounds :: RaidLayout.Bounds), shape.labelKey)
			end
			t.ok(#(Map08.sites :: { any }) > 0, "Map08 mất điểm địch")
		end
	)

	t.test("chọn map: place có thư mục Map08 thì chơi MAP08, không có thì map xám", function()
		local id, note = RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, nil, folders({ "Map08" }))
		t.eq(id, "map08")
		t.eq(note, nil)
		id = RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, nil, folders({}))
		t.eq(id, "test")
	end)

	t.test("chọn map: thuộc tính RaidMap ép map, tên lạ thì báo và chọn tự động", function()
		local id = RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, "test", folders({ "Map08" }))
		t.eq(id, "test")
		local other, note =
			RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, "khong_co", folders({ "Map08" }))
		t.eq(other, "map08")
		t.ok(note ~= nil, "phải có câu báo")
		local empty = RaidLayout.pick(RaidMaps.maps, RaidMaps.order, RaidMaps.fallback, "", folders({}))
		t.eq(empty, "test")
	end)

	t.test("map xám giữ như chặng A: vuông 400 quanh gốc, quay mặt vào giữa", function()
		t.eq(RaidLayout.prebuilt(TestMap), false)
		local b = RaidLayout.bounds(TestMap)
		t.eq(b.minX, -200)
		t.eq(b.minZ, -200)
		t.eq(b.size, 400)
		local look = RaidLayout.lookAt(TestMap, 1)
		t.eq(look.x, 0)
		t.eq(look.z, 0)
	end)

	t.test("MAP08: số lượng đúng trang đặt điểm", function()
		t.eq(RaidLayout.prebuilt(Map08), true)
		t.eq(Map08.worldFolder, "Map08")
		t.eq(#Map08.playerSpawns, 6)
		t.eq(#Map08.extractionPoints, 6)
		local count = { large = 0, medium = 0, small = 0 }
		local pool = { large = 0, medium = 0, small = 0 }
		local enemies = 0
		for _, site in SITES do
			count[site.level] += 1
			if site.pool then
				pool[site.level] += 1
			end
			enemies += #site.spots
		end
		t.eq(count.large, 17)
		t.eq(count.medium, 6)
		t.eq(count.small, 15)
		t.eq(pool.large, 0)
		t.eq(pool.medium, 6)
		t.eq(pool.small, 0)
		t.eq((Map08.sitePoolUsed :: { [string]: number }).medium, 3)
		t.eq(enemies, 295)
		local tiers = { 0, 0, 0, 0 }
		for _, c in allCrates() do
			tiers[c.tier :: number] += 1
		end
		t.eq(tiers[4], 17)
		t.eq(tiers[3], 93)
		t.eq(tiers[2], 143)
		t.eq(tiers[1], 313)
		-- Kiểu cũ để trống: không trại lớn, trại nhỏ, chỗ quái, hòm lẻ.
		t.eq(Map08.bigCamp, nil)
		t.eq(#Map08.smallCamps, 0)
		t.eq(#Map08.monsterSpots, 0)
		t.eq(#(Map08.crates or {}), 0)
		t.eq(#Map08.looseCrates, 0)
	end)

	t.test(
		"MAP08: mỗi điểm địch đúng luật cấp của nó (số con, một hòm cấp cao nhất, loại địch)",
		function()
			local names: { [string]: boolean } = {}
			for _, site in SITES do
				t.ok(not names[site.name], `trùng tên {site.name}`)
				names[site.name] = true
				local rule = RULE[site.level]
				t.ok(#site.spots >= rule.min and #site.spots <= rule.max, `{site.name}: {#site.spots} con`)
				local top, above = 0, 0
				for _, c in site.crates or {} do
					local tier = c.tier :: number
					if tier == rule.top then
						top += 1
					elseif tier > rule.top then
						above += 1
					end
				end
				t.eq(top, 1)
				t.eq(above, 0)
				if site.level == "large" then
					t.eq(site.enemy, "heavy")
				elseif site.level == "medium" then
					t.eq(site.enemy, "soldier")
				else
					t.eq(site.enemy, "monster")
				end
			end
		end
	)

	t.test(
		"MAP08: hòm dùng bảng loot có thật, không chồng nhau, không đè chỗ địch đứng",
		function()
			local crates = allCrates()
			for _, c in crates do
				t.ok(LootTables.byId[c.loot] ~= nil, `bảng loot {c.loot}`)
				local tier = c.tier :: number
				t.ok(tier >= 1 and tier <= 4 and tier % 1 == 0, `cấp hòm {tier}`)
			end
			local close = 0
			for i = 1, #crates do
				for j = i + 1, #crates do
					if dist(crates[i], crates[j]) < Map08.crateSize then
						close += 1
					end
				end
			end
			t.eq(close, 0)
			for _, site in SITES do
				for _, spot in site.spots do
					for _, c in site.crates or {} do
						t.ok(dist(spot, c) >= 3, `{site.name}: chỗ đứng đè hòm ({c.x}, {c.z})`)
					end
				end
			end
		end
	)

	t.test("MAP08: mọi điểm nằm trong khung bản đồ, chỗ đứng không trùng nhau", function()
		local b = RaidLayout.bounds(Map08)
		local all: { Point } = {}
		for _, list in { Map08.playerSpawns, Map08.extractionPoints, allCrates() } do
			for _, p in list :: { Point } do
				table.insert(all, p)
			end
		end
		local spots: { Point } = {}
		for _, site in SITES do
			table.insert(all, site)
			for _, spot in site.spots do
				table.insert(all, spot)
				table.insert(spots, spot)
			end
		end
		for _, p in all do
			t.ok(inside(p, b), `({p.x}, {p.z}) ngoài khung`)
		end
		local close = 0
		for i = 1, #spots do
			for j = i + 1, #spots do
				if dist(spots[i], spots[j]) < 3 then
					close += 1
				end
			end
		end
		t.eq(close, 0)
	end)

	t.test(
		"MAP08: điểm địch cách điểm vào ít nhất 150 stud, chỗ đứng ít nhất 120, hòm không trên cầu",
		function()
			for _, site in SITES do
				for _, s in Map08.playerSpawns do
					t.ok(dist(site, s) >= Map08.enemyMinDistanceFromSpawn, `{site.name} gần điểm vào`)
					for _, spot in site.spots do
						t.ok(dist(spot, s) >= 120, `{site.name}: chỗ đứng ({spot.x}, {spot.z}) gần điểm vào`)
					end
				end
			end
			for _, c in allCrates() do
				for _, br in BRIDGES do
					t.ok(dist(c, br) >= 30, `hòm ({c.x}, {c.z}) trên cầu`)
				end
			end
		end
	)

	t.test("MAP08: mỗi điểm vào mở hai điểm rút ở bờ bên kia, không trùng nhau", function()
		for index, s in Map08.playerSpawns do
			local open = RaidLayout.openExtracts(Map08, index)
			t.eq(#open, 2)
			t.ok(open[1] ~= open[2], `điểm vào {index}: hai điểm rút trùng nhau`)
			for _, e in open do
				local x = Map08.extractionPoints[e]
				t.ok(x ~= nil, `điểm vào {index}: điểm rút {e} không có`)
				t.ok(dist(x, s) >= 500, `điểm vào {index}: điểm rút {e} quá gần`)
			end
		end
		-- Không biết điểm vào (client chưa nhận): coi như mọi điểm rút đều mở.
		t.eq(#RaidLayout.openExtracts(Map08, nil), 6)
		t.eq(#RaidLayout.openExtracts(TestMap, 1), #TestMap.extractionPoints)
	end)

	t.test("điểm rút mở: bỏ chỉ số lạ và chỉ số lặp, không còn gì thì mở hết", function()
		local layout = table.clone(TestMap)
		layout.playerSpawns = {
			{ x = 0, z = 0, extracts = { 2, 2, 9 } },
			{ x = 0, z = 0, extracts = { 9 } },
			{ x = 0, z = 0 },
		}
		local first = RaidLayout.openExtracts(layout, 1)
		t.eq(#first, 1)
		t.eq(first[1], 2)
		t.eq(#RaidLayout.openExtracts(layout, 2), #TestMap.extractionPoints)
		t.eq(#RaidLayout.openExtracts(layout, 3), #TestMap.extractionPoints)
		t.eq(#RaidLayout.openExtracts(layout, 7), #TestMap.extractionPoints)
	end)

	t.test(
		"bốc điểm địch: điểm cố định luôn có, điểm pool bốc đủ số và tránh điểm vào",
		function()
			local sites: { RaidPlan.SiteRef } = {
				{ x = 0, z = 0, level = "large" },
				{ x = 500, z = 0, level = "medium", pool = true },
				{ x = 20, z = 0, level = "medium", pool = true }, -- sát điểm vào
				{ x = 800, z = 0, level = "medium", pool = true },
				{ x = 900, z = 0, level = "small" },
			}
			local function lowest(min: number, _max: number): number
				return min
			end
			local near: { RaidPlan.Near } = {}
			local picked = RaidPlan.pickSites(sites, { medium = 2 }, { x = 0, z = 0 }, 150, lowest, near)
			t.eq(table.concat(picked, ","), "1,2,4,5")
			t.eq(#near, 0)
			-- Cần 3 mà chỉ 2 điểm đủ xa: lấy thêm điểm gần và ghi lại.
			near = {}
			picked = RaidPlan.pickSites(sites, { medium = 3 }, { x = 0, z = 0 }, 150, lowest, near)
			t.eq(table.concat(picked, ","), "1,2,3,4,5")
			t.eq(#near, 1)
			t.eq(near[1].index, 3)
			t.eq(near[1].kind, "site")
			-- Không ghi số cho cấp: bốc hết.
			picked = RaidPlan.pickSites(sites, {}, { x = 5000, z = 0 }, 150, lowest, {})
			t.eq(#picked, 5)
		end
	)

	t.test(
		"MAP08: trận nào cũng có 17 điểm lớn, 15 điểm nhỏ, 3 trại trung, không trại nào gần điểm vào",
		function()
			for spawn = 1, #Map08.playerSpawns do
				local near: { RaidPlan.Near } = {}
				local picked = RaidPlan.pickSites(
					SITES,
					Map08.sitePoolUsed :: { [string]: number },
					Map08.playerSpawns[spawn],
					Map08.enemyMinDistanceFromSpawn,
					function(_min: number, max: number): number
						return max
					end,
					near
				)
				local count = { large = 0, medium = 0, small = 0 }
				for _, index in picked do
					count[SITES[index].level] += 1
				end
				t.eq(count.large, 17)
				t.eq(count.small, 15)
				t.eq(count.medium, 3)
				t.eq(#near, 0)
			end
		end
	)

	t.test("MAP08: điểm vào quay mặt vào map, không quay về chính nó", function()
		for index, s in Map08.playerSpawns do
			local look = RaidLayout.lookAt(Map08, index)
			t.ok(dist(look, s) > 10, `điểm vào {index}`)
		end
	end)

	t.test(
		"MAP08: bản đồ có 17 tên khu, chỉ vẽ điểm rút đang mở; mọi khóa chuỗi có trong bảng",
		function()
			local shapes = MinimapShapes.fromRaidMap(Map08, 1)
			local count: { [string]: number } = {}
			local letters: { string } = {}
			for _, shape in shapes do
				count[shape.kind] = (count[shape.kind] or 0) + 1
				if shape.labelKey then
					t.ok((Strings :: any)[shape.labelKey] ~= nil, `thiếu chuỗi {shape.labelKey}`)
				end
				if shape.kind == "extract" then
					table.insert(letters, (shape.labelArgs :: any).name)
				end
			end
			t.eq(count.label, 17)
			-- Nước và nhà nằm trong ảnh tổng thể, không vẽ khối đè lên.
			t.eq(count.picture, 4)
			t.eq(count.building, nil)
			t.eq(count.water, nil)
			t.eq(count.extract, 2)
			-- Tên điểm rút theo thứ tự trong bảng map (R4 là D, R5 là E), không đổi giữa các trận.
			t.eq(table.concat(letters, ","), "D,E")
			t.eq(count.outline, nil) -- không còn khung trại lớn
			t.eq(count.quest, nil) -- trang chưa đặt khu nhiệm vụ
			-- Chưa biết điểm vào: vẽ cả 6.
			local unknown = 0
			for _, shape in MinimapShapes.fromRaidMap(Map08) do
				if shape.kind == "extract" then
					unknown += 1
				end
			end
			t.eq(unknown, 6)
			t.ok((Strings :: any)[Map08.subtitleKey :: string] ~= nil, "thiếu chuỗi dòng phụ")
		end
	)

	t.test(
		"tên hòm theo cấp: cấp 1 đến 7 có tên riêng, không cấp hoặc cấp lạ dùng tên chung",
		function()
			t.eq(RaidLayout.crateTitleKey(nil), "container.crate")
			t.eq(RaidLayout.crateTitleKey(0), "container.crate")
			t.eq(RaidLayout.crateTitleKey(8), "container.crate")
			t.eq(RaidLayout.crateTitleKey(2.5), "container.crate")
			for tier = 1, 7 do
				local key = RaidLayout.crateTitleKey(tier)
				t.eq(key, `container.crate_tier{tier}`)
				t.ok((Strings :: any)[key] ~= nil, `thiếu chuỗi {key}`)
			end
		end
	)
end
