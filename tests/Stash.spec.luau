--!strict
-- Rương kho (GĐ2.2): cất, lấy, xếp chồng như balo, đầy thì không cất thêm; đổi qua lại dạng hồ sơ không mất
-- không nhân đôi đồ. Luật chuyển đồ là của Util/InventoryMove (`containerCells`, hợp đồng GĐ2.0); test ở đây
-- chạy đúng đường rương kho sẽ đi: hồ sơ -> Stash.open -> InventoryMove trong giao dịch -> Stash.save.
local Config = require("../src/Shared/Config/Inventory")
local Inventory = require("../src/Shared/Util/Inventory")
local InventoryMove = require("../src/Shared/Util/InventoryMove")
local Items = require("../src/Shared/Data/Items")
local RoomObjects = require("../src/Shared/Data/RoomObjects")
local Stash = require("../src/Shared/Util/Stash")
local Transaction = require("../src/Shared/Util/Transaction")
local Types = require("../src/Shared/Contracts/Types")

local defs = Items.byId
local BASE = Config.baseCells

local function make(id: string, count: number): Types.Stack
	return Inventory.newStack(defs[id], count)
end

local function context(inv: Types.Inventory, list: { [number]: Types.Stack }, cells: number): InventoryMove.Context
	return {
		inv = inv,
		defs = defs,
		baseCells = BASE,
		safeCells = Config.safeCells,
		container = list :: any,
		containerCells = cells,
	}
end

-- Tổng mỗi loại đồ trên người cộng trong rương (dạng hồ sơ).
local function totals(inv: Types.Inventory, chest: any): { [string]: number }
	local result = Inventory.totals(inv)
	for _, stack in chest.cells do
		result[stack.id] = (result[stack.id] or 0) + stack.count
	end
	return result
end

local function same(t, a: { [string]: number }, b: { [string]: number }, message: string)
	for id, count in a do
		t.eq(b[id], count, `{message}: {id}`)
	end
	for id, count in b do
		t.eq(a[id], count, `{message}: {id}`)
	end
end

