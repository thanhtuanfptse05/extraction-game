--!strict
-- Rút, chết, tổng kết (A7, D-010).
local Format = require("../src/Shared/Localization/Format")
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Kit = require("../src/Shared/Data/Kit")
local Raid = require("../src/Shared/Util/Raid")

local POINTS = { { x = 170, z = -170 }, { x = -170, z = 170 } }

return function(t)
	t.test("trong vòng rút bán kính 6 stud", function()
		t.eq(Raid.insideAny(170, -170, POINTS, 6), 1)
		t.eq(Raid.insideAny(-166, 170, POINTS, 6), 2)
		t.eq(Raid.insideAny(176, -170, POINTS, 6), 1) -- ngay mép
		t.eq(Raid.insideAny(176.1, -170, POINTS, 6), nil)
		t.eq(Raid.insideAny(0, 0, POINTS, 6), nil)
	end)

	t.test("đứng đủ 10 giây thì rút, ra khỏi vòng thì đếm lại", function()
		local waited: number? = nil
		local done = false
		for _ = 1, 50 do
			waited, done = Raid.stepExtract(waited, true, 0.1, 10)
		end
		t.ok(not done, "mới 5 giây")
		waited, done = Raid.stepExtract(waited, false, 0.1, 10)
		t.eq(waited, nil)
		t.ok(not done)
		for i = 1, 100 do
			waited, done = Raid.stepExtract(waited, true, 0.1, 10)
			if done then
				t.ok(i >= 99, `rút sớm ở nhịp {i}`)
				break
			end
		end
		t.ok(done, "phải rút sau 10 giây")
	end)

	t.test("chết mất hết đồ trừ dao", function()
		local inv = Inventory.fromKit(Kit, Items.byId, 6, function(): number?
			return nil
		end)
		t.ok(inv.equipment.melee ~= nil, "bộ đồ mẫu có dao")
		local knife = inv.equipment.melee and inv.equipment.melee.id
		local safeAmmo = Inventory.newStack(Items.byId.ammo_rifle_sample, 50)
		inv.safe[1] = safeAmmo
		inv.quick[1] = Inventory.newStack(Items.byId.med_bandage, 1)
		local lost = Raid.loseOnDeath(inv)
		t.ok(lost > 0)
		t.eq(inv.equipment.melee and inv.equipment.melee.id, knife)
		t.eq(next(inv.cells), nil)
		t.eq(next(inv.quick), nil)
		t.eq(inv.safe[1], safeAmmo, "ô an toàn giữ nguyên khi chết (D-012)")
		for slot in inv.equipment do
			t.eq(slot, "melee")
		end
		t.eq(#Inventory.validate(inv, Items.byId, 6), 0)
	end)

	t.test("chết rồi nhận lại bộ đồ mẫu: không có dao thứ hai, đủ súng và balo", function()
		local noMag = function(): number?
			return nil
		end
		local inv = Inventory.fromKit(Kit, Items.byId, 6, noMag)
		local knife = inv.equipment.melee and inv.equipment.melee.uid
		Raid.loseOnDeath(inv)
		local added = Inventory.addKit(inv, Kit, Items.byId, 6, noMag)
		t.eq(added.wpn_knife, nil, "ô cận chiến đã có dao thì không phát thêm")
		t.eq(inv.equipment.melee and inv.equipment.melee.uid, knife)
		t.eq(Inventory.totals(inv).wpn_knife, 1)
		t.ok(inv.equipment.gun1 ~= nil and inv.equipment.backpack ~= nil)
		t.eq(#Inventory.validate(inv, Items.byId, 6), 0)
	end)

	t.test("tổng kết: chết thì giá trị 0, rút thì giữ", function()
		local alive = Raid.summary("extracted", 3, 872.6, 1240)
		t.eq(alive.value, 1240)
		t.eq(alive.kills, 3)
		t.eq(alive.duration, 872)
		local dead = Raid.summary("dead", 2, 100, 1240)
		t.eq(dead.value, 0)
		t.eq(dead.kills, 2)
	end)

	t.test("đồng hồ phút giây", function()
		local m, s = Raid.clock(872.9)
		t.eq(m, 14)
		t.eq(s, 32)
		m, s = Raid.clock(-5)
		t.eq(m, 0)
		t.eq(s, 0)
	end)

	t.test("số có đúng một chữ số thập phân", function()
		t.eq(Format.fixed(6.4, 1, "vi"), "6,4")
		t.eq(Format.fixed(6, 1, "vi"), "6,0")
		t.eq(Format.fixed(6.96, 1, "en"), "7.0")
		t.eq(Format.fixed(1234.5, 1, "en"), "1,234.5")
		t.eq(Format.fixed(0.04, 1, "en"), "0.0")
	end)
	t.test("tổng kết chỉ tính đồ kiếm thêm, đồ mang vào không tính", function()
		local defs = {
			a = { id = "a", kind = "loot", nameKey = "x", weight = 1, value = 10, stack = 10 },
			b = { id = "b", kind = "loot", nameKey = "x", weight = 1, value = 3, stack = 10 },
		} :: any
		local start = { a = 2, b = 5 }
		-- Rút tay trắng với đúng bộ đồ mang vào: 0.
		t.eq(Raid.gainValue({ a = 2, b = 5 }, start, defs), 0)
		-- Dùng hết b, nhặt thêm 3 a: chỉ tính 3 a, không trừ b đã dùng.
		t.eq(Raid.gainValue({ a = 5 }, start, defs), 30)
		-- Đồ mới hoàn toàn tính đủ; id lạ bỏ qua.
		t.eq(Raid.gainValue({ a = 2, b = 7, khong_co = 4 }, start, defs), 6)
	end)
end
