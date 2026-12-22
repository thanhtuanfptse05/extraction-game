--!strict
-- Cụm vũ khí và thẻ giáp trên HUD (bản vẽ GĐ1.6 bản 8).
local HudView = require("../src/Shared/Util/HudView")
local Hud = require("../src/Shared/Config/Hud")
local Inventory = require("../src/Shared/Util/Inventory")
local Items = require("../src/Shared/Data/Items")

local defs = Items.byId
local LOW = Hud.armorPill.lowFraction

return function(t)
	t.test("thẻ giáp: không mặc, còn tốt, thấp, hết độ bền", function()
		t.eq(HudView.armorPill(nil, defs, LOW).state, "none")
		local armor = Inventory.newStack(defs.gear_armor_t4, 1)
		local max = armor.maxDurability :: number
		local full = HudView.armorPill(armor, defs, LOW)
		t.eq(full.state, "ok")
		t.eq(full.tier, 4)
		t.eq(full.current, max)
		t.eq(full.max, max)
		t.eq(full.fraction, 1)
		armor.durability = max * LOW - 1
		t.eq(HudView.armorPill(armor, defs, LOW).state, "low")
		armor.durability = 0.2
		local nearly = HudView.armorPill(armor, defs, LOW)
		t.eq(nearly.state, "low")
		t.eq(nearly.current, 1, "còn chút độ bền thì chưa hiện 0")
		armor.durability = 0
		local broken = HudView.armorPill(armor, defs, LOW)
		t.eq(broken.state, "broken")
		t.eq(broken.current, 0)
		t.eq(broken.fraction, 0)
	end)

	t.test("thẻ giáp: độ bền tối đa đã giảm sau khi sửa thì hiện theo tối đa mới", function()
		local armor = Inventory.newStack(defs.gear_armor_t4, 1)
		armor.durability = 55
		armor.maxDurability = 60
		local pill = HudView.armorPill(armor, defs, LOW)
		t.eq(pill.current, 55)
		t.eq(pill.max, 60)
		t.eq(pill.state, "ok")
	end)

	t.test("thẻ giáp: món đội đầu không có độ bền chỉ hiện hình và tên", function()
		local hat = Inventory.newStack(defs.gear_helmet_t3, 1)
		hat.durability = nil
		hat.maxDurability = nil
		local pill = HudView.armorPill(hat, defs, LOW)
		t.eq(pill.state, "plain")
		t.eq(pill.item, "gear_helmet_t3")
		t.eq(pill.current, nil)
	end)

	t.test("băng sắp hết: dưới ngưỡng của sức chứa băng", function()
		local limit = Hud.weaponBar.lowMag
		t.eq(HudView.magLow(7, 30, limit), true)
		t.eq(HudView.magLow(8, 30, limit), false)
		t.eq(HudView.magLow(0, 30, limit), true)
		t.eq(HudView.magLow(nil, 30, limit), false)
		t.eq(HudView.magLow(3, nil, limit), false)
	end)

	t.test("thanh vũ khí: ba ô theo phím 1, 2, 3; súng có số viên trong băng, dao thì không", function()
		local inv = Inventory.new()
		local rifle = Inventory.newStack(defs.wpn_rifle_sample, 1, 24)
		inv.equipment.gun1 = rifle
		inv.equipment.melee = Inventory.newStack(defs.wpn_knife, 1)
		local slots = HudView.weaponSlots(inv, "gun1", defs)
		t.eq(#slots, 3)
		t.eq(slots[1].slot, "gun1")
		t.eq(slots[1].item, "wpn_rifle_sample")
		t.eq(slots[1].mag, 24)
		t.eq(slots[1].held, true)
		t.eq(slots[2].item, nil)
		t.eq(slots[2].mag, nil)
		t.eq(slots[2].held, false)
		t.eq(slots[3].item, "wpn_knife")
		t.eq(slots[3].mag, nil)
		-- Cầm đèn: không ô nào là món đang cầm.
		for _, slot in HudView.weaponSlots(inv, "", defs) do
			t.eq(slot.held, false)
		end
	end)
end
