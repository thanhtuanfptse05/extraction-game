--!strict
-- D-178: súng lớn chiếm 2 ô và xoay được. Mọi thao tác giữ đúng tổng số đồ và không để món nào đè lên nhau.
local Grid = require("../src/Shared/Core/Grid")
local BagView = require("../src/Shared/View/BagView")
local GearRack = require("../src/Shared/Systems/GearRack")
local GunDefs = require("../src/Shared/Data/GunDefs")
local Inventory = require("../src/Shared/Core/Inventory")
local Items = require("../src/Shared/Data/Items")
local Move = require("../src/Shared/Core/InventoryMove")
local Profile = require("../src/Shared/Core/Profile")
local Trade = require("../src/Shared/Systems/Trade")
local TradeConfig = require("../src/Shared/Config/Trade")

local defs = Items.byId
local BASE = 6
local BIG, PISTOL, MED = "", "", "med_ct4"
for _, gun in GunDefs do
	if gun.group == "pistol" then
		PISTOL = gun.id
	elseif BIG == "" then
		BIG = gun.id
	end
end
local PACK, PACK_CELLS = "", 0
for _, def in Items.list do
	if def.kind == "backpack" and (def.cells or 0) > PACK_CELLS then
		PACK, PACK_CELLS = def.id, def.cells or 0
	end
end

local function item(id: string): any
	return Inventory.newStack(defs[id], 1)
end

local function context(inv: any, container: any?, cells: number?): any
	return {
		inv = inv,
		defs = defs,
		baseCells = BASE,
		safeCells = 2,
		container = container,
		containerCells = cells,
	}
end

local function snapshot(list: any): { [number]: string }
	local out: { [number]: string } = {}
	for index, stack in list do
		out[index] = stack.uid .. (if stack.rot then "|" else "-")
	end
	return out
end

local function flat(value: any): string
	if type(value) ~= "table" then
		return tostring(value)
	end
	local out: { string } = {}
	for key, child in value do
		table.insert(out, `{key}={flat(child)}`)
	end
	table.sort(out)
	return `\{{table.concat(out, ";")}\}`
end

