--!strict
local Inspect = require("../src/Shared/Util/Inspect")
local Items = require("../src/Shared/Data/Items")
return function(t)
	t.test("CX-073: chỉ 14 món sưu tầm bậc 7 được khoe", function()
		local n = 0
		for id, def in Items.byId do
			if Inspect.code(id) then
				n += 1
				t.ok(def.kind == "loot" and def.rank == 7)
				t.ok(Inspect.allowed("cell", 1, id, def.kind, nil, nil))
				t.ok(not Inspect.allowed("container", 1, id, def.kind, nil, nil))
			end
		end
		t.ok(n == 14)
	end)
	t.test("CX-073: phải sở hữu đúng uid, đúng súng đang cầm", function()
		local inv = { cells = {}, quick = {}, safe = { [3] = { uid = "sample", id = "item_gd4_mn30" } } }
		t.ok(Inspect.owned(inv, "sample") == "mn30")
		t.ok(not Inspect.owned(inv, "mn30") and not Inspect.owned(inv, {}))
		t.ok(not Inspect.allowed("equip", "gun2", "rifle", "gun", "gun1", "rifle"))
		t.ok(Inspect.allowed("equip", "gun1", "rifle", "gun", "gun1", "rifle"))
		t.ok(not Inspect.allowed("cell", 1, "item_nu2", "food", nil, nil))
	end)
end
