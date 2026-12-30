--!strict
-- Ngăn dùng nhanh chứa đồ thật và túi đeo ngực (hợp đồng v5, D-084 đến D-087, Tuán chọn 20/12):
-- món nằm hẳn trong ngăn, ngăn nhận mọi món như ô balo, tính nặng, túi đeo ngực thêm ngăn,
-- tháo hay đổi túi thì đồ ở ngăn thừa sang ô balo trống, không đủ chỗ thì không cho.
local Config = require("../src/Shared/Config/Inventory")
local Inventory = require("../src/Shared/Util/Inventory")
local InventoryMove = require("../src/Shared/Util/InventoryMove")
local Items = require("../src/Shared/Data/Items")

local defs = Items.byId
local BASE = 6
local SAFE = 2

local function make(id: string, count: number)
	return Inventory.newStack(defs[id], count)
end

local function ctxOf(inv, container: { any }?): any
	return { inv = inv, defs = defs, baseCells = BASE, safeCells = SAFE, container = container }
end

local function valid(t, inv, message: string)
	local problems = Inventory.validate(inv, defs, BASE, SAFE)
	t.eq(#problems, 0, `{message}: {table.concat(problems, "; ")}`)
end

local function totalsEqual(t, a: { [string]: number }, b: { [string]: number }, message: string)
	for id, n in a do
		t.eq(b[id] or 0, n, `{message}: {id}`)
	end
	for id, n in b do
		t.eq(a[id] or 0, n, `{message}: {id}`)
	end
end

return function(t)
	t.test("kéo băng vào ngăn 1: món rời balo, nằm hẳn ở ngăn, vẫn tính nặng", function()
		local inv = Inventory.new()
		local bandage = make("med_bandage", 1)
		inv.cells[2] = bandage
		local weight = Inventory.weight(inv, defs)
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 2, "quick", 1))
		t.eq(inv.cells[2], nil)
		t.eq(inv.quick[1], bandage)
		t.eq(Inventory.weight(inv, defs), weight)
		t.eq(Inventory.countOf(inv, "med_bandage"), 1)
		valid(t, inv, "sau khi kéo")
	end)

	t.test("ngăn nhận mọi món như ô balo (D-085), kể cả súng và giáp", function()
		local inv = Inventory.new()
		inv.cells[1] = make("wpn_smg_sample", 1)
		inv.cells[2] = make("gear_armor_t2", 1)
		inv.cells[3] = make("ammo_rifle_sample", 5)
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 1, "quick", 1))
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 2, "quick", 2))
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 3, "quick", 3))
		valid(t, inv, "đồ đủ loại trong ngăn")
	end)

	t.test("không túi đeo ngực: chỉ có ô cố định", function()
		local inv = Inventory.new()
		inv.cells[1] = make("med_bandage", 1)
		t.eq(Inventory.quickCount(inv, defs), Config.quickSlots)
		t.eq(InventoryMove.move(ctxOf(inv), "cell", 1, "quick", Config.quickSlots + 1), false)
		t.eq(inv.cells[1].id, "med_bandage")
	end)

	t.test("đeo túi đeo ngực: thêm ngăn sau ô cố định, không cộng sức mang", function()
		local inv = Inventory.new()
		inv.cells[1] = make("gear_rig_heavy", 1)
		inv.cells[2] = make("med_bandage", 1)
		local capacity = Inventory.capacity(inv, defs, 30)
		t.ok(InventoryMove.quickMove(ctxOf(inv), "cell", 1))
		t.eq(inv.equipment.rig and inv.equipment.rig.id, "gear_rig_heavy")
		t.eq(Inventory.quickCount(inv, defs), Config.quickSlots + defs.gear_rig_heavy.pouches)
		t.eq(Inventory.capacity(inv, defs, 30), capacity)
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 2, "quick", Config.quickSlots + 2))
		valid(t, inv, "đồ ở ngăn của túi")
	end)

	t.test("tháo túi: đồ ở ngăn thừa sang ô balo trống, không món nào rơi", function()
		local inv = Inventory.new()
		inv.equipment.rig = make("gear_rig_heavy", 1)
		local extra = Config.quickSlots + 1
		inv.quick[1] = make("med_gauze", 1)
		inv.quick[extra] = make("med_bandage", 1)
		inv.quick[extra + 2] = make("item_energy_drink", 1)
		inv.cells[1] = make("item_parts", 1)
		local before = Inventory.totals(inv)
		t.ok(InventoryMove.move(ctxOf(inv), "equip", "rig", "cell", nil))
		t.eq(inv.equipment.rig, nil)
		t.eq(inv.quick[1].id, "med_gauze", "ô cố định giữ nguyên")
		t.eq(inv.quick[extra], nil)
		t.eq(inv.quick[extra + 2], nil)
		t.eq(Inventory.countOf(inv, "med_bandage"), 1)
		t.eq(Inventory.countOf(inv, "item_energy_drink"), 1)
		totalsEqual(t, before, Inventory.totals(inv), "tháo túi")
		valid(t, inv, "sau khi tháo")
	end)

	t.test("tháo túi khi balo không đủ ô trống: không cho, không đổi gì", function()
		local inv = Inventory.new()
		inv.equipment.rig = make("gear_rig_standard", 1)
		local extra = Config.quickSlots + 1
		inv.quick[extra] = make("med_bandage", 1)
		for index = 1, BASE - 1 do
			inv.cells[index] = make("item_parts", 1)
		end
		-- Còn đúng một ô trống: đủ cho túi, không đủ cho băng ở ngăn thừa.
		local ctx = ctxOf(inv)
		t.eq(InventoryMove.move(ctx, "equip", "rig", "cell", nil), false)
		t.eq(inv.equipment.rig.id, "gear_rig_standard")
		t.eq(inv.quick[extra].id, "med_bandage")
		t.eq(inv.cells[BASE], nil)
		t.eq(Inventory.unequip(inv, defs, BASE, "rig"), false)
		t.eq(inv.equipment.rig.id, "gear_rig_standard")
		t.eq(inv.cells[BASE], nil)
		valid(t, inv, "không đổi gì")
		-- Vứt túi: túi không cần ô, băng vào ô trống cuối cùng. Balo đầy hết thì không vứt được.
		inv.cells[BASE] = make("item_parts", 1)
		t.eq(Inventory.removeAt(inv, defs, BASE, "equip", "rig"), nil, "balo đầy: không vứt được túi")
		t.eq(inv.quick[extra].id, "med_bandage")
		inv.cells[BASE] = nil
		local rig = Inventory.removeAt(inv, defs, BASE, "equip", "rig")
		t.eq(rig and rig.id, "gear_rig_standard")
		t.eq(inv.cells[BASE] and inv.cells[BASE].id, "med_bandage")
		valid(t, inv, "sau khi vứt túi")
	end)

	t.test("đổi sang túi ít ngăn hơn: đồ ở ngăn thừa sang balo", function()
		local inv = Inventory.new()
		inv.equipment.rig = make("gear_rig_heavy", 1)
		inv.cells[1] = make("gear_rig_light", 1)
		local last = Config.quickSlots + defs.gear_rig_heavy.pouches
		inv.quick[last] = make("med_bandage", 1)
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 1, "equip", "rig"))
		t.eq(inv.equipment.rig.id, "gear_rig_light")
		t.eq(inv.cells[1].id, "gear_rig_heavy")
		t.eq(inv.quick[last], nil)
		t.eq(Inventory.countOf(inv, "med_bandage"), 1)
		valid(t, inv, "sau khi đổi")
		-- Đường cũ (Remote EquipItem) cũng theo luật này.
		inv.quick[Config.quickSlots + 1] = make("med_gauze", 1)
		t.ok(Inventory.equipFromCell(inv, defs, BASE, 1))
		t.eq(inv.equipment.rig.id, "gear_rig_heavy")
		valid(t, inv, "đổi lại")
	end)

	t.test("ô an toàn không nhận túi đeo ngực (D-087 T6)", function()
		local inv = Inventory.new()
		inv.cells[1] = make("gear_rig_light", 1)
		t.eq(InventoryMove.move(ctxOf(inv), "cell", 1, "safe", 1), false)
	end)

	t.test("chuyển nhanh: món dùng được từ balo vào ngăn trống, từ ngăn về balo", function()
		local inv = Inventory.new()
		inv.cells[3] = make("med_bandage", 1)
		inv.cells[4] = make("item_old_watch", 1)
		t.ok(InventoryMove.quickMove(ctxOf(inv), "cell", 3))
		t.eq(inv.quick[1] and inv.quick[1].id, "med_bandage")
		t.ok(InventoryMove.quickMove(ctxOf(inv), "cell", 4))
		t.eq(inv.safe[1] and inv.safe[1].id, "item_old_watch", "món không dùng được vẫn vào ô an toàn")
		t.ok(InventoryMove.quickMove(ctxOf(inv), "quick", 1))
		t.eq(inv.quick[1], nil)
		t.eq(Inventory.countOf(inv, "med_bandage"), 1)
		valid(t, inv, "sau chuyển nhanh")
	end)

	t.test(
		"chuyển nhanh món dùng được khi ngăn đầy: món nằm yên, báo ngăn đầy, không vào ô an toàn",
		function()
			local inv = Inventory.new()
			for slot = 1, Config.quickSlots do
				inv.quick[slot] = make("med_gauze", 1)
			end
			inv.cells[1] = make("med_bandage", 1)
			local to, _, reason = InventoryMove.quickTarget(ctxOf(inv), "cell", 1)
			t.eq(to, nil)
			t.eq(reason, "bag.quick_full")
			t.eq(InventoryMove.quickMove(ctxOf(inv), "cell", 1), false)
			t.eq(inv.cells[1] and inv.cells[1].id, "med_bandage")
			t.eq(inv.safe[1], nil, "món dùng được không tự vào ô an toàn (bản 6 ô 3, Tuán 20/12)")
		end
	)

	t.test(
		"chuyển nhanh vào ngăn trống đầu tiên theo phím 4 đến 0, kể cả ngăn của túi đeo ngực",
		function()
			local inv = Inventory.new()
			inv.equipment.rig = make("gear_rig_heavy", 1)
			for slot = 1, Config.quickSlots do
				inv.quick[slot] = make("med_gauze", 1)
			end
			inv.quick[Config.quickSlots + 2] = make("med_gauze", 1)
			inv.cells[1] = make("med_bandage", 1)
			t.ok(InventoryMove.quickMove(ctxOf(inv), "cell", 1))
			t.eq(inv.quick[Config.quickSlots + 1] and inv.quick[Config.quickSlots + 1].id, "med_bandage")
			valid(t, inv, "sau chuyển nhanh vào ngăn túi")
		end
	)

	t.test("D-118: không dùng đèn cũ, nhấp đúp đưa đồ ném vào ngăn; đạn thì không", function()
		local inv = Inventory.new()
		inv.cells[1] = make("item_nm1_can_grenade", 1)
		inv.cells[2] = make("ammo_rifle_t2", 30)
		t.eq(InventoryMove.usable(defs.gear_flashlight), false)
		t.ok(InventoryMove.usable(defs.item_nm1_can_grenade))
		t.eq(InventoryMove.usable(defs.ammo_rifle_t2), false)
		t.ok(InventoryMove.quickMove(ctxOf(inv), "cell", 1))
		t.eq(inv.quick[1] and inv.quick[1].id, "item_nm1_can_grenade")
		t.ok(InventoryMove.quickMove(ctxOf(inv), "cell", 2))
		t.eq(inv.quick[2], nil, "đạn không tự vào ngăn")
		t.eq(inv.safe[1] and inv.safe[1].id, "ammo_rifle_t2")
	end)

	t.test("đang lục vật chứa: nhấp đúp món trong ngăn thì chuyển sang vật chứa", function()
		local inv = Inventory.new()
		inv.quick[1] = make("med_bandage", 1)
		local box = {}
		t.ok(InventoryMove.quickMove(ctxOf(inv, box), "quick", 1))
		t.eq(inv.quick[1], nil)
		t.eq(box[1] and box[1].id, "med_bandage")
	end)

	t.test("nhấp đúp món trong ngăn khi balo đầy: không làm gì", function()
		local inv = Inventory.new()
		for index = 1, BASE do
			inv.cells[index] = make("item_old_watch", 1)
		end
		inv.quick[1] = make("med_bandage", 1)
		t.eq(InventoryMove.quickMove(ctxOf(inv), "quick", 1), false)
		t.eq(inv.quick[1] and inv.quick[1].id, "med_bandage")
	end)

	t.test("tách chồng trong ngăn và vào ngăn", function()
		local inv = Inventory.new()
		inv.quick[1] = make("ammo_rifle_sample", 60)
		t.ok(InventoryMove.split(ctxOf(inv), "quick", 1, 20))
		t.eq(inv.quick[1].count, 40)
		t.eq(inv.quick[2].count, 20)
		t.ok(InventoryMove.split(ctxOf(inv), "quick", 1, 10, "cell", 1))
		t.eq(inv.cells[1].count, 10)
		t.eq(InventoryMove.split(ctxOf(inv), "cell", 1, 5, "quick", Config.quickSlots + 1), false)
		valid(t, inv, "sau tách")
	end)

	t.test("dùng và thay đạn lấy cả trong ngăn: balo trước, rồi ngăn", function()
		local inv = Inventory.new()
		inv.cells[1] = make("ammo_rifle_sample", 10)
		inv.quick[2] = make("ammo_rifle_sample", 30)
		t.eq(Inventory.ammoCount(inv, defs, "rifle"), 40)
		t.eq(Inventory.consume(inv, "ammo_rifle_sample", 25), 25)
		t.eq(inv.cells[1], nil)
		t.eq(inv.quick[2].count, 15)
		t.eq(Inventory.pickAmmo(inv, defs, "rifle", nil), "ammo_rifle_sample")
		inv.quick[1] = make("med_bandage", 1)
		t.eq(Inventory.consumeAt(inv, "quick", 1, 1), 1)
		t.eq(inv.quick[1], nil, "dùng hết thì ngăn trống")
		t.eq(Inventory.consumeAt(inv, "quick", 1, 1), 0)
	end)

	t.test("dùng xong lấy đúng chỗ đã bấm; chỗ đó đổi món thì lấy theo id", function()
		local inv = Inventory.new()
		inv.cells[1] = make("med_bandage", 1)
		inv.quick[2] = make("med_bandage", 2)
		t.eq(Inventory.consumeUsed(inv, "med_bandage", "quick", 2), 1)
		t.eq(inv.quick[2].count, 1, "lấy ở ngăn đã bấm")
		t.eq(inv.cells[1].count, 1)
		inv.quick[2] = make("med_gauze", 1)
		t.eq(Inventory.consumeUsed(inv, "med_bandage", "quick", 2), 1)
		t.eq(inv.quick[2].id, "med_gauze", "ngăn đã đổi món thì không đụng")
		t.eq(inv.cells[1], nil, "lấy theo id ở balo")
		t.eq(Inventory.consumeUsed(inv, "med_bandage", "quick", 2), 0, "hết món thì không lấy được")
		t.eq(Inventory.consumeUsed(inv, "med_gauze", nil, nil), 1)
	end)

	t.test("đồ mang theo: ô balo theo thứ tự rồi ngăn theo thứ tự", function()
		local inv = Inventory.new()
		inv.cells[5] = make("med_gauze", 1)
		inv.cells[2] = make("med_bandage", 1)
		inv.quick[3] = make("item_energy_drink", 1)
		inv.quick[1] = make("med_splint", 1)
		inv.safe[1] = make("item_old_watch", 1)
		local ids = {}
		for _, stack in Inventory.carried(inv) do
			table.insert(ids, stack.id)
		end
		t.eq(table.concat(ids, ","), "med_bandage,med_gauze,med_splint,item_energy_drink")
	end)

	t.test("bộ đồ mẫu: đồ dùng được vào ngăn trống, mỗi loại một ngăn", function()
		local inv = Inventory.new()
		inv.cells[1] = make("med_bandage", 1)
		inv.cells[2] = make("med_bandage", 1)
		t.ok(Inventory.toQuick(inv, defs, "med_bandage"))
		t.eq(inv.quick[1].id, "med_bandage")
		t.eq(inv.cells[1], nil)
		t.eq(Inventory.toQuick(inv, defs, "med_bandage"), false, "loại đã có ở một ngăn")
		t.eq(inv.cells[2].id, "med_bandage")
	end)

	t.test("kiểm túi: ngăn ngoài giới hạn là lỗi", function()
		local inv = Inventory.new()
		inv.quick[Config.quickSlots + 1] = make("med_bandage", 1)
		t.ok(#Inventory.validate(inv, defs, BASE, SAFE) > 0)
	end)

	t.test(
		"dữ liệu: túi đeo ngực có bậc, không độ bền, không sức mang, tổng ngăn không quá quickMax",
		function()
			local found = 0
			for _, def in Items.list do
				if def.kind == "rig" then
					found += 1
					t.ok(def.rank ~= nil, def.id)
					t.eq(def.durability, nil, def.id)
					t.eq(def.capacity, nil, def.id)
					t.ok(def.pouches ~= nil and def.pouches >= 1, def.id)
					t.ok(Config.quickSlots + (def.pouches or 0) <= Config.quickMax, def.id)
				end
			end
			t.ok(found >= 1)
		end
	)

	t.test("kéo túi đeo ngực vào ngăn của chính nó: không làm gì, đồ giữ nguyên chỗ", function()
		local inv = Inventory.new()
		inv.equipment.rig = make("gear_rig_heavy", 1)
		local last = Inventory.quickCount(inv, defs)
		inv.quick[last - 1] = make("med_bandage", 1)
		t.eq(InventoryMove.move(ctxOf(inv), "equip", "rig", "quick", last), false)
		t.eq(inv.equipment.rig.id, "gear_rig_heavy")
		t.eq(inv.quick[last - 1].id, "med_bandage")
		t.eq(next(inv.cells), nil)
	end)
end
