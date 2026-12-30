--!strict
local B = require("../src/Shared/Util/Blueprints")
local Shop = require("../src/Shared/Data/ShopItems")
local trade = require("../src/Shared/Data/DevLoot").trade
return function(t)
	t.test("CX-048: BV1–BV20 khớp nguyên liệu và mở đúng một công thức", function()
		local learned = {}
		for i = 1, 20 do
			local code = "S" .. i
			local gun = Shop.itemId(code)
			local bp = Shop.itemId("BV" .. i)
			local matched = false
			for _, cost in trade[code].recipe do
				if Shop.itemId(cost.code) == bp then
					matched = true
				end
			end
			t.ok(matched)
			t.eq(B.recipeOf(bp), gun)
			t.eq(B.canCraft(gun, nil), false)
			t.eq(B.canCraft(gun, learned), false)
			t.eq(B.learn(learned, bp), true)
			t.eq(B.canCraft(gun, learned), true)
			t.eq(B.learn(learned, bp), false)
		end
		t.eq(B.canCraft("med_bandage", nil), true)
		t.eq(B.learn(learned, "med_bandage"), false)
	end)
end
