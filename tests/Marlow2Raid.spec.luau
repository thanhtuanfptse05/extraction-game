--!strict
local Maps = require("../src/Shared/Config/RaidMaps")
local Places = require("../src/Shared/Config/Places")
local Layout = require("../src/Shared/Util/RaidLayout")
local Role = require("../src/Shared/Util/PlaceRole")
local Travel = require("../src/Shared/Util/Travel")
local Panel = require("../src/Shared/Util/SquadPanel")
local Pick = require("../src/Shared/Util/RaidPick")
local catalog = { maps = Maps.catalog, panel = Maps.panel }
local base, first, second = 132677191436065, 136080559577270, 78227367823729

return function(t)
	t.test("Hồ Marlow 2 không có trong bảng, không nhận chọn qua PvE hay PvP", function()
		t.eq(table.concat(Pick.visible(catalog, true), ","), "map08_new,test")
		t.eq(table.concat(Pick.visible(catalog, false), ","), "map08_new")
		t.eq(Maps.defaultPick.map, "map08_new")
		t.eq(Maps.catalog.marlow2, nil)
		t.eq(Panel.pickMap(catalog, Maps.defaultPick, "marlow2"), nil)
		for _, mode in { "pve", "pvp" } do
			for _, level in { "easy", "normal", "hard" } do
				t.eq(Pick.validate(catalog, { map = "marlow2", level = level, mode = mode }, true), false)
				t.ok(Pick.validate(catalog, { map = "map08_new", level = level, mode = mode }, true))
			end
		end
	end)
	t.test("Chỉ bản gốc nối căn cứ, bản 2 chọn bằng thuộc tính khi Play riêng", function()
		t.eq(Travel.targetOf(Places, base, "raid"), first)
		t.eq(Travel.targetOf(Places, first, "base"), base)
		t.eq(Travel.targetOf(Places, second, "base"), nil)
		t.eq(Travel.enabled(Places, second, true, true), false)
		t.eq(Role.resolve(Places, second, "raid", true), "raid")
		t.eq(
			Layout.pick(Maps.maps, Maps.order, Maps.fallback, "marlow2", function(name)
				return name == "Map08"
			end),
			"marlow2"
		)
	end)
	t.test("Marlow 2 có dữ liệu riêng, giữ nguyên bản đầu", function()
		local old, new = Maps.maps.map08_new, Maps.maps.marlow2
		t.eq(new.id, "marlow2")
		t.eq(old.id, "map08_new")
		t.eq(old.playerSpawns[2].x, 1830.25)
		t.eq(new.playerSpawns[2].x, 1611.25)
		t.eq(#new.playerSpawns, 6)
		t.eq(#new.extractionPoints, 6)
		t.eq(#new.sites, 50)
		t.ok(old.sites ~= new.sites and new.extractionPoints ~= old.extractionPoints)
		t.eq(new.extractionPoints[2].x, 1856.62)
	end)
end
