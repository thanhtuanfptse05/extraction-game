--!strict
-- Các ô thật, đường nạp model và bốn cỡ ảnh của QS15 phải dùng cùng một biến thể.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Models = require("../src/Shared/Models/Catalog")
local Shape = require("../src/Shared/Models/Shape")
local Items = require("../src/Shared/Data/Items")
local Shop = require("../src/Shared/Data/ShopItems")
local Icons = require("../src/Shared/Models/Icons")
local Uploaded = require("../src/Shared/Models/UploadedIcons")
local Pixels = require("../src/Client/UI/IconPixels")
local Assets = require("../src/Shared/Contracts/Assets")

return function(t)
	t.test("QS15: 24 mã GT/MU dùng đúng GLB, icon Roblox và 96 ảnh dự phòng", function()
		local records = serde.decode("json", fs.readFile("assets/source/giap-mu/quan-su-v2/index.json"))
		local cloud = serde.decode("json", fs.readFile("tools/models/giap/dong_bo/roblox.json"))
		local models, images, parts = {}, {}, 0
		for prefix, kind in { GT = "armor", MU = "helmet" } do
			for i = 1, 12 do
				local code = prefix .. i
				local id = Shop.itemId(code)
				local def = Items.byId[id]
				local row = records[code]
				local m = Models.byId[def.model]
				t.eq(def.kind, kind)
				t.eq(def.model, id, code)
				t.ok(Models.textures[id] > 0, code)
				t.eq(m.assetId, cloud[row.model].id, code)
				t.eq(m.iconId, cloud[row.icon].id, code)
				t.ok(not models[m.assetId] and not images[m.iconId], code)
				models[m.assetId] = true
				images[m.iconId] = true
				t.eq(Icons.itemImage(id), "rbxassetid://" .. m.iconId)
				t.eq(Uploaded[id], m.iconId, code)
				local key = Icons.itemKey(id)
				t.eq(key .. ".png", row.icon)
				t.eq(Pixels[id], Pixels[key])
				t.eq(Pixels[code], Pixels[key])
				for _, size in { "", "small_", "tray_", "touch_" } do
					local k = size .. key
					t.ok(Pixels[k] ~= nil, k)
				end
				t.eq(#m.pieces, #row.parts)
				for j, p in row.parts do
					parts += 1
					t.eq(m.pieces[j].name, p.name)
					t.eq(Assets.BODY_POINTS[m.pieces[j].bodyPoint], p.bone)
					local point = Shape.wornPoint(m, m.pieces[j], Models.centers[id])
					t.eq(point.piece, p.name)
					local origin = m.points[p.point]
					for a = 1, 3 do
						-- Kính và vỏ mũ có tâm khác nhau nhưng cùng bám một điểm trên đầu.
						local placed = Models.centers[id][p.name][a] + point.pos[a]
						local socket = Models.centers[id][origin.piece][a] + origin.pos[a]
						t.ok(math.abs(placed - socket) < 0.0001, code)
						if p.bone == "Head" then
							local delta = point.pos[a] + p.offset[a] - ({ 0, 0.6, -0.000272 })[a]
							t.ok(math.abs(delta) < 0.0002, code)
						end
						t.ok(math.abs(m.pieces[j].size[a] - p.size[a]) < 0.0001, code)
					end
				end
			end
		end
		t.eq(parts, 62)
	end)
end
