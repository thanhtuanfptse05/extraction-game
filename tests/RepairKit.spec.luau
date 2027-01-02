--!strict
-- Đồ sửa giáp (D-019, phiếu GĐ1.2 mục 8): chọn đồ sửa, sửa đúng món, điểm thừa ở lại để dùng tiếp
-- (Tuán chọn 2026-12-19), không dùng được thì không mất gì, điểm còn lại sống qua lưu hồ sơ và hoàn giao dịch.
local serde = require("@lune/serde")

local Config = require("../src/Shared/Config/Combat")
local Inventory = require("../src/Shared/Core/Inventory")
local Items = require("../src/Shared/Data/Items")
local Profile = require("../src/Shared/Core/Profile")
local RepairKit = require("../src/Shared/Core/RepairKit")
local Transaction = require("../src/Shared/Core/Transaction")

local defs = Items.byId
local tuning = Config.armor
local BASE = 6

local function viaJson(value: any): any
	return serde.decode("json", serde.encode("json", value))
end

local function near(a: number?, b: number): boolean
	return a ~= nil and math.abs(a - b) < 0.011
end

-- Túi đồ mặc giáp thân cấp `armorTier` còn `durability`, giáp đầu cấp 3 còn nguyên.
local function wearing(armorTier: number, durability: number)
	local inv = Inventory.new()
	local armor = Inventory.newStack(defs[`gear_armor_t{armorTier}`], 1)
	armor.durability = durability
	inv.equipment.armor = armor
	inv.equipment.head = Inventory.newStack(defs.gear_helmet_t3, 1)
	return inv
end

local function kit(tier: number, points: number?)
	local stack = Inventory.newStack(defs[`gear_repair_armor_t{tier}`], 1)
	stack.points = points
	return stack
end

local function problems(inv): { string }
	return Inventory.validate(inv, defs, BASE, 2)
end

