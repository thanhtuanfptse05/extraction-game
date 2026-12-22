--!strict
-- Giá treo bộ đồ (GĐ2.2, D-089): "Mặc" đổi cả bộ giữa người và giá, đồ trong balo đi theo balo, không mất
-- không nhân đôi món nào; dao, ô an toàn, ô balo gốc và ngăn dùng nhanh cố định ở lại người.
local Config = require("../src/Shared/Config/Inventory")
local GearRack = require("../src/Shared/Util/GearRack")
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")
local Profile = require("../src/Shared/Util/Profile")
local Transaction = require("../src/Shared/Util/Transaction")
local Types = require("../src/Shared/Contracts/Types")

local defs = Items.byId
local BASE = Config.baseCells
local FIXED = Config.quickSlots

local function make(id: string, count: number): Types.Stack
	return Inventory.newStack(defs[id], count)
end

-- uid -> "chỗ:khóa" của mọi món trên người và trên giá.
local function where(body: Types.Inventory, rack: Types.Inventory): { [string]: string }
	local result: { [string]: string } = {}
	Inventory.each(body, function(stack, place, key)
		result[stack.uid] = `body:{place}:{key}`
	end)
	Inventory.each(rack, function(stack, place, key)
		result[stack.uid] = `rack:{place}:{key}`
	end)
	return result
end

local function count(map: { [string]: string }): number
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end

-- Bộ đi trận khó: súng, giáp, mũ, balo có đồ, túi đeo ngực có đồ trong ngăn thêm.
local function fullSet(): Types.Inventory
	local inv = Inventory.new()
	inv.equipment.gun1 = make("wpn_rifle_sample", 1)
	inv.equipment.backpack = make("gear_backpack_large", 1)
	inv.equipment.rig = make("gear_rig_standard", 1)
	inv.equipment.melee = make("wpn_knife", 1)
	for id, def in defs do
		if def.kind == "armor" and inv.equipment.armor == nil then
			inv.equipment.armor = make(id, 1)
		elseif def.kind == "helmet" and inv.equipment.head == nil then
			inv.equipment.head = make(id, 1)
		end
	end
	inv.cells[1] = make("item_canned_food", 1) -- ô gốc
	inv.cells[BASE + 2] = make("item_old_watch", 1) -- ô của balo
	inv.quick[1] = make("med_bandage", 1) -- ngăn cố định
	inv.quick[FIXED + 1] = make("item_water_bottle", 1) -- ngăn của túi đeo ngực
	inv.safe[1] = make("ammo_rifle_sample", 30)
	return inv
end

