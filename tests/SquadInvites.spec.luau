--!strict
-- Lời mời vào tổ đội (GĐ3.2; D-013, D-101): ai mời được ai, hết hạn sau 30 giây, nhận một lời thì bỏ các lời khác.
local Config = require("../src/Shared/Config/Squad")
local Squad = require("../src/Shared/Util/Squad")
local SquadInvites = require("../src/Shared/Util/SquadInvites")

local A, B, C, D = 100, 200, 300, 400
local EASY: Squad.Pick = { map = "map08", level = "easy", mode = "pve" }
local SECONDS = Config.inviteSeconds

return function(t)
	t.test("lời mời hết hạn sau 30 giây (D-101)", function()
		t.eq(SECONDS, 30)
		local state = SquadInvites.new()
		SquadInvites.add(state, A, B, "sA", 1000, SECONDS)
		t.ok(SquadInvites.get(state, B, A, 1029))
		t.eq(SquadInvites.get(state, B, A, 1030), nil)
		t.eq(SquadInvites.accept(state, B, A, 1031), nil, "hết hạn thì không nhận được")
	end)

	t.test(
		"ai mời được: chỉ trưởng, còn chỗ, người kia đang mở game, không trong trận, chưa có tổ đội",
		function()
			local state = SquadInvites.new()
			local squad = Squad.new("sA", A, EASY)
			local function check(from: number, to: number, where: SquadInvites.Where, size: number): string
				return SquadInvites.check(state, squad, from, to, 2, where, size, 0)
			end
			t.eq(check(A, A, "here", 1), "self")
			t.eq(check(A, B, "here", 1), "ok")
			t.eq(check(A, B, "other", 1), "ok", "bạn ở căn cứ khác mời được")
			t.eq(check(A, B, "raid", 1), "raid")
			t.eq(check(A, B, "off", 1), "off")
			t.eq(check(A, B, "here", 2), "in_squad")
			Squad.add(squad, C, 2)
			t.eq(check(C, B, "here", 1), "not_leader")
			t.eq(check(A, B, "here", 1), "full")
		end
	)

	t.test("đã mời và còn hạn thì hiện là đã mời", function()
		local state = SquadInvites.new()
		local squad = Squad.new("sA", A, EASY)
		SquadInvites.add(state, A, B, "sA", 0, SECONDS)
		t.eq(SquadInvites.check(state, squad, A, B, 2, "here", 1, 10), "invited")
		t.eq(SquadInvites.check(state, squad, A, B, 2, "here", 1, 30), "ok", "hết hạn thì mời lại được")
	end)

	t.test("nhận một lời mời thì các lời mời khác gửi tới người đó bỏ đi", function()
		local state = SquadInvites.new()
		SquadInvites.add(state, A, C, "sA", 0, SECONDS)
		SquadInvites.add(state, B, C, "sB", 5, SECONDS, "base-7")
		local list = SquadInvites.forTarget(state, C, 6)
		t.eq(#list, 2)
		t.eq(list[1].from, A, "hết hạn sớm nhất trước")
		local invite = SquadInvites.accept(state, C, B, 6)
		t.ok(invite)
		t.eq(invite and invite.fromBase, "base-7", "lời mời mang căn cứ của người mời")
		t.eq(#SquadInvites.forTarget(state, C, 6), 0)
	end)

	t.test("từ chối bỏ đúng một lời mời", function()
		local state = SquadInvites.new()
		SquadInvites.add(state, A, C, "sA", 0, SECONDS)
		SquadInvites.add(state, B, C, "sB", 0, SECONDS)
		t.ok(SquadInvites.remove(state, C, A))
		t.eq(SquadInvites.remove(state, C, A), nil)
		t.eq(#SquadInvites.forTarget(state, C, 1), 1)
	end)

	t.test("người thoát game: bỏ mọi lời mời họ gửi và nhận", function()
		local state = SquadInvites.new()
		SquadInvites.add(state, A, B, "sA", 0, SECONDS)
		SquadInvites.add(state, A, C, "sA", 0, SECONDS)
		SquadInvites.add(state, D, A, "sD", 0, SECONDS)
		SquadInvites.add(state, D, B, "sD", 0, SECONDS)
		t.eq(#SquadInvites.dropUser(state, A), 3)
		t.eq(#SquadInvites.forTarget(state, B, 1), 1, "lời mời của D cho B còn")
		t.eq(#SquadInvites.forTarget(state, C, 1), 0)
	end)

	t.test("dọn lời mời hết hạn và trả về để báo người mời", function()
		local state = SquadInvites.new()
		SquadInvites.add(state, A, B, "sA", 0, SECONDS)
		SquadInvites.add(state, A, C, "sA", 20, SECONDS)
		local dropped = SquadInvites.expire(state, 30)
		t.eq(#dropped, 1)
		t.eq(dropped[1].to, B)
		t.eq(#SquadInvites.forTarget(state, C, 30), 1)
		t.eq(next(state.byTarget[B] or {}), nil)
	end)
end
