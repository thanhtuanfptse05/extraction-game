--!strict
-- Phép tính của sáu nhóm súng (D-022, phiếu GĐ1.3): giảm theo cự ly, chế độ bắn, cầm súng lên,
-- đổi cấp đạn, xuyên nhiều mục tiêu.
local CombatMath = require("../src/Shared/Util/CombatMath")

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-9
end

return function(t)
	local falloff = { start = 40, stop = 90, minMul = 0.6 }

	t.test("giảm theo cự ly: đủ sát thương trong tầm hiệu quả", function()
		t.eq(CombatMath.falloff(0, falloff), 1)
		t.eq(CombatMath.falloff(40, falloff), 1)
	end)

	t.test("giảm theo cự ly: giảm đều tới mức thấp nhất rồi giữ", function()
		t.ok(near(CombatMath.falloff(65, falloff), 0.8))
		t.eq(CombatMath.falloff(90, falloff), 0.6)
		t.eq(CombatMath.falloff(400, falloff), 0.6)
		local last = 1
		for d = 40, 100, 5 do
			local mul = CombatMath.falloff(d, falloff)
			t.ok(mul <= last, `không tăng lại ở {d} stud`)
			last = mul
		end
	end)

	t.test("giảm theo cự ly: không có bảng thì không giảm", function()
		t.eq(CombatMath.falloff(1000, nil), 1)
	end)

	t.test("giảm theo cự ly: bảng lỗi (stop <= start) không chia cho 0", function()
		t.eq(CombatMath.falloff(50, { start = 50, stop = 50, minMul = 0.5 }), 1)
		t.eq(CombatMath.falloff(51, { start = 50, stop = 50, minMul = 0.5 }), 0.5)
	end)

	t.test("đổi chế độ bắn đi một vòng", function()
		local modes: { CombatMath.FireMode } = { "auto", "semi" }
		t.eq(CombatMath.nextFireMode(modes, "auto"), "semi")
		t.eq(CombatMath.nextFireMode(modes, "semi"), "auto")
		t.eq(CombatMath.nextFireMode(modes, nil), "auto")
		t.eq(
			CombatMath.nextFireMode(modes, "burst"),
			"auto",
			"chế độ khẩu không có thì về chế độ đầu"
		)
		t.eq(CombatMath.nextFireMode({ "semi" }, "semi"), "semi", "khẩu một chế độ thì giữ nguyên")
		t.eq(CombatMath.nextFireMode({}, nil), nil)
	end)

	t.test("số viên mỗi lần bấm cò", function()
		t.eq(CombatMath.shotsPerPull("semi", nil), 1)
		t.eq(CombatMath.shotsPerPull("burst", 3), 3)
		t.eq(CombatMath.shotsPerPull("burst", nil), 3)
		t.eq(CombatMath.shotsPerPull("burst", 0), 1)
		t.eq(CombatMath.shotsPerPull("auto", nil), math.huge)
	end)

	t.test("cầm súng lên: chưa xong thì chưa bắn được", function()
		local ends = CombatMath.drawEnds(10, 0.6)
		t.eq(ends, 10.6)
		t.ok(not CombatMath.drawn(10.3, ends))
		t.ok(CombatMath.drawn(10.6, ends))
		t.ok(CombatMath.drawn(10, nil))
		t.eq(CombatMath.drawEnds(10, nil), 10)
		t.eq(CombatMath.drawEnds(10, -1), 10)
	end)

	t.test("đổi cấp đạn: đi lên từng cấp rồi quay về cấp thấp nhất", function()
		local options = {
			{ id = "ammo_rifle_t4", tier = 4 },
			{ id = "ammo_rifle_t1", tier = 1 },
			{ id = "ammo_rifle_t2", tier = 2 },
		}
		t.eq(CombatMath.nextAmmo(options, "ammo_rifle_t1"), "ammo_rifle_t2")
		t.eq(CombatMath.nextAmmo(options, "ammo_rifle_t2"), "ammo_rifle_t4")
		t.eq(CombatMath.nextAmmo(options, "ammo_rifle_t4"), "ammo_rifle_t1")
		t.eq(CombatMath.nextAmmo(options, nil), "ammo_rifle_t1")
		t.eq(
			CombatMath.nextAmmo(options, "ammo_rifle_t3"),
			"ammo_rifle_t1",
			"món đã hết thì về cấp thấp nhất"
		)
		t.eq(CombatMath.nextAmmo({}, "ammo_rifle_t1"), nil)
		t.eq(CombatMath.nextAmmo({ { id = "a", tier = 3 } }, "a"), "a", "chỉ một món thì giữ nguyên")
	end)

	t.test("đổi cấp đạn: cùng cấp thì xếp theo id, không đổi danh sách gốc", function()
		local options = { { id = "b", tier = 2 }, { id = "a", tier = 2 } }
		local sorted = CombatMath.sortAmmo(options)
		t.eq(sorted[1].id, "a")
		t.eq(options[1].id, "b")
	end)

	t.test("xuyên nhiều mục tiêu: mỗi mục tiêu đi qua giảm sát thương", function()
		t.eq(CombatMath.pierceDamage(80, 0, 0.6), 80)
		t.ok(near(CombatMath.pierceDamage(80, 1, 0.6), 48))
		t.ok(near(CombatMath.pierceDamage(80, 2, 0.6), 28.8))
	end)
end
