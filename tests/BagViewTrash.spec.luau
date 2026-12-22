--!strict
-- Nút và thùng rác của màn túi đồ ở căn cứ (D-089, bản vẽ GĐ2.6 bảng 1a chú thích 6, 1b): Vứt thành Xóa, đồ nhiệm vụ
-- thì Xóa mờ có lý do; kéo vào thùng rác được với mọi món trừ đồ nhiệm vụ, kể cả món trong rương kho và hòm chỉ lấy
-- ra. Đoán trước không được đổi túi thật.
local BagView = require("../src/Shared/Util/BagView")
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")

local defs = Items.byId
local BASE = 6

local function make(id: string, count: number?)
	return Inventory.newStack(defs[id], count or 1)
end

local function ctxOf(inv, container: any?, cells: number?, takeOnly: boolean?): any
	return {
		inv = inv,
		defs = defs,
		baseCells = BASE,
		safeCells = 2,
		container = container,
		containerCells = cells,
		containerTakeOnly = takeOnly,
	}
end

local function names(actions): { [string]: any }
	local out = {}
	for _, action in actions do
		out[action.name] = action
	end
	return out
end

return function(t)
	t.test("ở căn cứ: Vứt thành Xóa; trong trận vẫn là Vứt", function()
		local inv = Inventory.new()
		inv.cells[1] = make("item_parts", 3)
		local base = names(BagView.actions(ctxOf(inv), "cell", 1, true))
		t.ok(base.trash ~= nil and base.trash.enabled, "có nút Xóa bật")
		t.eq(base.drop, nil, "không còn nút Vứt")
		local raid = names(BagView.actions(ctxOf(inv), "cell", 1))
		t.ok(raid.drop ~= nil, "trong trận có Vứt")
		t.eq(raid.trash, nil)
	end)

	t.test("đồ nhiệm vụ: Xóa mờ, có lý do; đồ khởi đầu có khóa vẫn xóa được", function()
		local inv = Inventory.new()
		local quest = make("item_parts")
		quest.lock = "quest"
		inv.cells[1] = quest
		local starter = make("item_parts")
		starter.lock = "starter"
		inv.cells[2] = starter
		local questActions = names(BagView.actions(ctxOf(inv), "cell", 1, true))
		t.eq(questActions.trash.enabled, false)
		t.eq(questActions.trash.reasonKey, "bag.reason.quest_trash")
		t.eq(BagView.canTrash(ctxOf(inv), "cell", 1), false)
		t.eq(names(BagView.actions(ctxOf(inv), "cell", 2, true)).trash.enabled, true)
		t.eq(BagView.canTrash(ctxOf(inv), "cell", 2), true)
	end)

	t.test("ô trang bị ở căn cứ: Cởi ra và Xóa", function()
		local inv = Inventory.new()
		inv.equipment.helmet = make("gear_helmet_t1")
		local actions = names(BagView.actions(ctxOf(inv), "equip", "helmet", true))
		t.ok(actions.unequip ~= nil)
		t.ok(actions.trash ~= nil and actions.trash.enabled)
		t.eq(actions.drop, nil)
		t.eq(BagView.canTrash(ctxOf(inv), "equip", "helmet"), true)
	end)

	t.test(
		"thùng rác nhận món trong rương kho (lưới ô) và hòm chỉ lấy ra; túi thật không đổi",
		function()
			local inv = Inventory.new()
			local chest: { [number]: any } = { [7] = make("item_parts", 2) }
			t.eq(BagView.canTrash(ctxOf(inv, chest, 30), "container", 7), true)
			t.eq(BagView.canTrash(ctxOf(inv, chest, 30), "container", 8), false, "ô trống")
			t.ok(chest[7] ~= nil, "đoán trước không gỡ món thật")
			local mailbox = { make("item_parts", 1) }
			t.eq(BagView.canTrash(ctxOf(inv, mailbox, nil, true), "container", 1), true)
			t.eq(#mailbox, 1)
		end
	)
end
