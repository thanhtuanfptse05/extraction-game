--!strict
-- Lựa chọn trận ở bảng điều khiển (GĐ3.3; D-002, D-003, D-013, D-014): map hiện theo game, mức độ map có, PvP khóa,
-- server không tin lựa chọn client gửi.
local RaidPick = require("../src/Shared/Util/RaidPick")

local CATALOG: RaidPick.Catalog = {
	maps = {
		map08 = { nameKey = "squad.map_first", levels = { easy = { maxSquad = 2, tierMax = 3, valueCap = 12000 } } },
		test = {
			nameKey = "squad.map_test",
			devOnly = true,
			levels = { hard = { maxSquad = 3, tierMin = 3, tierMax = 5, valueFloor = 5000, valueCap = 60000 } },
		},
		empty = { nameKey = "x", levels = {} },
	},
	panel = { "map08", "test", "empty" },
}

return function(t)
	t.test("map thử chỉ hiện ở game Dev; map không có mức nào thì ẩn", function()
		t.eq(table.concat(RaidPick.visible(CATALOG, true), ","), "map08,test")
		t.eq(table.concat(RaidPick.visible(CATALOG, false), ","), "map08")
	end)

	t.test("mức độ theo thứ tự dễ, thường, khó; chỉ mức map có", function()
		t.eq(table.concat(RaidPick.levelsOf(CATALOG, "map08"), ","), "easy")
		t.eq(table.concat(RaidPick.levelsOf(CATALOG, "test"), ","), "hard")
		t.eq(#RaidPick.levelsOf(CATALOG, "nope"), 0)
	end)

	t.test("mặc định: map đầu tiên, mức thấp nhất, PvE", function()
		local pick = RaidPick.default(CATALOG, false)
		t.eq(pick and pick.map, "map08")
		t.eq(pick and pick.level, "easy")
		t.eq(pick and pick.mode, "pve")
		t.eq(RaidPick.default({ maps = {}, panel = {} }, true), nil)
	end)

	t.test("đọc lựa chọn client gửi: sai kiểu thì bỏ", function()
		t.eq(RaidPick.fromClient(nil), nil)
		t.eq(RaidPick.fromClient("map08"), nil)
		t.eq(RaidPick.fromClient({ map = 1, level = "easy", mode = "pve" }), nil)
		t.eq(RaidPick.fromClient({ map = "map08", level = "insane", mode = "pve" }), nil)
		t.eq(RaidPick.fromClient({ map = "map08", level = "easy", mode = "coop" }), nil)
		t.eq(RaidPick.fromClient({ map = string.rep("x", 41), level = "easy", mode = "pve" }), nil)
		local pick = RaidPick.fromClient({ map = "map08", level = "easy", mode = "pve", extra = true })
		t.eq(pick and pick.map, "map08")
	end)

	t.test("kiểm lựa chọn: map có thật và hiện được, mức có, PvP còn khóa", function()
		t.eq(RaidPick.validate(CATALOG, { map = "map08", level = "easy", mode = "pve" }, false), true)
		t.eq(select(2, RaidPick.validate(CATALOG, { map = "nope", level = "easy", mode = "pve" }, true)), "map")
		t.eq(
			select(2, RaidPick.validate(CATALOG, { map = "test", level = "hard", mode = "pve" }, false)),
			"map",
			"map thử ở game chính"
		)
		t.eq(RaidPick.validate(CATALOG, { map = "test", level = "hard", mode = "pve" }, true), true)
		t.eq(select(2, RaidPick.validate(CATALOG, { map = "map08", level = "hard", mode = "pve" }, true)), "level")
		t.eq(select(2, RaidPick.validate(CATALOG, { map = "map08", level = "easy", mode = "pvp" }, true)), "locked")
	end)

	t.test("luật và số người tối đa theo map và mức độ", function()
		t.eq(RaidPick.maxSquad(CATALOG, { map = "map08", level = "easy", mode = "pve" }), 2)
		t.eq(RaidPick.maxSquad(CATALOG, { map = "test", level = "hard", mode = "pve" }), 3)
		t.eq(RaidPick.maxSquad(CATALOG, { map = "nope", level = "easy", mode = "pve" }), 1)
		local rules = RaidPick.rules(CATALOG, { map = "map08", level = "easy", mode = "pve" })
		t.eq(rules and rules.valueCap, 12000)
		t.eq(rules and rules.valueFloor, nil, "map dễ chỉ có trần")
	end)
end
