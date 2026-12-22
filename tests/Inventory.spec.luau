--!strict
-- Túi đồ (A6): không mất đồ, không nhân đôi đồ (P0), đúng luật ô và xếp chồng.
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Kit = require("../src/Shared/Data/Kit")

local defs = Items.byId
local BASE = 6

local function sum(a: { [string]: number }, b: { [string]: number }): { [string]: number }
	local out: { [string]: number } = {}
	for id, n in a do
		out[id] = (out[id] or 0) + n
	end
	for id, n in b do
		out[id] = (out[id] or 0) + n
	end
	return out
end

local function containerTotals(list: { any }): { [string]: number }
	local out: { [string]: number } = {}
	for _, stack in list do
		out[stack.id] = (out[stack.id] or 0) + stack.count
	end
	return out
end

local function same(t, a: { [string]: number }, b: { [string]: number }, message: string)
	for id, n in a do
		t.eq(b[id] or 0, n, `{message}: {id}`)
	end
	for id, n in b do
		t.eq(a[id] or 0, n, `{message}: {id}`)
	end
end

-- Bản ghi mới có uid (hợp đồng v3), như đồ bốc ra từ vật chứa.
local function make(id: string, count: number, mag: number?)
	local stack = Inventory.newStack(defs[id], count, mag)
	return stack
end

local function kitInventory()
	return Inventory.fromKit(Kit, defs, BASE, function(id: string): number?
		return if id == "wpn_rifle_sample" then 30 else nil
	end)
end

