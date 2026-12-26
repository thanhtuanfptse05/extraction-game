--!strict
local CombatMath = require("../src/Shared/Util/CombatMath")
local LootRoll = require("../src/Shared/Util/LootRoll")
local RateLimit = require("../src/Shared/Util/RateLimit")
local Weapons = require("../src/Shared/Data/Weapons")
local LootTables = require("../src/Shared/Data/LootTables")
local Items = require("../src/Shared/Data/Items")
local RaidLayout = require("../src/Shared/Util/RaidLayout")

local rifle = Weapons.guns.wpn_rifle_sample

return function(t)
	t.test("trúng đầu tăng 50%", function()
		t.eq(CombatMath.damage(25, false, 1.5), 25)
		t.eq(CombatMath.damage(25, true, 1.5), 37.5)
	end)

	t.test("máu không xuống dưới 0, chết đúng một lần", function()
		local h, dead = CombatMath.applyDamage(30, 25)
		t.eq(h, 5)
		t.eq(dead, false)
		h, dead = CombatMath.applyDamage(h, 25)
		t.eq(h, 0)
		t.eq(dead, true)
		h, dead = CombatMath.applyDamage(h, 25)
		t.eq(dead, false)
		h = CombatMath.applyDamage(50, -10)
		t.eq(h, 50)
	end)

	t.test(
		"độ lệch: đứng < đi < chạy; ngắm xong thì theo spread.aim, đang nâng thì ở giữa",
		function()
			local gun = table.clone(rifle)
			gun.spread = { stand = 2, walk = 3, sprint = 6, aim = 0.2 }
			t.eq(CombatMath.spread(gun, "stand", 0, 0, 0.4), 2)
			t.eq(CombatMath.spread(gun, "walk", 0, 0, 0.4), 3)
			t.eq(CombatMath.spread(gun, "sprint", 0, 0, 0.4), 6)
			t.eq(CombatMath.spread(gun, "stand", 0, 1, 0.4), 3)
			t.ok(math.abs(CombatMath.spread(gun, "walk", 1, 1, 0.4) - 0.6) < 1e-9, "ngắm: 0,2 cộng 40% độ nở")
			t.ok(math.abs(CombatMath.spread(gun, "stand", 0.5, 0, 0.4) - 1.1) < 1e-9)
			gun.spread = { stand = 2, walk = 3, sprint = 6 }
			t.eq(CombatMath.spread(gun, "stand", 1, 0, 0.4), 2, "khẩu không ngắm được thì như bắn hông")
		end
	)

	t.test("tản tăng có trần, hồi về 0", function()
		local b = 0
		for _ = 1, 100 do
			b = CombatMath.addBloom(rifle, b)
		end
		t.eq(b, rifle.bloomMax)
		t.eq(CombatMath.recoverBloom(rifle, b, 10), 0)
	end)

	t.test("600 phát/phút = 0,1 giây một phát", function()
		t.eq(CombatMath.fireInterval(600), 0.1)
	end)

	t.test("lệch trong nón không vượt góc", function()
		for i = 0, 20 do
			local yaw, pitch = CombatMath.coneOffset(4, i / 20, (i * 7 % 20) / 20)
			t.ok(math.sqrt(yaw * yaw + pitch * pitch) <= math.rad(4) + 1e-9)
		end
	end)

	t.test("bốc đồ: balo của xác chỉ ra đồ để bán (D-105)", function()
		for _, id in { "loot_soldier_corpse", "loot_monster_corpse" } do
			local loot = LootTables.byId[id]
			t.ok(loot.rolls.min >= 1, id)
			t.eq(loot.guaranteed, nil)
			for _, entry in loot.entries do
				t.eq(Items.byId[entry.item].kind, "loot", entry.item)
			end
		end
	end)

	t.test(
		"hòm của map chỉ ra đồ giá trị, vật liệu, tiền; hòm cấp cao ra đồ quý hơn (D-105)",
		function()
			local allowed = { loot = true, material = true, cash = true }
			local lastValue = 0
			for tier = 1, 4 do
				local loot = LootTables.byId[RaidLayout.crateLoot(tier, "loot_crate_basic")]
				t.eq(loot.id, `loot_crate_tier{tier}`)
				local total, value = 0, 0
				for _, entry in loot.entries do
					local def = Items.byId[entry.item]
					t.ok(allowed[def.kind], entry.item)
					t.ok(
						entry.weight >= 1 and entry.weight % 1 == 0,
						`{entry.item}: trọng số phải là số nguyên`
					)
					total += entry.weight
					value += entry.weight * def.value * (entry.min + entry.max) / 2
				end
				local perCrate = value / total * (loot.rolls.min + loot.rolls.max) / 2
				t.ok(perCrate > lastValue, `hòm cấp {tier}: trung bình {perCrate}`)
				lastValue = perCrate
			end
			-- Hòm không ghi cấp hay cấp lạ: dùng bảng ghi ở chỗ đặt hòm.
			t.eq(RaidLayout.crateLoot(nil, "loot_crate_basic"), "loot_crate_basic")
			t.eq(RaidLayout.crateLoot(5, "loot_crate_basic"), "loot_crate_basic")
			for _, id in { "loot_crate_basic", "loot_crate_camp_big" } do
				for _, entry in LootTables.byId[id].entries do
					t.ok(allowed[Items.byId[entry.item].kind], entry.item)
				end
			end
		end
	)

	t.test("bốc đồ: món luôn có ra trước", function()
		local stacks = LootRoll.roll({
			id = "loot_test",
			rolls = { min = 1, max = 1 },
			entries = { { item = "ammo_rifle_sample", weight = 1, min = 10, max = 25 } },
			guaranteed = { { item = "wpn_rifle_sample", count = 1 } },
		}, function(a, _b)
			return a
		end)
		t.eq(stacks[1].id, "wpn_rifle_sample")
		t.eq(stacks[2].id, "ammo_rifle_sample")
		t.eq(stacks[2].count, 10)
	end)

	t.test("bốc đồ: số lượt trong khoảng, đồ có thật", function()
		local seed = 7
		local function rand(a: number, b: number): number
			seed = (seed * 1103515245 + 12345) % 2147483648
			return a + seed % (b - a + 1)
		end
		for _, loot in LootTables.byId do
			for _ = 1, 50 do
				for _, stack in LootRoll.split(LootRoll.roll(loot, rand), Items.byId) do
					t.ok(Items.byId[stack.id] ~= nil, stack.id)
					t.ok(stack.count >= 1 and stack.count <= Items.byId[stack.id].stack)
				end
			end
		end
	end)

	t.test("giới hạn tần suất", function()
		local limiter = RateLimit.new(2)
		t.ok(RateLimit.allow(limiter, "a", 0))
		t.ok(RateLimit.allow(limiter, "a", 0))
		t.ok(not RateLimit.allow(limiter, "a", 0))
		t.ok(RateLimit.allow(limiter, "b", 0))
		t.ok(RateLimit.allow(limiter, "a", 0.5))
	end)
end
