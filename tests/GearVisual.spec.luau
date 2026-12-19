--!strict
-- Đồ hiện trên nhân vật (GĐ1.5; D-019, D-026).
local Config = require("../src/Shared/Config/GearVisual")
local GearVisual = require("../src/Shared/Util/GearVisual")

local function anchors(pieces: { GearVisual.Piece }): string
	local list = {}
	for _, piece in pieces do
		table.insert(list, `{piece.slot}>{piece.anchor}`)
	end
	return table.concat(list, ",")
end

local FULL = {
	armor = "gear_armor_c3",
	head = "gear_helmet_c2",
	backpack = "gear_backpack_sample",
	gun1 = "wpn_rifle_sample",
	gun2 = "wpn_pistol_sample",
	melee = "wpn_knife",
}

return function(t)
	t.test("cầm súng 1: giáp, đầu, balo hiện; súng 2 đeo sau lưng; dao không hiện", function()
		t.eq(anchors(GearVisual.plan(FULL, "gun1")), "armor>body,head>head,backpack>back,gun2>back_gun_2")
	end)

	t.test("cầm súng 2: súng 1 đeo sau lưng", function()
		t.eq(anchors(GearVisual.plan(FULL, "gun2")), "armor>body,head>head,backpack>back,gun1>back_gun_1")
	end)

	t.test("cầm dao, đèn pin hay tay không: cả hai súng đeo sau lưng, mỗi ô súng một chỗ", function()
		t.eq(
			anchors(GearVisual.plan(FULL, "melee")),
			"armor>body,head>head,backpack>back,gun1>back_gun_1,gun2>back_gun_2"
		)
		t.eq(anchors(GearVisual.plan(FULL, nil)), "armor>body,head>head,backpack>back,gun1>back_gun_1,gun2>back_gun_2")
	end)

	t.test("ô trống thì không hiện gì; chỉ có dao thì không hiện gì", function()
		t.eq(#GearVisual.plan({}, nil), 0)
		t.eq(#GearVisual.plan({ melee = "wpn_knife" }, nil), 0)
		t.eq(anchors(GearVisual.plan({ gun2 = "wpn_rifle_sample" }, "melee")), "gun2>back_gun_2")
	end)

	t.test("balo to dần theo sức mang thêm, nhìn là biết to hay nhỏ", function()
		local sizes = Config.backpack
		local small = GearVisual.backpackSize(sizes.smallCapacity, sizes)
		local large = GearVisual.backpackSize(sizes.largeCapacity, sizes)
		local mid = GearVisual.backpackSize((sizes.smallCapacity + sizes.largeCapacity) / 2, sizes)
		t.eq(small.y, sizes.small.y)
		t.eq(large.y, sizes.large.y)
		t.ok(mid.y > small.y and mid.y < large.y)
		t.eq(GearVisual.backpackSize(0, sizes).y, sizes.small.y)
		t.eq(GearVisual.backpackSize(1000, sizes).y, sizes.large.y)
	end)

	t.test("súng sau lưng đẩy ra sau theo độ dày balo", function()
		local base = Config.backPoints.gun1
		t.eq(GearVisual.backPoint(base, 0).z, base.z)
		t.eq(GearVisual.backPoint(base, 1.3).z, base.z + 1.3)
		t.eq(GearVisual.backPoint(base, 1.3).tilt, base.tilt)
	end)

	t.test("so hai danh sách để chỉ dựng lại khi đồ đổi", function()
		local a = GearVisual.plan(FULL, "gun1")
		t.ok(GearVisual.same(a, GearVisual.plan(FULL, "gun1")))
		t.ok(not GearVisual.same(a, GearVisual.plan(FULL, "gun2")))
	end)
end
