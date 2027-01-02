--!strict
-- Kiểm GĐ4.0 đợt 2: đủ 42 đạn, 28 y tế, 24 ăn uống, 12 giáp, 12 mũ, 21 balo, 10 túi ngực,
-- 20 bản vẽ, 3 cận chiến, 8 đồ ném + logic thuần ThrowMath (N2, N3, K1..K5).

local Items = require("../src/Shared/Data/Items")
local ShopItems = require("../src/Shared/Data/ShopItems")
local Weapons = require("../src/Shared/Data/Weapons")
local ThrowMath = require("../src/Shared/Core/ThrowMath")

local Catalog = require("../src/Shared/Data/ItemGroups/CatalogGD4")
local Shop = require("../src/Shared/Systems/Shop")
local Loot = require("../src/Shared/Data/DevLoot")

return function(t)
	t.test(
		"CX-053: phụ kiện GĐ4 lắp đúng súng, không bán đồ mẫu hoặc khóa theo quan hệ",
		function()
			local parts = require("../src/Shared/Data/ItemGroups/AttachmentItems")
			local count = 0
			local seen = {}
			for _, row in require("../src/Shared/Data/ShopStock") do
				local id = ShopItems.itemId(row.code)
				t.ok(not string.find(id, "item_demo_", 1, true), id)
				t.eq(Shop.required(id), 1)
				if row.group == "phukien" then
					count += 1
					t.ok(not seen[id], id)
					seen[id] = true
					t.eq(Items.byId[id].kind, "attachment")
					local found = 0
					for _, gun in Weapons.order do
						if parts.definition(gun, id) then
							found += 1
						end
					end
					t.ok(found > 0, id)
					if string.find(id, "_wpn_") then
						t.eq(found, 1, id)
					end
				end
			end
			t.eq(count, 86)
			for id in Items.byId do
				t.ok(not string.match(id, "_sample$") and not string.match(id, "^item_demo_"), id)
			end
			t.eq(Items.byId.med_bandage, nil)
			t.eq(Items.byId.med_ct4.use.health, 50)
		end
	)
	t.test("CX-053: chuyển hồ sơ v3 một lần, giữ mã cá thể, khóa và phụ kiện", function()
		local Profile = require("../src/Shared/Core/Profile")
		local gun = {
			uid = "a",
			id = "wpn_rifle_sample",
			count = 1,
			magAmmo = "ammo_rifle_sample",
			ammoPick = "ammo_rifle_sample",
			attachments = { magazine = { uid = "m", id = "item_att_magazine_drum_60", count = 1 } },
		}
		local med = { uid = "b", id = "med_bandage", count = 1, lock = "starter" }
		local data = {
			version = 3,
			body = { equipment = { gun1 = gun } },
			mailbox = { med },
			pendingSale = {
				{ uid = "p", id = "item_demo_bd18", count = 1 },
			},
		}
		t.ok(Profile.migrate(data))
		t.eq(gun.id, "wpn_m4a1")
		t.eq(gun.magAmmo, "ammo_rifle_t1")
		t.eq(gun.ammoPick, gun.magAmmo)
		t.eq(gun.attachments.magazine.id, ShopItems.itemId("BD18"))
		t.eq(data.pendingSale[1].id, gun.attachments.magazine.id)
		t.eq(med.uid, "b")
		t.eq(med.lock, "starter")
		t.eq(med.id, "med_ct4")
		t.eq(med.durability, 50)
		local bag, orphans = Profile.unpackInventory({ quick = { ["4"] = med } } :: any, Items.byId)
		t.eq(#orphans, 0)
		t.eq(bag.cells[1].uid, "b")
		t.eq(bag.cells[1].lock, "starter")
		local ok, changed = Profile.migrate(data)
		t.ok(ok)
		t.eq(changed, false)
	end)

	t.test("03.05: đủ 193 mã mới và tổng số từng nhóm, không trùng món", function()
		local seen = {}
		local count = 0
		for code, id in Catalog.codeToId do
			t.ok(not seen[id] and Items.byId[id] ~= nil, id)
			t.eq(ShopItems.itemId(code), id)
			t.eq(ShopItems.codeById[id], code)
			seen[id] = true
			count += 1
		end
		t.eq(count, 193)
		t.eq(#Catalog.list, 193)
		local counts = {}
		for _, item in Items.list do
			counts[item.kind] = (counts[item.kind] or 0) + 1
		end
		for kind, n in
			{
				med = 28,
				food = 24,
				armor = 12,
				helmet = 12,
				backpack = 21,
				rig = 10,
				repair = 14,
				throwable = 8,
				melee = 3,
			}
		do
			t.eq(counts[kind], n, kind)
		end
	end)
	t.test("03.05: 42 mã đạn trỏ tới đúng loại, cấp và giá gói", function()
		for i, family in { "pistol", "smg", "shotgun", "rifle", "sniper", "mg" } do
			for rank = 1, 7 do
				local code = `D{i}-{rank}`
				local item = Items.byId[ShopItems.itemId(code)]
				t.ok(item ~= nil, code)
				t.eq(item.ammoType, family)
				t.eq(item.rank, rank)
				t.eq(Shop.price(item, 10), Loot.trade[code].value * Loot.npcMultiplier)
				t.eq(Shop.offer({ uid = "test", id = item.id, count = 10 }), Loot.trade[code].value)
			end
		end
	end)
	t.test("đủ toàn bộ 42 đạn, 3 cận chiến và 8 đồ ném thật trong Items.byId", function()
		local ammoCount = 0
		local meleeCount = 0
		local throwCount = 0
		for _, def in Items.list do
			if def.kind == "ammo" then
				ammoCount += 1
			elseif def.kind == "melee" then
				meleeCount += 1
			elseif def.kind == "throwable" then
				throwCount += 1
			end
		end
		t.eq(ammoCount, 42)
		t.eq(meleeCount, 3)
		t.eq(throwCount, 8)
		t.ok(Weapons.melee.wpn_knife ~= nil)
		t.ok(Weapons.melee.wpn_hatchet ~= nil)
		t.ok(Weapons.melee.wpn_shovel ~= nil)
	end)

	t.test(
		"mã shop GĐ4 ánh xạ sang món thật, không còn sinh item_demo_ giả cho nhóm đã nhập",
		function()
			for _, code in
				{ "CT6", "CN1", "TS1", "DA1", "NU1", "GT4", "MU4", "BL2", "TN2A", "D1-2", "BV1", "CC2", "NM2" }
			do
				local id = ShopItems.itemId(code)
				t.ok(string.sub(id, 1, 10) ~= "item_demo_", `{code} vẫn trỏ sang {id}`)
				t.ok(Items.byId[id] ~= nil, `thiếu {id} cho mã {code}`)
			end
		end
	)

	t.test("ThrowMath: sát thương lựu đạn nổ NM2 gặp giáp cấp 0..7 khớp bảng duyệt N2", function()
		local expected = { [0] = 110, [1] = 94, [2] = 77, [3] = 61, [4] = 46, [5] = 35, [6] = 26, [7] = 20 }
		for tier, dmg in expected do
			t.eq(ThrowMath.blastDamage(110, 0, 16, tier), dmg, `giáp cấp {tier}`)
		end
		-- Trong 4 stud chịu 100%, ở mép bán kính còn 20%, ngoài bán kính = 0
		t.eq(ThrowMath.blastDamage(100, 4, 16, 0), 100)
		t.eq(ThrowMath.blastDamage(100, 16, 16, 0), 20)
		t.eq(ThrowMath.blastDamage(100, 16.1, 16, 0), 0)
	end)

	t.test(
		"ThrowMath: choáng quay lưng giảm một nửa, không đau đồng đội, đau người ném (N3/K3)",
		function()
			t.eq(ThrowMath.stunDuration(3.0, 5, 14, 0.8), 3.0)
			t.eq(ThrowMath.stunDuration(3.0, 5, 14, -0.5), 1.5)
			t.eq(ThrowMath.stunDuration(3.0, 15, 14, 1.0), 0)
			t.eq(ThrowMath.affectsTarget(true, false), true)
			t.eq(ThrowMath.affectsTarget(false, true), false)
			t.eq(ThrowMath.affectsTarget(false, false), true)
		end
	)

	t.test("ThrowMath: lửa không giảm bởi giáp, cháy thêm giảm một nửa", function()
		t.eq(ThrowMath.fireTickDamage(12, 1, false), 12)
		t.eq(ThrowMath.fireTickDamage(12, 1, true), 6)
	end)
end
