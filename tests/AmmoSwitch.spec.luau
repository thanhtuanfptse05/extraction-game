--!strict
-- Đổi cấp đạn và thay đạn đúng cấp (D-020, D-054, phiếu GĐ1.2 mục 9).
local CombatMath = require("../src/Shared/Util/CombatMath")
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Types = require("../src/Shared/Contracts/Types")

local function stack(id: string, count: number): Types.Stack
	return { uid = id .. ":" .. count, id = id, count = count }
end

local function counter(map: { [string]: number }): (string) -> number
	return function(id: string): number
		return map[id] or 0
	end
end

return function(t)
	t.test("món chọn được: đúng loại đạn, mỗi món một lần, xếp theo cấp", function()
		local cells = {
			[1] = stack("ammo_rifle_t4", 30),
			[2] = stack("ammo_pistol_t1", 30),
			[3] = stack("ammo_rifle_t2", 10),
			[4] = stack("ammo_rifle_t4", 5),
			[5] = stack("med_bandage", 1),
		}
		local options = CombatMath.ammoOptions(cells, Items.byId, "rifle", nil, 0)
		t.eq(#options, 2)
		t.eq(options[1].id, "ammo_rifle_t2")
		t.eq(options[2].id, "ammo_rifle_t4")
		t.eq(options[2].tier, 4)
	end)

	t.test("món chọn được: có cả món đang nằm trong băng dù balo đã hết", function()
		local cells = { [1] = stack("ammo_rifle_t3", 30) }
		local options = CombatMath.ammoOptions(cells, Items.byId, "rifle", "ammo_rifle_t6", 12)
		t.eq(#options, 2)
		t.eq(options[2].id, "ammo_rifle_t6")
		local empty = CombatMath.ammoOptions(cells, Items.byId, "rifle", "ammo_rifle_t6", 0)
		t.eq(#empty, 1, "băng rỗng thì món cũ trong băng không còn để chọn")
	end)

	t.test("món chọn được: có cả đạn trong ngăn dùng nhanh (hợp đồng v5)", function()
		local inv = Inventory.new()
		inv.cells[1] = stack("ammo_rifle_t2", 30)
		inv.quick[1] = stack("ammo_rifle_t5", 20)
		inv.quick[2] = stack("med_bandage", 1)
		local options = CombatMath.ammoOptions(Inventory.carried(inv), Items.byId, "rifle", nil, 0)
		t.eq(#options, 2)
		t.eq(options[2].id, "ammo_rifle_t5")
		-- Thay đạn lấy được đạn chỉ có trong ngăn.
		t.eq(Inventory.countOf(inv, "ammo_rifle_t5"), 20)
		t.eq(Inventory.consume(inv, "ammo_rifle_t5", 30), 20)
		t.eq(inv.quick[1], nil)
	end)

	t.test("chọn thẳng một cấp (kéo nút thay đạn trên điện thoại)", function()
		local options = { { id = "ammo_rifle_t2", tier = 2 }, { id = "ammo_rifle_t5", tier = 5 } }
		t.eq(CombatMath.pickTier(options, 5), "ammo_rifle_t5")
		t.eq(CombatMath.pickTier(options, 3), nil)
	end)

	t.test("thay đạn: băng còn đạn cùng cấp thì nạp thêm cho đầy", function()
		local plan = CombatMath.reloadPlan(30, 12, "ammo_rifle_t2", nil, nil, counter({ ammo_rifle_t2 = 100 }))
		assert(plan, "phải có kế hoạch thay đạn")
		t.eq(plan.ammo, "ammo_rifle_t2")
		t.eq(plan.unload, 0)
		t.eq(plan.load, 18)
	end)

	t.test("thay đạn: chọn cấp khác thì trả hết đạn cũ rồi nạp đầy cấp mới", function()
		local plan = CombatMath.reloadPlan(
			30,
			12,
			"ammo_rifle_t2",
			"ammo_rifle_t5",
			nil,
			counter({ ammo_rifle_t2 = 40, ammo_rifle_t5 = 100 })
		)
		assert(plan, "phải có kế hoạch thay đạn")
		t.eq(plan.ammo, "ammo_rifle_t5")
		t.eq(plan.unload, 12)
		t.eq(plan.load, 30)
	end)

	t.test("thay đạn: băng đầy nhưng chọn cấp khác vẫn thay được", function()
		local plan =
			CombatMath.reloadPlan(30, 30, "ammo_rifle_t2", "ammo_rifle_t5", nil, counter({ ammo_rifle_t5 = 7 }))
		assert(plan, "phải có kế hoạch thay đạn")
		t.eq(plan.unload, 30)
		t.eq(plan.load, 7, "chỉ còn 7 viên cấp mới thì nạp 7")
	end)

	t.test("thay đạn: băng đầy cùng cấp thì không cần thay", function()
		t.eq(CombatMath.reloadPlan(30, 30, "ammo_rifle_t2", nil, nil, counter({ ammo_rifle_t2 = 50 })), nil)
		t.eq(CombatMath.reloadPlan(30, 30, "ammo_rifle_t2", "ammo_rifle_t2", nil, counter({ ammo_rifle_t2 = 50 })), nil)
	end)

	t.test("thay đạn: cấp đã chọn hết trong balo thì nạp thêm cấp đang trong băng", function()
		local plan = CombatMath.reloadPlan(
			30,
			10,
			"ammo_rifle_t2",
			"ammo_rifle_t5",
			"ammo_rifle_t2",
			counter({ ammo_rifle_t2 = 50 })
		)
		assert(plan, "phải có kế hoạch thay đạn")
		t.eq(plan.ammo, "ammo_rifle_t2")
		t.eq(plan.unload, 0)
		t.eq(plan.load, 20)
	end)

	t.test(
		"thay đạn: cấp trong băng và cấp đã chọn đều hết thì nạp món cùng loại còn lại",
		function()
			local plan =
				CombatMath.reloadPlan(30, 10, "ammo_rifle_t2", nil, "ammo_rifle_t1", counter({ ammo_rifle_t1 = 50 }))
			assert(plan, "phải có kế hoạch thay đạn")
			t.eq(plan.ammo, "ammo_rifle_t1")
			t.eq(plan.unload, 10)
			t.eq(plan.load, 30)
		end
	)

	t.test(
		"thay đạn: băng rỗng thì nạp món đã chọn, không có thì món cùng loại còn lại",
		function()
			local plan =
				CombatMath.reloadPlan(30, 0, "ammo_rifle_t2", nil, "ammo_rifle_t3", counter({ ammo_rifle_t3 = 9 }))
			assert(plan, "phải có kế hoạch thay đạn")
			t.eq(plan.ammo, "ammo_rifle_t3")
			t.eq(plan.unload, 0, "băng rỗng không có gì để trả")
			t.eq(plan.load, 9)
			t.eq(CombatMath.reloadPlan(30, 0, nil, nil, nil, counter({})), nil, "hết đạn thì không thay")
		end
	)

	t.test(
		"số viên còn lại ghi theo món mà lần thay tới sẽ nạp (bản vẽ GĐ1.6-4a khung 5)",
		function()
			local bag = counter({ ammo_rifle_t3 = 60, ammo_rifle_t4 = 120, ammo_rifle_t5 = 30 })
			t.eq(CombatMath.nextLoad(24, "ammo_rifle_t4", "ammo_rifle_t5", "ammo_rifle_t3", bag), "ammo_rifle_t5")
			t.eq(
				CombatMath.nextLoad(24, "ammo_rifle_t4", nil, "ammo_rifle_t3", bag),
				"ammo_rifle_t4",
				"chưa chọn: cấp trong băng"
			)
			local noPick = counter({ ammo_rifle_t3 = 60, ammo_rifle_t4 = 5 })
			t.eq(
				CombatMath.nextLoad(24, "ammo_rifle_t4", "ammo_rifle_t5", "ammo_rifle_t3", noPick),
				"ammo_rifle_t4",
				"cấp đã chọn hết trong balo: cấp trong băng"
			)
			t.eq(
				CombatMath.nextLoad(0, "ammo_rifle_t4", nil, "ammo_rifle_t3", counter({ ammo_rifle_t3 = 1 })),
				"ammo_rifle_t3",
				"băng rỗng: món cùng loại còn lại"
			)
			t.eq(CombatMath.nextLoad(30, "ammo_rifle_t4", nil, nil, counter({})), nil, "balo hết đạn cùng loại")
		end
	)
end
