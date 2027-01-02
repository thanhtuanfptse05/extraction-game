--!strict
-- Đồ của lính: bốc cấp giáp và món còn lại trong xác (D-104, D-105).

local Config = require("../src/Shared/Config/Enemies")
local Enemies = require("../src/Shared/Data/Enemies")
local Items = require("../src/Shared/Data/Items")
local SoldierGear = require("../src/Shared/Systems/SoldierGear")
local Weapons = require("../src/Shared/Data/Weapons")

local function always(value: number): () -> number
	return function()
		return value
	end
end

local function low(a: number, _b: number): number
	return a
end

return function(t)
	t.test("bộ đồ lính: món có thật, đạn hợp súng, cấp càng cao càng hiếm", function()
		local lastRank, lastWeight = 0, math.huge
		for index, outfit in Config.soldierOutfits do
			local def = Enemies.byId[outfit.enemy]
			t.ok(def ~= nil and def.kind == "soldier", outfit.enemy)
			local armor = Items.byId[outfit.armor]
			t.eq(armor.kind, "armor", outfit.armor)
			t.eq(Items.byId[outfit.helmet].kind, "helmet", outfit.helmet)
			t.eq(Items.byId[outfit.ammo].ammoType, Weapons.guns[def.weapon :: string].ammoType, outfit.ammo)
			local rank = armor.rank or 0
			t.ok(rank > lastRank, `bộ {index}: cấp phải tăng dần`)
			t.ok(outfit.weight > 0 and outfit.weight < lastWeight, `bộ {index}: phải hiếm hơn bộ trước`)
			lastRank, lastWeight = rank, outfit.weight
		end
	end)

	t.test("bốc bộ đồ: chia đúng theo tỷ lệ 40/30/20/10", function()
		local count: { [string]: number } = {}
		for step = 0, 99 do
			local outfit = SoldierGear.pick(Config.soldierOutfits, always((step + 0.5) / 100))
			count[outfit.armor] = (count[outfit.armor] or 0) + 1
		end
		t.eq(count.gear_armor_t1, 40)
		t.eq(count.gear_armor_t2, 30)
		t.eq(count.gear_armor_t3, 20)
		t.eq(count.gear_armor_t4, 10)
	end)

	t.test("mặc bộ đồ không sửa bảng gốc trong Data", function()
		local def = Enemies.byId[Enemies.soldier]
		local before = def.armor
		local dressed = SoldierGear.dress(def, Config.soldierOutfits[3])
		t.eq(dressed.armor, "gear_armor_t3")
		t.eq(dressed.ammo, "ammo_rifle_t3")
		t.eq(dressed.health, def.health)
		t.eq(def.armor, before)
	end)

	t.test("xác lính: không phải lúc nào cũng có, có đủ, hay không có gì", function()
		local def = SoldierGear.dress(Enemies.byId[Enemies.soldier], Config.soldierOutfits[2])
		local all = SoldierGear.corpse(def, Config.corpseKeep, always(0), low)
		t.eq(#all, 2 + #Config.corpseKeep.pocket)
		t.eq(all[1].id, def.weapon)
		t.eq(all[2].id, "ammo_rifle_t2")
		t.eq(all[2].count, Config.corpseKeep.ammoCount.min)
		t.eq(#SoldierGear.corpse(def, Config.corpseKeep, always(0.999), low), 0)
	end)

	t.test("mô phỏng 20.000 xác: tỷ lệ từng món đúng với Config", function()
		local def = SoldierGear.dress(Enemies.byId[Enemies.soldier], Config.soldierOutfits[1])
		local keep = Config.corpseKeep
		local total = 20000
		local seen: { [string]: number } = {}
		math.randomseed(20261223)
		for _ = 1, total do
			for _, drop in SoldierGear.corpse(def, keep, math.random, math.random) do
				seen[drop.id] = (seen[drop.id] or 0) + 1
			end
		end
		local function near(id: string, chance: number)
			local rate = (seen[id] or 0) / total
			t.ok(math.abs(rate - chance) < 0.02, `{id}: {rate}, cần {chance}`)
		end
		near(def.weapon :: string, keep.weapon)
		near(def.ammo :: string, keep.ammo)
		for _, entry in keep.pocket do
			near(entry.item, entry.chance)
		end
	end)

	t.test("tỷ lệ trong xác nằm giữa 0 và 1, món có thật", function()
		local keep = Config.corpseKeep
		for _, chance in { keep.weapon, keep.armor, keep.helmet, keep.ammo } do
			t.ok(chance > 0 and chance < 1, `{chance}`)
		end
		for _, entry in keep.pocket do
			t.ok(Items.byId[entry.item] ~= nil, entry.item)
			t.ok(entry.chance > 0 and entry.chance < 1, entry.item)
		end
	end)
end
