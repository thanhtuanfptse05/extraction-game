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

	t.test("lấy từ vật chứa: không vừa hết thì phần dư ở lại", function()
		local inv = Inventory.new()
		Inventory.add(inv, defs, BASE, "item_parts", 5)
		local container = { { id = "ammo_rifle_sample", count = 160 } }
		local before = sum(Inventory.totals(inv), containerTotals(container))
		local moved = Inventory.takeFrom(container, 1, inv, defs, BASE)
		t.eq(moved, 120)
		t.eq(container[1].count, 40)
		same(t, before, sum(Inventory.totals(inv), containerTotals(container)), "tổng đổi")
	end)

	t.test("súng lấy từ xác vào ô súng trống, giữ số đạn trong băng", function()
		local inv = Inventory.new()
		local container = { { id = "wpn_rifle_sample", count = 1, mag = 12 } }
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
			{ id = "ammo_rifle_sample", count = 45 },
			{ id = "wpn_rifle_sample", count = 1, mag = 5 },
			{ id = "gear_backpack_sample", count = 1 },
			{ id = "item_meat", count = 1 },
		}
		local before = sum(Inventory.totals(inv), containerTotals(container))
		local slots = { "backpack", "gun1", "gun2", "melee", "bad" }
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
					if taken > 0 then
						table.insert(container, { id = id, count = taken })
					end
				end
			end
			local problems = Inventory.validate(inv, defs, BASE)
			t.eq(#problems, 0, table.concat(problems, "; "))
		end
		same(t, before, sum(Inventory.totals(inv), containerTotals(container)), "sau 2000 lệnh")
	end)
end
