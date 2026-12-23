--!strict
-- Thông tin trận gửi từ server căn cứ sang server trận (hợp đồng GĐ3.0): tạo, kiểm, nhận cùng trận.
local RaidMaps = require("../src/Shared/Config/RaidMaps")
local RaidTicket = require("../src/Shared/Util/RaidTicket")
local Types = require("../src/Shared/Contracts/Types")

local NOW = 1_800_000_000
local MAX_AGE = 300

local function squad(): Types.Squad
	return {
		id = "sq1",
		leader = 11,
		members = { 11, 22 },
		ready = { [22] = true },
		away = {},
		pick = { map = "map08", level = "easy", mode = "pve" },
	}
end

return function(t)
	t.test("tạo bản cho tổ đội: chép thành viên và lựa chọn, không dính bảng gốc", function()
		local s = squad()
		local ticket = RaidTicket.make(s, "raid-guid", 12, NOW)
		t.eq(ticket.raid, "raid-guid")
		t.eq(ticket.squad, "sq1")
		t.eq(ticket.leader, 11)
		t.eq(#ticket.members, 2)
		t.eq(ticket.pick.map, "map08")
		t.eq(ticket.homeBase, 12)
		s.members[1] = 99
		s.pick.map = "test"
		t.eq(ticket.members[1], 11)
		t.eq(ticket.pick.map, "map08")
		t.eq(RaidTicket.key(22), "ticket_22")
	end)

	t.test("bản đúng qua được kiểm cho mỗi thành viên, bản chép sạch", function()
		local ticket: any = RaidTicket.make(squad(), "raid-guid", nil, NOW)
		ticket.extra = "rác"
		for _, userId in { 11, 22 } do
			local ok, why = RaidTicket.validate(ticket, userId, NOW + 10, MAX_AGE)
			t.ok(ok ~= nil, why or "")
			t.eq((ok :: any).extra, nil)
		end
	end)

	t.test(
		"bản sai bị bỏ: người lạ, quá hạn, trưởng không trong tổ, lựa chọn sai, thành viên lặp",
		function()
			local good = RaidTicket.make(squad(), "raid-guid", nil, NOW)
			t.eq(RaidTicket.validate(good, 33, NOW, MAX_AGE), nil)
			t.eq(RaidTicket.validate(good, 11, NOW + MAX_AGE + 1, MAX_AGE), nil)
			t.eq(RaidTicket.validate(nil, 11, NOW, MAX_AGE), nil)
			t.eq(RaidTicket.validate("x", 11, NOW, MAX_AGE), nil)

			local function broken(change: (any) -> ())
				local copy: any = RaidTicket.make(squad(), "raid-guid", nil, NOW)
				change(copy)
				return RaidTicket.validate(copy, 11, NOW, MAX_AGE)
			end
			t.eq(
				broken(function(c)
					c.leader = 44
				end),
				nil
			)
			t.eq(
				broken(function(c)
					c.pick.level = "nightmare"
				end),
				nil
			)
			t.eq(
				broken(function(c)
					c.pick.mode = 1
				end),
				nil
			)
			t.eq(
				broken(function(c)
					c.members = { 11, 11 }
				end),
				nil
			)
			t.eq(
				broken(function(c)
					c.members = { 11, 1.5 }
				end),
				nil
			)
			t.eq(
				broken(function(c)
					c.raid = ""
				end),
				nil
			)
			t.eq(
				broken(function(c)
					c.homeBase = "Căn cứ 3"
				end),
				nil
			)
		end
	)

	t.test("server trận nhận bản đầu tiên, người tới sau phải cùng trận", function()
		local a = RaidTicket.make(squad(), "raid-a", nil, NOW)
		local b = RaidTicket.make(squad(), "raid-b", nil, NOW)
		t.ok(RaidTicket.accepts(nil, a))
		t.ok(RaidTicket.accepts("raid-a", a))
		t.ok(not RaidTicket.accepts("raid-a", b))
		t.ok(RaidTicket.sameSquad(a, a))
		t.ok(not RaidTicket.sameSquad(a, b))
		t.ok(not RaidTicket.sameSquad(a, nil))
	end)

	t.test(
		"không chuyển place: mỗi người một tổ đội, hoặc cả server một tổ đội khi thử hai người",
		function()
			local pick = RaidMaps.defaultPick
			local alone = RaidTicket.offline({ 5, 3 }, 5, false, pick, NOW)
			t.eq(#alone.members, 1)
			t.eq(alone.leader, 5)
			local other = RaidTicket.offline({ 5, 3 }, 3, false, pick, NOW)
			t.ok(not RaidTicket.sameSquad(alone, other))
			local together = RaidTicket.offline({ 5, 3 }, 5, true, pick, NOW)
			t.eq(#together.members, 2)
			t.eq(together.leader, 3)
			t.ok(RaidTicket.sameSquad(together, RaidTicket.offline({ 5, 3 }, 3, true, pick, NOW)))
		end
	)

	t.test(
		"bảng map của bảng điều khiển: map có trong maps, mức hợp lệ, có số người tối đa",
		function()
			local levels = { easy = true, normal = true, hard = true }
			for id, info in RaidMaps.catalog do
				t.ok(RaidMaps.maps[id] ~= nil, `{id}: không có trong maps`)
				local count = 0
				for level, rules in info.levels do
					count += 1
					t.ok(levels[level], `{id}: mức lạ {level}`)
					t.ok(rules.maxSquad >= 1, `{id}.{level}: maxSquad`)
					if rules.tierMin and rules.tierMax then
						t.ok(rules.tierMin <= rules.tierMax, `{id}.{level}: tierMin > tierMax`)
					end
					if level == "easy" then
						t.eq(rules.valueFloor, nil) -- map dễ chỉ có trần (D-014)
						t.eq(rules.tierMin, nil)
					end
				end
				t.ok(count > 0, `{id}: không có mức nào`)
			end
			local pick = RaidMaps.defaultPick
			t.ok(RaidMaps.catalog[pick.map] and RaidMaps.catalog[pick.map].levels[pick.level], "defaultPick")
		end
	)
end
