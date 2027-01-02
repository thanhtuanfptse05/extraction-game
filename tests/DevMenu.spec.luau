--!strict
local DevTools = require("../src/Shared/View/DevTools")
local Crates = require("../src/Shared/Core/DevCrates")
local Shop = require("../src/Shared/Systems/Shop")
local Loadouts = require("../src/Shared/Config/DevLoadouts")
local Items = require("../src/Shared/Data/Items")
local Schema = require("../src/Shared/Config/DevSchema")
local Snapshot = require("../src/Shared/Systems/DevBagSnapshot")
local Types = require("../src/Shared/Contracts/Types")

return function(t)
	t.test("Pha 2 tìm tên có dấu và dùng cùng quy tắc làm tròn giá", function()
		t.eq(DevTools.searchText("ĐỒ GỖ"), "do go")
		t.eq(Shop.unitPrice(3, 1.5), 5)
		t.eq(Shop.unitPrice(0, 2), 0)
		for _, preset in Loadouts do
			for _, item in preset.items do
				t.eq(Items.byId[item.id] ~= nil, true, item.id)
			end
		end
	end)

	t.test("Mô phỏng 100 hòm có kết quả lặp lại và đếm đúng số hòm có món", function()
		local function simulate()
			local state = 42
			return DevTools.simulate(2, nil, nil, function(low, high)
				state = (state * 48271) % 2147483647
				return low + state % (high - low + 1)
			end, Crates.defaults)
		end
		local a, empty = simulate()
		local b, emptyAgain = simulate()
		t.eq(empty, emptyAgain)
		t.eq(#a > 0, true)
		t.eq(#a, #b)
		for index, row in a do
			t.eq(row.id, b[index].id)
			t.eq(row.units, b[index].units)
			t.eq(row.chests, b[index].chests)
			t.eq(row.chests <= 100 and row.units >= row.chests, true)
		end
	end)

	t.test("Gỗ và hòm có gốc và thời điểm đọc khác nhau", function()
		local wood = assert(Schema.item("M5", "value"))
		t.eq(wood.base, 10)
		t.eq(wood.mode, "Live")
		t.eq(Schema.item("invalid", "value"), nil)
		local loot = assert(Schema.economy("phanST"))
		t.eq(loot.mode, "Next Spawn")
		t.eq(type(loot.base), "number")
	end)

	t.test("Balo đổi ô, số lượng hoặc khóa sẽ làm xác nhận cũ hết hiệu lực", function()
		local stack: Types.Stack = { uid = "test_uid", id = "item_gd4_m5", count = 5 }
		local cells = { [1] = stack }
		local key = Snapshot.key(cells)
		t.eq(Snapshot.key({ [1] = table.clone(stack) }), key)
		t.eq(Snapshot.key({ [2] = stack }) == key, false)
		stack.count = 4
		t.eq(Snapshot.key(cells) == key, false)
		stack.count = 5
		stack.quest = "quest"
		t.eq(Snapshot.key(cells) == key, false)
	end)
end
