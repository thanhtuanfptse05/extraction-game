--!strict
-- Màn túi đồ và lục đồ (GĐ1.1 đợt 2, bản vẽ GĐ1.6 đã duyệt): ô đồ hiện gì, bảng giữa có dòng và nút gì,
-- đoán trước kéo thả có được không mà không đổi túi thật.
local BagView = require("../src/Shared/Util/BagView")
local Combat = require("../src/Shared/Config/Combat")
local Config = require("../src/Shared/Config/Inventory")
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Movement = require("../src/Shared/Config/Movement")
local RepairKit = require("../src/Shared/Util/RepairKit")

local defs = Items.byId
local BASE = 6
local SAFE = 2

local function make(id: string, count: number?)
	return Inventory.newStack(defs[id], count or 1)
end

local function ctxOf(inv, container: { any }?): any
	return { inv = inv, defs = defs, baseCells = BASE, safeCells = SAFE, container = container }
end

local function names(actions): { [string]: any }
	local out = {}
	for _, action in actions do
		out[action.name] = action
	end
	return out
end

return function(t)
	t.test(
		"ô đồ: giáp có số cấp, vạch bậc, độ bền; súng có số viên, không vạch bậc; đạn có số chồng",
		function()
			local armor = make("gear_armor_t4")
			armor.durability = 55
			armor.maxDurability = 60
			local info = BagView.cell(defs.gear_armor_t4, armor)
			t.eq(info.chip, 4)
			t.eq(info.rank, 4)
			t.eq((info.ratio :: any).value, 55)
			t.eq((info.ratio :: any).max, 60)
			t.eq(info.count, nil)

			local gun = make("wpn_rifle_sample")
			gun.mag = 24
			local gunInfo = BagView.cell(defs.wpn_rifle_sample, gun, 30)
			t.eq(gunInfo.chip, nil)
			t.eq(gunInfo.rank, nil, "súng không có vạch bậc (D-020)")
			t.eq((gunInfo.ratio :: any).value, 24)

			local ammo = BagView.cell(defs.ammo_rifle_sample, make("ammo_rifle_sample", 120))
			t.eq(ammo.count, 120)
			t.eq(ammo.chip, 1)

			local bandage = BagView.cell(defs.med_bandage, make("med_bandage"))
			t.eq(bandage.chip, nil, "đồ y tế chỉ có vạch bậc, không có số cấp trên ô")
			t.ok(bandage.rank ~= nil)
			t.eq(bandage.count, nil)
		end
	)

	t.test(
		"bảng giữa: giáp có cấp, độ bền, độ bền tối đa lúc mới, trọng lượng, giá trị",
		function()
			local armor = make("gear_armor_t4")
			armor.durability = 55
			armor.maxDurability = 60
			local rows = BagView.rows(defs.gear_armor_t4, armor)
			local kinds = {}
			for _, row in rows do
				kinds[row.kind] = row
			end
			t.eq(kinds.tier.value, 4)
			t.eq(kinds.durability.value, 55)
			t.eq(kinds.durability.max, 60)
			t.eq(kinds.maxDurability.value, 60)
			t.eq(kinds.maxDurability.max, defs.gear_armor_t4.durability)
			t.eq(kinds.weight.value, defs.gear_armor_t4.weight)
			t.eq(kinds.value.value, defs.gear_armor_t4.value)
			t.eq(kinds.rank, nil)

			local med = BagView.rows(defs.med_bandage, make("med_bandage"))
			local medKinds = {}
			for _, row in med do
				medKinds[row.kind] = row
			end
			t.ok(medKinds.rank ~= nil, "đồ y tế ghi Bậc, không ghi Cấp")
			t.ok(medKinds.useTime ~= nil)
		end
	)

	t.test("mức trọng lượng bốn mức theo Config/Movement", function()
		local tiers = Movement.tiers
		t.eq(BagView.weight(10, 45, tiers).level, 1)
		t.eq(BagView.weight(31.4, 45, tiers).level, 2)
		t.eq(BagView.weight(40.2, 45, tiers).level, 3)
		t.eq(BagView.weight(45, 45, tiers).level, 3, "đúng bằng sức mang vẫn là Nặng")
		local over = BagView.weight(52, 45, tiers)
		t.eq(over.level, 4)
		t.eq(over.fraction, 1)
		t.eq(over.key, "hud.weight_tier.overloaded")
	end)

	t.test("đoán kéo thả không đổi túi thật", function()
		local inv = Inventory.new()
		inv.cells[1] = make("gear_armor_t2")
		inv.cells[2] = make("ammo_rifle_sample", 50)
		local before = Inventory.totals(inv)
		local ctx = ctxOf(inv)
		t.ok(BagView.canMove(ctx, "cell", 1, "equip", "armor"))
		t.ok(not BagView.canMove(ctx, "cell", 1, "safe", 1), "ô an toàn không nhận trang bị")
		t.ok(BagView.canMove(ctx, "cell", 2, "safe", 1))
		t.ok(not BagView.canMove(ctx, "cell", 2, "equip", "gun1"))
		t.ok(BagView.canSplit(ctx, "cell", 2, 10, "cell", 5))
		t.ok(BagView.canQuickMove(ctx, "cell", 1))
		t.eq(inv.cells[1].id, "gear_armor_t2")
		t.eq(inv.equipment.armor, nil)
		t.eq(inv.cells[5], nil)
		local after = Inventory.totals(inv)
		for id, n in before do
			t.eq(after[id], n)
		end
	end)

	t.test("nút bảng giữa: ô balo, ô trang bị, vật chứa", function()
		local inv = Inventory.new()
		inv.cells[1] = make("ammo_rifle_sample", 50)
		inv.cells[2] = make("med_bandage")
		inv.cells[3] = make("gear_armor_t3")
		inv.equipment.armor = make("gear_armor_t1")
		local crate = { make("gear_helmet_t2"), make("item_bone") }
		local ctx = ctxOf(inv, crate)

		local ammo = names(BagView.actions(ctx, "cell", 1))
		t.ok(ammo.split and ammo.split.enabled)
		t.ok(ammo.drop and ammo.drop.enabled)
		t.eq(ammo.use, nil)
		t.eq(ammo.equip, nil)

		local bandage = names(BagView.actions(ctx, "cell", 2))
		t.ok(bandage.use and bandage.use.enabled)
		t.eq(bandage.split, nil, "chồng 1 không có nút Tách")

		local armor = names(BagView.actions(ctx, "cell", 3))
		t.ok(armor.equip and armor.equip.enabled, "mặc giáp đổi chỗ với giáp đang mặc")

		local worn = names(BagView.actions(ctx, "equip", "armor"))
		t.ok(worn.unequip and worn.unequip.enabled)
		t.ok(worn.drop)

		local helmet = names(BagView.actions(ctx, "container", 1))
		t.ok(helmet.take and helmet.take.enabled)
		t.ok(helmet.wear and helmet.wear.enabled)
		local bone = names(BagView.actions(ctx, "container", 2))
		t.ok(bone.take and bone.take.enabled)
		t.eq(bone.wear, nil)

		t.eq(#BagView.actions(ctx, "cell", 6), 0, "ô trống không có nút")
	end)

	t.test("balo hết ô: Lấy bị khóa có lý do, Tách bị khóa; đếm món chưa lấy được", function()
		local inv = Inventory.new()
		for index = 1, BASE do
			inv.cells[index] = make("med_bandage")
		end
		inv.cells[1] = make("ammo_rifle_sample", 50)
		local crate = { make("item_bone"), make("ammo_rifle_sample", 10), make("item_teeth") }
		local ctx = ctxOf(inv, crate)
		local bone = names(BagView.actions(ctx, "container", 1))
		t.ok(not bone.take.enabled)
		t.eq(bone.take.reasonKey, "bag.reason.full")
		local ammoTake = names(BagView.actions(ctx, "container", 2))
		t.ok(ammoTake.take.enabled, "đạn gộp được vào chồng sẵn có")
		local ammo = names(BagView.actions(ctx, "cell", 1))
		t.ok(not ammo.split.enabled)
		t.eq(BagView.leftOver(ctx), 2)
		t.eq(#crate, 3, "đếm trên bản sao")
	end)

	t.test("cởi balo khi đồ không vừa số ô mới thì bị khóa, có lý do", function()
		local inv = Inventory.new()
		inv.equipment.backpack = make("gear_backpack_large")
		local cells = Inventory.cellCount(inv, defs, BASE)
		t.ok(cells > BASE + 1)
		for index = 1, BASE + 1 do
			inv.cells[index] = make("item_bone")
		end
		local worn = names(BagView.actions(ctxOf(inv), "equip", "backpack"))
		t.ok(not worn.unequip.enabled)
		t.eq(worn.unequip.reasonKey, "bag.reason.backpack_fit")
	end)

	t.test("xác lính: món trang bị vào hàng ô trang bị, còn lại là balo của xác", function()
		local items = {
			make("ammo_rifle_sample", 38),
			make("gear_helmet_t3"),
			make("gear_armor_t5"),
			make("wpn_rifle_sample"),
			make("wpn_pistol_sample"),
			make("gear_armor_t2"),
			make("med_bandage"),
		}
		local layout = BagView.bodyLayout(items, defs)
		t.eq(layout.equipment.head, 2)
		t.eq(layout.equipment.armor, 3)
		t.eq(layout.equipment.gun1, 4)
		t.eq(layout.equipment.gun2, 5)
		t.eq(#layout.rest, 3, "giáp thứ hai nằm trong balo của xác")
		t.eq(layout.rest[1], 1)
		t.eq(layout.rest[2], 6)
	end)

	t.test("số ô của vật chứa và bước của thanh tách", function()
		t.eq(BagView.containerCells(0, 5), 5)
		t.eq(BagView.containerCells(4, 5), 5)
		t.eq(BagView.containerCells(5, 5), 10)
		t.eq(BagView.splitStep(40, 1, 120), 41)
		t.eq(BagView.splitStep(1, -1, 120), 1)
		t.eq(BagView.splitStep(119, 5, 120), 119)
		t.eq(BagView.splitStep(1, 0, 2), 1)
	end)
	t.test(
		"đồ sửa giáp: góc ô và dòng điểm sửa là điểm còn lại (làm tròn lên) trên điểm lúc mới",
		function()
			local kit = make("gear_repair_armor_t4")
			local max = defs.gear_repair_armor_t4.repair.points
			local fresh = BagView.cell(defs.gear_repair_armor_t4, kit)
			t.eq((fresh.ratio :: any).value, max)
			t.eq((fresh.ratio :: any).max, max)
			kit.points = 12.3
			t.eq((BagView.cell(defs.gear_repair_armor_t4, kit).ratio :: any).value, 13)
			local points
			for _, row in BagView.rows(defs.gear_repair_armor_t4, kit) do
				if row.kind == "points" then
					points = row
				end
			end
			t.eq(points.value, 13)
			t.eq(points.max, max)
		end
	)

	t.test(
		"xem trước sửa giáp: cùng số với lần sửa thật của server, đồ sửa nằm ở đâu cũng xem được",
		function()
			local inv = Inventory.new()
			local armor = make("gear_armor_t4")
			armor.durability = 20
			inv.equipment.armor = armor
			local kit = make("gear_repair_armor_t4")
			kit.points = 25
			inv.cells[3] = kit
			local plan = RepairKit.plan(inv, defs.gear_repair_armor_t4, defs, Combat.armor, kit.uid)
			assert(plan, "server sửa được")
			local preview = BagView.repairPreview(inv, kit, defs.gear_repair_armor_t4, defs, Combat.armor, true) :: any
			t.eq(preview.reason, nil)
			t.eq(preview.tier, 4)
			t.eq(preview.durability, 20)
			t.eq(preview.after, plan.repair.durability)
			t.eq(preview.afterMax, plan.repair.maxDurability)
			t.eq(preview.maxLoss, plan.repair.maxLoss)
			t.eq(preview.pointsLeft, plan.pointsLeft)
			t.eq(armor.durability, 20) -- chỉ xem, không sửa túi thật
			t.eq(kit.points, 25)

			-- Cùng đồ sửa nhưng đang nằm trong vật đang lục (không ở balo): số xem trước như nhau.
			inv.cells[3] = nil
			local onBody = BagView.repairPreview(inv, kit, defs.gear_repair_armor_t4, defs, Combat.armor) :: any
			t.eq(onBody.after, plan.repair.durability)
			t.eq(onBody.maxLoss, plan.repair.maxLoss)
		end
	)

	t.test(
		"xem trước sửa giáp: chưa mặc, còn nguyên, đồ sửa thấp hơn 3 cấp thì có lý do",
		function()
			local inv = Inventory.new()
			local kit = make("gear_repair_armor_t2")
			local none = BagView.repairPreview(inv, kit, defs.gear_repair_armor_t2, defs, Combat.armor) :: any
			t.eq(none.reason, "no_piece")
			t.eq(none.tier, nil)
			t.eq(none.target, "armor")

			local armor = make("gear_armor_t2")
			inv.equipment.armor = armor
			local full = BagView.repairPreview(inv, kit, defs.gear_repair_armor_t2, defs, Combat.armor) :: any
			t.eq(full.reason, "full")

			local high = make("gear_armor_t5")
			high.durability = 10
			inv.equipment.armor = high
			local low = BagView.repairPreview(inv, kit, defs.gear_repair_armor_t2, defs, Combat.armor) :: any
			t.eq(low.reason, "tier_low")
			t.eq(low.tier, 5)
			t.eq(low.durability, 10)
			t.eq(low.after, nil)

			t.eq(BagView.repairPreview(inv, make("gear_armor_t4"), defs.gear_armor_t4, defs, Combat.armor), nil)
		end
	)
	t.test("ô đồ báo độ bền thấp dưới 25% và hết độ bền (bản vẽ 1b khung 1)", function()
		local armor = make("gear_armor_t4")
		armor.maxDurability = 60
		armor.durability = 30
		t.eq(BagView.cell(defs.gear_armor_t4, armor).wear, nil)
		armor.durability = 12
		t.eq(BagView.cell(defs.gear_armor_t4, armor).wear, "low")
		armor.durability = 0
		t.eq(BagView.cell(defs.gear_armor_t4, armor).wear, "broken")
		t.eq(BagView.cell(defs.gear_armor_t4, armor).ratio.value, 0)
	end)

	t.test(
		"ngăn dùng nhanh: số phím 4 đến 0, nút như ô balo, túi đeo ngực khóa nút Cởi khi balo đầy",
		function()
			t.eq(BagView.quickKey(1), 4)
			t.eq(BagView.quickKey(6), 9)
			t.eq(BagView.quickKey(7), 0)
			local inv = Inventory.new()
			inv.quick[1] = make("med_bandage")
			local inQuick = names(BagView.actions(ctxOf(inv), "quick", 1))
			t.ok(inQuick.use ~= nil and inQuick.drop ~= nil)
			inv.equipment.rig = make("gear_rig_standard")
			inv.quick[6] = make("med_gauze")
			for index = 1, BASE do
				inv.cells[index] = make("item_parts")
			end
			local worn = names(BagView.actions(ctxOf(inv), "equip", "rig"))
			t.eq(worn.unequip.enabled, false)
			t.eq(worn.unequip.reasonKey, "bag.reason.rig_fit")
			t.eq(worn.drop.enabled, false, "vứt túi cũng khóa khi đồ ở ngăn thừa không có chỗ")
			inv.cells[1] = nil
			local roomy = names(BagView.actions(ctxOf(inv), "equip", "rig"))
			t.eq(roomy.drop.enabled, true)
		end
	)
	t.test("túi đeo ngực: chip +N số ngăn, dòng số ngăn trong thẻ món", function()
		local def = Items.byId.gear_rig_heavy
		local stack = Inventory.newStack(def, 1)
		local info = BagView.cell(def, stack, nil)
		t.eq(info.plus, def.pouches)
		local kinds = {}
		for _, row in BagView.rows(def, stack, nil) do
			kinds[row.kind] = row.value
		end
		t.eq(kinds.pouches, def.pouches)
		t.eq(BagView.cell(Items.byId.med_bandage, Inventory.newStack(Items.byId.med_bandage, 1), nil).plus, nil)
	end)

	t.test(
		"nhấp đúp món dùng được khi ngăn đầy: báo ngăn đầy; có chỗ thì không báo",
		function()
			local inv = Inventory.new()
			for slot = 1, Config.quickSlots do
				inv.quick[slot] = Inventory.newStack(Items.byId.med_gauze, 1)
			end
			inv.cells[1] = Inventory.newStack(Items.byId.med_bandage, 1)
			inv.cells[2] = Inventory.newStack(Items.byId.item_old_watch, 1)
			local ctx = { inv = inv, defs = Items.byId, baseCells = 6, safeCells = 2 }
			t.eq(BagView.quickMoveNotice(ctx, "cell", 1), "bag.quick_full")
			t.eq(BagView.quickMoveNotice(ctx, "cell", 2), nil)
			t.eq(inv.cells[1].id, "med_bandage", "chỉ xem, không đổi túi đồ")
		end
	)

	t.test(
		"giá treo đang mở: đoán kéo thả lên giá, nút Lấy và Mặc cho món trên giá, không đổi giá thật",
		function()
			local inv = Inventory.new()
			inv.cells[1] = make("gear_armor_t4")
			inv.cells[2] = make("wpn_knife")
			local rack = Inventory.new()
			rack.equipment.backpack = make("gear_backpack_small")
			local ctx: any = ctxOf(inv)
			ctx.rack = rack
			t.ok(BagView.canMove(ctx, "cell", 1, "rack", "armor"), "giáp lên ô giáp của giá")
			t.ok(not BagView.canMove(ctx, "cell", 1, "rack", "head"), "sai loại thì không")
			t.ok(not BagView.canMove(ctx, "cell", 2, "rack", "gun1"), "dao không lên giá")
			t.eq(rack.equipment.armor, nil, "chỉ đoán, giá thật không đổi")
			local actions = names(BagView.actions(ctx, "rack", "backpack"))
			t.ok(actions.take and actions.take.enabled, "Lấy về balo")
			t.ok(actions.wear and actions.wear.enabled, "Mặc món này")
			t.eq(actions.drop, nil, "không vứt từ giá")
		end
	)

	t.test(
		"món ở mọi loại chỗ tìm đúng bảng, kể cả giá treo (chọn món trên giá thì hiện thông tin)",
		function()
			local inv = Inventory.new()
			inv.cells[1] = make("med_bandage", 2)
			local worn = make("med_bandage", 1)
			local chest = { items = { make("med_bandage", 3) } }
			local rack = { items = {}, rack = { equipment = { armor = worn } } } :: any
			t.eq(BagView.stackIn(inv, nil, "cell", 1), inv.cells[1])
			t.eq(BagView.stackIn(inv, chest, "container", 1), chest.items[1])
			t.eq(BagView.stackIn(inv, rack, "rack", "armor"), worn, "món trên giá")
			t.eq(BagView.stackIn(inv, rack, "container", "armor"), nil, "giá không có chỗ vật chứa")
			t.eq(BagView.stackIn(inv, chest, "rack", "armor"), nil, "rương không có giá")
			t.eq(BagView.stackIn(inv, nil, "container", 1), nil, "chưa mở gì")
		end
	)
end
