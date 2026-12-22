--!strict
-- Hợp đồng GĐ2.0: giá treo bộ đồ (D-089, bản vẽ GĐ2.6 bản 2) là chỗ "rack" của InventoryMove.
-- Không mất, không nhân đôi đồ; balo hay túi đeo ngực còn đồ bên trong thì không tách riêng khỏi người hay giá.
local Inventory = require("../src/Shared/Util/Inventory")
local InventoryMove = require("../src/Shared/Util/InventoryMove")
local InventoryConfig = require("../src/Shared/Config/Inventory")
local Items = require("../src/Shared/Data/Items")

local defs = Items.byId
local BASE = InventoryConfig.baseCells
local SAFE = 2

local function make(id: string, count: number?)
	return Inventory.newStack(defs[id], count or 1)
end

local function ctxOf(inv, rack, container): any
	return { inv = inv, defs = defs, baseCells = BASE, safeCells = SAFE, rack = rack, container = container }
end

local function total(list: { any }): { [string]: number }
	local out: { [string]: number } = {}
	for _, inv in list do
		for id, n in Inventory.totals(inv) do
			out[id] = (out[id] or 0) + n
		end
	end
	return out
end

local function same(t, a: { [string]: number }, b: { [string]: number })
	for id, n in a do
		t.eq(b[id] or 0, n, id)
	end
	for id, n in b do
		t.eq(a[id] or 0, n, id)
	end
end