return function(t)
	t.test("mọi đồ sửa có cấp, có điểm, có thời gian dùng; sửa đúng loại món", function()
		for tier = 1, 7 do
			for _, target in { "armor", "helmet" } do
				local def = defs[`gear_repair_{target}_t{tier}`]
				t.ok(def ~= nil, `thiếu gear_repair_{target}_t{tier}`)
				local spec = def.repair
				t.ok(spec ~= nil and spec.target == target and spec.points > 0, def.id)
				t.eq(def.rank, tier, def.id)
				t.ok(def.use ~= nil and def.use.duration > 0, `{def.id}: cần use.duration để vào ô dùng nhanh`)
			end
		end
	end)

	t.test("sửa thừa: điểm thừa ở lại trong đồ sửa", function()
		local inv = wearing(4, 55) -- giáp cấp 4 tối đa 65, thiếu 10
		inv.cells[1] = kit(4, 30) -- còn 30 điểm
		local plan, reason = RepairKit.plan(inv, defs.gear_repair_armor_t4, defs, tuning)
		t.ok(plan ~= nil, reason)
		assert(plan, "có kế hoạch")
		t.eq(plan.slot, "armor")
		-- Dùng 10 điểm cho chỗ thiếu 10; độ bền tối đa giảm 1 nên giáp về 64/64.
		t.ok(
			near(plan.repair.durability, 64) and near(plan.repair.maxDurability, 64),
			"đầy tới mức tối đa mới"
		)
		t.ok(near(plan.pointsLeft, 20), `còn {plan.pointsLeft}`)
		local usedUp = RepairKit.apply(inv, plan)
		t.eq(usedUp, false)
		t.ok(near(inv.equipment.armor.durability, plan.repair.durability), "giáp nhận độ bền mới")
		t.ok(near(inv.equipment.armor.maxDurability, 65 - 10 * tuning.repairMaxLoss), "độ bền tối đa giảm")
		t.ok(near(inv.cells[1].points, 20), "đồ sửa còn 20 điểm")
		t.eq(#problems(inv), 0, table.concat(problems(inv), "; "))

		-- Dùng tiếp đồ sửa còn 20 điểm cho lần mòn sau.
		inv.equipment.armor.durability = 30
		local again = RepairKit.plan(inv, defs.gear_repair_armor_t4, defs, tuning)
		assert(again, "dùng tiếp được")
		t.ok(near(again.repair.restored, 20), "dùng hết 20 điểm còn lại")
		t.eq(again.pointsLeft, 0)
		t.eq(RepairKit.apply(inv, again), true, "hết điểm thì đồ sửa mất")
		t.eq(inv.cells[1], nil)
	end)

	t.test(
		"đồ sửa thấp hơn giáp 1 cấp: hồi ít hơn 1/3 cho mỗi điểm, điểm còn lại tính theo điểm đã dùng",
		function()
			local inv = wearing(5, 65) -- giáp cấp 5 tối đa 75, thiếu 10
			inv.cells[1] = kit(4, nil)
			local plan = RepairKit.plan(inv, defs.gear_repair_armor_t4, defs, tuning)
			assert(plan, "sửa được")
			-- Chỗ thiếu 10 cần 15 điểm (mỗi điểm hồi 2/3); phần mất tối đa nhân 4/3.
			t.ok(
				near(plan.repair.maxDurability, 75 - 10 * tuning.repairMaxLoss * 4 / 3),
				"mất tối đa nhiều hơn 1/3"
			)
			t.ok(near(plan.repair.durability, plan.repair.maxDurability), "đầy tới mức tối đa mới")
			t.ok(near(plan.pointsLeft, 55), `còn {plan.pointsLeft}`)
		end
	)

	t.test("không dùng được thì báo lý do và không đổi gì", function()
		local inv = wearing(4, 65) -- còn nguyên
		inv.cells[1] = kit(4, nil)
		local plan, reason = RepairKit.plan(inv, defs.gear_repair_armor_t4, defs, tuning)
		t.eq(plan, nil)
		t.eq(reason, "full")

		local low = wearing(5, 10)
		low.cells[1] = kit(2, nil)
		plan, reason = RepairKit.plan(low, defs.gear_repair_armor_t2, defs, tuning)
		t.eq(plan, nil)
		t.eq(reason, "tier_low", "thấp hơn 3 cấp không sửa được")

		local bare = Inventory.new()
		bare.cells[1] = kit(1, nil)
		plan, reason = RepairKit.plan(bare, defs.gear_repair_armor_t1, defs, tuning)
		t.eq(reason, "no_piece")

		-- Đồ sửa giáp đầu không sửa mũ đặc biệt (mũ có đèn) ở ô đầu.
		local hat = Inventory.new()
		for _, def in Items.list do
			if def.kind == "headgear" and def.durability then
				hat.equipment.head = Inventory.newStack(def, 1)
				break
			end
		end
		if hat.equipment.head then
			hat.equipment.head.durability = 1
			hat.cells[1] = Inventory.newStack(defs.gear_repair_helmet_t7, 1)
			plan, reason = RepairKit.plan(hat, defs.gear_repair_helmet_t7, defs, tuning)
			t.eq(reason, "no_piece")
		end

		local none = wearing(3, 10)
		plan, reason = RepairKit.plan(none, defs.gear_repair_armor_t3, defs, tuning)
		t.eq(reason, "empty", "không có đồ sửa trong balo")
		t.eq(none.equipment.armor.durability, 10)
	end)

	t.test("đồ sửa giáp đầu sửa ô đầu", function()
		local inv = wearing(1, 40)
		inv.equipment.head.durability = 10
		inv.cells[2] = Inventory.newStack(defs.gear_repair_helmet_t3, 1)
		local plan = RepairKit.plan(inv, defs.gear_repair_helmet_t3, defs, tuning)
		assert(plan, "sửa được")
		t.eq(plan.slot, "head")
		t.eq(plan.kitPlace, "cell")
		t.eq(plan.kitKey, 2)
	end)

	t.test("có nhiều đồ sửa cùng loại: dùng cái còn ít điểm nhất trước", function()
		local inv = wearing(3, 10)
		inv.cells[1] = kit(3, nil)
		inv.cells[4] = kit(3, 5)
		inv.cells[6] = kit(3, 12)
		local plan = RepairKit.plan(inv, defs.gear_repair_armor_t3, defs, tuning)
		assert(plan, "sửa được")
		t.eq(plan.kitKey, 4)
		t.eq(plan.pointsLeft, 0)
		-- uid cho trước thì chỉ dùng đúng món đó.
		local fixed = RepairKit.plan(inv, defs.gear_repair_armor_t3, defs, tuning, inv.cells[6].uid)
		assert(fixed, "sửa được")
		t.eq(fixed.kitKey, 6)
	end)

	t.test(
		"đồ sửa trong ngăn dùng nhanh (hợp đồng v5): chọn được, hết điểm thì ngăn trống",
		function()
			local inv = wearing(4, 60)
			inv.quick[2] = kit(4, 5)
			local plan = RepairKit.plan(inv, defs.gear_repair_armor_t4, defs, tuning)
			assert(plan, "sửa được")
			t.eq(plan.kitPlace, "quick")
			t.eq(plan.kitKey, 2)
			t.eq(plan.pointsLeft, 0)
			t.eq(RepairKit.apply(inv, plan), true)
			t.eq(inv.quick[2], nil, "đồ sửa hết điểm rời ngăn")
			t.eq(#problems(inv), 0)
			-- Cùng điểm: ô balo trước ngăn. Ít điểm hơn thì ngăn vẫn được chọn trước.
			local both = wearing(4, 60)
			both.cells[3] = kit(4, 8)
			both.quick[1] = kit(4, 8)
			local first = RepairKit.plan(both, defs.gear_repair_armor_t4, defs, tuning)
			assert(first, "sửa được")
			t.eq(first.kitPlace, "cell")
			both.quick[1].points = 4
			local second = RepairKit.plan(both, defs.gear_repair_armor_t4, defs, tuning)
			assert(second, "sửa được")
			t.eq(second.kitPlace, "quick")
			-- uid của món trong ngăn (phím dùng nhanh của ngăn đó) thì dùng đúng món đó dù balo có cái ít điểm hơn.
			both.cells[3].points = 2
			local chosen = RepairKit.plan(both, defs.gear_repair_armor_t4, defs, tuning, both.quick[1].uid)
			assert(chosen, "sửa được")
			t.eq(chosen.kitPlace, "quick")
			t.eq(chosen.kitKey, 1)
		end
	)

	t.test("điểm sửa sai bị validate bắt", function()
		local inv = wearing(3, 10)
		inv.cells[1] = kit(3, defs.gear_repair_armor_t3.repair.points + 1)
		t.ok(#problems(inv) > 0, "quá số điểm của đồ sửa")
		inv.cells[1] = kit(3, 0)
		t.ok(#problems(inv) > 0, "0 điểm thì đồ sửa phải mất")
		inv.cells[1] = Inventory.newStack(defs.ammo_rifle_t1, 10)
		inv.cells[1].points = 3
		t.ok(#problems(inv) > 0, "món không phải đồ sửa không có điểm")
	end)

	t.test("điểm còn lại sống qua lưu rồi nạp hồ sơ", function()
		local inv = wearing(3, 10)
		inv.cells[3] = kit(3, 7.5)
		local back, orphans = Profile.unpackInventory(viaJson(Profile.packInventory(inv)), defs)
		t.eq(#orphans, 0)
		t.eq(back.cells[3].points, 7.5)
		t.eq(back.cells[3].uid, inv.cells[3].uid)
	end)

	t.test("giao dịch sửa bị hủy: giáp và điểm đồ sửa trả về như cũ", function()
		local inv = wearing(4, 20)
		inv.cells[1] = kit(4, 25)
		local plan = RepairKit.plan(inv, defs.gear_repair_armor_t4, defs, tuning)
		assert(plan, "sửa được")
		local outcome = Transaction.run({
			reason = "sửa giáp",
			places = { { name = "body", kind = "inventory", ref = inv } },
			apply = function(): (boolean, string?)
				RepairKit.apply(inv, plan)
				return false, "bị ngắt"
			end,
		})
		t.eq(outcome, "aborted")
		t.eq(inv.equipment.armor.durability, 20)
		t.eq(inv.equipment.armor.maxDurability, 65)
		t.eq(inv.cells[1].points, 25)
	end)

	t.test("giao dịch sửa xong: đồ sửa hết điểm được khai báo mất đi", function()
		local inv = wearing(4, 20)
		inv.cells[1] = kit(4, 10)
		local plan = RepairKit.plan(inv, defs.gear_repair_armor_t4, defs, tuning)
		assert(plan, "sửa được")
		local outcome, why = Transaction.run({
			reason = "sửa giáp",
			places = { { name = "body", kind = "inventory", ref = inv } },
			validate = function(): { string }
				return problems(inv)
			end,
			apply = function(tx): (boolean, string?)
				if RepairKit.apply(inv, plan) then
					tx:destroy("gear_repair_armor_t4", 1, "đồ sửa giáp hết điểm")
				end
				return true
			end,
		})
		t.eq(outcome, "ok", why)
		t.eq(inv.cells[1], nil)
		t.ok(near(inv.equipment.armor.durability, 30), "hồi đúng 10 điểm")
	end)
end
