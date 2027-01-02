--!strict
-- Điều kiện vào trận (GĐ3.4; D-013, D-014, D-020, D-048, D-067, D-087, luật Tuán 23/12): giới hạn cấp (cả ô an toàn,
-- cả đạn trong băng), giáp thân tối thiểu, sàn và trần giá trị, món mòn rẻ hơn, một người thiếu thì cả tổ đội dừng.
local EntryRules = require("../src/Shared/Systems/EntryRules")
local Inventory = require("../src/Shared/Core/Inventory")
local Types = require("../src/Shared/Contracts/Types")

type Stack = Types.Stack

local function def(id: string, kind: Types.ItemKind, value: number, rank: number?, durability: number?): Types.ItemDef
	return {
		id = id,
		kind = kind,
		nameKey = `item.{id}.name`,
		weight = 1,
		value = value,
		stack = if kind == "ammo" then 120 else 1,
		rank = rank,
		durability = durability,
	}
end

local DEFS: { [string]: Types.ItemDef } = {
	rifle = def("rifle", "gun", 5000),
	knife = def("knife", "melee", 900, 1),
	vest2 = def("vest2", "armor", 2000, 2, 100),
	vest3 = def("vest3", "armor", 3000, 3, 100),
	vest5 = def("vest5", "armor", 9000, 5, 100),
	helm1 = def("helm1", "helmet", 500, 1, 50),
	cap = def("cap", "headgear", 300, 2, 40),
	pack = def("pack", "backpack", 1000, 2),
	rig = def("rig", "rig", 400, 1),
	torch = def("torch", "light", 200, 1, 60),
	ammo2 = def("ammo2", "ammo", 2, 2),
	ammo4 = def("ammo4", "ammo", 8, 4),
	kit6 = def("kit6", "repair", 700, 6),
	bandage = def("bandage", "med", 50, 1),
}

local TUNING: EntryRules.Tuning = { wornMinFraction = 0.2 }
local ME, MATE = 100, 200

local n = 0
local function stack(id: string, extra: { [string]: any }?): Stack
	n += 1
	local s: Stack = { uid = `u{n}`, id = id, count = 1 }
	for key, value in extra or {} do
		(s :: any)[key] = value
	end
	return s
end

-- Bộ đồ đủ chuẩn map dễ: súng, giáp cấp 2, mũ cấp 1, balo; đạn cấp 2.
local function kit(): Types.Inventory
	local inv = Inventory.new()
	inv.equipment.gun1 = stack("rifle", { mag = 30, magAmmo = "ammo2" })
	inv.equipment.melee = stack("knife")
	inv.equipment.armor = stack("vest2", { durability = 100 })
	inv.equipment.head = stack("helm1", { durability = 50 })
	inv.equipment.backpack = stack("pack")
	inv.cells[1] = stack("ammo2", { count = 60 })
	inv.cells[2] = stack("bandage")
	return inv
end

local function kinds(failures: { EntryRules.Failure }): string
	local parts: { string } = {}
	for _, failure in failures do
		table.insert(parts, `{failure.userId}:{failure.kind}:{failure.item or "-"}`)
	end
	return table.concat(parts, ",")
end

