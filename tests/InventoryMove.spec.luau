--!strict
-- Túi đồ đầy đủ (GĐ1.1): kéo thả, tách chồng, chuyển nhanh. Không mất đồ, không nhân đôi đồ (P0),
-- đúng luật ô trang bị, ô an toàn, số ô balo.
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

-- Tổng số từng loại đồ ở túi và vật chứa, và mọi uid đều khác nhau.
local function snapshot(inv, container: { any }?): { [string]: number }
	-- totals trả về bảng mới nên cộng thẳng vào được.
	local out: { [string]: number } = Inventory.totals(inv)
	for _, stack in container or {} do
		out[stack.id] = (out[stack.id] or 0) + stack.count
	end
	return out
end

local function sameTotals(t, a: { [string]: number }, b: { [string]: number }, message: string)
	for id, n in a do
		t.eq(b[id] or 0, n, `{message}: {id}`)
	end
	for id, n in b do
		t.eq(a[id] or 0, n, `{message}: {id}`)
	end
end

local function uniqueUids(t, inv, container: { any }?)
	local seen: { [string]: boolean } = {}
	Inventory.each(inv, function(stack)
		t.ok(not seen[stack.uid], `uid trùng {stack.uid}`)
		seen[stack.uid] = true
	end)
	for _, stack in container or {} do
		t.ok(not seen[stack.uid], `uid trùng {stack.uid}`)
		seen[stack.uid] = true
	end
end

