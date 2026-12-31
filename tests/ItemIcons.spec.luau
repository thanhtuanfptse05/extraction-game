--!strict
local items = require("../src/Shared/Data/Items")
local index = require("../src/Client/UI/IconPixels")
return function(t)
	t.test("Active item icons resolve to a packed image", function()
		for _, def in items.list do
			local id = def.id
			if id == "gear_flashlight" or id == "gear_headlamp" then
				t.eq(index[id], nil)
				continue
			end
			local row = index[id]
			t.ok(row and row[3] >= 128 and row[4] >= (if def.kind == "gun" then 32 else 128), id)
			local small = index["small_" .. row[2]]
			t.eq(small[3], if def.kind == "gun" then 144 else 64)
			local page = require("../src/Client/UI/IconPixels/" .. row[1])
			t.ok(page[row[2]] and #page[row[2]] > 0, id)
			if def.kind == "gun" or def.kind == "attachment" then
				t.eq(row[2], id)
			end
			if def.kind == "gun" then
				t.eq(row[3], 256)
				t.ok(row[3] > row[4] and small[3] > small[4] and small[4] >= 20, id)
				t.eq(index[id .. "_wide"][2], id)
				t.eq(index["small_" .. id .. "_wide"][2], small[2])
			end
		end
	end)
	t.test("Different melee weapons and quest items do not share placeholder art", function()
		t.eq(index.wpn_hatchet[2], "cc2")
		t.eq(index.wpn_shovel[2], "cc3")
		t.eq(index.item_quest_beacon[2], "item_quest_beacon")
		t.eq(index.item_bp_bv1[2], "blueprint")
	end)
end
