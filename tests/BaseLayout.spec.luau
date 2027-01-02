--!strict
-- Căn cứ khối xám (GĐ2.1): bố cục theo luật của thiết kế (D-018), điểm hiện nằm đúng khu.
local Base = require("../src/Shared/Config/Base")
local BaseLayout = require("../src/Shared/Systems/BaseLayout")

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = copy(v)
	end
	return out
end

local function zoneOf(config: any, id: string): any
	for _, zone in config.zones do
		if zone.id == id then
			return zone
		end
	end
	error(`không có khu {id}`)
end

local function has(problems: { string }, part: string): boolean
	for _, problem in problems do
		if string.find(problem, part, 1, true) then
			return true
		end
	end
	return false
end

return function(t)
	t.test("bố cục trong Config/Base đúng mọi luật", function()
		local problems = BaseLayout.check(Base)
		t.eq(#problems, 0, table.concat(problems, "; "))
	end)

	t.test("có đủ các khu của thiết kế (D-012, D-018)", function()
		for _, id in { "carpark", "traders", "quests", "elevator", "medical", "tavern", "range" } do
			t.ok(BaseLayout.zone(Base, id) ~= nil, `thiếu khu {id}`)
		end
	end)

	t.test(
		"sáu thương nhân; NPC linh tinh đứng giữa khu thương nhân; y tế và chữa trị đứng chung",
		function()
			local traders = zoneOf(Base, "traders")
			local medical = zoneOf(Base, "medical")
			local ids = {}
			for _, zone in { traders, medical } do
				for _, npc in zone.npcs do
					ids[npc.id] = zone.id
				end
			end
			for _, id in { "weapons", "supplies", "gear", "materials", "misc" } do
				t.eq(ids[id], "traders", `thương nhân {id}`)
			end
			t.eq(ids.medic_trader, "medical")
			t.eq(ids.healer, "medical")
			local misc = traders.npcs[1]
			t.eq(misc.id, "misc")
			t.eq(misc.at.x, traders.center.x)
			t.eq(misc.at.z, traders.center.z)
		end
	)

	t.test("NPC nhiệm vụ khởi đầu có tag cho luồng phòng riêng gắn chức năng", function()
		local starter = zoneOf(Base, "quests").npcs[1]
		t.eq(starter.id, "starter")
		t.eq(starter.tag, "StarterNpc")
	end)

	t.test("khu đặt sai thứ tự vòng đi thì báo lỗi", function()
		local config = copy(Base)
		-- Đổi chỗ khu thương nhân sang phía sau thang máy.
		local traders = zoneOf(config, "traders")
		traders.center = { x = -55, z = 20 }
		for _, npc in traders.npcs do
			npc.at = { x = -55, z = 20 }
		end
		local problems = BaseLayout.check(config)
		t.ok(has(problems, "chiều đi") or has(problems, "chồng"), table.concat(problems, "; "))
	end)

	t.test("khu vòng ngoài sát vòng đi, khu chồng lên nhau, NPC đứng ngoài khu: báo lỗi", function()
		local config = copy(Base)
		zoneOf(config, "tavern").center = { x = -30, z = -60 }
		t.ok(has(BaseLayout.check(config), "vòng ngoài"))

		config = copy(Base)
		zoneOf(config, "medical").center = zoneOf(config, "elevator").center
		t.ok(has(BaseLayout.check(config), "chồng lên"))

		config = copy(Base)
		zoneOf(config, "quests").npcs[1].at = { x = 0, z = 0 }
		t.ok(has(BaseLayout.check(config), "đứng ngoài"))
	end)

	t.test("bia nằm sau vạch bắn, xe đỗ trong bãi xe", function()
		local config = copy(Base)
		config.range.targets[1] = { x = 35, z = -82 }
		t.ok(has(BaseLayout.check(config), "vạch bắn"))
		config = copy(Base)
		config.car.at = { x = 0, z = 0 }
		t.ok(has(BaseLayout.check(config), "bãi xe"))
	end)

	t.test("hình chữ nhật: chồng, sát, nằm trong", function()
		local a = { center = { x = 0, z = 0 }, size = { x = 10, z = 10 } }
		local b = { center = { x = 11, z = 0 }, size = { x = 10, z = 10 } }
		t.eq(BaseLayout.overlaps(a, b), false)
		t.eq(BaseLayout.touches(a, b), true)
		t.eq(BaseLayout.touches(a, b, 0), false)
		local c = { center = { x = 1, z = 1 }, size = { x = 4, z = 4 } }
		t.eq(BaseLayout.contains(a, c), true)
		t.eq(BaseLayout.overlaps(a, c), true)
		t.eq(BaseLayout.contains(c, a), false)
		local path = BaseLayout.pathRect({ from = { x = 5, z = 0 }, to = { x = 5, z = -20 }, width = 8 })
		t.eq(path.center.x, 5)
		t.eq(path.center.z, -10)
		t.eq(path.size.x, 8)
		t.eq(path.size.z, 20)
	end)

	t.test("rải người chơi quanh điểm hiện trong bán kính cho phép", function()
		local zero = BaseLayout.spreadOffset(0, 4)
		t.eq(zero.x, 0)
		t.eq(zero.z, 0)
		local seen: { string } = {}
		for index = 1, 30 do
			local offset = BaseLayout.spreadOffset(index, 4)
			t.ok(math.sqrt(offset.x ^ 2 + offset.z ^ 2) <= 4 + 1e-9, `điểm {index} quá xa`)
			if index <= 12 then
				local key = `{math.floor(offset.x * 10)}:{math.floor(offset.z * 10)}`
				t.ok(table.find(seen, key) == nil, `điểm {index} trùng điểm trước`)
				table.insert(seen, key)
			end
		end
	end)
end
