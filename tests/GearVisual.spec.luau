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

	t.test("túi đeo ngực không hiện trên người (D-087)", function()
		local withRig = table.clone(FULL)
		withRig.rig = "gear_rig_sample"
		t.eq(anchors(GearVisual.plan(withRig, "gun1")), "armor>body,head>head,backpack>back,gun2>back_gun_2")
	end)

	t.test("súng sau lưng đẩy ra sau theo độ dày balo", function()
		local base = Config.backPoints.gun1
		t.eq(GearVisual.backPoint(base, 0).z, base.z)
		t.eq(GearVisual.backPoint(base, 1.3).z, base.z + 1.3)
		t.eq(GearVisual.backPoint(base, 1.3).tilt, base.tilt)
	end)

	t.test(
		"balo bọc quanh thân: chỉ tính phần nhô ra sau lưng, không tính cả bề dày khung bao",
		function()
			-- Balo 70L của danh mục: khung bao sâu 2,69 stud, tâm cách tâm UpperTorso 0,50 về sau (dây đeo vòng ra trước
			-- ngực), lưng trần ở 0,519. Mặt sau balo ở 0,50 + 1,345 = 1,845, nên nhô ra sau lưng 1,326 stud.
			local depth = GearVisual.packDepth(0.50, 2.69 / 2, 0.519)
			t.ok(math.abs(depth - 1.326) < 1e-6)
			t.ok(depth < 2.69)
			-- Balo nằm trong lưng (khung bao không vượt lưng trần) thì không đẩy.
			t.eq(GearVisual.packDepth(0.1, 0.3, 0.519), 0)
		end
	)

	t.test("so hai danh sách để chỉ dựng lại khi đồ đổi", function()
		local a = GearVisual.plan(FULL, "gun1")
		t.ok(GearVisual.same(a, GearVisual.plan(FULL, "gun1")))
		t.ok(not GearVisual.same(a, GearVisual.plan(FULL, "gun2")))
	end)
end
