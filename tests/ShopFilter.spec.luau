--!strict
local Filter = require("../src/Shared/View/ShopFilter")
local Shop = require("../src/Shared/Systems/Shop")
local Items = require("../src/Shared/Data/Items")
local Strings = require("../src/Shared/Localization/Strings")

local function catalog(vendor: string)
	local rows = {}
	for _, item in Items.shopEntries do
		local def = Items.byId[item.id]
		if Shop.vendor(def) == vendor and Shop.price(def) > 0 then
			table.insert(rows, { stack = { id = item.id }, price = Shop.price(def) })
		end
	end
	return rows
end

return function(t)
	t.test("CX-068: each visible tier and subtype leads to stock without a second apply step", function()
		for _, vendor in { "weapons", "medic_trader", "gear", "supplies", "misc", "materials" } do
			local rows = catalog(vendor)
			local state = Filter.new()
			local _, categories = Filter.select(rows, state)
			for category in categories do
				state.category = category
				state.tier = 0
				state.sub = "all"
				local _, _, types = Filter.select(rows, state)
				types.all = true
				for sub in types do
					state.sub = sub
					state.tier = 0
					local _, _, _, tiers = Filter.select(rows, state)
					for tier in tiers do
						state.tier = tier
						local visible = Filter.select(rows, state)
						t.eq(#visible > 0, true)
					end
				end
			end
		end
	end)
	t.test("CX-067: all vendor filters have labels and partition actual stock", function()
		for _, vendor in { "weapons", "gear", "medic_trader", "supplies", "misc", "materials" } do
			local rows = catalog(vendor)
			local state = Filter.new()
			local _, cats = Filter.select(rows, state)
			local sum = 0
			for key in cats do
				t.eq(Strings["shop.filter." .. key] ~= nil, true)
				state.category = key
				local group, _, subs = Filter.select(rows, state)
				sum += #group
				local n = 0
				for sub in subs do
					t.eq(Strings["shop.filter." .. sub] ~= nil, true)
					state.sub = sub
					local matches = Filter.select(rows, state)
					n += #matches
				end
				if next(subs) then
					t.eq(n, #group)
				end
				state.sub = "all"
			end
			t.eq(sum, #rows)
			t.eq(sum > 0, true)
		end
	end)
	t.test("CX-067: subtype, tier, price ordering and reset preserve server rows", function()
		local rows = catalog("weapons")
		local original = table.clone(rows)
		local state = Filter.new()
		state.category = "gun"
		state.sub = "rifle"
		state.sort = "high"
		local guns = Filter.select(rows, state)
		t.eq(#guns > 1, true)
		for i = 2, #guns do
			t.eq(guns[i - 1].price >= guns[i].price, true)
		end
		for i, row in original do
			t.eq(rows[i] == row, true)
		end
		local all = Filter.select(rows, Filter.new())
		t.eq(#all, #rows)
		state.category = "helmet"
		state.sub = "all"
		state.tier = 2
		local helmets = Filter.select(catalog("gear"), state)
		t.eq(#helmets > 0, true)
		for _, row in helmets do
			local item = Items.byId[row.stack.id]
			t.eq(item.kind, "helmet")
			t.eq(item.rank, 2)
		end
	end)
end
