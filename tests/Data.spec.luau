--!strict
-- Dữ liệu mẫu chặng A: id đúng quy ước, khóa chuỗi có trong bảng, tham chiếu chéo có thật.
local Ids = require("../src/Shared/Contracts/Ids")
local Strings = require("../src/Shared/Localization/Strings")
local Items = require("../src/Shared/Data/Items")
local Weapons = require("../src/Shared/Data/Weapons")
local Enemies = require("../src/Shared/Data/Enemies")
local LootTables = require("../src/Shared/Data/LootTables")
local Kit = require("../src/Shared/Data/Kit")
local Remotes = require("../src/Shared/Contracts/Remotes")

return function(t)
	t.test("vật phẩm: id đúng quy ước, có tên en/vi, số hợp lệ", function()
		for id, def in Items.byId do
			t.eq(def.id, id)
			t.ok(Ids.isValid(id), id)
			t.ok(Strings[def.nameKey] ~= nil, `thiếu khóa {def.nameKey}`)
			t.ok(def.stack >= 1 and def.weight >= 0 and def.value >= 0, id)
			if def.weapon then
				t.ok(Weapons.guns[def.weapon] ~= nil or Weapons.melee[def.weapon] ~= nil, id)
			end
		end
	end)

	t.test("súng có món đạn cùng loại đạn", function()
		for _, gun in Weapons.guns do
			local found = false
			for _, def in Items.byId do
				if def.kind == "ammo" and def.ammoType == gun.ammoType then
					found = true
				end
			end
			t.ok(found, `{gun.id}: không có đạn loại {gun.ammoType}`)
		end
	end)

	-- Hợp đồng v3 (GĐ0.2), luật D-014, D-019, D-020, D-054.
	t.test("bậc: mọi món trừ súng có bậc 1..7, súng không có", function()
		for id, def in Items.byId do
			if def.kind == "gun" then
				t.eq(def.rank, nil, `{id}: súng không có bậc`)
			else
				local rank = def.rank
				t.ok(rank ~= nil and rank >= 1 and rank <= 7 and rank == math.floor(rank), `{id}: bậc sai`)
			end
		end
	end)

	t.test("độ bền chỉ có ở giáp, giáp đầu, mũ đặc biệt, đèn", function()
		local allowed = { armor = true, helmet = true, headgear = true, light = true }
		for id, def in Items.byId do
			if def.durability ~= nil then
				t.ok(allowed[def.kind] == true and def.durability > 0, `{id}: không được có độ bền`)
			end
		end
	end)

	t.test("xếp chồng: chỉ đạn, tiền nhặt, vật liệu chồng lên được", function()
		local stackable = { ammo = true, cash = true, material = true }
		for id, def in Items.byId do
			if not stackable[def.kind] then
				t.eq(def.stack, 1, `{id}: nhóm {def.kind} mỗi món một ô`)
			end
		end
	end)

	t.test("đạn có loại đạn, món khác thì không", function()
		for id, def in Items.byId do
			if def.kind == "ammo" then
				t.ok(type(def.ammoType) == "string" and def.ammoType ~= "", `{id}: thiếu loại đạn`)
			else
				t.eq(def.ammoType, nil, `{id}: không phải đạn`)
			end
		end
	end)

	t.test("kẻ địch: id, tên, súng, bảng đồ có thật", function()
		for id, def in Enemies.byId do
			t.ok(Ids.isValid(id), id)
			t.ok(Strings[def.nameKey] ~= nil, `thiếu khóa {def.nameKey}`)
			t.ok(LootTables.byId[def.loot] ~= nil, def.loot)
			if def.weapon then
				t.ok(Weapons.guns[def.weapon] ~= nil, def.weapon)
			end
		end
	end)

	t.test("bảng tỉ lệ chỉ ra đồ có thật", function()
		for _, loot in LootTables.byId do
			for _, entry in loot.entries do
				t.ok(Items.byId[entry.item] ~= nil, entry.item)
				t.ok(entry.min >= 1 and entry.max >= entry.min, entry.item)
			end
		end
	end)

	t.test("bộ đồ mẫu chỉ có đồ có thật", function()
		for _, id in Kit.equipment do
			t.ok(Items.byId[id] ~= nil, id)
		end
		for _, entry in Kit.items do
			t.ok(Items.byId[entry.item] ~= nil, entry.item)
		end
	end)

	t.test("Remote client->server có giới hạn tần suất", function()
		for name, spec in Remotes do
			if spec.direction == "toServer" then
				t.ok(spec.rate ~= nil and spec.rate > 0, name)
			end
		end
	end)
end