return function(t)
	t.test("bộ đồ mẫu: đủ món, 20 ô, sức mang thêm 15 kg", function()
		local inv = kitInventory()
		t.eq(#Inventory.validate(inv, defs, BASE), 0)
		t.eq(Inventory.cellCount(inv, defs, BASE), 20)
		t.eq(Inventory.capacity(inv, defs, 30), 45)
		t.eq(Inventory.countOf(inv, "ammo_rifle_sample"), 90)
		t.eq(Inventory.countOf(inv, "med_bandage"), 2)
		t.eq(inv.equipment.gun1.mag, 30)
		-- 90 viên = 1 ô (120 một ô), 2 băng, 2 nước tăng lực, 2 loot, 2 đồ hộp, 2 chai nước (A8) = 11 ô
		local used = 0
		for _ in inv.cells do
			used += 1
		end
		t.eq(used, 11)
		t.eq(Inventory.countOf(inv, "item_canned_food"), 2)
		t.eq(Inventory.countOf(inv, "item_water_bottle"), 2)
	end)

	t.test("không balo chỉ có 6 ô, đầy thì không nhặt thêm", function()
		local inv = Inventory.new()
		t.eq(Inventory.add(inv, defs, BASE, "item_parts", 10), 6)
		t.eq(Inventory.add(inv, defs, BASE, "item_meat", 1), 0)
	end)

	t.test("đạn xếp chồng tối đa 120 một ô", function()
		local inv = Inventory.new()
		t.eq(Inventory.add(inv, defs, BASE, "ammo_rifle_sample", 250), 250)
		t.eq(inv.cells[1].count, 120)
		t.eq(inv.cells[2].count, 120)
		t.eq(inv.cells[3].count, 10)
	end)

	t.test("số lượng sai bị từ chối", function()
		local inv = Inventory.new()
		t.eq(Inventory.add(inv, defs, BASE, "ammo_rifle_sample", 0), 0)
		t.eq(Inventory.add(inv, defs, BASE, "ammo_rifle_sample", -5), 0)
		t.eq(Inventory.add(inv, defs, BASE, "ammo_rifle_sample", 1.5), 0)
		t.eq(Inventory.add(inv, defs, BASE, "khong_co", 1), 0)
	end)

	t.test("thay đạn lấy đúng số viên, ô trống thì xóa", function()
		local inv = Inventory.new()
		Inventory.add(inv, defs, BASE, "ammo_rifle_sample", 70)
		t.eq(Inventory.consume(inv, "ammo_rifle_sample", 25), 25)
		t.eq(Inventory.countOf(inv, "ammo_rifle_sample"), 45)
		t.eq(Inventory.consume(inv, "ammo_rifle_sample", 100), 45)
		t.eq(next(inv.cells), nil)
	end)

	t.test("không tháo được balo khi ô của balo còn đồ", function()
		local inv = kitInventory()
		Inventory.add(inv, defs, BASE, "item_parts", 5) -- lấn sang ô 9 trở đi
		t.eq(Inventory.removeAt(inv, defs, BASE, "equip", "backpack"), nil)
		t.ok(inv.equipment.backpack ~= nil)
	end)

	t.test("lấy từ vật chứa: không vừa hết thì phần dư ở lại, giữ uid", function()
		local inv = Inventory.new()
		Inventory.add(inv, defs, BASE, "item_parts", 5)
		Inventory.add(inv, defs, BASE, "ammo_rifle_sample", 100) -- ô thứ 6, còn chỗ cho 20 viên
		local container = { make("ammo_rifle_sample", 60) }
		local uid = container[1].uid
		local before = sum(Inventory.totals(inv), containerTotals(container))
		local moved = Inventory.takeFrom(container, 1, inv, defs, BASE)
		t.eq(moved, 20)
		t.eq(container[1].count, 40)
		t.eq(container[1].uid, uid, "phần dư giữ uid cũ")
		same(t, before, sum(Inventory.totals(inv), containerTotals(container)), "tổng đổi")
	end)

	t.test("súng lấy từ xác vào ô súng trống, giữ số đạn trong băng", function()
		local inv = Inventory.new()
		local container = { make("wpn_rifle_sample", 1, 12) }
		t.eq(Inventory.takeFrom(container, 1, inv, defs, BASE), 1)
		t.eq(inv.equipment.gun1.mag, 12)
		t.eq(#container, 0)
	end)

	t.test("bỏ vào vật chứa rồi lấy lại: tổng không đổi", function()
		local inv = kitInventory()
		local container = {}
		local before = Inventory.totals(inv)
		t.ok(Inventory.putInto(container, inv, defs, BASE, "cell", 1))
		t.ok(Inventory.putInto(container, inv, defs, BASE, "equip", "gun1"))
		t.ok(not Inventory.putInto(container, inv, defs, BASE, "cell", 999))
		t.ok(not Inventory.putInto(container, inv, defs, BASE, "equip", "khong_co"))
		Inventory.takeAll(container, inv, defs, BASE)
		t.eq(#container, 0)
		same(t, before, Inventory.totals(inv), "sau khi lấy lại")
	end)

	t.test("trang bị và tháo: đổi chỗ, không mất món nào", function()
		local inv = kitInventory()
		Inventory.add(inv, defs, BASE, "wpn_rifle_sample", 1)
		local before = Inventory.totals(inv)
		local cell = 0
		for index, stack in inv.cells do
			if stack.id == "wpn_rifle_sample" then
				cell = index
			end
		end
		t.ok(Inventory.equipFromCell(inv, defs, BASE, cell))
		t.ok(inv.equipment.gun2 ~= nil)
		t.ok(Inventory.unequip(inv, defs, BASE, "gun2"))
		t.ok(not Inventory.unequip(inv, defs, BASE, "gun2"))
		same(t, before, Inventory.totals(inv), "sau khi trang bị")
	end)

	t.test("thử ngẫu nhiên 2000 lệnh: tổng đồ túi + vật chứa luôn giữ nguyên", function()
		local seed = 12345
		local function rand(a: number, b: number): number
			seed = (seed * 1103515245 + 12345) % 2147483648
			return a + seed % (b - a + 1)
		end
		local inv = kitInventory()
		local container = {
			make("ammo_rifle_sample", 45),
			make("wpn_rifle_sample", 1, 5),
			make("gear_backpack_sample", 1),
			make("item_meat", 1),
		}
		local before = sum(Inventory.totals(inv), containerTotals(container))
		local slots = { "backpack", "gun1", "gun2", "melee", "armor", "head", "bad" }
		for _ = 1, 2000 do
			local action = rand(1, 7)
			if action == 1 then
				Inventory.takeFrom(container, rand(0, #container + 1), inv, defs, BASE)
			elseif action == 2 then
				Inventory.putInto(container, inv, defs, BASE, "cell", rand(0, 22))
			elseif action == 3 then
				Inventory.putInto(container, inv, defs, BASE, "equip", slots[rand(1, #slots)])
			elseif action == 4 then
				Inventory.equipFromCell(inv, defs, BASE, rand(0, 22))
			elseif action == 5 then
				Inventory.unequip(inv, defs, BASE, slots[rand(1, #slots)])
			elseif action == 6 then
				Inventory.takeAll(container, inv, defs, BASE)
			else
				local id = container[1] and container[1].id
				if id then
					-- chuyển qua lại giữa túi và vật chứa
					local taken = Inventory.consume(inv, id, rand(1, 30))
					while taken > 0 do
						local part = math.min(taken, defs[id].stack)
						table.insert(container, make(id, part))
						taken -= part
					end
				end
			end
			local problems = Inventory.validate(inv, defs, BASE)
			t.eq(#problems, 0, table.concat(problems, "; "))
			-- Không uid nào nằm hai chỗ cùng lúc (P0: nhân đôi đồ).
			local seen: { [string]: boolean } = {}
			Inventory.each(inv, function(stack)
				seen[stack.uid] = true
			end)
			for _, stack in container do
				t.ok(not seen[stack.uid], `uid {stack.uid} nằm ở cả túi và vật chứa`)
				seen[stack.uid] = true
			end
		end
		same(t, before, sum(Inventory.totals(inv), containerTotals(container)), "sau 2000 lệnh")
	end)

	-- Hợp đồng v3 (GĐ0.2)
	t.test(
		"mỗi món có uid riêng; chuyển chỗ giữ uid; gộp chồng thì uid phần gộp vào mất",
		function()
			local inv = kitInventory()
			local seen: { [string]: boolean } = {}
			Inventory.each(inv, function(stack)
				t.ok(type(stack.uid) == "string" and stack.uid ~= "", "có uid")
				t.ok(not seen[stack.uid], "uid không trùng")
				seen[stack.uid] = true
			end)
			local watch = make("item_old_watch", 1)
			local container = { watch }
			Inventory.takeFrom(container, 1, inv, defs, BASE)
			local found = false
			Inventory.each(inv, function(stack)
				if stack.uid == watch.uid then
					found = true
				end
			end)
			t.ok(found, "đồng hồ giữ uid khi vào túi")
			local ammo = make("ammo_rifle_sample", 10)
			Inventory.takeFrom({ ammo }, 1, inv, defs, BASE)
			local ammoUids = 0
			Inventory.each(inv, function(stack)
				if stack.uid == ammo.uid then
					ammoUids += 1
				end
			end)
			t.eq(ammoUids, 0, "10 viên gộp vào chồng 90 viên, uid của 10 viên mất")
			t.eq(Inventory.countOf(inv, "ammo_rifle_sample"), 100)
		end
	)

	t.test("mác khóa: đồ khóa không gộp chồng với đồ thường", function()
		local inv = Inventory.new()
		Inventory.add(inv, defs, BASE, "ammo_rifle_sample", 50)
		local locked = make("ammo_rifle_sample", 30)
		locked.lock = "starter"
		local moved, placed = Inventory.insert(inv, defs, BASE, locked)
		t.eq(moved, 30)
		t.ok(placed, "nằm riêng một ô")
		local stacks = 0
		for _, stack in inv.cells do
			if stack.id == "ammo_rifle_sample" then
				stacks += 1
			end
		end
		t.eq(stacks, 2)
		t.eq(
			Inventory.room(inv, defs, BASE, "ammo_rifle_sample"),
			70 + 4 * 120,
			"chồng khóa không tính chỗ trống"
		)
	end)

	-- Món mẫu cho nhóm chưa có trong Data (giáp, mũ, đèn): chỉ dùng trong test.
	local extra: { [string]: any } = table.clone(defs)
	extra.gear_armor_test = {
		id = "gear_armor_test",
		kind = "armor",
		nameKey = "x",
		weight = 5,
		value = 100,
		stack = 1,
		rank = 3,
		durability = 50,
	}
	extra.gear_helmet_test = {
		id = "gear_helmet_test",
		kind = "helmet",
		nameKey = "x",
		weight = 1,
		value = 60,
		stack = 1,
		rank = 2,
		durability = 30,
	}
	extra.gear_hat_test = {
		id = "gear_hat_test",
		kind = "headgear",
		nameKey = "x",
		weight = 1,
		value = 40,
		stack = 1,
		rank = 1,
		durability = 20,
	}
	extra.item_light_test = {
		id = "item_light_test",
		kind = "light",
		nameKey = "x",
		weight = 0.3,
		value = 20,
		stack = 1,
		rank = 1,
		durability = 40,
	}

	t.test("giáp vào ô giáp, giáp đầu và mũ đặc biệt chung một ô đội đầu", function()
		local inv = Inventory.new()
		t.eq(Inventory.add(inv, extra, BASE, "gear_armor_test", 1, nil, true), 1)
		t.eq(inv.equipment.armor and inv.equipment.armor.id, "gear_armor_test")
		t.eq(inv.equipment.armor and inv.equipment.armor.durability, 50, "độ bền đầy khi mới")
		t.eq(Inventory.add(inv, extra, BASE, "gear_helmet_test", 1, nil, true), 1)
		t.eq(inv.equipment.head and inv.equipment.head.id, "gear_helmet_test")
		t.eq(Inventory.add(inv, extra, BASE, "gear_hat_test", 1, nil, true), 1)
		t.eq(inv.equipment.head and inv.equipment.head.id, "gear_helmet_test", "ô đội đầu đã có giáp đầu")
		local hatCell = 0
		for index, stack in inv.cells do
			if stack.id == "gear_hat_test" then
				hatCell = index
			end
		end
		t.ok(Inventory.equipFromCell(inv, extra, BASE, hatCell), "đội mũ thì giáp đầu xuống ô")
		t.eq(inv.equipment.head and inv.equipment.head.id, "gear_hat_test")
		t.eq(inv.cells[hatCell] and inv.cells[hatCell].id, "gear_helmet_test")
		t.eq(#Inventory.validate(inv, extra, BASE), 0)
	end)

	t.test("ô an toàn: không chứa món trang bị và đèn; chứa đạn; chết vẫn giữ", function()
		local inv = Inventory.new()
		inv.safe[1] = make("ammo_rifle_sample", 120)
		t.eq(#Inventory.validate(inv, defs, BASE, 2), 0)
		inv.safe[2] = Inventory.newStack(extra.item_light_test, 1)
		t.ok(#Inventory.validate(inv, extra, BASE, 2) > 0, "đèn không được vào ô an toàn")
		inv.safe[2] = make("wpn_knife", 1)
		t.ok(#Inventory.validate(inv, defs, BASE, 2) > 0, "dao không được vào ô an toàn")
		inv.safe[2] = nil
		inv.safe[3] = make("med_bandage", 1)
		t.ok(#Inventory.validate(inv, defs, BASE, 2) > 0, "chỉ có 2 ô an toàn")
		t.ok(not Inventory.safeAllows(defs.gear_backpack_sample))
		t.ok(Inventory.safeAllows(defs.med_bandage))
	end)

	t.test("kiểm túi đồ bắt được uid trùng và độ bền sai", function()
		local inv = Inventory.new()
		local a = make("item_meat", 1)
		inv.cells[1] = a
		inv.cells[2] = Inventory.copyStack(a)
		t.ok(#Inventory.validate(inv, defs, BASE) > 0, "uid trùng")
		inv.cells[2] = nil
		local armor = Inventory.newStack(extra.gear_armor_test, 1)
		armor.durability = 60
		inv.equipment.armor = armor
		t.ok(#Inventory.validate(inv, extra, BASE) > 0, "độ bền lớn hơn tối đa")
	end)

	t.test("nạp đạn theo loại đạn", function()
		local inv = kitInventory()
		t.eq(Inventory.ammoCount(inv, defs, "rifle"), 90)
		t.eq(Inventory.ammoCount(inv, defs, "pistol"), 0)
		t.eq(Inventory.pickAmmo(inv, defs, "rifle", nil), "ammo_rifle_sample")
		t.eq(Inventory.pickAmmo(inv, defs, "pistol", nil), nil)
	end)

	-- GĐ1.0: copyStack dùng ở giao dịch (hoàn tác) và lúc đọc hồ sơ: thiếu trường nào là mất trường đó.
	t.test("copyStack giữ mọi trường của một món", function()
		local full = {
			uid = "u1",
			id = "wpn_rifle_sample",
			count = 1,
			mag = 12,
			magAmmo = "ammo_rifle_t3",
			durability = 40,
			maxDurability = 90,
			lock = "quest",
			quest = "q1",
			ammoPick = "ammo_rifle_t5",
			fireMode = "burst",
			points = 12.5,
		} :: any
		local copy = Inventory.copyStack(full) :: any
		for key, value in full do
			t.eq(copy[key], value, `copyStack mất trường {key}`)
		end
		t.ok(copy ~= full, "phải là bản sao")
	end)

	-- Báo từ luồng giáp, đạn (19/12): súng trong bộ đồ mẫu có băng nạp sẵn nhưng không ghi magAmmo,
	-- nên không biết băng đang chứa đạn cấp nào.
	t.test("bộ đồ mẫu nạp sẵn băng thì ghi đạn trong băng", function()
		local inv = Inventory.fromKit(Kit, defs, BASE, function(id: string): (number?, string?)
			if id == "wpn_rifle_sample" then
				return 30, "ammo_rifle_sample"
			end
			return nil, nil
		end)
		t.eq(inv.equipment.gun1.mag, 30)
		t.eq(inv.equipment.gun1.magAmmo, "ammo_rifle_sample")
		t.eq(inv.equipment.melee.magAmmo, nil)
	end)

	t.test("đạn cấp thấp nhất của một loại đạn", function()
		t.eq(Inventory.lowestAmmo(defs, "rifle"), "ammo_rifle_sample")
		t.eq(Inventory.lowestAmmo(defs, "pistol"), "ammo_pistol_t1")
		t.eq(Inventory.lowestAmmo(defs, "laser"), nil)
	end)
end