return function(t)
	t.test(
		"giá trị: sàn tính đồ đang mặc, trần tính cả balo và ngăn dùng nhanh; cận chiến, đạn, y tế không tính",
		function()
			local inv = kit()
			inv.cells[3] = stack("torch", { durability = 60 })
			inv.quick[1] = stack("rig")
			local worn, carried = EntryRules.gearValue(inv, DEFS, TUNING)
			t.eq(worn, 5000 + 2000 + 500 + 1000)
			t.eq(carried, worn + 200 + 400)
		end
	)

	t.test("món mòn tính giá theo độ bền còn lại; hết độ bền còn phần sàn (TẠM)", function()
		t.eq(EntryRules.stackValue(stack("vest2", { durability = 100 }), DEFS, TUNING), 2000)
		t.eq(EntryRules.stackValue(stack("vest2", { durability = 50 }), DEFS, TUNING), 1200)
		t.eq(EntryRules.stackValue(stack("vest2", { durability = 0 }), DEFS, TUNING), 400)
		t.eq(EntryRules.stackValue(stack("rifle"), DEFS, TUNING), 5000, "súng không có độ bền: đủ giá")
		t.eq(EntryRules.stackValue(stack("nope"), DEFS, TUNING), 0)
	end)

	t.test("map dễ chỉ có trần: người trắng tay cầm dao vẫn vào được", function()
		local inv = Inventory.new()
		inv.equipment.melee = stack("knife")
		t.eq(#EntryRules.check(ME, inv, DEFS, { maxSquad = 2, tierMax = 3, valueCap = 12000 }, TUNING), 0)
	end)

	t.test("vượt trần giá trị: ghi giá trị của người đó và trần", function()
		local inv = kit()
		inv.cells[3] = stack("rifle")
		local failures = EntryRules.check(ME, inv, DEFS, { maxSquad = 2, valueCap = 12000 }, TUNING)
		t.eq(kinds(failures), "100:cap:-")
		t.eq(failures[1].value, 13500)
		t.eq(failures[1].limit, 12000)
	end)

	t.test("thiếu sàn: chỉ tính đồ đang mặc, súng trong balo không cứu được", function()
		local inv = kit()
		inv.cells[3] = stack("vest5", { durability = 100 })
		local failures = EntryRules.check(ME, inv, DEFS, { maxSquad = 3, valueFloor = 9000 }, TUNING)
		t.eq(kinds(failures), "100:floor:-")
		t.eq(failures[1].value, 8500)
	end)

	t.test("giáp mòn làm hụt sàn (hệ quả D-020)", function()
		local inv = kit()
		inv.equipment.armor = stack("vest2", { durability = 0 })
		local worn = EntryRules.gearValue(inv, DEFS, TUNING)
		t.eq(worn, 8500 - 1600)
		t.eq(kinds(EntryRules.check(ME, inv, DEFS, { maxSquad = 3, valueFloor = 8000 }, TUNING)), "100:floor:-")
	end)

	t.test(
		"giới hạn trên về cấp xét giáp, mũ, đạn, đồ sửa ở mọi chỗ, cả ô an toàn và đạn trong băng",
		function()
			local inv = kit()
			inv.equipment.gun1 = stack("rifle", { mag = 30, magAmmo = "ammo4" })
			inv.safe[1] = stack("ammo4", { count = 30 })
			inv.quick[1] = stack("kit6")
			local failures = EntryRules.check(ME, inv, DEFS, { maxSquad = 2, tierMax = 3 }, TUNING)
			t.eq(kinds(failures), "100:tier:ammo4,100:tier:kit6,100:tier:ammo4")
			t.eq(failures[1].safe, false, "đạn trong băng súng")
			t.eq(failures[3].safe, true, "đạn trong ô an toàn")
			t.eq(failures[3].tier, 4)
			t.eq(failures[3].limit, 3)
		end
	)

	t.test("băng súng rỗng không tính cấp đạn; súng và mũ đặc biệt không có cấp", function()
		local inv = kit()
		inv.equipment.gun1 = stack("rifle", { mag = 0, magAmmo = "ammo4" })
		inv.equipment.head = stack("cap", { durability = 40 })
		t.eq(
			#EntryRules.check(ME, inv, DEFS, { maxSquad = 2, tierMax = 1 }, TUNING),
			2,
			"giáp cấp 2 và đạn cấp 2"
		)
		t.eq(EntryRules.maxTier(inv, DEFS), 2)
	end)

	t.test(
		"giới hạn dưới chỉ xét giáp thân đang mặc; không giáp là không đạt; mũ, đạn cấp thấp vẫn mang",
		function()
			local rules = { maxSquad = 3, tierMin = 3 }
			local inv = kit()
			local failures = EntryRules.check(ME, inv, DEFS, rules, TUNING)
			t.eq(kinds(failures), "100:armor_min:vest2")
			t.eq(failures[1].tier, 2)
			inv.equipment.armor = stack("vest3", { durability = 100 })
			t.eq(
				#EntryRules.check(ME, inv, DEFS, rules, TUNING),
				0,
				"giáp cấp 3; mũ cấp 1, đạn cấp 2 vẫn được"
			)
			inv.equipment.armor = nil
			inv.cells[3] = stack("vest5", { durability = 100 })
			failures = EntryRules.check(ME, inv, DEFS, rules, TUNING)
			t.eq(kinds(failures), "100:armor_min:-", "giáp trong balo không tính")
			t.eq(failures[1].tier, nil)
		end
	)

	t.test("cấp cao nhất để hiện 'Bạn: cấp N'", function()
		local inv = kit()
		t.eq(EntryRules.maxTier(inv, DEFS), 2)
		inv.safe[1] = stack("kit6")
		t.eq(EntryRules.maxTier(inv, DEFS), 6)
		t.eq(EntryRules.maxTier(Inventory.new(), DEFS), 0)
	end)

	t.test(
		"tổ đội: tính riêng từng người, một người thiếu thì cả tổ đội không vào",
		function()
			local rules = { maxSquad = 2, tierMax = 3, valueCap = 12000 }
			local mine, mate = kit(), kit()
			local failures, ok = EntryRules.checkSquad({
				{ userId = ME, inv = mine },
				{ userId = MATE, inv = mate },
			}, DEFS, rules, TUNING)
			t.eq(ok, true, "8.500 mỗi người: tổng 17.000 vượt 12.000 nhưng trần tính riêng")
			t.eq(#failures, 0)
			mate.equipment.armor = stack("vest5", { durability = 100 })
			failures, ok = EntryRules.checkSquad({
				{ userId = ME, inv = mine },
				{ userId = MATE, inv = mate },
			}, DEFS, rules, TUNING)
			t.eq(ok, false)
			t.eq(kinds(failures), "200:tier:vest5,200:cap:-")
		end
	)
	t.test(
		'cấp giáp thân đang mặc cho dòng "Bạn: cấp N": không mặc là 0, giáp trong balo không tính',
		function()
			local inv = kit()
			t.eq(EntryRules.armorTier(inv, DEFS), 2)
			inv.equipment.armor = nil
			t.eq(EntryRules.armorTier(inv, DEFS), 0)
		end
	)
end
