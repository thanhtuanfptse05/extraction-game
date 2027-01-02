--!strict
-- Bảng hòm GĐ4.0 và đường giữ đồ khi rút về rương kho.

local Config = require("../src/Shared/Config/Inventory")
local Data = require("../src/Shared/Data/DevLoot")
local DevCrates = require("../src/Shared/Core/DevCrates")
local DevEconomy = require("../src/Shared/Core/DevEconomy")
local IdCheck = require("../src/Shared/Util/IdCheck")
local Inventory = require("../src/Shared/Core/Inventory")
local InventoryMove = require("../src/Shared/Core/InventoryMove")
local Items = require("../src/Shared/Data/Items")
local LootRoll = require("../src/Shared/Core/LootRoll")
local Profile = require("../src/Shared/Core/Profile")
local RoomObjects = require("../src/Shared/Data/RoomObjects")
local Stash = require("../src/Shared/Systems/Stash")
local Strings = require("../src/Shared/Localization/Strings")
local Transaction = require("../src/Shared/Core/Transaction")
local Types = require("../src/Shared/Contracts/Types")

local defs = table.clone(Items.byId)
local byId: { [string]: Data.Entry } = {}
for _, entry in Data.list do
	defs[entry.def.id] = entry.def
	byId[entry.def.id] = entry
end

local function lowest(low: number, _high: number): number
	return low
end

return function(t)
	t.test("228 món thử có định danh, khóa chuỗi, mã thiết kế và đủ ba nhóm", function()
		t.eq(#Data.list, 228)
		local counts = { loot = 0, material = 0, cash = 0 }
		local seen: { [string]: boolean } = {}
		for _, entry in Data.list do
			local def = entry.def
			t.ok(IdCheck.isValid(def.id) and not seen[def.id] and Strings[def.nameKey] ~= nil, def.id)
			seen[def.id] = true
			t.eq(DevEconomy.byCode[entry.code], entry)
			counts[def.kind] += 1
		end
		t.eq(counts.loot, 200)
		t.eq(counts.material, 25)
		t.eq(counts.cash, 3)
	end)

	t.test("bảy cấp hòm có đúng số lượt và món bảo đảm đúng thẻ", function()
		local settings = { collectible = 0, cash = 100, tagBonus = 100 }
		for tier, mean in Data.count do
			local normal = DevCrates.roll(tier, nil, nil, lowest, settings)
			local tagged = DevCrates.roll(tier, "YT", "ĐT", lowest, settings)
			t.eq(#normal, math.ceil(mean))
			t.eq(#tagged, #normal)
			t.eq(byId[tagged[1].id].category, "YT")
			for index = 2, #tagged do
				t.eq(defs[tagged[index].id].kind, "cash")
			end
		end
		local tagged = DevCrates.roll(7, "YT", "ĐT", lowest, { collectible = 100, cash = 0, tagBonus = 0 })
		t.eq(byId[tagged[1].id].category, "YT")
		t.eq(byId[tagged[2].id].category, "ĐT")
		t.eq(DevCrates.tier("loot_monster_wolf"), nil)
	end)

	t.test("đồ GĐ4 từ hòm đi qua balo, hồ sơ sau khi rút và rương mà giữ nguyên UID", function()
		local rolls = DevCrates.roll(4, "YT", "ĐT", lowest, { collectible = 0, cash = 100, tagBonus = 20 })
		local crate = LootRoll.split(rolls, defs)
		local grabbed = table.clone(crate[1])
		local inv = Inventory.new()
		local take = Transaction.run({
			reason = "take",
			places = {
				{ name = "body", kind = "inventory", ref = inv },
				{ name = "crate", kind = "stacks", ref = crate },
			},
			apply = function()
				return InventoryMove.take(
					{ inv = inv, defs = defs, baseCells = 6, safeCells = 2, container = crate },
					1
				) == 1
			end,
		})
		t.eq(take, "ok")
		local data = Profile.template()
		data.body = Profile.packInventory(inv)
		Profile.raidEnded(data, "extracted")
		local home = Profile.unpackInventory(data.body, defs)
		t.eq(home.cells[1].uid, grabbed.uid)
		local chest = Stash.new("chest_basic")
		local cells, _, limit = Stash.open(chest, RoomObjects.byId)
		local put = Transaction.run({
			reason = "stash",
			places = {
				{ name = "body", kind = "inventory", ref = home },
				{ name = "stash", kind = "stacks", ref = cells },
			},
			apply = function()
				return InventoryMove.put({
					inv = home,
					defs = defs,
					baseCells = Config.baseCells,
					safeCells = Config.safeCells,
					container = cells,
					containerCells = limit,
				}, "cell", 1)
			end,
		})
		t.eq(put, "ok")
		Stash.save(chest, cells)
		local stored = chest.cells["1"] :: Types.Stack
		t.eq(stored.uid, grabbed.uid)
		t.eq(stored.id, grabbed.id)
		t.eq(stored.count, grabbed.count)
		t.eq(home.cells[1], nil)
	end)

	t.test("số Dev kiểm trường nhập, phát hiện hở giá và giữ bản gốc", function()
		t.eq(DevEconomy.clean({ phanST = 101 }), nil)
		t.eq(DevEconomy.clean({ rieng = { invalid = { v = 1 } } }), nil)
		t.eq(DevEconomy.priceLeaks({ rieng = {} }), 0)
		local changed = assert(DevEconomy.clean({ nhan = 0.5, rieng = { M1 = { v = 50, kg = 0.25 } } }))
		t.ok(DevEconomy.priceLeaks(changed) > 0)
		t.eq(changed.rieng.M1.kg, 0.25)
		t.ok(DevEconomy.byCode.M1.def.value ~= 50)
	end)
end
