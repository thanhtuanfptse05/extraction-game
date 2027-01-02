--!strict
-- Synthetic v3 fixture based on Profile.template at da54f37c. Never touches a live profile.
local serde = require("@lune/serde")
local fs = require("@lune/fs")
local function decode(x: string): any
	return serde.decode("json", x)
end
local function encode(x: any): string
	return serde.encode("json", x)
end
local Profile = require("../src/Shared/Core/Profile")
local Items = require("../src/Shared/Data/Items")
local Settings = require("../src/Shared/Systems/Settings")
local B = require("../src/Shared/Systems/Blueprints")
local function check(d: any, change: boolean): any
	local ok, changed = Profile.migrate(d)
	assert(ok and changed == change and d.version == 4, "migration")
	local bag, orphans = Profile.unpackInventory(d.body, Items.byId)
	local chest, loose = Profile.unpackCells(d.chests.chest_1.cells, 12)
	assert(#orphans + #loose == 0 and #d.orphans == 0, "orphan")
	assert(
		chest[1].uid == "kit-a"
			and chest[1].id == "med_ct4"
			and chest[1].durability == 50
			and chest[1].lock == "starter",
		"med"
	)
	assert(chest[5].id == "item_gd4_mn25" and chest[5].uid == "watch", "watch")
	assert(d.mailbox[1].id == "med_ct2" and d.mailbox[1].uid == "letter" and #d.mailbox == 1, "mail")
	assert(
		bag.equipment.gun1.id == "wpn_m4a1"
			and bag.equipment.gun1.magAmmo == "ammo_rifle_t1"
			and bag.equipment.gun1.uid == "rifle",
		"gun"
	)
	assert(bag.cells[1].id == "ammo_rifle_t1" and bag.cells[1].count == 30 and bag.cells[1].uid == "ammo", "ammo")
	assert(bag.quick[1].uid == "kit-b" and bag.quick[1].id == "med_ct4" and bag.quick[1].durability == 17, "quick")
	assert(
		d.progress.skills.combat_1 == 1
			and d.progress.skills.combat_2 == 1
			and d.progress.xp == 37
			and d.progress.level == 4
			and d.progress.skillPoints == 1
			and d.money == 38765,
		"progress"
	)
	assert(
		B.isLearned(d.blueprints, "wpn_m4a1")
			and B.isLearned(d.blueprints, "wpn_awm")
			and not B.isLearned(d.blueprints, "wpn_mp5"),
		"recipes"
	)
	d.settings = Settings.sanitize(d.settings)
	assert(
		d.settings.language == "vi"
			and d.settings.showSoundCompass == false
			and d.settings.volumeSfx == 0.35
			and d.settings.sensitivity == 1.35,
		"settings"
	)
	d.body = Profile.packInventory(bag)
	d.chests.chest_1.cells = Profile.packCells(chest)
	return d
end
return function(t)
	t.test(
		"17.05 · Hồ sơ v3 giữ hành trang, kho, tiền, kỹ năng, tùy chọn và bản vẽ qua hai lần lưu",
		function()
			local input = fs.readFile("tests/lib/profile-v3.json")
			local a = check(decode(input), true)
			local b = check(decode(encode(a)), false)
			local after = check(decode(encode(b)), false)
			t.eq(after.version, 4)
		end
	)

	t.test(
		"P2: chuyển hồ sơ v3 đổi mã cả món trên giá treo bộ đồ và khay trao đổi chưa chốt",
		function()
			local d = decode(fs.readFile("tests/lib/profile-v3.json"))
			-- Giá treo giữ một bộ đồ đóng gói như `body` (D-089): chép bộ đồ cũ lên một giá.
			d.racks = { rack_1 = decode(encode(d.body)) }
			d.pendingTrade = { { uid = "tray-bar", id = "item_gold_bar", count = 1 } }
			local ok = Profile.migrate(d)
			t.eq(ok, true)
			local rack, orphans = Profile.unpackInventory(d.racks.rack_1, Items.byId)
			t.eq(#orphans, 0, "món trên giá phải đọc lại được, không rơi vào đồ mồ côi")
			t.eq(rack.equipment.gun1.id, "wpn_m4a1")
			t.eq(rack.equipment.gun1.magAmmo, "ammo_rifle_t1")
			t.eq(rack.cells[1].id, "ammo_rifle_t1")
			t.eq(d.pendingTrade[1].id, "item_gd4_mn28")
			t.eq(d.pendingTrade[1].uid, "tray-bar")
		end
	)
end