return function(t)
	t.test(
		"giá trống: Mặc là treo cả bộ lên giá, dao, ô gốc, ngăn cố định, ô an toàn ở lại người",
		function()
			local body = fullSet()
			local rack = GearRack.new()
			local before = where(body, rack)
			t.ok(GearRack.wear(body, rack, BASE), "có đổi")
			for _, slot in GearRack.SLOTS do
				t.eq(body.equipment[slot], nil, `người hết {slot}`)
			end
			t.ok(rack.equipment.gun1 and rack.equipment.backpack and rack.equipment.rig, "bộ lên giá")
			t.ok(body.equipment.melee ~= nil, "dao ở lại")
			t.ok(body.cells[1] ~= nil, "ô gốc ở lại")
			t.ok(body.quick[1] ~= nil, "ngăn cố định ở lại")
			t.ok(body.safe[1] ~= nil, "ô an toàn ở lại")
			t.ok(rack.cells[BASE + 2] ~= nil, "đồ trong balo đi theo balo")
			t.ok(rack.quick[FIXED + 1] ~= nil, "đồ trong ngăn túi đeo ngực đi theo túi")
			local after = where(body, rack)
			t.eq(count(after), count(before), "không mất, không thêm món nào")
			t.eq(#Inventory.validate(body, defs, BASE, Config.safeCells), 0, "người hợp lệ")
			t.eq(#GearRack.validate(rack, defs, BASE), 0, "giá hợp lệ")
		end
	)

	t.test("đổi hai bộ rồi đổi lại: mọi món về đúng chỗ cũ", function()
		local body = fullSet()
		local rack = GearRack.new()
		rack.equipment.gun1 = make("wpn_rifle_sample", 1)
		rack.equipment.backpack = make("gear_backpack_small", 1)
		rack.cells[BASE + 1] = make("item_parts", 1)
		local before = where(body, rack)
		t.ok(GearRack.wear(body, rack, BASE))
		t.eq(body.equipment.backpack.id, "gear_backpack_small", "đeo balo trên giá")
		t.eq(body.cells[BASE + 1].id, "item_parts", "đồ trong balo trên giá về người")
		t.eq(body.cells[BASE + 2], nil, "đồ trong balo cũ không còn trên người")
		t.eq(body.equipment.rig, nil, "giá không có túi đeo ngực thì người tháo túi")
		t.eq(body.quick[FIXED + 1], nil, "ngăn của túi đi theo túi")
		t.eq(#Inventory.validate(body, defs, BASE, Config.safeCells), 0, "người hợp lệ")
		t.eq(#GearRack.validate(rack, defs, BASE), 0, "giá hợp lệ")
		t.ok(GearRack.wear(body, rack, BASE))
		local back = where(body, rack)
		for uid, place in before do
			t.eq(back[uid], place, `món {uid} về chỗ cũ`)
		end
		t.eq(count(back), count(before))
	end)

	t.test("người và giá đều không có bộ đồ: không đổi gì", function()
		local body = Inventory.new()
		body.equipment.melee = make("wpn_knife", 1)
		local rack = GearRack.new()
		t.eq(GearRack.wear(body, rack, BASE), false)
		t.ok(body.equipment.melee ~= nil)
		t.ok(GearRack.isEmpty(rack))
	end)

	t.test("Mặc trong giao dịch: lớp giao dịch thấy không món nào sinh ra hay mất đi", function()
		local body = fullSet()
		local rack = GearRack.new()
		local outcome, reason = Transaction.run({
			reason = "rack.wear",
			places = {
				{ name = "body", kind = "inventory", ref = body },
				{ name = "rack", kind = "inventory", ref = rack },
			},
			apply = function()
				return GearRack.wear(body, rack, BASE), nil
			end,
			validate = function(place)
				if place.name == "rack" then
					return GearRack.validate(place.ref, defs, BASE)
				end
				return Inventory.validate(place.ref, defs, BASE, Config.safeCells)
			end,
		})
		t.eq(outcome, "ok", reason)
	end)

	t.test("giá lưu vào hồ sơ và đọc lại giữ nguyên bộ đồ", function()
		local body = fullSet()
		local rack = GearRack.new()
		GearRack.wear(body, rack, BASE)
		local packed = Profile.packInventory(rack)
		local loaded, orphans = Profile.unpackInventory(packed, defs)
		t.eq(#orphans, 0, "không món nào rơi ra orphans")
		local a, b = where(Inventory.new(), rack), where(Inventory.new(), loaded)
		for uid, place in a do
			t.eq(b[uid], place, `món {uid}`)
		end
		t.eq(count(a), count(b))
	end)

	t.test("kiểm giá bắt dao, ô an toàn, ô gốc, ngăn cố định nằm trên giá", function()
		local rack = GearRack.new()
		rack.equipment.melee = make("wpn_knife", 1)
		rack.safe[1] = make("item_old_watch", 1)
		rack.cells[1] = make("item_old_watch", 1)
		rack.quick[1] = make("med_bandage", 1)
		local problems = GearRack.validate(rack, defs, BASE)
		t.ok(#problems >= 4, `cần ít nhất 4 lỗi, có {#problems}: {table.concat(problems, "; ")}`)
	end)
	t.test(
		"kéo từng món: chỉ treo đúng nhóm đồ vào ô trống của giá, dao không lên giá",
		function()
			local rack = GearRack.new()
			local gun = make("wpn_rifle_sample", 1)
			t.ok(GearRack.accepts(defs[gun.id], "gun2"), "súng vào ô súng 2")
			t.eq(GearRack.accepts(defs[gun.id], "armor"), false, "súng không vào ô giáp")
			t.eq(GearRack.accepts(defs.wpn_knife, "melee"), false, "giá không có ô dao")
			t.ok(GearRack.hang(rack, defs, "gun1", gun), "treo súng")
			t.eq(GearRack.hang(rack, defs, "gun1", make("wpn_rifle_sample", 1)), false, "ô đã có món")
			t.eq(GearRack.hang(rack, defs, "backpack", make("med_bandage", 1)), false, "băng không phải balo")
			t.eq(GearRack.takeOff(rack, "gun1"), gun, "lấy lại đúng món")
			t.eq(GearRack.takeOff(rack, "gun1"), nil, "ô trống thì không lấy được gì")
			t.ok(GearRack.isEmpty(rack))
		end
	)

	t.test(
		"balo hay túi đeo ngực trên giá còn đồ thì không lấy riêng được, Mặc thì được",
		function()
			local body = fullSet()
			local rack = GearRack.new()
			GearRack.wear(body, rack, BASE)
			t.eq(GearRack.takeOff(rack, "backpack"), nil, "balo còn đồ")
			t.eq(GearRack.takeOff(rack, "rig"), nil, "túi đeo ngực còn đồ trong ngăn")
			t.ok(rack.equipment.backpack ~= nil and rack.equipment.rig ~= nil, "cả hai vẫn trên giá")
			t.ok(GearRack.takeOff(rack, "gun1") ~= nil, "súng lấy riêng được")
			rack.cells = {}
			rack.quick = {}
			t.ok(GearRack.takeOff(rack, "backpack") ~= nil, "balo rỗng lấy riêng được")
			t.ok(GearRack.takeOff(rack, "rig") ~= nil, "túi rỗng lấy riêng được")
		end
	)
end
