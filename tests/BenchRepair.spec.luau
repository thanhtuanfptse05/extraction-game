--!strict
local Armor = require("../src/Shared/Core/Armor")
local BenchRepair = require("../src/Shared/Systems/BenchRepair")
local BlueprintsConfig = require("../src/Shared/Config/Blueprints")
local CombatConfig = require("../src/Shared/Config/Combat")
return function(t)
	t.test(
		"BenchRepair tụt độ bền tối đa giảm 1/2 so với tự sửa ngoài trận và vẫn phạt x2 nếu hỏng 0",
		function()
			local wear = { tier = 4, durability = 40, maxDurability = 100 }
			local field = Armor.repair(wear, 4, 200, CombatConfig.armor)
			local bench = BenchRepair.quote(wear, CombatConfig.armor, BlueprintsConfig.benchRepair)
			t.eq(field ~= nil and bench ~= nil, true)
			if field and bench then
				t.eq(bench.maxLoss < field.maxLoss, true, "tụt maxDurability tại bàn ít hơn sửa ngoài trận")
				t.eq(bench.cost, math.ceil(bench.restored * 4 * wear.tier))
				t.eq(bench.maxLoss, field.maxLoss / 2)
			end

			-- Giáp hỏng hẳn về 0 vẫn chịu brokenRepairMul (x2)
			local broken = BenchRepair.quote(
				{ tier = 4, durability = 0, maxDurability = 100 },
				CombatConfig.armor,
				BlueprintsConfig.benchRepair
			)
			local intact = BenchRepair.quote(
				{ tier = 4, durability = 1, maxDurability = 100 },
				CombatConfig.armor,
				BlueprintsConfig.benchRepair
			)
			t.eq(broken ~= nil and intact ~= nil, true)
			if broken and intact then
				t.eq(broken.maxLoss > intact.maxLoss, true)
			end

			-- Giáp còn nguyên không cần sửa
			t.eq(
				BenchRepair.quote(
					{ tier = 4, durability = 100, maxDurability = 100 },
					CombatConfig.armor,
					BlueprintsConfig.benchRepair
				),
				nil
			)
		end
	)

	t.test(
		"BenchRepair.rows: giáp và mũ bị hỏng đang mặc hoặc trong balo, kèm báo giá (thẻ Sửa, bản vẽ L6)",
		function()
			local defs = {
				armor3 = { kind = "armor", durability = 80, rank = 3 },
				helmet2 = { kind = "helmet", durability = 60, rank = 2 },
				armor5 = { kind = "armor", durability = 120, rank = 5 },
				bandage = { kind = "heal" },
				pack = { kind = "backpack", durability = 50, rank = 2 },
			}
			local inv = {
				equipment = {
					armor = { id = "armor3", uid = "a", count = 1, durability = 32 },
					head = { id = "helmet2", uid = "b", count = 1, durability = 41 },
					backpack = { id = "pack", uid = "p", count = 1, durability = 10 },
				},
				cells = {
					[1] = { id = "bandage", uid = "c", count = 3 },
					[2] = { id = "armor5", uid = "d", count = 1, durability = 0 },
					[4] = { id = "armor3", uid = "e", count = 1 }, -- còn nguyên: không vào danh sách
					[6] = { id = "helmet2", uid = "f", count = 1, durability = 0, maxDurability = 0 }, -- mòn hết
				},
			}
			local rows = BenchRepair.rows(inv, defs, 8, CombatConfig.armor, BlueprintsConfig.benchRepair)
			t.eq(#rows, 4)
			t.eq(`{rows[1].from}:{rows[1].key}:{rows[1].id}`, "equip:armor:armor3")
			t.eq(`{rows[2].from}:{rows[2].key}:{rows[2].id}`, "equip:head:helmet2")
			t.eq(`{rows[3].from}:{rows[3].key}:{rows[3].id}`, "cell:2:armor5")
			t.eq(`{rows[4].from}:{rows[4].key}:{rows[4].id}`, "cell:6:helmet2")
			t.eq(rows[1].tier, 3)
			t.eq(rows[1].durability, 32)
			t.eq(rows[1].maxDurability, 80)
			local first = rows[1].quote
			t.ok(first ~= nil, "giáp đang mặc có báo giá")
			if first then
				t.eq(first.durability, 77.6)
				t.eq(first.maxDurability, 77.6)
				t.eq(first.cost, 548)
			end
			local broken = rows[3].quote
			t.ok(broken ~= nil, "giáp hỏng về 0 có báo giá")
			if broken then
				t.eq(broken.maxDurability, 108)
				t.eq(broken.cost, 2160)
			end
			t.eq(rows[3].broken, true)
			t.eq(rows[1].broken, false)
			-- Mòn hết độ bền tối đa: vẫn hiện để người chơi biết, nhưng không có báo giá.
			t.eq(rows[4].quote, nil)
		end
	)
end
