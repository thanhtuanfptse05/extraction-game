--!strict
-- Bảng phím PC (Config/Keys, GĐ2.8): mọi hành động của Contracts/UIActions có phím, không phím nào trùng, và tham
-- số khớp với bên làm (ô vũ khí, số trên ô dùng nhanh).
local BagView = require("../src/Shared/Util/BagView")
local InventoryConfig = require("../src/Shared/Config/Inventory")
local Keys = require("../src/Shared/Config/Keys")
local UIActions = require("../src/Shared/Contracts/UIActions")

return function(t)
	t.test("mọi dòng là hành động có thật, không phím nào dùng hai lần", function()
		local seen: { [string]: string } = {}
		for _, binding in Keys.bindings do
			t.eq(UIActions.byName[binding.action] ~= nil, true, binding.action)
			t.eq(seen[binding.input], nil, `{binding.input} đã dùng cho {seen[binding.input]}`)
			seen[binding.input] = binding.action
		end
	end)

	t.test("mọi hành động đều có phím trên PC (trừ hành động chờ bản vẽ)", function()
		for _, def in UIActions.list do
			if not Keys.awaitingDrawing[def.name] then
				t.eq(Keys.inputFor(def.name) ~= nil, true, def.name)
			end
		end
	end)

	t.test("ba ô vũ khí và mọi ngăn dùng nhanh có phím riêng", function()
		t.eq(Keys.inputFor("weapon", "gun1"), "One")
		t.eq(Keys.inputFor("weapon", "gun2"), "Two")
		t.eq(Keys.inputFor("weapon", "melee"), "Three")
		for slot = 1, InventoryConfig.quickMax do
			t.eq(Keys.inputFor("quick_use", BagView.quickKey(slot)) ~= nil, true, `ngăn {slot}`)
		end
		t.eq(Keys.inputFor("quick_use", 4), "Four")
		t.eq(Keys.inputFor("quick_use", 0), "Zero")
	end)

	t.test("Space luôn bị nuốt (không còn nhảy), Tab và F chỉ nuốt khi có bên nhận", function()
		for _, binding in Keys.bindings do
			if binding.input == "Space" then
				t.eq(binding.sink, "always")
			elseif binding.input == "Tab" or binding.input == "F" then
				t.eq(binding.sink, "handled")
			end
		end
	end)
end
