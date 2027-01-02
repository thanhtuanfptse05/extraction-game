--!strict
local Inspect = require("../src/Shared/Systems/Inspect")
local Press = require("../src/Shared/Config/InspectPress")
local Times = require("../src/Shared/Config/InspectTimes")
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
	t.test("D-212: tay chỉ bấm vào món trong đúng đoạn của kịch bản", function()
		for code, entry in Press do
			local length = Times[code]
			t.ok(length ~= nil)
			for _, side in { "right", "left" } do
				for i, key in entry[side] or {} do
					local before = entry[side][i - 1]
					t.ok(key[1] < length and (before == nil or before[1] < key[1]))
				end
				t.ok(Inspect.press(code, side, 0) == 0 and Inspect.press(code, side, length) == 0)
			end
		end
		t.ok(Inspect.press("dc30", "right", 3.1) == 1 and Inspect.press("dc30", "left", 3.1) == 0)
		t.ok(Inspect.press("dc31", "left", 3.1) == 1)
		t.ok(math.abs(Inspect.press("dc30", "right", 2.725) - 0.5) < 1e-9)
		t.ok(Inspect.press("mn30", "right", 3) == 0)
	end)
end
