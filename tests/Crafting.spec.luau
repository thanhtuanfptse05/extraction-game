--!strict
local Craft = require("../src/Shared/Systems/Crafting")
local Items = require("../src/Shared/Data/Items")
local Inventory = require("../src/Shared/Core/Inventory")
local Transaction = require("../src/Shared/Core/Transaction")
local Config = require("../src/Shared/Config/Inventory")

return function(t)
	t.test("craft draws from bag and packed chest and sends overflow to delivery box", function()
		local bag = Inventory.new()
		local fabric = Items.byId.item_fabric
		local chest = { ["1"] = Inventory.newStack(fabric, 3) }
		local mail = {}
		bag.cells[1] = Inventory.newStack(fabric, 1)
		for i = 2, Config.baseCells do
			bag.cells[i] = Inventory.newStack(Items.byId.med_ct1, 1)
		end
		local places = {
			{ kind = "inventory", name = "body", ref = bag },
			{ kind = "stacks", name = "chest", ref = chest },
			{ kind = "stacks", name = "mail", ref = mail },
		}
		local function craft(batches: number)
			return Transaction.run({
				reason = "craft",
				places = places,
				apply = function(tx)
					if not Craft.consume(tx, { [fabric.id] = 2 }, { bag.cells, chest }, batches) then
						return false, "materials"
					end
					Craft.deliver(tx, { med_ct3 = 3 }, bag, mail, batches)
					return true, nil
				end,
			})
		end
		t.eq(craft(3), "aborted")
		t.eq(chest["1"].count, 3)
		local outcome, why = craft(2)
		t.eq(outcome, "ok", why)
		t.eq(chest["1"], nil)
		local received = 0
		for _, stack in mail do
			received += stack.count
		end
		t.eq(received + Inventory.countOf(bag, "med_ct3"), 6)
		t.ok(received > 0)
	end)

	t.test(
		"nâng bàn chế: bàn cấp 2 cần phòng bậc 2, bàn cấp 3 cần phòng bậc 4 (D-145, mốc Tuán chọn 01/01/2027)",
		function()
			t.eq(Craft.roomNeeded(1), 1)
			t.eq(Craft.roomNeeded(2), 2)
			t.eq(Craft.roomNeeded(3), 4)
			t.eq(Craft.roomReady(1, 2), false)
			t.eq(Craft.roomReady(2, 2), true)
			t.eq(Craft.roomReady(3, 3), false)
			t.eq(Craft.roomReady(4, 3), true)
			t.eq(Craft.roomReady(5, 3), true)
			-- Dựng bàn mới (cấp 1) không đòi bậc phòng.
			t.eq(Craft.roomReady(1, 1), true)
		end
	)
end