return function(t)
	t.test("giá treo: sáu ô, không có dao", function()
		t.eq(#InventoryMove.RACK_SLOTS, 6)
		t.eq(table.find(InventoryMove.RACK_SLOTS, "melee"), nil)
	end)

	t.test("giá treo: treo món lên đúng ô, sai ô thì không nhận", function()
		local inv, rack = Inventory.new(), Inventory.new()
		local armor = make("gear_armor_t2")
		inv.cells[1] = armor
		local ctx = ctxOf(inv, rack)
		t.ok(not InventoryMove.move(ctx, "cell", 1, "rack", "head"), "giáp không vào ô đội đầu")
		t.ok(not InventoryMove.move(ctx, "cell", 1, "rack", "melee"), "giá không có ô dao")
		t.ok(InventoryMove.move(ctx, "cell", 1, "rack", "armor"))
		t.eq(rack.equipment.armor, armor)
		t.eq(inv.cells[1], nil)
	end)

	-- Lỗi tìm khi chạy thử 22/12: giá đang mở mà server vẫn đưa danh sách rỗng của nguồn làm vật chứa, món không hợp ô
	-- nào của giá (dao) bị chuyển nhanh vào danh sách đó, ngoài giao dịch.
	t.test("giá treo: đang mở giá thì không có chỗ vật chứa", function()
		local inv, rack, list = Inventory.new(), Inventory.new(), {}
		inv.cells[1] = make("wpn_knife")
		inv.cells[2] = make("item_parts")
		local ctx = ctxOf(inv, rack, list)
		local place = InventoryMove.quickTarget(ctx, "cell", 1)
		t.ok(place ~= "container", "dao không vào vật chứa")
		InventoryMove.quickMove(ctx, "cell", 1)
		t.ok(not InventoryMove.move(ctx, "cell", 2, "container", 1))
		t.ok(not InventoryMove.put(ctx, "cell", 2))
		t.eq(#list, 0)
		t.eq(rack.equipment.melee, nil)
	end)

	t.test("giá treo: đổi súng trên người với súng trên giá", function()
		local inv, rack = Inventory.new(), Inventory.new()
		local mine, other = make("wpn_rifle_sample"), make("wpn_rifle_sample")
		inv.equipment.gun1 = mine
		rack.equipment.gun1 = other
		t.ok(InventoryMove.move(ctxOf(inv, rack), "equip", "gun1", "rack", "gun1"))
		t.eq(inv.equipment.gun1, other)
		t.eq(rack.equipment.gun1, mine)
	end)

	t.test("giá treo: balo trên giá còn đồ bên trong thì không lấy riêng được", function()
		local inv, rack = Inventory.new(), Inventory.new()
		rack.equipment.backpack = make("gear_backpack_sample")
		rack.cells[BASE + 1] = make("item_parts")
		local ctx = ctxOf(inv, rack)
		t.ok(not InventoryMove.move(ctx, "rack", "backpack", "cell", nil))
		t.ok(not InventoryMove.quickMove(ctx, "rack", "backpack"))
		t.ok(rack.equipment.backpack ~= nil)
		rack.cells[BASE + 1] = nil
		t.ok(InventoryMove.quickMove(ctx, "rack", "backpack"), "balo trống thì lấy được")
		t.ok(inv.equipment.backpack ~= nil)
	end)

	t.test("giá treo: balo đang đeo còn đồ trong ô balo thì không treo riêng được", function()
		local inv, rack = Inventory.new(), Inventory.new()
		inv.equipment.backpack = make("gear_backpack_sample")
		inv.cells[BASE + 2] = make("item_parts")
		t.ok(not InventoryMove.move(ctxOf(inv, rack), "equip", "backpack", "rack", "backpack"))
		t.eq(rack.equipment.backpack, nil)
	end)

	t.test("giá treo: không tách chồng vào hay ra khỏi giá", function()
		local inv, rack = Inventory.new(), Inventory.new()
		inv.cells[1] = make("ammo_rifle_sample", 60)
		rack.equipment.head = make("gear_helmet_t1")
		local ctx = ctxOf(inv, rack)
		t.ok(not InventoryMove.split(ctx, "cell", 1, 10, "rack", "head"))
		t.ok(not InventoryMove.split(ctx, "rack", "head", 1))
	end)

	t.test(
		"giá treo: chuyển nhanh món hợp ô trống của giá thì lên giá, món khác theo luật thường",
		function()
			local inv, rack = Inventory.new(), Inventory.new()
			inv.cells[1] = make("gear_helmet_t1")
			inv.cells[2] = make("med_bandage")
			local ctx = ctxOf(inv, rack)
			t.ok(InventoryMove.quickMove(ctx, "cell", 1))
			t.ok(rack.equipment.head ~= nil)
			InventoryMove.quickMove(ctx, "cell", 2)
			local count = 0
			for _ in rack.equipment do
				count += 1
			end
			t.eq(count, 1, "băng không lên giá")
			t.ok(InventoryMove.quickMove(ctx, "rack", "head"), "từ giá về người")
			t.ok(inv.equipment.head ~= nil)
		end
	)

	t.test(
		"1000 thao tác ngẫu nhiên với giá treo: tổng số đồ không đổi, cả hai túi luôn hợp lệ",
		function()
			local inv, rack = Inventory.new(), Inventory.new()
			inv.equipment.backpack = make("gear_backpack_sample")
			inv.equipment.gun1 = make("wpn_rifle_sample")
			inv.equipment.armor = make("gear_armor_t2")
			inv.cells[1] = make("gear_helmet_t1")
			inv.cells[2] = make("ammo_rifle_sample", 60)
			inv.cells[BASE + 1] = make("med_bandage")
			rack.equipment.gun2 = make("wpn_rifle_sample")
			rack.equipment.head = make("gear_helmet_t1")
			rack.equipment.backpack = make("gear_backpack_sample")
			rack.cells[BASE + 3] = make("item_parts")
			local before = total({ inv, rack })
			local places = { "cell", "equip", "rack", "safe", "quick" }
			local seed = 4242
			local function rand(n: number): number
				seed = (seed * 1103515245 + 12345) % 2147483648
				return seed % n + 1
			end
			local function key(place: string): any
				if place == "equip" then
					return Inventory.EQUIP_SLOTS[rand(#Inventory.EQUIP_SLOTS)]
				elseif place == "rack" then
					return InventoryMove.RACK_SLOTS[rand(#InventoryMove.RACK_SLOTS)]
				end
				return rand(16)
			end
			for _ = 1, 1000 do
				local ctx = ctxOf(inv, rack)
				local from = places[rand(#places)]
				if rand(2) == 1 then
					local to = places[rand(#places)]
					InventoryMove.move(ctx, from, key(from), to, if rand(3) == 1 then nil else key(to))
				else
					InventoryMove.quickMove(ctx, from, key(from))
				end
				t.eq(#Inventory.validate(inv, defs, BASE, SAFE), 0, "túi trên người không hợp lệ")
				t.eq(#Inventory.validate(rack, defs, BASE, SAFE), 0, "giá không hợp lệ")
				t.eq(rack.equipment.melee, nil)
			end
			same(t, before, total({ inv, rack }))
		end
	)
end
