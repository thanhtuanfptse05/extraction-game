--!strict
-- Hợp đồng GĐ2.0: vật đang mở là lưới ô cố định (rương kho, D-012) hoặc chỉ lấy ra (hòm nhận đồ, D-018).
-- Không mất đồ, không nhân đôi đồ (P0); món trong rương nằm yên ở ô của nó; rương đầy thì không cất thêm.
local Inventory = require("../src/Shared/Util/Inventory")
local InventoryMove = require("../src/Shared/Util/InventoryMove")
local Items = require("../src/Shared/Data/Items")

local defs = Items.byId
local BASE = 6
local SAFE = 2
local CELLS = 8

local function make(id: string, count: number)
	return Inventory.newStack(defs[id], count)
end

local function gridCtx(inv, chest: { [number]: any }, cells: number?): any
	return {
		inv = inv,
		defs = defs,
		baseCells = BASE,
		safeCells = SAFE,
		container = chest,
		containerCells = cells or CELLS,
	}
end

local function mailCtx(inv, mail: { any }): any
	return { inv = inv, defs = defs, baseCells = BASE, safeCells = SAFE, container = mail, containerTakeOnly = true }
end

local function totals(inv, chest: { [number]: any }): { [string]: number }
	local out: { [string]: number } = Inventory.totals(inv)
	for _, stack in chest do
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

local function uniqueUids(t, inv, chest: { [number]: any })
	local seen: { [string]: boolean } = {}
	Inventory.each(inv, function(stack)
		t.ok(not seen[stack.uid], `uid trùng {stack.uid}`)
		seen[stack.uid] = true
	end)
	for _, stack in chest do
		t.ok(not seen[stack.uid], `uid trùng {stack.uid}`)
		seen[stack.uid] = true
	end
end

