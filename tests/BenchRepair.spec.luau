--!strict
local Armor = require("../src/Shared/Util/Armor")
local BenchRepair = require("../src/Shared/Util/BenchRepair")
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
end