local function contiguous(t, list: { any })
	local count = 0
	for _ in list do
		count += 1
	end
	t.eq(count, #list, "vật chứa phải là mảng liền")
end

return function(t)
	for _, id in { "item_quest_beacon", "ammo_rifle_t1" } do
		t.test("07.03: chặn mọi đường cất món nhiệm vụ " .. id, function()
			local inv = Inventory.new()
			local ctx = ctxOf(inv)
			local stack = make(id, if id == "item_quest_beacon" then 1 else 5)
			if id == "ammo_rifle_t1" then
				stack.lock = "quest"
				stack.quest = "q_sample_qitem"
			end
			inv.cells[1] = stack
			inv.safe[1] = make("item_gd4_mn28", 1)
			t.eq(InventoryMove.move(ctx, "cell", 1, "safe", 2), false)
			t.eq(InventoryMove.move(ctx, "cell", 1, "safe", nil), false)
			t.eq(InventoryMove.move(ctx, "safe", 1, "cell", 1), false)
			t.eq(InventoryMove.split(ctx, "cell", 1, 1, "safe", 2), false)
			t.eq(InventoryMove.quickMove(ctx, "cell", 1), false)
			t.eq(inv.cells[1], stack)
			t.eq(inv.safe[2], nil)
			inv.cells[1] = nil
			inv.safe[2] = stack
			t.eq(#Inventory.validate(inv, defs, BASE, SAFE) > 0, true)
			local P = require("../src/Shared/Util/Profile")
			local restored, orphans = P.unpackInventory(P.packInventory(inv), defs)
			t.eq(restored.safe[2], nil)
			t.eq(#orphans, 0)
			t.eq(Inventory.totals(restored)[id], stack.count)
		end)
	end
	t.test("loot NPC: hai người cùng lấy ô đã trống không lấy nhầm món còn lại", function()
		local first, second = ctxOf(Inventory.new()), ctxOf(Inventory.new())
		local armor = make("gear_armor_t1", 1)
		armor.durability = 23
		local bag = { make("item_parts", 1), armor }
		first.container, second.container = bag, bag
		first.containerCells, second.containerCells = 2, 2
		first.containerTakeOnly, second.containerTakeOnly = true, true
		t.eq(InventoryMove.take(first, 1), 1)
		t.eq(InventoryMove.take(second, 1), 0)
		t.eq(bag[1], nil)
		t.eq(bag[2], armor)
		t.ok(not InventoryMove.move(first, "cell", 1, "container", 1))
		t.eq(InventoryMove.takeAll(second), 1)
		t.eq(second.inv.equipment.armor.uid, armor.uid)
		t.eq(second.inv.equipment.armor.durability, 23)
		t.eq(next(bag), nil)
	end)

	t.test("kéo vào ô trống: giữ uid, chỗ cũ trống", function()
		local inv = Inventory.new()
		local stack = make("item_parts", 1)
		inv.cells[1] = stack
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 1, "cell", 4))
		t.eq(inv.cells[1], nil)
		t.eq(inv.cells[4], stack)
	end)

	t.test("kéo lên món khác: đổi chỗ hai món", function()
		local inv = Inventory.new()
		local a, b = make("item_parts", 1), make("item_bone", 1)
		inv.cells[1], inv.cells[2] = a, b
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 1, "cell", 2))
		t.eq(inv.cells[1], b)
		t.eq(inv.cells[2], a)
	end)

	t.test("kéo đạn lên chồng cùng loại: gộp tới 120, phần thừa ở lại", function()
		local inv = Inventory.new()
		inv.cells[1] = make("ammo_rifle_t1", 100)
		inv.cells[2] = make("ammo_rifle_t1", 50)
		local before = snapshot(inv)
		t.ok(InventoryMove.move(ctxOf(inv), "cell", 1, "cell", 2))
		t.eq(inv.cells[2].count, 120)
		t.eq(inv.cells[1].count, 30)
		sameTotals(t, before, snapshot(inv), "gộp")
	end)

	t.test(
		"đạn khác cấp không gộp mà đổi chỗ (D-020: cùng loại và cùng cấp mới xếp chồng)",
		function()
			local inv = Inventory.new()
			local a, b = make("ammo_rifle_t1", 10), make("ammo_rifle_t3", 10)
			inv.cells[1], inv.cells[2] = a, b
			t.ok(InventoryMove.move(ctxOf(inv), "cell", 1, "cell", 2))
			t.eq(inv.cells[2], a)
			t.eq(inv.cells[1], b)
			t.eq(a.count, 10)
		end
	)

	t.test("ô trang bị chỉ nhận đúng nhóm đồ", function()
		local inv = Inventory.new()
		inv.cells[1] = make("wpn_glock_17", 1)
		inv.cells[2] = make("gear_armor_t3", 1)
		inv.cells[3] = make("gear_helmet_t2", 1)
		inv.cells[4] = make("gear_headlamp", 1)
		local ctx = ctxOf(inv)
		t.ok(not InventoryMove.move(ctx, "cell", 1, "equip", "armor"), "súng không vào ô giáp")
		t.ok(InventoryMove.move(ctx, "cell", 1, "equip", "gun2"), "súng vào ô súng 2")
		t.ok(InventoryMove.move(ctx, "cell", 2, "equip", "armor"))
		t.ok(InventoryMove.move(ctx, "cell", 3, "equip", "head"))
		-- Một ô đội đầu: đội mũ có đèn thì giáp đầu ra chỗ mũ vừa nằm (D-014).
		t.ok(InventoryMove.move(ctx, "cell", 4, "equip", "head"))
		t.eq(inv.equipment.head.id, "gear_headlamp")
		t.eq(inv.cells[4].id, "gear_helmet_t2")
		t.ok(not InventoryMove.move(ctx, "equip", "head", "equip", "armor"), "đồ đội đầu không vào ô giáp")
	end)

	t.test("hai ô súng như nhau: đổi chỗ súng giữa hai ô", function()
		local inv = Inventory.new()
		local a, b = make("wpn_m4a1", 1), make("wpn_awm", 1)
		inv.equipment.gun1, inv.equipment.gun2 = a, b
		t.ok(InventoryMove.move(ctxOf(inv), "equip", "gun1", "equip", "gun2"))
		t.eq(inv.equipment.gun1, b)
		t.eq(inv.equipment.gun2, a)
	end)

	t.test("đổi chỗ bị từ chối khi món kia không hợp chỗ cũ", function()
		local inv = Inventory.new()
		local gun, ammo = make("wpn_m4a1", 1), make("ammo_rifle_t1", 30)
		inv.cells[1] = gun
		inv.safe[1] = ammo
		-- Súng không vào được ô an toàn nên không đổi chỗ súng với đạn ở ô an toàn.
		t.ok(not InventoryMove.move(ctxOf(inv), "safe", 1, "cell", 1))
		t.eq(inv.cells[1], gun)
		t.eq(inv.safe[1], ammo)
	end)

	t.test(
		"ô an toàn: 2 ô, nhận đạn và đồ sửa giáp, không nhận trang bị và đèn (D-012, D-020, D-037)",
		function()
			local inv = Inventory.new()
			inv.cells[1] = make("ammo_rifle_t4", 120)
			inv.cells[2] = make("gear_repair_armor_t2", 1)
			inv.cells[3] = make("gear_flashlight", 1)
			inv.cells[4] = make("gear_helmet_t1", 1)
			inv.cells[5] = make("med_ct1", 1)
			local ctx = ctxOf(inv)
			t.ok(InventoryMove.move(ctx, "cell", 1, "safe", 1), "một chồng đầy vào một ô (D-058)")
			t.ok(InventoryMove.move(ctx, "cell", 2, "safe", 2))
			t.ok(not InventoryMove.move(ctx, "cell", 3, "safe", 1), "đèn")
			t.ok(not InventoryMove.move(ctx, "cell", 4, "safe", 1), "giáp đầu")
			t.ok(not InventoryMove.move(ctx, "cell", 5, "safe", 3), "ô thứ 3 không có")
			t.ok(not InventoryMove.move(ctx, "cell", 5, "safe", nil), "hết ô an toàn")
		end
	)

	t.test(
		"tháo balo: chỉ được khi đồ nằm gọn trong ô không balo, và balo vào ô trong số đó",
		function()
			local inv = Inventory.new()
			inv.equipment.backpack = make("gear_backpack_bl5", 1) -- 14 ô thêm
			inv.cells[10] = make("item_parts", 1)
			local ctx = ctxOf(inv)
			t.ok(not InventoryMove.move(ctx, "equip", "backpack", "cell", 1), "còn đồ ở ô 10")
			t.ok(inv.equipment.backpack ~= nil)
			t.ok(InventoryMove.move(ctx, "cell", 10, "cell", 2))
			t.ok(not InventoryMove.move(ctx, "equip", "backpack", "cell", 8), "ô 8 ngoài 6 ô không balo")
			t.ok(InventoryMove.move(ctx, "equip", "backpack", "cell", 3))
			t.eq(inv.equipment.backpack, nil)
			t.eq(inv.cells[3].id, "gear_backpack_bl5")
		end
	)

	t.test("đổi sang balo nhỏ hơn: từ chối nếu đồ không vừa", function()
		local inv = Inventory.new()
		inv.equipment.backpack = make("gear_backpack_bl8", 1) -- 20 ô thêm, tổng 26
		inv.cells[1] = make("gear_backpack_bl1", 1) -- 8 ô thêm, tổng 14
		inv.cells[20] = make("item_parts", 1)
		local ctx = ctxOf(inv)
		t.ok(not InventoryMove.move(ctx, "cell", 1, "equip", "backpack"))
		t.ok(InventoryMove.move(ctx, "cell", 20, "cell", 2))
		t.ok(InventoryMove.move(ctx, "cell", 1, "equip", "backpack"))
		t.eq(inv.equipment.backpack.id, "gear_backpack_bl1")
		t.eq(inv.cells[1].id, "gear_backpack_bl8")
	end)

	t.test(
		"kéo giữa túi và vật đang mở: vật chứa luôn là mảng liền, tổng không đổi",
		function()
			local inv = Inventory.new()
			local crate = { make("item_old_watch", 1), make("ammo_smg_t1", 40), make("med_ct2", 1) }
			inv.cells[1] = make("item_parts", 1)
			inv.cells[2] = make("ammo_smg_t1", 100)
			local before = snapshot(inv, crate)
			local ctx = ctxOf(inv, crate)
			t.ok(InventoryMove.move(ctx, "container", 1, "cell", 3), "lấy đồng hồ")
			contiguous(t, crate)
			t.eq(crate[1].id, "ammo_smg_t1")
			t.ok(InventoryMove.move(ctx, "container", 1, "cell", 2), "gộp 20 viên, còn 20 ở rương")
			t.eq(inv.cells[2].count, 120)
			t.eq(crate[1].count, 20)
			t.ok(InventoryMove.move(ctx, "cell", 1, "container", 1), "đổi linh kiện với 20 viên")
			t.eq(crate[1].id, "item_parts")
			t.eq(inv.cells[1].id, "ammo_smg_t1")
			t.ok(InventoryMove.move(ctx, "cell", 3, "container", nil), "bỏ đồng hồ vào cuối")
			t.eq(crate[#crate].id, "item_old_watch")
			contiguous(t, crate)
			sameTotals(t, before, snapshot(inv, crate), "kéo với vật chứa")
			uniqueUids(t, inv, crate)
		end
	)

	t.test("tách chồng: số tự chọn, chồng mới có uid mới, tổng không đổi", function()
		local inv = Inventory.new()
		inv.cells[1] = make("ammo_rifle_t1", 90)
		local ctx = ctxOf(inv)
		local before = snapshot(inv)
		t.ok(not InventoryMove.split(ctx, "cell", 1, 90), "tách hết là không tách")
		t.ok(not InventoryMove.split(ctx, "cell", 1, 0))
		t.ok(not InventoryMove.split(ctx, "cell", 1, 2.5))
		t.ok(InventoryMove.split(ctx, "cell", 1, 25))
		t.eq(inv.cells[1].count, 65)
		t.eq(inv.cells[2].count, 25)
		t.ok(inv.cells[1].uid ~= inv.cells[2].uid)
		sameTotals(t, before, snapshot(inv), "tách")
	end)

	t.test(
		"tách chồng: hết ô trống thì không tách; trong vật chứa thì chồng mới nằm ngay sau",
		function()
			local inv = Inventory.new()
			for index = 1, BASE do
				inv.cells[index] = make("ammo_mg_t1", 50)
			end
			t.ok(not InventoryMove.split(ctxOf(inv), "cell", 1, 10))
			local crate = { make("ammo_mg_t1", 60), make("item_bone", 1) }
			t.ok(InventoryMove.split(ctxOf(inv, crate), "container", 1, 20))
			t.eq(crate[1].count, 40)
			t.eq(crate[2].count, 20)
			t.eq(crate[3].id, "item_bone")
			inv.safe[1] = make("ammo_mg_t1", 30)
			t.ok(InventoryMove.split(ctxOf(inv), "safe", 1, 10))
			t.eq(inv.safe[2].count, 10)
		end
	)

	t.test(
		"tách thẳng vào ô chỉ định (Ctrl + kéo): ô trống, gộp cùng loại, từ chối chỗ sai",
		function()
			local inv = Inventory.new()
			inv.cells[1] = make("ammo_rifle_t1", 90)
			inv.cells[3] = make("ammo_rifle_t1", 50)
			inv.cells[4] = make("med_ct4", 1)
			local crate = { make("item_bone", 1) }
			local ctx = ctxOf(inv, crate)
			local before = snapshot(inv, crate)
			t.ok(InventoryMove.split(ctx, "cell", 1, 20, "cell", 5), "ô trống")
			t.eq(inv.cells[5].count, 20)
			t.eq(inv.cells[1].count, 70)
			t.ok(inv.cells[5].uid ~= inv.cells[1].uid)
			t.ok(InventoryMove.split(ctx, "cell", 1, 10, "cell", 3), "gộp vào chồng cùng loại")
			t.eq(inv.cells[3].count, 60)
			local limit = defs.ammo_rifle_t1.stack
			t.ok(not InventoryMove.split(ctx, "cell", 1, limit, "cell", 3), "vượt giới hạn chồng")
			t.ok(not InventoryMove.split(ctx, "cell", 1, 5, "cell", 4), "ô có món khác")
			t.ok(not InventoryMove.split(ctx, "cell", 1, 5, "cell", 1), "chính ô đó")
			t.ok(not InventoryMove.split(ctx, "cell", 1, 5, "equip", "gun1"), "ô trang bị")
			t.ok(not InventoryMove.split(ctx, "cell", 1, 5, "cell", BASE + 1), "ngoài số ô balo")
			t.ok(not InventoryMove.split(ctx, "cell", 1, 5, "container", 1), "vật chứa: ô có món khác")
			t.ok(InventoryMove.split(ctx, "cell", 1, 5, "container", 2), "vật chứa: ô ngay sau món cuối")
			t.eq(crate[2].count, 5)
			t.ok(not InventoryMove.split(ctx, "cell", 1, 5, "container", 9), "vật chứa: ô xa hơn món cuối")
			t.ok(InventoryMove.split(ctx, "container", 2, 2, "safe", 1), "từ vật chứa vào ô an toàn")
			t.eq(inv.safe[1].count, 2)
			t.ok(InventoryMove.split(ctxOf(inv), "cell", 1, 5, "safe", 2))
			t.ok(not InventoryMove.split(ctxOf(inv), "cell", 4, 1, "cell", 6), "chồng 1 không tách được")
			sameTotals(t, before, snapshot(inv, crate), "tách vào ô chỉ định")
			uniqueUids(t, inv, crate)
		end
	)

	t.test(
		"chuyển nhanh từ vật chứa: súng vào ô súng trống, đạn gộp vào chồng sẵn có",
		function()
			local inv = Inventory.new()
			inv.cells[1] = make("ammo_pistol_t1", 100)
			local crate = { make("wpn_glock_17", 1), make("ammo_pistol_t1", 50) }
			local ctx = ctxOf(inv, crate)
			local before = snapshot(inv, crate)
			t.ok(InventoryMove.quickMove(ctx, "container", 1))
			t.eq(inv.equipment.gun1.id, "wpn_glock_17")
			t.ok(InventoryMove.quickMove(ctx, "container", 1))
			t.eq(inv.cells[1].count, 120)
			t.eq(inv.cells[2].count, 30)
			t.eq(#crate, 0)
			sameTotals(t, before, snapshot(inv, crate), "chuyển nhanh vào người")
		end
	)

	t.test("chuyển nhanh khi đang mở vật chứa: từ người vào vật chứa", function()
		local inv = Inventory.new()
		inv.equipment.armor = make("gear_armor_t2", 1)
		inv.cells[1] = make("item_meat", 1)
		local crate = {}
		local ctx = ctxOf(inv, crate)
		t.ok(InventoryMove.quickMove(ctx, "cell", 1))
		t.ok(InventoryMove.quickMove(ctx, "equip", "armor"))
		t.eq(#crate, 2)
		t.eq(inv.equipment.armor, nil)
	end)

	t.test(
		"chuyển nhanh khi không mở gì: ô balo lên ô trang bị, rồi ô an toàn; ô an toàn về balo",
		function()
			local inv = Inventory.new()
			inv.cells[1] = make("gear_armor_t1", 1)
			inv.cells[2] = make("ammo_rifle_t2", 60)
			inv.cells[3] = make("item_parts", 1)
			local ctx = ctxOf(inv)
			t.ok(InventoryMove.quickMove(ctx, "cell", 1))
			t.eq(inv.equipment.armor.id, "gear_armor_t1")
			t.ok(InventoryMove.quickMove(ctx, "cell", 2))
			t.eq(inv.safe[1].count, 60)
			t.ok(InventoryMove.quickMove(ctx, "cell", 3), "đồ thường vào ô an toàn")
			t.ok(InventoryMove.quickMove(ctx, "safe", 1))
			t.eq(inv.cells[1].id, "ammo_rifle_t2")
			t.ok(InventoryMove.quickMove(ctx, "equip", "armor"))
			t.eq(inv.equipment.armor, nil)
		end
	)

	t.test("chuyển nhanh không có chỗ: không đổi gì", function()
		local inv = Inventory.new()
		inv.equipment.armor = make("gear_armor_t1", 1)
		inv.cells[1] = make("gear_armor_t2", 1) -- ô giáp đã có, giáp không vào ô an toàn
		t.ok(not InventoryMove.quickMove(ctxOf(inv), "cell", 1))
		t.eq(inv.cells[1].id, "gear_armor_t2")
	end)

	t.test("ngẫu nhiên 3000 thao tác: không mất, không nhân đôi, túi luôn hợp lệ", function()
		local inv = Inventory.new()
		inv.equipment.backpack = make("gear_backpack_bl5", 1)
		local pool = {
			"ammo_rifle_t1",
			"ammo_rifle_t3",
			"wpn_mp5",
			"gear_armor_t2",
			"gear_helmet_t1",
			"gear_backpack_bl1",
			"med_ct1",
			"item_parts",
			"gear_flashlight",
			"gear_rig_tn1a",
			"gear_rig_tn5a",
			"item_nu6",
		}
		local crate = {}
		for index, id in pool do
			table.insert(crate, make(id, math.min(defs[id].stack, 70)))
			Inventory.insert(inv, defs, BASE, make(id, math.min(defs[id].stack, 90)))
		end
		local before = snapshot(inv, crate)
		local places = { "cell", "safe", "equip", "quick", "container" }
		local slots = Inventory.EQUIP_SLOTS
		local seed = 7
		local function rand(n: number): number
			seed = (seed * 1103515245 + 12345) % 2147483648
			return seed % n + 1
		end
		local function key(place: string): any
			if place == "equip" then
				return slots[rand(#slots)]
			elseif place == "container" then
				return rand(#crate + 1)
			elseif place == "safe" then
				return rand(SAFE + 1)
			elseif place == "quick" then
				return rand(8)
			end
			return rand(22)
		end
		local done = 0
		-- Chỗ đang có đồ (để phần lớn thao tác có món để chuyển).
		local function occupied(): (string, any)
			local list: { { any } } = {}
			Inventory.each(inv, function(_, place, k)
				table.insert(list, { place, k })
			end)
			for index in crate do
				table.insert(list, { "container", index })
			end
			local pick = list[rand(#list)]
			return pick[1], pick[2]
		end
		for _ = 1, 3000 do
			local ctx = ctxOf(inv, if rand(4) == 1 then nil else crate)
			local action = rand(3)
			local from, fromKey = occupied()
			if from == "container" and ctx.container == nil then
				from, fromKey = "cell", key("cell")
			end
			local changed
			if action == 1 then
				local to = places[rand(#places)]
				changed = InventoryMove.move(ctx, from, fromKey, to, if rand(3) == 1 then nil else key(to))
			elseif action == 2 then
				if rand(2) == 1 then
					local to = places[rand(#places)]
					changed = InventoryMove.split(ctx, from, fromKey, rand(40), to, key(to))
				else
					changed = InventoryMove.split(ctx, from, fromKey, rand(40))
				end
			else
				changed = InventoryMove.quickMove(ctx, from, fromKey)
			end
			if changed then
				done += 1
			end
			t.eq(#Inventory.validate(inv, defs, BASE, SAFE), 0, "túi không hợp lệ")
			contiguous(t, crate)
		end
		t.ok(done > 500, `quá ít thao tác thành công ({done}), phép thử không đủ mạnh`)
		sameTotals(t, before, snapshot(inv, crate), "sau 3000 thao tác")
		uniqueUids(t, inv, crate)
	end)
end