return function(t)
	t.test(
		"rương mặc định có đúng số ô của loại rương; loại lạ hay không phải rương là 0 ô",
		function()
			t.eq(Stash.limit(Stash.new("chest_basic"), RoomObjects.byId), RoomObjects.byId.chest_basic.cells)
			t.eq(Stash.limit(Stash.new("nothing_here"), RoomObjects.byId), 0)
			t.eq(Stash.limit(Stash.new("bed_basic"), RoomObjects.byId), 0)
		end
	)

	t.test(
		"mở rồi ghi lại: giữ nguyên món, không dùng chung bản ghi với hồ sơ, ô hỏng ra danh sách riêng thay vì mất",
		function()
			local chest = Stash.new("chest_basic")
			local watch = make("item_old_watch", 1)
			chest.cells["4"] = watch
			chest.cells["31"] = make("item_old_watch", 1) -- ngoài 30 ô
			chest.cells["x"] = make("item_canned_food", 1)
			local list, orphans, limit = Stash.open(chest, RoomObjects.byId)
			t.eq(limit, 30)
			t.eq(list[4].uid, watch.uid, "đúng món")
			t.ok(list[4] ~= watch, "bản sao: sửa bảng đang mở không đụng hồ sơ")
			t.eq(#orphans, 2, "hai món ở ô hỏng")
			Stash.save(chest, list)
			t.eq((chest.cells["4"] :: Types.Stack).uid, watch.uid)
			t.ok(chest.cells["4"] ~= list[4], "ghi vào hồ sơ cũng là bản sao")
			t.eq(Stash.used(chest), 1)
		end
	)

	t.test(
		"cất từ balo vào rương rồi lấy lại trong giao dịch: giữ uid, tổng đồ không đổi",
		function()
			local inv = Inventory.new()
			inv.cells[1] = make("item_old_watch", 1)
			local uid = inv.cells[1].uid
			local chest = Stash.new("chest_basic")
			local before = totals(inv, chest)
			local list, _, limit = Stash.open(chest, RoomObjects.byId)
			local ctx = context(inv, list, limit)
			local outcome = Transaction.run({
				reason = "stash.put",
				places = {
					{ name = "body", kind = "inventory", ref = inv },
					{ name = "chest", kind = "stacks", ref = list },
				},
				apply = function()
					return InventoryMove.put(ctx, "cell", 1), nil
				end,
			})
			t.eq(outcome, "ok")
			Stash.save(chest, list)
			t.eq(inv.cells[1], nil, "ô balo trống")
			t.eq((chest.cells["1"] :: Types.Stack).uid, uid, "uid giữ nguyên, vào ô 1")
			same(t, before, totals(inv, chest), "sau khi cất")

			list = Stash.open(chest, RoomObjects.byId)
			ctx = context(inv, list, limit)
			t.ok(InventoryMove.take(ctx, 1) == 1, "lấy ra được")
			Stash.save(chest, list)
			t.eq(chest.cells["1"], nil)
			t.eq(inv.cells[1].uid, uid)
			same(t, before, totals(inv, chest), "sau khi lấy")
		end
	)

	t.test(
		"đạn xếp chồng như balo: gộp vào chồng cùng loại trước, phần thừa sang ô trống",
		function()
			local chest = Stash.new("chest_basic")
			local stackMax = defs.ammo_rifle_sample.stack
			chest.cells["3"] = make("ammo_rifle_sample", stackMax - 10)
			local inv = Inventory.new()
			inv.cells[2] = make("ammo_rifle_sample", 30)
			local list, _, limit = Stash.open(chest, RoomObjects.byId)
			t.ok(InventoryMove.put(context(inv, list, limit), "cell", 2))
			Stash.save(chest, list)
			t.eq((chest.cells["3"] :: Types.Stack).count, stackMax, "chồng cũ đầy")
			t.eq((chest.cells["1"] :: Types.Stack).count, 20, "phần thừa vào ô trống đầu tiên")
			t.eq(inv.cells[2], nil)
		end
	)

	t.test("đồ mác khóa không gộp với đồ thường trong rương", function()
		local chest = Stash.new("chest_basic")
		chest.cells["1"] = make("ammo_rifle_sample", 10)
		local inv = Inventory.new()
		local locked = make("ammo_rifle_sample", 10)
		locked.lock = "starter"
		inv.cells[1] = locked
		local list, _, limit = Stash.open(chest, RoomObjects.byId)
		t.ok(InventoryMove.put(context(inv, list, limit), "cell", 1))
		Stash.save(chest, list)
		t.eq((chest.cells["1"] :: Types.Stack).count, 10, "chồng thường giữ nguyên")
		t.eq((chest.cells["2"] :: Types.Stack).lock, "starter", "món khóa vào ô riêng")
	end)

	t.test(
		"rương đầy thì không cất thêm, món nằm yên trên người, giao dịch không đổi gì",
		function()
			local chest = Stash.new("chest_basic")
			local limit = Stash.limit(chest, RoomObjects.byId)
			for index = 1, limit do
				chest.cells[tostring(index)] = make("item_old_watch", 1)
			end
			local inv = Inventory.new()
			inv.cells[1] = make("item_old_watch", 1)
			local uid = inv.cells[1].uid
			local list = Stash.open(chest, RoomObjects.byId)
			local ctx = context(inv, list, limit)
			local outcome = Transaction.run({
				reason = "stash.put",
				places = {
					{ name = "body", kind = "inventory", ref = inv },
					{ name = "chest", kind = "stacks", ref = list },
				},
				apply = function()
					return InventoryMove.put(ctx, "cell", 1), "rương đầy"
				end,
			})
			t.eq(outcome, "aborted")
			t.eq(inv.cells[1].uid, uid, "món còn trên người")
			t.eq(
				InventoryMove.move(ctx, "cell", 1, "container", limit + 1),
				false,
				"không lấn sang ô ngoài giới hạn"
			)
			Stash.save(chest, list)
			t.eq(Stash.used(chest), limit)
		end
	)

	t.test(
		"giao dịch cất đồ bị hủy giữa chừng: hồ sơ của rương không giữ số đã cộng (nhân đôi đồ)",
		function()
			-- Hai lượt: rương vừa mở từ hồ sơ, và rương đã ghi lại một lần sau giao dịch xong.
			for _, savedOnce in { false, true } do
				local chest = Stash.new("chest_basic")
				chest.cells["1"] = make("ammo_rifle_sample", 20)
				local inv = Inventory.new()
				inv.cells[1] = make("ammo_rifle_sample", 30)
				local before = totals(inv, chest)
				local list, _, limit = Stash.open(chest, RoomObjects.byId, defs)
				if savedOnce then
					Stash.save(chest, list)
				end
				local outcome = Transaction.run({
					reason = "stash.put",
					places = {
						{ name = "body", kind = "inventory", ref = inv },
						{ name = "chest", kind = "stacks", ref = list },
					},
					apply = function(): (boolean, string?)
						InventoryMove.put(context(inv, list, limit), "cell", 1)
						error("lỗi giả sau khi đã chuyển đồ")
					end,
				})
				t.eq(outcome, "error")
				same(t, before, totals(inv, chest), `sau khi hủy ({savedOnce})`)
			end
		end
	)

	t.test(
		"Data hạ số chồng: chồng cũ trong rương tách sang ô trống, hết ô thì trả về để cất riêng",
		function()
			local chest = Stash.new("chest_basic")
			local max = defs.ammo_rifle_sample.stack
			chest.cells["1"] = make("ammo_rifle_sample", max * 2 + 5)
			local list, orphans, limit = Stash.open(chest, RoomObjects.byId, defs)
			t.eq(#orphans, 0)
			t.eq(list[1].count, max)
			t.eq(list[2].count, max)
			t.eq(list[3].count, 5)
			for index = 1, limit do
				chest.cells[tostring(index)] = make("ammo_rifle_sample", if index == 1 then max + 5 else max)
			end
			list, orphans = Stash.open(chest, RoomObjects.byId, defs)
			t.eq(#orphans, 1)
			t.eq(orphans[1].count, 5)
		end
	)

	t.test("kiểm rương: khóa ô sai, ngoài giới hạn, id lạ; món lạ không bị xóa", function()
		local chest = Stash.new("chest_basic")
		chest.cells["2"] = { uid = "x1", id = "item_removed_long_ago", count = 1 }
		chest.cells["40"] = make("item_old_watch", 1)
		chest.cells["abc"] = make("item_old_watch", 1)
		local problems = Stash.validate(chest, defs, 30)
		t.eq(#problems, 3, table.concat(problems, "; "))
		t.ok(chest.cells["2"] ~= nil, "không tự xóa")
	end)

	t.test("kiểm nhiều rương bắt một uid nằm ở hai rương", function()
		local a = Stash.new("chest_basic")
		local b = Stash.new("chest_basic")
		a.cells["1"] = make("item_old_watch", 1)
		b.cells["1"] = Inventory.copyStack(a.cells["1"] :: Types.Stack)
		local seen = {}
		t.eq(#Stash.validate(a, defs, 30, seen), 0)
		t.eq(#Stash.validate(b, defs, 30, seen), 1, "uid trùng giữa hai rương")
	end)
end
