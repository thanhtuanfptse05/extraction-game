--!strict
local items = require("../src/Shared/Data/Items")
local index = require("../src/Client/UI/IconPixels")
local expand = require("../src/Client/UI/ExpandThumbnail")

local decode = require("../src/Client/UI/DecodeIcon")

local mobileKey = require("../src/Client/UI/MobileIconKey")

return function(t)
	t.test("Mobile picks the approved size for every item and fits wide guns", function()
		local n = 0
		for _, def in items.list do
			local row = index[def.id]
			if not row then
				continue
			end
			n += 1
			local key = row[2]
			for _, width in { 65, 75, 77, 96 } do
				t.eq(mobileKey(index, key, width, width), "tray_" .. key)
			end
			t.eq(mobileKey(index, key, 64, 64), "small_" .. key)
			t.eq(mobileKey(index, key, 97, 97), if def.kind == "gun" then "small_" .. key else key)
			t.eq(mobileKey(index, key, 200, 200), key)
		end
		t.eq(n, 538)
		t.eq(mobileKey(index, "wpn_ak_47", 180, 30), "tray_wpn_ak_47")
		t.eq(mobileKey(index, "item_meat", 160, 75), "tray_item_meat")
		t.eq(mobileKey(index, "item_meat", 25, 25), "touch_item_meat")
		t.eq(mobileKey(index, "ui_room_bed", 75, 75), "ui_room_bed")
	end)
	t.test("Icon deltas wrap each color independently and preserve hidden RGB", function()
		-- RGB-G planes, green, blue-green, alpha. Second pixel crosses byte boundaries.
		local data = buffer.fromstring(string.char(2, 253, 254, 3, 255, 3, 255, 1))
		local rgba = decode("D", data, 2)
		t.eq(buffer.tostring(rgba), string.char(0, 254, 253, 255, 0, 1, 3, 0))
		t.eq(decode("R", rgba, 2), rgba)
		t.eq(pcall(decode, "D", data, 3), false)
		t.eq(pcall(decode, "?", data, 2), false)
	end)
	t.test("Trade palette preserves RGB order and independent edge coverage", function()
		local data = buffer.create(6 + 4)
		buffer.writeu8(data, 0, 17)
		buffer.writeu8(data, 4, 50)
		buffer.writeu8(data, 6, 1)
		buffer.writeu8(data, 8, 128)
		buffer.writeu8(data, 9, 255)
		local rgba = expand(data, 2)
		t.eq(buffer.readu32(rgba, 0), 0x80003200)
		t.eq(buffer.readu32(rgba, 4), 0xFF000011)
		buffer.writeu8(data, 6, 2)
		t.eq(pcall(expand, data, 2), false)
	end)
	t.test("Trade thumbnails fit both trays for every active item", function()
		for _, def in items.list do
			if def.id == "gear_flashlight" or def.id == "gear_headlamp" then
				continue
			end
			local key = index[def.id][2]
			for _, prefix in { "tray_", "touch_" } do
				local row = index[prefix .. key]
				t.ok(row ~= nil, def.id)
				local width = if prefix == "tray_" then 96 elseif def.kind == "gun" then 60 else 25
				t.eq(row[3], width)
				t.ok(row[4] > 0 and row[4] <= width, def.id)
				local page = require("../src/Client/UI/IconPixels/" .. row[1])
				t.ok(page[row[2]] and #page[row[2]] > 0, def.id)
			end
		end
	end)
	t.test("Active item icons resolve to a packed image", function()
		for _, def in items.list do
			local id = def.id
			if id == "gear_flashlight" or id == "gear_headlamp" then
				t.eq(index[id], nil)
				continue
			end
			local row = index[id]
			t.ok(row and row[3] >= 128 and row[4] >= (if def.kind == "gun" then 32 else 128), id)
			local small = index["small_" .. row[2]]
			t.eq(small[3], if def.kind == "gun" then 144 else 64)
			local page = require("../src/Client/UI/IconPixels/" .. row[1])
			t.ok(page[row[2]] and #page[row[2]] > 0, id)
			if def.kind == "gun" or def.kind == "attachment" then
				t.eq(row[2], id)
			end
			if def.kind == "gun" then
				t.eq(row[3], 256)
				t.ok(row[3] > row[4] and small[3] > small[4] and small[4] >= 20, id)
				t.eq(index[id .. "_wide"][2], id)
				t.eq(index["small_" .. id .. "_wide"][2], small[2])
			end
		end
	end)
	t.test("Different melee weapons and quest items do not share placeholder art", function()
		t.eq(index.wpn_hatchet[2], "cc2")
		t.eq(index.wpn_shovel[2], "cc3")
		t.eq(index.item_quest_beacon[2], "item_quest_beacon")
		t.eq(index.item_bp_bv1[2], "blueprint")
	end)
end