return function(t: any)
	local function same(actual: any, expected: any, message: string?)
		t.eq(flat(actual), flat(expected), message)
	end

	t.test("mọi súng trừ súng lục chiếm 2 ô", function()
		for _, gun in GunDefs do
			t.eq(Grid.span(defs[gun.id]), if gun.group == "pistol" then 1 else 2, gun.id)
		end
		for _, def in Items.list do
			if def.kind ~= "gun" then
				t.eq(Grid.span(def), 1, def.id)
			end
		end
	end)

	t.test("nhặt: tự tìm chỗ, tự xoay khi chỉ còn chỗ dọc, hết chỗ thì không vào", function()
		local inv = Inventory.new()
		-- Balo gốc 6 ô: hàng 1 bốn ô, hàng 2 hai ô. Chặn ô 2, 4, 6: chỉ còn cặp dọc 1 và 5.
		for _, index in { 2, 4, 6 } do
			inv.cells[index] = item(MED)
		end
		t.eq(Inventory.room(inv, defs, BASE, BIG), 1)
		local _, placed = Inventory.insert(inv, defs, BASE, item(BIG), false)
		t.ok(placed)
		t.eq(inv.cells[1].id, BIG)
		t.eq(inv.cells[1].rot, true)
		t.eq(#Inventory.validate(inv, defs, BASE), 0)
		t.eq(Inventory.add(inv, defs, BASE, BIG, 1), 0, "còn một ô lẻ: súng lớn không vào")
		t.eq(Inventory.add(inv, defs, BASE, PISTOL, 2), 1, "súng lục vào ô lẻ, không vào ô đã bị phủ")
		t.eq(#Inventory.validate(inv, defs, BASE), 0)
	end)

	t.test(
		"kéo: ô thứ hai tràn mép thì lùi vào, hướng chỉ định không vừa thì về chỗ cũ",
		function()
			local inv = Inventory.new()
			inv.cells[1] = item(BIG)
			local ctx = context(inv)
			t.ok(Move.move(ctx, "cell", 1, "cell", 4, false))
			t.eq(inv.cells[3].id, BIG, "thả ở cột cuối thì neo lùi một ô")
			inv.cells[1] = item(MED)
			inv.cells[2] = item(MED)
			inv.cells[5] = item(MED)
			local before = snapshot(inv.cells)
			t.eq(Move.move(ctx, "cell", 3, "cell", 3, true), false, "ô 7 ngoài giới hạn")
			same(snapshot(inv.cells), before)
		end
	)

	t.test(
		"thả súng lớn lên chỗ có đồ: không đổi chỗ, mọi món đứng yên (bản vẽ bảng B)",
		function()
			local inv = Inventory.new()
			inv.cells[2] = item(PISTOL)
			inv.equipment.gun1 = item(BIG)
			local chest: any = { [1] = item(BIG), [6] = item(MED) }
			local ctx = context(inv, chest, 15)
			local before = snapshot(inv.cells)
			t.eq(Move.move(ctx, "container", 1, "cell", 1, false), false, "chỉ còn 1 ô trống")
			t.eq(Move.move(ctx, "equip", "gun1", "cell", 1, false), false)
			same(snapshot(inv.cells), before)
			t.eq(Move.move(ctx, "container", 1, "container", 1, true), false, "ô dưới có đồ")
			t.ok(Move.move(ctx, "container", 1, "cell", 3, false), "đủ 2 ô trống thì vào")
			t.ok(Move.move(ctx, "cell", 3, "cell", 2, false) == false)
			inv.cells[2] = nil
			t.ok(Move.move(ctx, "cell", 3, "cell", 2, false), "đè lên một ô của chính nó thì được")
			t.eq(#Inventory.validate(inv, defs, BASE), 0)
			-- Mảng liền (thùng trong trận): thả lên món đang có cũng không đổi chỗ.
			local crate: any = { item(MED) }
			t.eq(Move.move(context(inv, crate), "cell", 2, "container", 1, false), false)
			t.ok(Move.move(context(inv, crate), "cell", 2, "container", 2, false))
			t.eq(#crate, 2)
		end
	)

	t.test(
		"món nhỏ thả lên súng lớn: đổi chỗ khi súng vừa chỗ kia, không vừa thì đứng yên",
		function()
			local inv = Inventory.new()
			inv.cells[1] = item(MED)
			inv.cells[3] = item(BIG)
			local ctx = context(inv)
			local gun = inv.cells[3].uid
			t.ok(Move.move(ctx, "cell", 1, "cell", 3))
			t.eq(inv.cells[1].uid, gun)
			t.eq(inv.cells[3].id, MED)
			t.eq(#Inventory.validate(inv, defs, BASE), 0)
		end
	)

	t.test("xoay tại chỗ, không có chỗ thì giữ nguyên", function()
		local inv = Inventory.new()
		inv.cells[1] = item(BIG)
		local ctx = context(inv)
		t.ok(Move.rotate(ctx, "cell", 1))
		t.eq(inv.cells[1].rot, true)
		inv.cells[2] = item(MED)
		inv.cells[4] = item(MED)
		inv.cells[6] = item(MED)
		local before = snapshot(inv.cells)
		t.eq(Move.rotate(ctx, "cell", 1), false)
		same(snapshot(inv.cells), before)
		t.eq(Move.rotate(ctx, "cell", 2), false, "món 1 ô không xoay")
	end)

	t.test("ngăn dùng nhanh và ô an toàn không nhận súng lớn", function()
		local inv = Inventory.new()
		inv.cells[1] = item(BIG)
		inv.cells[3] = item(PISTOL)
		local ctx = context(inv)
		t.eq(Move.move(ctx, "cell", 1, "quick", 1), false)
		t.eq(Move.move(ctx, "cell", 1, "safe", 1), false)
		t.ok(Move.move(ctx, "cell", 3, "quick", 1), "súng lục vẫn vào ngăn dùng nhanh")
	end)

	t.test("mặc, cởi, đổi súng lớn với súng lục đang cầm", function()
		local inv = Inventory.new()
		inv.equipment.gun1 = item(BIG)
		inv.equipment.gun2 = item(BIG)
		inv.cells[1] = item(PISTOL)
		inv.cells[2] = item(MED)
		t.ok(Inventory.equipFromCell(inv, defs, BASE, 1))
		t.eq(inv.equipment.gun1.id, PISTOL)
		t.eq(#Inventory.validate(inv, defs, BASE), 0)
		t.eq(Grid.used(inv.cells, defs), 3)
		-- Đầy balo: cởi súng lớn không được, không mất gì.
		local added = 1
		while added == 1 do
			added = Inventory.add(inv, defs, BASE, MED, 1)
		end
		local before = Inventory.totals(inv)
		t.eq(Inventory.unequip(inv, defs, BASE, "gun2"), false)
		same(Inventory.totals(inv), before)
	end)

	t.test("tháo balo: súng vắt sang ô của balo thì không tháo được", function()
		local inv = Inventory.new()
		inv.equipment.backpack = item(PACK)
		inv.cells[6] = item(BIG)
		t.eq(Inventory.removeAt(inv, defs, BASE, "equip", "backpack"), nil)
		t.ok(inv.equipment.backpack)
	end)

	t.test(
		"giá treo: súng vắt giữa ô gốc và ô balo ở lại người, không đè lên đồ của bộ mới",
		function()
			local body, rack = Inventory.new(), GearRack.new()
			body.equipment.backpack = item(PACK)
			rack.equipment.backpack = item(PACK)
			body.cells[6] = item(BIG)
			body.cells[9] = item(BIG)
			rack.cells[7] = item(MED)
			rack.cells[8] = item(BIG)
			rack.cells[8].rot = true
			t.ok((GearRack.wear(body, rack, BASE, nil, defs)))
			t.ok(Grid.valid(body.cells, defs, Grid.BAG, BASE + PACK_CELLS))
			t.eq(#GearRack.validate(rack, defs, BASE), 0)
			t.eq(Grid.used(body.cells, defs), 5)
			-- Giá trống, ô gốc đã đầy: không có chỗ cho khẩu vắt ngang, không đổi gì.
			local full, empty = Inventory.new(), GearRack.new()
			full.equipment.backpack = item(PACK)
			for index = 1, 5 do
				full.cells[index] = item(MED)
			end
			full.cells[6] = item(BIG)
			local before = snapshot(full.cells)
			local moved, why = GearRack.wear(full, empty, BASE, nil, defs)
			t.eq(moved, false)
			t.eq(why, "full")
			same(snapshot(full.cells), before)
			t.ok(GearRack.isEmpty(empty))
		end
	)

	t.test(
		"hồ sơ cũ: xếp lại một lần, khẩu không còn chỗ ra danh sách hòm nhận đồ, không mất món nào",
		function()
			local inv = Inventory.new()
			for index = 1, 4 do
				inv.cells[index] = item(BIG)
			end
			inv.cells[5] = item(MED)
			inv.cells[6] = item(PISTOL)
			inv.quick[1] = item(BIG)
			local back, orphans, overflow = Profile.unpackInventory(Profile.packInventory(inv), defs)
			t.eq(#orphans, 0)
			t.eq(#Inventory.validate(back, defs, BASE), 0)
			local guns = Inventory.totals(back)[BIG]
			t.eq(guns, 2)
			t.eq(#overflow, 3)
			t.eq(Inventory.totals(back)[MED], 1)
			t.eq(Inventory.totals(back)[PISTOL], 1)
			-- Đã xếp rồi thì lần sau đọc lại y nguyên.
			local again, _, none = Profile.unpackInventory(Profile.packInventory(back), defs)
			same(snapshot(again.cells), snapshot(back.cells))
			t.eq(#none, 0)
		end
	)

	t.test("bàn trao đổi: 8 ô lưới 4 × 2, nhiều nhất 4 khẩu lớn", function()
		local inv = Inventory.new()
		inv.equipment.backpack = item(PACK)
		for _ = 1, 4 do
			t.eq(Inventory.add(inv, defs, BASE, BIG, 1), 1)
		end
		Inventory.add(inv, defs, BASE, PISTOL, 3)
		local side, other = Trade.newSide(), Trade.newSide()
		local order: { any } = {}
		for _, stack in inv.cells do
			table.insert(order, stack)
		end
		table.sort(order, function(a, b)
			return a.id == PISTOL and b.id ~= PISTOL
		end)
		local put = 0
		for _, stack in order do
			if Trade.addFromBag(inv, side, other, stack.uid) then
				put += 1
			end
		end
		t.eq(put, 5, "3 súng lục và 2 súng lớn là 7 ô, khẩu thứ ba không vừa")
		local seen: { [number]: boolean } = {}
		for index, at in Trade.layout(side.items) do
			for cell = at, at + Grid.span(defs[side.items[index].id]) - 1 do
				t.ok(cell <= TradeConfig.maxSlots and not seen[cell])
				seen[cell] = true
			end
		end
	end)

	t.test("3.000 thao tác ngẫu nhiên: không mất, không nhân đôi, không đè nhau", function()
		local random = 7
		local function roll(n: number): number
			random = (random * 1103515245 + 12345) % 2147483648
			return math.floor(random / 65536) % n + 1
		end
		local inv = Inventory.new()
		inv.equipment.backpack = item(PACK)
		inv.equipment.gun1 = item(BIG)
		local chest: any = {}
		for index, id in { BIG, MED, BIG, PISTOL, BIG, MED, BIG, MED, PISTOL } do
			Grid.place(if index % 2 == 0 then chest else inv.cells, defs, Grid.BAG, 15, item(id))
		end
		Grid.relayout(chest, defs, Grid.BOX, 15)
		local ctx = context(inv, chest, 15)
		local function uids(): string
			local out: { string } = {}
			Inventory.each(inv, function(stack)
				table.insert(out, stack.uid)
			end)
			for _, stack in chest do
				table.insert(out, stack.uid)
			end
			table.sort(out)
			return table.concat(out, ",")
		end
		local before = uids()
		local places = { "cell", "container", "equip", "quick" }
		local function key(place: string): any
			return if place == "equip"
				then ({ "gun1", "gun2", "backpack" })[roll(3)]
				elseif place == "quick" then roll(2)
				elseif place == "cell" then roll(BASE + PACK_CELLS)
				else roll(15)
		end
		local done = 0
		for step = 1, 3000 do
			local from, to = places[roll(4)], places[roll(4)]
			local fromKey = key(from)
			local was = { snapshot(inv.cells), snapshot(chest) }
			local ok
			if roll(5) == 1 then
				ok = Move.rotate(ctx, from, fromKey)
			elseif roll(4) == 1 then
				ok = Move.quickMove(ctx, from, fromKey)
			else
				local toKey = if roll(5) == 1 then nil else key(to)
				ok = Move.move(ctx, from, fromKey, to, toKey, ({ true, false, nil :: any })[roll(3)])
			end
			done += if ok then 1 else 0
			if not ok then
				same(
					{ snapshot(inv.cells), snapshot(chest) },
					was,
					`bước {step}: thất bại thì không đổi gì`
				)
			end
			t.eq(uids(), before, `bước {step}`)
			t.eq(#Inventory.validate(inv, defs, BASE), 0, `bước {step}`)
			t.ok(Grid.valid(chest, defs, Grid.BOX, 15), `bước {step}: rương`)
		end
		t.ok(done > 150, `phải có đủ thao tác thành công, được {done}`)
	end)

	t.test("con trỏ trên lưới: món 2 ô neo theo giữa bóng, không tràn mép", function()
		-- Balo 4 cột, 6 ô: hàng hai chỉ có ô 5, 6.
		t.eq(Grid.aim(1.4, 0.5, false, nil, 4, 6), 2)
		t.eq(Grid.aim(2.0, 0.5, true, false, 4, 6), 2, "giữa ô 2 và 3")
		t.eq(Grid.aim(2.6, 0.5, true, false, 4, 6), 3)
		t.eq(Grid.aim(0.1, 0.5, true, false, 4, 6), 1, "mép trái")
		t.eq(Grid.aim(3.9, 0.5, true, false, 4, 6), 3, "mép phải")
		t.eq(Grid.aim(1.5, 1.9, true, false, 4, 6), 5, "hàng thiếu ô")
		t.eq(Grid.aim(1.5, 1.9, true, true, 4, 6), 2, "dọc ở hàng cuối")
		t.eq(Grid.aim(3.5, 0.2, true, true, 4, 12), 4, "dọc ở hàng đầu")
		t.eq(Grid.aim(0.5, 2.0, true, true, 4, 12), 5)
	end)

	t.test("nút Xoay chỉ sáng khi có chỗ, và không đổi túi thật", function()
		local inv = Inventory.new()
		inv.cells[1] = Inventory.newStack(defs[BIG], 1)
		local ctx: any = { inv = inv, defs = defs, baseCells = BASE, safeCells = 2 }
		t.ok(BagView.canRotate(ctx, "cell", 1))
		t.eq(inv.cells[1].rot, nil)
		for index = 3, BASE do
			inv.cells[index] = Inventory.newStack(defs[MED], 1)
		end
		t.ok(not BagView.canRotate(ctx, "cell", 1))
	end)
end