return function(t)
	t.test("rương kho: cất vào đúng ô đã chọn, ô khác vẫn trống", function()
		local inv = Inventory.new()
		local stack = make("item_parts", 1)
		inv.cells[1] = stack
		local chest = {}
		t.ok(InventoryMove.move(gridCtx(inv, chest), "cell", 1, "container", 5))
		t.eq(chest[5], stack)
		t.eq(chest[1], nil)
		t.eq(inv.cells[1], nil)
	end)

	t.test("rương kho: lấy món ra thì các món khác nằm yên ở ô của nó", function()
		local inv = Inventory.new()
		local a, b = make("item_parts", 1), make("item_bone", 1)
		local chest = { [2] = a, [6] = b }
		t.ok(InventoryMove.move(gridCtx(inv, chest), "container", 2, "cell", 1))
		t.eq(inv.cells[1], a)
		t.eq(chest[2], nil)
		t.eq(chest[6], b)
	end)

	t.test("rương kho: không cất vào ô ngoài số ô của rương", function()
		local inv = Inventory.new()
		inv.cells[1] = make("item_parts", 1)
		local chest = {}
		t.ok(not InventoryMove.move(gridCtx(inv, chest), "cell", 1, "container", CELLS + 1))
		t.ok(inv.cells[1] ~= nil)
	end)

	t.test("rương kho đầy: thả không chỉ ô thì không cất, đồ ở lại trên người", function()
		local inv = Inventory.new()
		local stack = make("item_parts", 1)
		inv.cells[1] = stack
		local chest = {}
		for index = 1, 3 do
			chest[index] = make("item_bone", 1)
		end
		local ctx = gridCtx(inv, chest, 3)
		t.ok(not InventoryMove.move(ctx, "cell", 1, "container", nil))
		t.ok(not InventoryMove.put(ctx, "cell", 1))
		t.ok(not InventoryMove.quickMove(ctx, "cell", 1))
		t.eq(inv.cells[1], stack)
	end)

	t.test(
		"rương kho: thả không chỉ ô thì gộp chồng trước, rồi vào ô trống đầu tiên",
		function()
			local inv = Inventory.new()
			inv.cells[1] = make("ammo_rifle_sample", 100)
			local chest = { [3] = make("ammo_rifle_sample", 60) }
			local ctx = gridCtx(inv, chest)
			local before = totals(inv, chest)
			t.ok(InventoryMove.put(ctx, "cell", 1))
			t.eq(chest[3].count, 120)
			t.eq(chest[1].count, 40)
			t.eq(inv.cells[1], nil)
			sameTotals(t, before, totals(inv, chest), "sau khi cất đạn")
			uniqueUids(t, inv, chest)
		end
	)

	t.test("rương kho: đổi chỗ món trong rương với món trên người", function()
		local inv = Inventory.new()
		local a, b = make("item_parts", 1), make("item_bone", 1)
		inv.cells[1] = a
		local chest = { [4] = b }
		t.ok(InventoryMove.move(gridCtx(inv, chest), "cell", 1, "container", 4))
		t.eq(chest[4], a)
		t.eq(inv.cells[1], b)
	end)

	t.test("rương kho: tách chồng trong rương vào ô trống đầu tiên, uid mới", function()
		local inv = Inventory.new()
		local chest = { [2] = make("ammo_rifle_sample", 100) }
		local ctx = gridCtx(inv, chest)
		t.ok(InventoryMove.split(ctx, "container", 2, 30))
		t.eq(chest[2].count, 70)
		t.eq(chest[1].count, 30)
		t.ok(chest[1].uid ~= chest[2].uid)
		-- Tách thẳng vào một ô chỉ định của rương.
		t.ok(InventoryMove.split(ctx, "container", 2, 10, "container", 7))
		t.eq(chest[7].count, 10)
		t.eq(chest[2].count, 60)
	end)

	t.test("rương kho đầy: tách chồng trong rương không được", function()
		local inv = Inventory.new()
		local chest = { [1] = make("ammo_rifle_sample", 100), [2] = make("item_bone", 1) }
		t.ok(not InventoryMove.split(gridCtx(inv, chest, 2), "container", 1, 30))
		t.eq(chest[1].count, 100)
	end)

	t.test("rương kho: lấy hết những gì vừa, phần không vừa nằm yên ở ô cũ", function()
		local inv = Inventory.new() -- không balo: BASE ô
		local chest = {}
		for index = 1, CELLS do
			chest[index] = make("item_bone", 1)
		end
		local ctx = gridCtx(inv, chest)
		local before = totals(inv, chest)
		t.eq(InventoryMove.takeAll(ctx), BASE)
		local left = 0
		for index, stack in chest do
			left += stack.count
			t.ok(index > BASE, "món không vừa phải nằm yên ở ô cũ")
		end
		t.eq(left, CELLS - BASE)
		sameTotals(t, before, totals(inv, chest), "sau khi lấy hết")
		t.eq(#Inventory.validate(inv, defs, BASE, SAFE), 0)
	end)

	t.test(
		"hòm nhận đồ: lấy ra được, không cất vào, không đổi chỗ, không tách bên trong",
		function()
			local inv = Inventory.new()
			local mine = make("item_parts", 1)
			inv.cells[1] = mine
			local gift = make("item_bone", 1)
			local ammo = make("ammo_rifle_sample", 100)
			local mail = { gift, ammo }
			local ctx = mailCtx(inv, mail)
			t.ok(not InventoryMove.move(ctx, "cell", 1, "container", nil), "cất vào hòm")
			t.ok(not InventoryMove.put(ctx, "cell", 1), "cất vào hòm bằng put")
			t.ok(not InventoryMove.move(ctx, "container", 1, "cell", 1), "đổi chỗ với món trên người")
			t.ok(not InventoryMove.split(ctx, "container", 2, 10), "tách trong hòm")
			t.ok(not InventoryMove.split(ctx, "cell", 1, 1, "container", 3), "tách vào hòm")
			t.eq(#mail, 2)
			t.eq(inv.cells[1], mine)
			-- Chuyển nhanh món trên người khi đang mở hòm: không bao giờ vào hòm.
			InventoryMove.quickMove(ctx, "cell", 1)
			t.eq(#mail, 2)
			-- Lấy ra: như vật chứa thường.
			t.ok(InventoryMove.move(ctx, "container", 1, "cell", 2))
			t.eq(inv.cells[2], gift)
			t.eq(#mail, 1)
			t.ok(InventoryMove.takeAll(ctx) > 0)
			t.eq(#mail, 0)
		end
	)

	t.test(
		"2000 thao tác ngẫu nhiên với rương kho: tổng số đồ không đổi, uid không trùng, không món nào ra ngoài ô",
		function()
			local inv = Inventory.new()
			inv.equipment.backpack = make("gear_backpack_sample", 1)
			inv.cells[1] = make("ammo_rifle_sample", 120)
			inv.cells[2] = make("ammo_rifle_sample", 45)
			inv.cells[3] = make("med_bandage", 1)
			inv.cells[4] = make("item_parts", 1)
			inv.cells[5] = make("wpn_rifle_sample", 1)
			inv.cells[6] = make("item_canned_food", 1)
			local chest: { [number]: any } = {
				[1] = make("ammo_rifle_sample", 80),
				[3] = make("item_bone", 1),
				[4] = make("med_bandage", 1),
				[8] = make("wpn_knife", 1),
			}
			local before = totals(inv, chest)
			local places = { "cell", "safe", "equip", "quick", "container" }
			local slots = Inventory.EQUIP_SLOTS
			local seed = 20261222
			local function rand(n: number): number
				seed = (seed * 1103515245 + 12345) % 2147483648
				return seed % n + 1
			end
			local function key(place: string): any
				if place == "equip" then
					return slots[rand(#slots)]
				elseif place == "container" then
					return rand(CELLS + 1)
				elseif place == "safe" then
					return rand(SAFE + 1)
				elseif place == "quick" then
					return rand(8)
				end
				return rand(22)
			end
			local function occupied(): (string, any)
				local list: { { any } } = {}
				Inventory.each(inv, function(_, place, k)
					table.insert(list, { place, k })
				end)
				for index in chest do
					table.insert(list, { "container", index })
				end
				local pick = list[rand(#list)]
				return pick[1], pick[2]
			end
			local done = 0
			for _ = 1, 2000 do
				local ctx = gridCtx(inv, chest)
				local action = rand(5)
				local from, fromKey = occupied()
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
				elseif action == 3 then
					changed = InventoryMove.quickMove(ctx, from, fromKey)
				elseif action == 4 then
					changed = if from == "container"
						then InventoryMove.take(ctx, fromKey) > 0
						else InventoryMove.put(ctx, from, fromKey)
				else
					changed = rand(20) == 1 and InventoryMove.takeAll(ctx) > 0
				end
				if changed then
					done += 1
				end
				t.eq(#Inventory.validate(inv, defs, BASE, SAFE), 0, "túi không hợp lệ")
				for index, stack in chest do
					t.ok(index >= 1 and index <= CELLS and index == math.floor(index), `ô rương sai: {index}`)
					local def = defs[stack.id]
					t.ok(stack.count >= 1 and stack.count <= def.stack, `chồng sai ở ô rương {index}`)
				end
			end
			t.ok(done > 500, `quá ít thao tác thành công ({done}), phép thử không đủ mạnh`)
			sameTotals(t, before, totals(inv, chest), "sau 2000 thao tác")
			uniqueUids(t, inv, chest)
		end
	)
end
