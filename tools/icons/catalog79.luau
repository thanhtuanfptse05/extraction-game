local items = require("../../src/Shared/Data/Items")
local icons = require("../../src/Shared/Models/Icons")
local codes = {}
-- Cấp 7 không bán trong shop nhưng vẫn có mã GT11–12 và MU11–12.
local shop = require("../../src/Shared/Data/ShopItems")
for _, prefix in { "GT", "MU" } do
	for i = 1, 12 do
		local code = prefix .. i
		codes[shop.itemId(code)] = code
	end
end
local out = {}
for _, e in items.shopEntries do
	codes[e.id] = e.code
end
for _, e in require("../../src/Shared/Data/DevLoot").list do
	codes[e.def.id] = e.code
end
for _, d in items.list do
	local id = d.id
	table.insert(out, {
		id = id,
		model = d.model,
		kind = d.kind,
		key = icons.itemKey(id),
		code = codes[id],
		fallback = icons.keyOf(d.model or id),
	})
end
require("@lune/fs").writeFile("build/items79.json", require("@lune/serde").encode("json", out))
