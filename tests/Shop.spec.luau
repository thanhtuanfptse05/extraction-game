--!strict
local Items = require("../src/Shared/Data/Items")
local Inventory = require("../src/Shared/Util/Inventory")
local Shop = require("../src/Shared/Util/Shop")
local Transaction = require("../src/Shared/Util/Transaction")
local Config = require("../src/Shared/Config/Inventory")
return function(t)
	local def = Items.byId.gear_flashlight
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
					return Shop.checkout(tx, inv, wallet, "misc", 1, cart)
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
		t.eq(quote, math.floor(def.value / 2))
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
		for _, id in { "weapons", "gear", "misc", "medic_trader", "supplies" } do
			t.ok(vendors[id], id)
		end
		t.eq(Shop.vendor(require("../src/Shared/Data/DevLoot").list[1].def), "materials")
	end)
end
