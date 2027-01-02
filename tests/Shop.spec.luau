--!strict
local Items = require("../src/Shared/Data/Items")
local Inventory = require("../src/Shared/Core/Inventory")
local Shop = require("../src/Shared/Systems/Shop")
local Transaction = require("../src/Shared/Core/Transaction")
local Config = require("../src/Shared/Config/Inventory")
return function(t)
	t.test("D-118: đèn cũ vẫn đọc được nhưng không còn bán", function()
		t.eq(Shop.vendor(Items.byId.gear_flashlight), nil)
		t.eq(Shop.vendor(Items.byId.gear_headlamp), nil)
	end)
	local def = Items.byId.gear_armor_t1
	local price = Shop.price(def)
	local cart = { { id = def.id, count = 1, price = price }, { id = def.id, count = 1, price = price } }
	t.test("buy all or roll back on the last item", function()
		local inv = Inventory.new()
		local wallet = { money = price * 2 }
		for i = 1, Config.baseCells - 1 do
			inv.cells[i] = Inventory.newStack(def, 1)
		end
		local function buy()
			return Transaction.run({
				reason = "purchase",
				wallet = wallet,
				places = { { name = "bag", kind = "inventory", ref = inv } },
				apply = function(tx)
					return Shop.checkout(tx, inv, wallet, "gear", 1, cart)
				end,
			})
		end
		t.eq(buy(), "aborted")
		t.eq(wallet.money, 2 * price)
		t.eq(inv.cells[Config.baseCells], nil)
		inv.cells[1] = nil
		t.eq(buy(), "ok")
		t.eq(wallet.money, 0)
		t.eq(buy(), "aborted")
	end)
	t.test("sell the pending stack once, respecting wear", function()
		local stack = Inventory.newStack(def, 1)
		stack.durability = def.durability / 2
		local pending = { stack }
		local wallet = { money = 0 }
		local quote = Shop.offer(stack)
		t.eq(quote, math.floor(Shop.price(def) / 4))
		local function sell()
			return Transaction.run({
				reason = "sell",
				wallet = wallet,
				places = { { name = "pending", kind = "stacks", ref = pending } },
				apply = function(tx)
					return Shop.sell(tx, wallet, pending, quote)
				end,
			})
		end
		t.eq(sell(), "ok")
		t.eq(sell(), "aborted")
		t.eq(wallet.money, quote)
	end)
	t.test("recover to bag then mailbox exactly once", function()
		local inv = Inventory.new()
		for i = 1, Config.baseCells - 1 do
			inv.cells[i] = Inventory.newStack(def, 1)
		end
		local pending = { Inventory.newStack(def, 1), Inventory.newStack(def, 1) }
		local mailbox = {}
		Shop.restore(inv, pending, mailbox)
		Shop.restore(inv, pending, mailbox)
		t.eq(#mailbox, 1)
		t.eq(#pending, 0)
		t.ok(inv.cells[Config.baseCells] ~= nil)
	end)
	t.test("six shops have stock, no melee or high tier purchases", function()
		local vendors = {}
		for _, item in Items.list do
			local id = Shop.vendor(item)
			if id then
				t.ok((item.rank or 1) <= 5 and item.kind ~= "melee")
				vendors[id] = true
			end
		end
		for _, entry in Items.shopEntries do
			if entry.def and entry.vendor == "misc" then
				t.eq(Shop.vendor(entry.def), "misc")
				vendors.misc = true
			end
		end
		for _, id in { "weapons", "gear", "misc", "medic_trader", "supplies" } do
			t.ok(vendors[id], id)
		end
		t.eq(Shop.vendor(require("../src/Shared/Data/DevLoot").list[1].def), "materials")
	end)
	t.test("01.07: báo giá đúng ba món, từ chối giá cũ và xác nhận lặp", function()
		local pending = {}
		for _, id in { "item_gold_ring", "item_hard_drive", "item_tablet" } do
			table.insert(pending, Inventory.newStack(Items.byId[id], 1))
		end
		local wallet = { money = 137 }
		local function confirm(total)
			return Transaction.run({
				reason = "shop_confirm",
				wallet = wallet,
				places = { { name = "pendingSale", kind = "stacks", ref = pending } },
				apply = function(tx)
					return Shop.sell(tx, wallet, pending, total)
				end,
			})
		end
		t.eq(Shop.offer(pending[1]), 1700)
		t.eq(Shop.offer(pending[2]), 100)
		t.eq(Shop.offer(pending[3]), 580)
		t.eq(confirm(2379), "aborted")
		t.eq(#pending, 3)
		t.eq(wallet.money, 137)
		t.eq(confirm(2380), "ok")
		t.eq(confirm(2380), "aborted")
		t.eq(wallet.money, 2517)
		t.eq(#pending, 0)
	end)
	t.test("01.07: NPC từ chối đồ khởi đầu và nhiệm vụ", function()
		local stack = Inventory.newStack(Items.byId.item_camera, 1)
		stack.lock = "starter"
		t.eq(Shop.offer(stack), 0)
		stack.lock = "quest"
		t.eq(Shop.offer(stack), 0)
	end)
	t.test("CX-046: gói 10 và viên lẻ, báo giá chung khi tách dòng", function()
		local bullet = Items.byId.ammo_pistol_t1
		for _, row in { { 1, 1, 0 }, { 9, 9, 1 }, { 10, 4, 2 }, { 11, 5, 2 }, { 23, 11, 4 } } do
			local n = row[1]
			t.eq(Shop.price(bullet, n), row[2])
			t.eq(Shop.offer(Inventory.newStack(bullet, n)), row[3])
		end
		local lines = {}
		for _, n in { 9, 9, 5 } do
			table.insert(lines, { id = bullet.id, count = n, price = 1 })
		end
		t.eq(Shop.cartTotal(lines), 11)
		local bag = Inventory.new()
		local wallet = { money = 11 }
		local function buy()
			return Transaction.run({
				reason = "purchase",
				wallet = wallet,
				places = { { name = "bag", kind = "inventory", ref = bag } },
				apply = function(tx)
					return Shop.checkout(tx, bag, wallet, "weapons", 1, lines)
				end,
			})
		end
		lines[1].price = 4
		t.eq(buy(), "aborted")
		lines[1].price = 1
		t.eq(buy(), "ok")
		t.eq(wallet.money, 0)
		t.eq(bag.cells[1].count, 23)
	end)
	t.test("CX-046: thu mua gộp theo mã, chặn chồng khóa, hoàn đủ khi hủy", function()
		local bullet = Items.byId.ammo_pistol_t1
		local a, b = Inventory.newStack(bullet, 3), Inventory.newStack(bullet, 2)
		t.ok(Shop.canStage(a))
		t.eq(Shop.saleTotal({ a }), 0)
		t.eq(Shop.saleTotal({ a, b }), 1)
		t.eq(Shop.saleTotal({ a, Inventory.newStack(Items.byId.ammo_smg_t1, 2) }), 0)
		a.lock = "starter"
		t.eq(Shop.saleTotal({ a, b }), 0)
		a.lock = nil
		local bag = Inventory.new()
		Shop.restore(bag, { a, b }, {})
		t.eq(bag.cells[1].count, 5)
	end)
	t.test("CX-046: không có lời khi bán lại từng cỡ chồng đạn", function()
		for _, item in Items.list do
			if item.kind == "ammo" then
				for n = 1, item.stack do
					t.ok(Shop.price(item, n) >= Shop.offer(Inventory.newStack(item, n)))
				end
			end
		end
	end)
end
