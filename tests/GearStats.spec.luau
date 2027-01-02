--!strict
-- Thông số trang bị hiện trong thẻ món và có tác dụng (Tuán báo 01/01/2027; trang-bi.md L7, L8, D-157).
local fs = require("@lune/fs")
local BagView = require("../src/Shared/View/BagView")
local Inventory = require("../src/Shared/Core/Inventory")
local Items = require("../src/Shared/Data/Items")

local function rowsOf(id: string): { [string]: number }
	local result: { [string]: number } = {}
	for _, row in BagView.rows(Items.byId[id], Inventory.newStack(Items.byId[id], 1), nil) do
		result[row.kind] = row.value
	end
	return result
end

return function(t)
	t.test(
		"21 balo: gọn tốn ít thể lực hơn 10%, cân bằng như thường, tải nặng tốn thêm 20%",
		function()
			for index = 1, 21 do
				local id = `gear_backpack_bl{index}`
				local inv = Inventory.new()
				inv.equipment.backpack = Inventory.newStack(Items.byId[id], 1)
				local want = ({ 0.9, 1, 1.2 })[(index - 1) % 3 + 1]
				t.eq(Inventory.staminaMul(inv, Items.byId), want, id)
			end
			t.eq(Inventory.staminaMul(Inventory.new(), Items.byId), 1, "không đeo balo")
		end
	)

	t.test("thẻ món hiện số ô, sức mang, thể lực của balo và tầm nghe của mũ", function()
		local heavy = rowsOf("gear_backpack_bl21")
		t.eq(heavy.cells, 36)
		t.eq(heavy.capacity, 50)
		t.eq(heavy.stamina, 20)
		t.eq(rowsOf("gear_backpack_bl1").stamina, -10)
		t.eq(rowsOf("gear_backpack_bl2").stamina, nil, "balo cân bằng không cần dòng này")
		t.eq(rowsOf("gear_helmet_t1").hearing, 5)
		t.eq(rowsOf("gear_helmet_t7").hearing, 50)
	end)

	t.test(
		"màn nằm dưới thanh Roblox mà có nền tối phủ màn thì nền phải tràn lên trên (ScreenDim)",
		function()
			for _, name in { "Shop", "Craft", "Trade", "QuestBoard", "QuestJournal", "Clinic" } do
				local source = fs.readFile(`src/Client/UI/{name}Screen.luau`)
				t.ok(string.find(source, "ScreenDim.cover(", 1, true), name)
			end
		end
	)
end
