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
	backpack = "gear_backpack_bl5",
	gun1 = "wpn_m4a1",
	gun2 = "wpn_glock_17",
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
		t.eq(anchors(GearVisual.plan({ gun2 = "wpn_m4a1" }, "melee")), "gun2>back_gun_2")
	end)

	t.test("túi đeo ngực không hiện trên người (D-087)", function()
		local withRig = table.clone(FULL)
		withRig.rig = "gear_rig_sample"
		t.eq(anchors(GearVisual.plan(withRig, "gun1")), "armor>body,head>head,backpack>back,gun2>back_gun_2")
	end)

	local rule = Config.backGun
	-- Súng dài 5,4 stud: thân dày 0,26, tay kéo thò phải 0,1, thước ngắm cao hơn thân 0,2, băng đạn thò xuống.
	local RIFLE = GearVisual.gunBox({
		{ low = { -0.13, 0.1, -1.5 }, high = { 0.13, 0.6, 1.4 } },
		{ low = { -0.05, 0.3, -4 }, high = { 0.05, 0.5, -1 } },
		{ low = { 0.13, 0.4, -0.6 }, high = { 0.23, 0.5, -0.4 } },
		{ low = { -0.05, 0.6, -0.5 }, high = { 0.05, 0.8, -0.3 } },
		{ low = { -0.06, -1, -1 }, high = { 0.06, 0.2, -0.5 } },
	}, rule.longPart)

	-- Một điểm của súng (hệ Grip) nằm ở đâu trong UpperTorso.
	local function place(pose: GearVisual.Pose, point: { number }): { number }
		local out = {}
		for axis = 1, 3 do
			out[axis] = pose.pos[axis]
				+ pose.right[axis] * point[1]
				+ pose.up[axis] * point[2]
				+ pose.back[axis] * point[3]
		end
		return out
	end
	local function near(a: number, b: number): boolean
		return math.abs(a - b) < 1e-6
	end

	t.test(
		"khung thân súng bỏ qua tay kéo, thước ngắm, băng đạn nhưng giữ đủ chiều dài",
		function()
			t.eq(RIFLE.left, -0.13)
			t.eq(RIFLE.right, 0.13)
			t.eq(RIFLE.top, 0.6)
			t.eq(RIFLE.front, -4)
			t.eq(RIFLE.back, 1.4)
			-- Súng ngắn không có bộ phận dài: lấy cả khẩu.
			t.eq(GearVisual.gunBox({ { low = { -0.1, -0.3, -1 }, high = { 0.1, 0.5, 0 } } }, rule.longPart).right, 0.1)
		end
	)

	t.test("không balo: hai súng chéo nhau, nòng chúc xuống, mặt súng ép vào lưng không hở", function()
		for _, side in { 1, -1 } do
			local pose = GearVisual.across(rule, RIFLE, side, 0.5)
			local face = if side > 0 then RIFLE.left else RIFLE.right
			local muzzle, stock = place(pose, { face, 0, RIFLE.front }), place(pose, { face, 0, RIFLE.back })
			t.ok(
				near(muzzle[3], 0.5 - rule.press) and near(stock[3], 0.5 - rule.press),
				"chạm lưng suốt chiều dài"
			)
			t.ok(muzzle[2] < stock[2], "nòng ở dưới")
			t.ok(stock[1] * side > 0, "báng về phía vai của ô súng đó")
			t.ok(
				place(pose, { if side > 0 then RIFLE.right else RIFLE.left, 0, 0 })[3] > 0.5,
				"thân súng ở ngoài lưng"
			)
		end
		-- Khẩu thứ hai lún nửa bề dày vào khẩu thứ nhất.
		t.ok(near(GearVisual.stacked(rule, RIFLE), (RIFLE.right - RIFLE.left) / 2))
	end)

	t.test(
		"có balo: súng kẹp sát hai bên túi, lưng súng áp vào người, băng đạn quay ra sau",
		function()
			for _, side in { 1, -1 } do
				local pose = GearVisual.beside(rule, RIFLE, side, 0.8, 0.6)
				local inner = if side > 0 then RIFLE.left else RIFLE.right
				local point = place(pose, { inner, RIFLE.top, 0 })
				t.ok(near(point[1], side * (0.8 - rule.tuck)), "chạm hông túi")
				t.ok(near(point[3], 0.6 - rule.press), "chạm lưng")
				t.ok(place(pose, { 0, -1, -0.7 })[3] > 0.6, "băng đạn ra sau")
			end
		end
	)

	t.test("súng dài quá thì nâng lên, nòng không chạm đất", function()
		local long = { left = -0.1, right = 0.1, top = 0.5, front = -5.5, back = 1.3 }
		local pose = GearVisual.beside(rule, long, 1, 0.8, 0.5)
		t.ok(near(place(pose, { 0, 0, long.front })[2], rule.floor))
	end)

	t.test(
		"ngồi xổm, ngồi ghế: súng dài được nâng cho nòng khỏi cắm đất, súng ngắn giữ nguyên",
		function()
			local pose = GearVisual.beside(rule, RIFLE, 1, 0.8, 0.5)
			for _, drop in { rule.crouch, rule.sit } do
				local lift = GearVisual.lift(rule, pose, RIFLE, drop)
				t.ok(lift > 0)
				t.ok(near(place(pose, { 0, 0, RIFLE.front })[2] + lift, rule.floor + drop))
				-- Bắt chéo thì mép trên của nòng mới là chỗ thấp nhất.
				for _, side in { 1, -1 } do
					local leaning = GearVisual.across(rule, RIFLE, side, 0.5)
					local raised = GearVisual.lift(rule, leaning, RIFLE, drop)
					local low = place(leaning, { 0, RIFLE.top, RIFLE.front })[2] + raised
					t.ok(low >= rule.floor + drop - 1e-6)
				end
			end
			local pistol = { left = -0.1, right = 0.1, top = 0.5, front = -1.2, back = 0.2 }
			t.eq(GearVisual.lift(rule, GearVisual.beside(rule, pistol, 1, 0.8, 0.5), pistol, rule.sit), 0)
		end
	)

	t.test("đổi phụ kiện trên súng sau lưng thì dựng lại", function()
		local a = GearVisual.plan(FULL, nil, { gun1 = "kinh=holo" })
		t.ok(GearVisual.same(a, GearVisual.plan(FULL, nil, { gun1 = "kinh=holo" })))
		t.ok(not GearVisual.same(a, GearVisual.plan(FULL, nil, {})))
	end)

	t.test("so hai danh sách để chỉ dựng lại khi đồ đổi", function()
		local a = GearVisual.plan(FULL, "gun1")
		t.ok(GearVisual.same(a, GearVisual.plan(FULL, "gun1")))
		t.ok(not GearVisual.same(a, GearVisual.plan(FULL, "gun2")))
	end)
end
