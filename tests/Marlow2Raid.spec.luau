--!strict
local Maps = require("../src/Shared/Config/RaidMaps")
local Places = require("../src/Shared/Config/Places")
local Role = require("../src/Shared/Util/PlaceRole")
local Travel = require("../src/Shared/Util/Travel")
local Panel = require("../src/Shared/Util/SquadPanel")
local Pick = require("../src/Shared/Util/RaidPick")
local Squad = require("../src/Shared/Util/Squad")
local Tickets = require("../src/Shared/Util/RaidTicket")
local Queue = require("../src/Shared/Util/PvpQueue")
local Strings = require("../src/Shared/Localization/Strings")
local catalog = { maps = Maps.catalog, panel = Maps.panel }
local base, first, second = 132677191436065, 136080559577270, 78227367823729

return function(t)
	t.test("Bảng raid giữ thứ tự, tên và mức của cả hai hồ", function()
		local choices = Pick.visible(catalog, true)
		t.eq(table.concat(choices, ","), "map08_new,marlow2,test")
		t.eq(table.concat(Pick.visible(catalog, false), ","), "map08_new")
		t.eq(Pick.default(catalog, true).map, "map08_new")
		local key = Maps.catalog.marlow2.nameKey
		t.eq(Strings[key].en, "Marlow Lake 2")
		t.eq(Strings[key].vi, "Hồ Marlow 2")
		t.eq(table.concat(Pick.levelsOf(catalog, "marlow2"), ","), "easy,normal,hard")
		for _, level in Pick.levelsOf(catalog, "map08_new") do
			t.eq(Maps.catalog.map08_new.levels[level], Maps.catalog.marlow2.levels[level])
			for _, mode in { "pve", "pvp" } do
				local pick = Panel.pickMap(catalog, { map = "map08_new", level = level, mode = mode }, "marlow2")
				t.ok(pick and Pick.validate(catalog, pick, true))
				t.eq(pick.level, level)
				t.eq(pick.mode, mode)
				t.eq(Panel.pickMap(catalog, pick, "map08_new").map, "map08_new")
				t.eq(Pick.validate(catalog, pick, false), false)
			end
		end
	end)
	t.test("Đích đi, về, nhận diện bạn bè và tách hai place", function()
		t.eq(Travel.targetOf(Places, base, "raid", "map08_new"), first)
		t.eq(Travel.targetOf(Places, base, "raid", "test"), first)
		t.eq(Travel.targetOf(Places, base, "raid", "marlow2"), second)
		t.eq(Travel.targetOf(Places, base, "raid", "khong_co"), nil)
		t.eq(Travel.targetOf(Places, 0, "raid", "marlow2"), nil)
		t.eq(Travel.targetOf(Places, 999, "raid", "marlow2"), nil)
		for _, id in { first, second } do
			t.eq(Role.ofPlaceId(Places, id), "raid")
			t.ok(Travel.isDev(Places, id, false))
			t.eq(Travel.targetOf(Places, id, "base"), base)
			t.ok(Travel.enabled(Places, id, false))
		end
	end)
	t.test("Đội ba người giữ map trên vé PvE và PvP, không ghép hai phiên bản", function()
		for _, mode in { "pve", "pvp" } do
			local team = Squad.new("party", 1, { map = "marlow2", level = "normal", mode = mode })
			t.ok(Squad.add(team, 2, 3))
			t.ok(Squad.add(team, 3, 3))
			local ticket = Tickets.make(team, "match", 1, 100)
			for user = 1, 3 do
				local valid = Tickets.validate(ticket, user, 101, 60)
				t.eq(valid.pick.mode, mode)
				t.eq(Travel.targetOf(Places, base, "raid", valid.pick.map), second)
			end
		end
		local state = Queue.new()
		for i, map in { "map08_new", "marlow2" } do
			t.ok(
				Queue.enqueue(
					state,
					{ squadId = tostring(i), map = map, level = "easy", platform = "pc", members = { i }, queuedAt = 1 }
				)
			)
		end
		t.eq(#Queue.popReadyMatches(state, 2, function()
			return 2
		end, 45), 0)
		t.eq(#Queue.popReadyMatches(state, 50, function()
			return 2
		end, 45), 2)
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
