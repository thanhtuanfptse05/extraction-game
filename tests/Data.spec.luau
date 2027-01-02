--!strict
-- Dữ liệu mẫu chặng A: id đúng quy ước, khóa chuỗi có trong bảng, tham chiếu chéo có thật.
local IdCheck = require("../src/Shared/Util/IdCheck")
local Strings = require("../src/Shared/Localization/Strings")
local Items = require("../src/Shared/Data/Items")
local Weapons = require("../src/Shared/Data/Weapons")
local Enemies = require("../src/Shared/Data/Enemies")
local EnemyConfig = require("../src/Shared/Config/Enemies")
local LootTables = require("../src/Shared/Data/LootTables")
local Kit = require("../src/Shared/Data/Kit")
local RoomObjects = require("../src/Shared/Data/RoomObjects")
local Inventory = require("../src/Shared/Core/Inventory")
local Remotes = require("../src/Shared/Contracts/Remotes")
local Types = require("../src/Shared/Contracts/Types")
local Assets = require("../src/Shared/Contracts/Assets")
local Attributes = require("../src/Shared/Contracts/Attributes")
local Catalog = require("../src/Shared/Models/Catalog")

return function(t)
	t.test(
		"đồ đặt trong phòng: có tên en/vi, cỡ trên lưới hợp lệ, chỉ rương kho có số ô",
		function()
			local kinds = { chest = true, bench = true, bed = true, rack = true }
			local count = 0
			for id, def in RoomObjects.byId do
				count += 1
				t.eq(def.id, id)
				t.ok(kinds[def.kind], `{id}: loại lạ {def.kind}`)
				t.ok(Strings[def.nameKey] ~= nil, `thiếu khóa {def.nameKey}`)
				t.ok(def.size.x >= 1 and def.size.y >= 1 and def.size.x % 1 == 0 and def.size.y % 1 == 0, id)
				if def.kind == "chest" then
					t.ok(def.cells ~= nil and def.cells >= 1 and def.cells % 1 == 0, `{id}: rương phải có số ô`)
				else
					t.eq(def.cells, nil, `{id}: chỉ rương kho có số ô`)
				end
			end
			t.eq(count, #RoomObjects.list)
			-- Phòng mặc định (D-018) cần đủ bốn loại.
			for kind in kinds do
				local found = false
				for _, def in RoomObjects.list do
					found = found or def.kind == kind
				end
				t.ok(found, `thiếu loại {kind}`)
			end
		end
	)

	t.test("vật phẩm: id đúng quy ước, có tên en/vi, số hợp lệ", function()
		for id, def in Items.byId do
			t.eq(def.id, id)
			t.ok(IdCheck.isValid(id), id)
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

	t.test("độ bền chỉ có ở giáp, giáp đầu, mũ đặc biệt, đèn và thuốc", function()
		local allowed = { armor = true, helmet = true, headgear = true, light = true, med = true }
		for id, def in Items.byId do
			if def.durability ~= nil then
				t.ok(allowed[def.kind] == true and def.durability > 0, `{id}: không được có độ bền`)
			end
		end
	end)

	t.test(
		"xếp chồng: chỉ đạn, tiền nhặt, vật liệu, đồ ăn uống (T11) và đồ ném (K1) chồng lên được",
		function()
			local stackable = { ammo = true, cash = true, material = true, food = true, throwable = true }
			for id, def in Items.byId do
				if not stackable[def.kind] then
					t.eq(def.stack, 1, `{id}: nhóm {def.kind} mỗi món một ô`)
				end
			end
		end
	)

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
			t.ok(IdCheck.isValid(id), id)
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

	t.test("bộ đồ mẫu: mỗi món trang bị nằm đúng ô hợp nhóm của nó", function()
		for slot, id in Kit.equipment do
			local def = Items.byId[id]
			t.ok(def ~= nil and table.find(Inventory.slotsFor(def.kind), slot) ~= nil, `{slot} = {id}`)
		end
	end)

	-- Từ D-105 trang bị không còn trong hòm: túi đeo ngực tìm được trên xác lính.
	t.test("túi đeo ngực tìm được trong trận (màn balo đã có ô túi ngực)", function()
		local found: { [string]: boolean } = {}
		for _, entry in EnemyConfig.corpseKeep.pocket do
			found[entry.item] = true
		end
		for id, def in Items.byId do
			if def.kind == "rig" then
				t.ok(found[id] == true, id)
			end
		end
	end)

	t.test("Remote client->server có giới hạn tần suất", function()
		for name, spec in Remotes do
			if spec.direction == "toServer" then
				t.ok(spec.rate ~= nil and spec.rate > 0, name)
			end
		end
	end)
	-- Hợp đồng v4 (GĐ1.0), luật D-019 đến D-022, D-054, D-083.
	local function isStatus(id: string): boolean
		return table.find(Types.STATUS_IDS, id) ~= nil
	end

	local function checkTraits(where: string, traits: { Types.StatusTrait }?)
		for _, trait in traits or {} do
			local ok = trait.status == "bleeding" or trait.status == "fracture" or trait.status == "trauma"
			t.ok(ok, `{where}: đặc tính trạng thái {trait.status} không có`)
			t.ok(trait.chance > 0 and trait.chance <= 1, `{where}: tỉ lệ {trait.status} phải trong (0, 1]`)
		end
	end

	t.test("súng: đủ sáu nhóm, mỗi nhóm một loại đạn riêng, số hợp lệ", function()
		local groupAmmo: { [string]: string } = {}
		for id, gun in Weapons.guns do
			t.ok(table.find(Types.GUN_GROUPS, gun.group) ~= nil, `{id}: nhóm {gun.group} không có`)
			local seen = groupAmmo[gun.group]
			t.ok(seen == nil or seen == gun.ammoType, `{id}: nhóm {gun.group} dùng hai loại đạn`)
			groupAmmo[gun.group] = gun.ammoType
			t.ok(gun.damage > 0 and gun.rpm > 0 and gun.magazine >= 1 and gun.reloadTime > 0, id)
			t.ok(gun.noise > 0 and gun.drawTime >= 0, id)
			local f = gun.falloff
			t.ok(f.start >= 0 and f.stop > f.start and f.minMul > 0 and f.minMul <= 1, `{id}: falloff sai`)
			t.ok(#gun.fireModes >= 1, `{id}: thiếu chế độ bắn`)
			for _, mode in gun.fireModes do
				t.ok(table.find({ "semi", "burst", "auto", "both", "pump" }, mode) ~= nil, `{id}: chế độ {mode}`)
			end
			if table.find(gun.fireModes, "burst") then
				t.ok(gun.burstCount ~= nil and gun.burstCount >= 2, `{id}: bắn loạt cần burstCount`)
			end
			if gun.pellets ~= nil then
				t.ok(
					gun.pellets >= 2 and gun.pelletSpread ~= nil,
					`{id}: bắn chùm cần pellets >= 2 và pelletSpread`
				)
			end
			checkTraits(id, gun.statusTraits)
		end
		for _, group in Types.GUN_GROUPS do
			t.ok(groupAmmo[group] ~= nil, `thiếu súng nhóm {group}`)
		end
		local ammoOwner: { [string]: string } = {}
		for group, ammoType in groupAmmo do
			t.ok(ammoOwner[ammoType] == nil, `loại đạn {ammoType} dùng cho hai nhóm`)
			ammoOwner[ammoType] = group
		end
	end)

	t.test("dao: đặc tính trạng thái hợp lệ", function()
		for id, melee in Weapons.melee do
			checkTraits(id, melee.statusTraits)
		end
	end)

	t.test("đạn súng trường đủ cấp 1 đến 7, mỗi loại đạn có cấp 1", function()
		local tiers: { [string]: { [number]: boolean } } = {}
		for _, def in Items.byId do
			if def.kind == "ammo" then
				local ammoType = def.ammoType :: string
				tiers[ammoType] = tiers[ammoType] or {}
				tiers[ammoType][def.rank :: number] = true
			end
		end
		for tier = 1, 7 do
			t.ok(tiers.rifle[tier] == true, `thiếu đạn súng trường cấp {tier}`)
		end
		for ammoType, set in tiers do
			t.ok(set[1] == true, `thiếu đạn {ammoType} cấp 1`)
		end
	end)

	t.test("giáp thân và giáp đầu đủ cấp 1 đến 7, có độ bền", function()
		for _, kind in { "armor", "helmet" } do
			local tiers: { [number]: boolean } = {}
			for id, def in Items.byId do
				if def.kind == kind then
					t.ok(def.durability ~= nil, `{id}: giáp cần độ bền`)
					tiers[def.rank :: number] = true
				end
			end
			for tier = 1, 7 do
				t.ok(tiers[tier] == true, `thiếu {kind} cấp {tier}`)
			end
		end
	end)

	t.test("đồ sửa giáp: đủ cấp cho cả giáp thân và giáp đầu", function()
		local tiers: { [string]: { [number]: boolean } } = { armor = {}, helmet = {} }
		for id, def in Items.byId do
			if def.kind == "repair" then
				local spec = def.repair
				t.ok(spec ~= nil, `{id}: thiếu repair`)
				if spec then
					t.ok(spec.target == "armor" or spec.target == "helmet", id)
					t.ok(spec.points > 0, id)
					tiers[spec.target][def.rank :: number] = true
				end
			else
				t.eq(def.repair, nil, `{id}: chỉ đồ sửa giáp có repair`)
			end
		end
		for tier = 1, 7 do
			t.ok(tiers.armor[tier] and tiers.helmet[tier], `thiếu đồ sửa cấp {tier}`)
		end
	end)

	t.test("đồ y tế: chữa đúng trạng thái có thật, đủ món chữa và món chữa hết", function()
		local cured: { [string]: boolean } = {}
		local cureAll = 0
		local heals = 0
		for id, def in Items.byId do
			local use = def.use
			if use and use.cures then
				t.eq(def.kind, "med", `{id}: món chữa trạng thái phải là đồ y tế`)
				for _, status in use.cures do
					t.ok(isStatus(status), `{id}: trạng thái {status} không có`)
					cured[status] = true
				end
			end
			if use and use.cures and #use.cures == 4 then
				t.ok(not table.find(use.cures, "stun"))
				cureAll += 1
			end
			if def.kind == "med" and use and (use.health or 0) > 0 and not use.cureAll then
				heals += 1
			end
		end
		for _, status in { "bleeding", "fracture", "pain", "heavy_wound" } do
			t.ok(cured[status] == true, `thiếu món chữa {status}`)
		end
		t.ok(cureAll >= 1, "thiếu món chữa hết")
		t.ok(heals >= 2, "cần hai món hồi máu")
	end)

	t.test("đèn: đèn pin và mũ có đèn có độ bền và thông số chùm sáng", function()
		local kinds: { [string]: boolean } = {}
		for id, def in Items.byId do
			local light = def.light
			if light then
				t.ok(def.kind == "light" or def.kind == "headgear", `{id}: chỉ đèn và mũ có đèn có light`)
				t.ok(def.durability ~= nil, `{id}: đèn cần độ bền`)
				t.ok(light.range > 0 and light.drain > 0 and light.angle > 0, id)
				kinds[def.kind] = true
			elseif def.kind == "light" then
				t.ok(false, `{id}: đèn thiếu light`)
			end
		end
		t.ok(kinds.light and kinds.headgear, "cần đèn pin và mũ có đèn")
	end)

	t.test("balo: có số ô và sức mang", function()
		local count = 0
		for id, def in Items.byId do
			if def.kind == "backpack" then
				t.ok((def.cells or 0) > 0 and (def.capacity or 0) > 0, id)
				count += 1
			end
		end
		t.ok(count >= 3, "cần ít nhất ba cỡ balo")
	end)

	t.test("kẻ địch: giáp, đạn, đặc tính trạng thái trỏ tới món có thật", function()
		for id, def in Enemies.byId do
			if def.armor then
				t.eq(Items.byId[def.armor] and Items.byId[def.armor].kind, "armor", `{id}: armor`)
			end
			if def.helmet then
				t.eq(Items.byId[def.helmet] and Items.byId[def.helmet].kind, "helmet", `{id}: helmet`)
			end
			if def.ammo then
				local ammo = Items.byId[def.ammo]
				local gun = if def.weapon then Weapons.guns[def.weapon] else nil
				t.ok(ammo ~= nil and gun ~= nil and ammo.ammoType == gun.ammoType, `{id}: đạn không hợp súng`)
			end
			checkTraits(id, def.statusTraits)
		end
	end)

	t.test("model: mã model đúng luật, mục danh mục đủ điểm gắn hợp lệ", function()
		for id, def in Items.byId do
			if def.model then
				t.ok(IdCheck.isValid(def.model), `{id}: mã model {def.model} sai luật`)
				t.ok(Assets.KIND_BY_ITEM[def.kind] ~= nil, `{id}: nhóm {def.kind} không có model`)
			end
		end
		local function isVec3(v: { number }): boolean
			return #v == 3 and type(v[1]) == "number" and type(v[2]) == "number" and type(v[3]) == "number"
		end
		for _, entry in Catalog.list do
			t.ok(IdCheck.isValid(entry.id), `danh mục model: mã {entry.id} sai luật`)
			t.ok(isVec3(entry.size) and entry.tris > 0 and #entry.pieces >= 1, entry.id)
			local pieces: { [string]: boolean } = {}
			for _, piece in entry.pieces do
				pieces[piece.name] = true
				t.ok(isVec3(piece.size), `{entry.id}.{piece.name}: cỡ`)
				if piece.bodyPoint then
					t.ok(Assets.BODY_POINTS[piece.bodyPoint] ~= nil, `{entry.id}: điểm thân {piece.bodyPoint}`)
				end
			end
			for name, point in entry.points do
				local known = table.find({ "Grip", "Support", "Muzzle" }, name) ~= nil
					or Assets.BODY_POINTS[name] ~= nil
				t.ok(known, `{entry.id}: điểm {name} không có trong hợp đồng`)
				t.ok(pieces[point.piece] == true and isVec3(point.pos) and isVec3(point.rot), `{entry.id}.{name}`)
			end
			if entry.kind == "held" then
				t.ok(entry.points.Grip ~= nil, `{entry.id}: đồ cầm tay cần điểm Grip`)
			end
		end
		for _, name in Assets.HELD_POINTS do
			t.ok(name ~= "", name)
		end
	end)

	t.test("thuộc tính nhân vật: tên trùng khóa, không trùng nhau", function()
		local seen: { [string]: boolean } = {}
		for key, name in Attributes do
			t.eq(key, name)
			t.ok(not seen[name], name)
			seen[name] = true
		end
	end)
end
