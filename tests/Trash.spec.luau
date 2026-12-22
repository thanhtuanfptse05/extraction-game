--!strict
-- Thùng rác ở căn cứ (D-089, bản vẽ GĐ2.6 bảng 1): món bỏ vào bị gỡ ra cả chồng, đồ nhiệm vụ thì không,
-- balo đang đeo còn đồ trong ô thêm thì không; lưới ô của rương kho: ô đó trống, món khác nằm yên.
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Trash = require("../src/Shared/Util/Trash")

local defs = Items.byId
local BASE = 6

local function make(id: string, count: number)
	return Inventory.newStack(defs[id], count)
end

local function ctx(inv, container: any?, cells: number?, takeOnly: boolean?): any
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

return function(t)
	t.test("món trong balo: gỡ ra cả chồng, ô trống đi", function()
		local inv = Inventory.new()
		inv.cells[2] = make("item_parts", 3)
		local stack = Trash.take(ctx(inv), "cell", 2)
		t.ok(stack ~= nil, "phải gỡ được")
		t.eq((stack :: any).count, 3)
		t.eq(inv.cells[2], nil)
	end)

	t.test("ô trống hay khóa sai kiểu: không gỡ gì", function()
		local inv = Inventory.new()
		inv.cells[1] = make("item_parts", 1)
		t.eq(Trash.take(ctx(inv), "cell", 3), nil)
		t.eq(Trash.take(ctx(inv), "cell", "1"), nil)
		t.eq(Trash.take(ctx(inv), "equip", 1), nil)
		t.eq(Trash.take(ctx(inv), "floor", 1), nil)
		t.ok(inv.cells[1] ~= nil)
	end)

	t.test("ô an toàn, ngăn dùng nhanh, ô trang bị đều xóa được", function()
		local inv = Inventory.new()
		inv.safe[1] = make("item_parts", 1)
		inv.quick[1] = make("item_bone", 1)
		inv.equipment.gun1 = make("wpn_pistol_sample", 1)
		t.ok(Trash.take(ctx(inv), "safe", 1) ~= nil)
		t.ok(Trash.take(ctx(inv), "quick", 1) ~= nil)
		t.ok(Trash.take(ctx(inv), "equip", "gun1") ~= nil)
		t.eq(inv.safe[1], nil)
		t.eq(inv.quick[1], nil)
		t.eq(inv.equipment.gun1, nil)
	end)

	t.test("đồ nhiệm vụ không xóa được, đồ khởi đầu có khóa thì được", function()
		local inv = Inventory.new()
		local quest = make("item_parts", 1)
		quest.lock = "quest"
		quest.quest = "q_test"
		inv.cells[1] = quest
		local starter = make("item_bone", 1)
		starter.lock = "starter"
		inv.cells[2] = starter
		t.eq(Trash.take(ctx(inv), "cell", 1), nil)
		t.ok(inv.cells[1] ~= nil, "đồ nhiệm vụ còn nguyên")
		t.ok(Trash.take(ctx(inv), "cell", 2) ~= nil)
		t.eq(Trash.reason({ kind = "quest" } :: any, make("item_parts", 1)), "bag.reason.quest_trash")
		t.eq(Trash.reason(defs.item_parts, make("item_parts", 1)), nil)
	end)

	t.test("balo đang đeo còn đồ trong ô thêm thì không xóa được", function()
		local inv = Inventory.new()
		inv.equipment.backpack = make("gear_backpack_sample", 1)
		inv.cells[BASE + 1] = make("item_parts", 1)
		t.eq(Trash.take(ctx(inv), "equip", "backpack"), nil)
		t.ok(inv.equipment.backpack ~= nil)
		inv.cells[BASE + 1] = nil
		t.ok(Trash.take(ctx(inv), "equip", "backpack") ~= nil)
	end)

	t.test("rương kho lưới ô: ô đó trống, món khác nằm yên", function()
		local inv = Inventory.new()
		local chest: { [number]: any } = { [2] = make("item_parts", 1), [5] = make("item_bone", 1) }
		local stack = Trash.take(ctx(inv, chest, 8), "container", 2)
		t.ok(stack ~= nil)
		t.eq(chest[2], nil)
		t.ok(chest[5] ~= nil, "món ô 5 nằm yên")
		t.eq(Trash.take(ctx(inv, chest, 8), "container", 3), nil, "ô trống")
	end)

	t.test("vật chứa mảng liền và hòm chỉ lấy ra: gỡ được, món sau dồn lên", function()
		local inv = Inventory.new()
		local mail = { make("item_parts", 1), make("item_bone", 1) }
		t.ok(Trash.take(ctx(inv, mail, nil, true), "container", 1) ~= nil)
		t.eq(#mail, 1)
		t.eq(mail[1].id, "item_bone")
		t.eq(Trash.take(ctx(inv, nil), "container", 1), nil, "không mở gì")
	end)
end
