--!strict
local serde = require("@lune/serde")
local Inventory = require("../src/Shared/Util/Inventory")
local InventoryAttachments = require("../src/Shared/Util/InventoryAttachments")
local Items = require("../src/Shared/Data/Items")
local LiveGuns = require("../src/Shared/Util/LiveGuns")
local Profile = require("../src/Shared/Util/Profile")
local Transaction = require("../src/Shared/Util/Transaction")
local Types = require("../src/Shared/Contracts/Types")

local defs = Items.byId
local base = 5

local function make(id: string): Types.Stack
	return Inventory.newStack(defs[id], 1)
end

local function change(inv: Types.Inventory, gun: Types.Stack, slot: string, part: Types.Stack?)
	return Transaction.run({
		reason = "test attachments",
		places = { { name = "body", kind = "inventory", ref = inv } },
		validate = function()
			return Inventory.validate(inv, defs, base)
		end,
		apply = function(tx)
			local ok, ammo, count =
				InventoryAttachments.change(inv, defs, base, gun.uid, slot, if part then part.uid else nil)
			if ok and ammo and count then
				tx:create(ammo, count, "loaded ammunition returned")
			end
			return ok
		end,
	})
end

return function(t)
	t.test(
		"phụ kiện giữ UID và chỉ tác động khẩu đã lắp, kể cả sau lần tải lại",
		function()
			local inv = Inventory.new()
			inv.equipment.gun1 = make("wpn_m4a1")
			inv.equipment.gun2 = make("wpn_m4a1")
			local gun = inv.equipment.gun1
			local other = inv.equipment.gun2
			local part = make("item_att_magazine_drum_60_wpn_m4a1")
			inv.cells[1] = part
			t.eq((change(inv, gun, "magazine", part)), "ok")
			t.eq(inv.cells[1], nil)
			t.eq((assert(gun.attachments, "súng phải giữ phụ kiện")).magazine.uid, part.uid)
			t.eq((assert(LiveGuns.forStack(gun.id, gun))).magazine, 60)
			t.eq((assert(LiveGuns.forStack(other.id, other))).magazine, 30)
			local packed = serde.decode("json", serde.encode("json", Profile.packInventory(inv)))
			local loaded = Profile.unpackInventory(packed, defs)
			local restored = loaded.equipment.gun1
			t.eq((assert(restored.attachments, "hồ sơ phải giữ phụ kiện")).magazine.uid, part.uid)
			t.eq((change(loaded, restored, "magazine", nil)), "ok")
			t.eq(loaded.cells[1].uid, part.uid)
		end
	)

	t.test("tháo băng không mất phụ kiện hay đạn nếu balo đầy", function()
		local inv = Inventory.new()
		inv.equipment.gun1 = make("wpn_m4a1")
		local gun = inv.equipment.gun1
		local part = make("item_att_magazine_drum_60_wpn_m4a1")
		inv.cells[1] = part
		t.eq((change(inv, gun, "magazine", part)), "ok")
		gun.mag = 60
		gun.magAmmo = "ammo_rifle_t1"
		for index = 1, base - 1 do
			inv.cells[index] = make("item_old_watch")
		end
		t.eq((change(inv, gun, "magazine", nil)), "aborted")
		local restored = inv.equipment.gun1
		t.eq(restored.mag, 60)
		t.eq((assert(restored.attachments, "giao dịch hủy phải giữ phụ kiện")).magazine.uid, part.uid)
		t.eq(inv.cells[base], nil)
		inv.cells[1] = nil
		t.eq((change(inv, restored, "magazine", nil)), "ok")
		t.eq(restored.mag, 30)
		t.eq(inv.cells[1].uid, part.uid)
		t.eq(inv.cells[base].count, 30)
	end)
end
