--!strict
-- Tổ đội trận (GĐ3.2, GĐ3.3; D-013, D-101, luật Tuán 23/12): thêm người, rời, trao quyền trưởng, trưởng thoát thì
-- quyền tự chuyển, sẵn sàng ở bãi xe, vào trận và chờ đồng đội về.
local Squad = require("../src/Shared/Systems/Squad")

local A, B, C = 100, 200, 300
local EASY: Squad.Pick = { map = "map08", level = "easy", mode = "pve" }
local HARD: Squad.Pick = { map = "test", level = "hard", mode = "pve" }

local function pair(): Squad.Squad
	local squad = Squad.new("s1", A, EASY)
	assert(Squad.add(squad, B, 2))
	return squad
end

return function(t)
	t.test("10.01 CX-029: mời ba người, rời, lập lại, giới hạn cấp và chỗ xuất hiện", function()
		local Invites = require("../src/Shared/Systems/SquadInvites")
		local Maps = require("../src/Shared/Config/RaidMaps")
		local Pick = require("../src/Shared/Systems/RaidPick")
		local Layout = require("../src/Shared/Core/RaidLayout")
		for _, level in { "normal", "hard" } do
			local pick = { map = Maps.defaultPick.map, level = level, mode = "pve" }
			local max = Pick.maxSquad({ maps = Maps.catalog, panel = Maps.panel }, pick)
			t.eq(max, 3)
			local s = Squad.new("three", A, pick)
			local state = Invites.new()
			local function invite(id)
				t.eq(Invites.check(state, s, A, id, max, "here", 1, 0), "ok")
				Invites.add(state, A, id, s.id, 0, 30, nil)
				t.ok(Invites.accept(state, id, A, 1))
				t.ok(Squad.add(s, id, max))
			end
			invite(B)
			invite(C)
			t.eq(Invites.check(state, s, A, 400, max, "here", 1, 2), "full")
			t.eq(Squad.canStart(s, A, max), false)
			Squad.remove(s, C)
			invite(C)
			for _, id in { B, C } do
				t.ok(Squad.setReady(s, id, true, true))
			end
			t.ok(Squad.canStart(s, A, max))
			t.eq(select(2, Squad.canStart(s, A, Maps.catalog[Maps.defaultPick.map].levels.easy.maxSquad)), "too_many")
			t.eq(Squad.remove(s, A), B)
		end
		for i = 1, 3 do
			local x, z = Layout.seat(i)
			for j = 1, i - 1 do
				local a, b = Layout.seat(j)
				t.ok((x - a) ^ 2 + (z - b) ^ 2 >= 4, "chỗ đứng không chồng nhau")
			end
		end
	end)

	t.test("đi một mình là tổ đội 1 người, trưởng vào trận ngay không cần sẵn sàng", function()
		local squad = Squad.new("s1", A, EASY)
		t.eq(Squad.size(squad), 1)
		t.ok(Squad.isLeader(squad, A))
		t.eq(Squad.canStart(squad, A, 2), true)
	end)

	t.test("thêm người tới số tối đa của trận; không thêm trùng, không quá số", function()
		local squad = Squad.new("s1", A, EASY)
		t.eq(Squad.add(squad, B, 2), true)
		t.eq(select(2, Squad.add(squad, B, 2)), "member")
		t.eq(select(2, Squad.add(squad, C, 2)), "full")
		t.eq(Squad.size(squad), 2)
		t.eq(Squad.add(squad, C, 3), true, "map 3 người (sau GĐ3) nhận người thứ ba")
	end)

	t.test("thành viên rời: trưởng giữ nguyên, tổ đội còn trưởng", function()
		local squad = pair()
		t.eq(Squad.remove(squad, B), nil)
		t.eq(squad.leader, A)
		t.eq(Squad.size(squad), 1)
		t.eq(Squad.remove(squad, B), nil, "rời lần hai không đổi gì")
	end)

	t.test(
		"trưởng rời hay thoát game (kể cả trong trận): quyền chuyển ngay cho người còn lại",
		function()
			local squad = pair()
			Squad.start(squad)
			t.eq(Squad.remove(squad, A), B)
			t.eq(squad.leader, B)
			t.ok(squad.away[B], "người còn lại vẫn đang trong trận")
			t.eq(squad.away[A], nil)
			t.eq(Squad.remove(squad, B), nil, "người cuối rời thì tổ đội trống")
			t.eq(Squad.size(squad), 0)
		end
	)

	t.test("quyền chuyển cho người vào sớm nhất", function()
		local squad = Squad.new("s1", A, EASY)
		Squad.add(squad, B, 3)
		Squad.add(squad, C, 3)
		t.eq(Squad.remove(squad, A), B)
	end)

	t.test(
		"trao quyền trưởng: chỉ trưởng trao, cho thành viên khác; mọi người sẵn sàng lại",
		function()
			local squad = pair()
			Squad.setReady(squad, B, true, true)
			t.eq(select(2, Squad.giveLead(squad, B, A)), "not_leader")
			t.eq(select(2, Squad.giveLead(squad, A, A)), "self")
			t.eq(select(2, Squad.giveLead(squad, A, C)), "not_member")
			t.eq(Squad.giveLead(squad, A, B), true)
			t.eq(squad.leader, B)
			t.eq(squad.ready[B], nil)
			local ok, reason, who = Squad.canStart(squad, B, 2)
			t.eq(ok, false)
			t.eq(reason, "not_ready")
			t.eq(who, A, "trưởng cũ giờ là thành viên, phải sẵn sàng")
		end
	)

	t.test("sẵn sàng: chỉ thành viên, chỉ khi đứng ở bãi xe; hủy lúc nào cũng được", function()
		local squad = pair()
		t.eq(select(2, Squad.setReady(squad, A, true, true)), "leader")
		t.eq(select(2, Squad.setReady(squad, C, true, true)), "not_member")
		t.eq(select(2, Squad.setReady(squad, B, true, false)), "not_at_car")
		t.eq(squad.ready[B], nil)
		t.eq(Squad.setReady(squad, B, true, true), true)
		t.ok(squad.ready[B])
		t.eq(Squad.setReady(squad, B, false, false), true)
		t.eq(squad.ready[B], nil)
	end)

	t.test("đi khỏi bãi xe thì mất sẵn sàng", function()
		local squad = pair()
		Squad.setReady(squad, B, true, true)
		t.eq(Squad.leftCarPark(squad, B), true)
		t.eq(squad.ready[B], nil)
		t.eq(Squad.leftCarPark(squad, B), false, "đã không sẵn sàng thì không có gì đổi")
	end)

	t.test(
		"trưởng đổi trận thì thành viên sẵn sàng lại; chọn lại đúng trận cũ thì giữ",
		function()
			local squad = pair()
			Squad.setReady(squad, B, true, true)
			t.eq(select(2, Squad.setPick(squad, B, HARD)), "not_leader")
			t.eq(Squad.setPick(squad, A, table.clone(EASY)), true)
			t.ok(squad.ready[B], "cùng trận: giữ sẵn sàng")
			t.eq(Squad.setPick(squad, A, HARD), true)
			t.eq(squad.pick.map, "test")
			t.eq(squad.ready[B], nil)
		end
	)

	t.test("vào trận: chỉ trưởng, khi mọi người đã sẵn sàng và không quá số người", function()
		local squad = pair()
		t.eq(select(2, Squad.canStart(squad, B, 2)), "not_leader")
		local ok, reason, who = Squad.canStart(squad, A, 2)
		t.eq(ok, false)
		t.eq(reason, "not_ready")
		t.eq(who, B)
		t.eq(select(2, Squad.canStart(squad, A, 1)), "too_many")
		Squad.setReady(squad, B, true, true)
		t.eq(Squad.canStart(squad, A, 2), true)
	end)

	t.test(
		"người về trước phải chờ đồng đội về mới vào trận mới; tổ đội giữ nguyên",
		function()
			local squad = pair()
			Squad.setReady(squad, B, true, true)
			Squad.start(squad)
			t.eq(squad.ready[B], nil, "vào trận thì hết sẵn sàng")
			t.eq(Squad.back(squad, B), false, "B rút trước, A còn trong trận")
			t.eq(select(2, Squad.setReady(squad, A, true, true)), "leader")
			local ok, reason, who = Squad.canStart(squad, A, 2)
			t.eq(ok, false)
			t.eq(reason, "away")
			t.eq(who, A)
			t.eq(Squad.back(squad, A), true, "cả hai đã về")
			t.eq(Squad.size(squad), 2)
			Squad.setReady(squad, B, true, true)
			t.eq(Squad.canStart(squad, A, 2), true)
		end
	)

	t.test(
		"người còn trong trận không bấm sẵn sàng được; muốn đi một mình thì rời tổ đội",
		function()
			local squad = pair()
			Squad.start(squad)
			Squad.back(squad, A)
			Squad.giveLead(squad, A, B)
			t.eq(select(2, Squad.setReady(squad, A, true, true)), nil, "A đã về, sẵn sàng được")
			t.eq(Squad.anyAway(squad), true, "B còn trong trận")
			Squad.remove(squad, A)
			local solo = Squad.new("s2", A, EASY)
			t.eq(Squad.canStart(solo, A, 2), true, "rời tổ đội rồi đi một mình được ngay")
		end
	)

	t.test(
		"đọc lại bản ghi cũ: người đang đứng ở căn cứ không còn bị ghi là trong trận",
		function()
			local stale = pair()
			Squad.start(stale) -- bản trong kho: cả hai còn trong trận
			t.eq(Squad.arrived(stale, { A }), true, "A đang ở đây")
			t.eq(stale.away[A], nil)
			t.ok(stale.away[B], "B chưa về thì giữ nguyên")
			t.eq(Squad.arrived(stale, { A }), false, "không đổi nữa thì không ghi lại")
			t.eq(Squad.arrived(stale, { B }), true)
			Squad.setReady(stale, B, true, true)
			t.eq(Squad.canStart(stale, A, 2), true, "cả hai đã về thì vào trận mới được")
		end
	)
end
