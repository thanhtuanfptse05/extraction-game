--!strict
local H = require("../src/Shared/Systems/Headset")
local items = require("../src/Shared/Data/Items")
return function(t)
	t.test("Tai nghe mũ thật 1–7 kể cả độ bền 0", function()
		t.eq(H.fromInventory(nil, items.byId), 1)
		for tier, mul in { 1.05, 1.12, 1.2, 1.28, 1.36, 1.43, 1.5 } do
			for _, dur in { 0, 10 } do
				local inv: any = { equipment = { head = { id = `gear_helmet_t{tier}`, durability = dur } } }
				t.eq(H.fromInventory(inv, items.byId), mul)
				for _, kind in { "gunshot", "monster", "footstep" } do
					t.eq(H.effectiveRange(160, mul, kind), 160 * mul)
				end
			end
		end
	end)
end
