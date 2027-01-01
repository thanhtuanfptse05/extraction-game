--!strict
-- Icon ô đồ cho món chưa có model (Models/Icons, bản vẽ GĐ2.6-5a). Chạy bằng `lune run tests/run`.
local fs = require("@lune/fs")

local Catalog = require("../src/Shared/Models/Catalog")
local Icons = require("../src/Shared/Models/Icons")
local Items = require("../src/Shared/Data/Items")
local AttachmentItems = require("../src/Shared/Data/ItemGroups/AttachmentItems")

-- Món còn chưa có model nên chưa có icon (bản vẽ 5a mục 4): ô hiện tên ngắn.
-- Hai kiện nội thất dùng tên từ RoomObjects, chưa có ảnh riêng.
local WITHOUT = {
	item_room_bed_basic = true,
	item_room_rack_basic = true,
	item_bone = true,
	item_meat = true,
	item_teeth = true,
	gear_flashlight = true,
	gear_headlamp = true,
}

local Uploaded = require("../src/Shared/Models/UploadedIcons")
local Loot = require("../src/Shared/Data/DevLoot")
local ShopItems = require("../src/Shared/Data/ShopItems")
return function(t)
	t.test("03.06: 359 ảnh GĐ4 có mã Roblox và được tra đúng theo từng món", function()
		local used = {}
		local function check(id)
			local key = Icons.itemKey(id)
			if key then
				t.ok(Uploaded[key] ~= nil, key)
				t.eq(Icons.itemImage(id), `rbxassetid://{Uploaded[key]}`)
				used[key] = true
			end
		end
		for _, entry in Loot.list do
			check(entry.def.id)
		end
		for _, item in Items.list do
			check(item.id)
		end
		local count = 0
		for _ in used do
			count += 1
		end
		t.eq(count, 359)
		for code, key in
			{
				GT3 = "giap-q3a",
				GT4 = "giap-q3b",
				MU12 = "mu-q7b",
				BL1 = "bl01",
				CT1 = "ct1",
				CC1 = "cc1",
				NM8 = "nm8",
				SG7 = "sg7",
				TN1A = "tn1a",
				["ĐT1"] = "dt1",
			}
		do
			t.eq(Icons.itemKey(ShopItems.itemId(code)), key, code)
		end
	end)
	t.test("icon món: mỗi khóa có ảnh trong assets/export/icons", function()
		for _, key in Icons.keys do
			t.ok(fs.isFile(`assets/export/icons/{key}.png`), `{key}: thiếu ảnh`)
		end
	end)

	t.test("icon món: mọi loại đạn, mọi cấp dùng hình của loại", function()
		t.eq(Icons.keyOf("ammo_rifle_t1"), "ammo_rifle")
		t.eq(Icons.keyOf("ammo_pistol_t3"), "ammo_pistol")
		t.eq(Icons.keyOf("ammo_mg_t5"), "ammo_mg")
		t.eq(Icons.keyOf("gear_rig_standard"), "gear_rig_standard")
		t.eq(Icons.keyOf("item_bone"), nil)
		for id, def in Items.byId do
			if def.kind == "ammo" then
				t.ok(Icons.keyOf(id) ~= nil, `{id}: đạn chưa có khóa icon`)
			end
		end
	end)

	t.test("icon món: mọi món có icon (Catalog hay Icons) trừ các món chưa có model", function()
		for id, def in Items.byId do
			local model = def.model or id
			local has = (Catalog.byId[model] ~= nil and Catalog.byId[model].iconId ~= nil) or Icons.image(id) ~= nil
			if def.kind == "attachment" then
				-- Phụ kiện được xem từ mesh; các lựa chọn chỉ có số hiện bằng tên.
				local visual = AttachmentItems.visual(id)
				if visual then
					t.ok(AttachmentItems.definition(visual.gun, id) ~= nil, `{id}: hình sai mẫu súng`)
				end
			elseif WITHOUT[id] then
				t.ok(not has, `{id}: đã có icon, bỏ khỏi danh sách chưa có`)
			else
				t.ok(has, `{id}: chưa có icon`)
			end
		end
	end)

	t.test("icon món: hình mờ ô túi ngực trỏ tới khóa có thật", function()
		for _, id in Icons.ghosts do
			t.ok(Icons.keyOf(id) ~= nil, `{id}: không có khóa icon`)
		end
	end)
end
