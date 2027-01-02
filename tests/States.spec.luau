--!strict
-- Bảng trạng thái loại trừ của Lõi và của AI địch (docs/kien-truc.md mục 3.4, phiếu GĐ0.7 đợt 5).
local Downed = require("../src/Shared/Core/Downed")
local EnemyTactics = require("../src/Shared/Systems/EnemyTactics")
local Fsm = require("../src/Shared/Core/Fsm")
local CharStats = require("../src/Shared/Core/CharStats")
local States = require("../src/Shared/Core/States")

local RULES: Downed.Rules = {
	bleedOut = 60,
	reviveTime = 5,
	reviveHealth = 0.3,
	maxDowns = 2,
	giveUpHold = 2,
	reviveRange = 8,
	reviveMove = 2,
}

-- Mọi cặp (từ, tới) của một bảng, kèm việc bảng có cho đi hay không.
local function pairsOf(def: Fsm.Def): { { from: string, to: string, allowed: boolean } }
	local names = {}
	for name in def.transitions do
		table.insert(names, name)
	end
	table.sort(names)
	local list = {}
	for _, from in names do
		for _, to in names do
			table.insert(list, { from = from, to = to, allowed = Fsm.allows(def, from, to) })
		end
	end
	return list
end

return function(t)
	t.test("xét lần chuyển không cần máy: được thì trả bản ghi, không thì trả lý do", function()
		local change = Fsm.change(States.life, "up", "down", 7)
		t.ok(change ~= nil, "đứng sang gục phải được")
		if change then
			t.eq(change.machine, "Life")
			t.eq(change.from, "up")
			t.eq(change.to, "down")
			t.eq(change.at, 7)
		end
		local refused, reason = Fsm.change(States.life, "dead", "up", 8)
		t.eq(refused, nil)
		t.ok(
			reason ~= nil and string.find(reason, "dead", 1, true) ~= nil,
			"lý do phải nêu trạng thái đang có"
		)
		local unknown, why = Fsm.change(States.life, "up", "ngu", 9)
		t.eq(unknown, nil)
		t.ok(why ~= nil, "trạng thái chưa khai báo phải bị từ chối kèm lý do")
	end)

	t.test("vòng đời: chết và đã rút là điểm cuối, không đi tiếp được", function()
		for _, pair in pairsOf(States.life) do
			if pair.from == "dead" or pair.from == "out" then
				t.eq(pair.allowed, false, `{pair.from} -> {pair.to}`)
			end
		end
		t.ok(Fsm.allows(States.life, "down", "up"), "gục được cứu thì đứng dậy")
		t.eq(Fsm.allows(States.life, "down", "out"), false, "người gục không rút được")
	end)

	t.test("trận của một người kết thúc đúng một lần", function()
		t.eq(States.raid.initial, "in_raid")
		t.ok(Fsm.allows(States.raid, "in_raid", "extracted"))
		t.ok(Fsm.allows(States.raid, "in_raid", "dead"))
		t.eq(Fsm.allows(States.raid, "extracted", "dead"), false)
		t.eq(Fsm.allows(States.raid, "dead", "extracted"), false)
		t.eq(Fsm.allows(States.raid, "dead", "in_raid"), false)
	end)

	t.test("việc đang làm: chỉ rảnh sang bận và bận sang rảnh", function()
		t.ok(Fsm.allows(States.action, "idle", "busy"))
		t.ok(Fsm.allows(States.action, "busy", "idle"))
		t.eq(Fsm.allows(States.action, "busy", "busy"), false, "việc mới phải chờ việc cũ về rảnh")
	end)

	t.test("AI địch: đang giao chiến chỉ thôi bằng cách đi về chỗ", function()
		t.eq(Fsm.allows(EnemyTactics.modes, "combat", "idle"), false)
		t.eq(Fsm.allows(EnemyTactics.modes, "combat", "investigate"), false)
		t.ok(Fsm.allows(EnemyTactics.modes, "combat", "return"))
		for _, from in { "idle", "investigate", "return" } do
			t.ok(Fsm.allows(EnemyTactics.modes, from, "combat"), `{from} phải vào giao chiến được`)
		end
	end)

	t.test("luật gục chỉ đổi trạng thái theo bảng vòng đời", function()
		-- Chạy một chuỗi việc dài trên một tổ đội ba người, ghi lại mọi lần một người đổi trạng thái.
		local squad = Downed.new({ "a", "b", "c" })
		local seen: { [string]: string } = { a = "up", b = "up", c = "up" }
		local moves = 0
		local function check()
			for _, id in squad.order do
				local state = squad.members[id].state
				if state ~= seen[id] then
					t.ok(
						Fsm.allows(States.life, seen[id], state),
						`{id}: {seen[id]} -> {state} không có trong bảng`
					)
					seen[id] = state
					moves += 1
				end
			end
		end
		Downed.zeroHealth(squad, "a", RULES) -- a gục
		check()
		Downed.startRevive(squad, "b", "a")
		for _ = 1, 60 do
			Downed.step(squad, 0.1, RULES) -- b cứu a đứng dậy
			check()
		end
		Downed.zeroHealth(squad, "a", RULES) -- a gục lần hai
		check()
		Downed.zeroHealth(squad, "a", RULES) -- người gục không mất máu thêm
		check()
		Downed.extracted(squad, "a") -- người gục không rút được
		check()
		Downed.extracted(squad, "b") -- b rút
		check()
		Downed.die(squad, "b", "killed") -- người đã rút không chết nữa
		check()
		Downed.zeroHealth(squad, "c", RULES) -- c là người đứng cuối: chết, kéo a chết theo
		check()
		Downed.die(squad, "a", "left") -- đã chết rồi
		check()
		t.eq(seen.a, "dead")
		t.eq(seen.b, "out")
		t.eq(seen.c, "dead")
		t.eq(moves, 6)
	end)

	t.test("mỗi máy: đủ mọi mũi tên, mũi tên ngoài bảng bị từ chối", function()
		local expected: { [string]: { def: Fsm.Def, arrows: { string } } } = {
			Life = { def = States.life, arrows = { "down>dead", "down>up", "up>dead", "up>down", "up>out" } },
			Raid = { def = States.raid, arrows = { "in_raid>dead", "in_raid>extracted" } },
			Action = { def = States.action, arrows = { "busy>idle", "idle>busy" } },
			EnemyMode = {
				def = EnemyTactics.modes,
				arrows = {
					"combat>return",
					"idle>combat",
					"idle>investigate",
					"idle>return",
					"investigate>combat",
					"investigate>idle",
					"investigate>return",
					"return>combat",
					"return>idle",
					"return>investigate",
				},
			},
		}
		for name, case in expected do
			t.eq(case.def.name, name)
			local allowed = {}
			for _, pair in pairsOf(case.def) do
				local change, reason = Fsm.change(case.def, pair.from, pair.to, 1)
				if pair.allowed then
					table.insert(allowed, `{pair.from}>{pair.to}`)
					t.ok(change ~= nil, `{name}: {pair.from} -> {pair.to} phải đi được`)
				else
					t.eq(change, nil, `{name}: {pair.from} -> {pair.to} phải bị từ chối`)
					t.ok(reason ~= nil, `{name}: từ chối phải kèm lý do`)
				end
			end
			t.eq(table.concat(allowed, " "), table.concat(case.arrows, " "), name)
		end
	end)

	t.test("tầm cứu: đo theo mặt đất, không cứu xuyên sàn", function()
		local from = { x = 0, y = 0, z = 0 }
		t.ok(Downed.reviveReach(from, { x = 3, y = 0, z = 4 }, 5, 6), "đúng 5 stud thì vừa tầm")
		t.eq(Downed.reviveReach(from, { x = 3, y = 0, z = 4.1 }, 5, 6), false, "quá tầm")
		t.ok(Downed.reviveReach(from, { x = 1, y = 6, z = 0 }, 5, 6), "lệch cao đúng 6 stud vẫn được")
		t.eq(Downed.reviveReach(from, { x = 1, y = -6.5, z = 0 }, 5, 6), false, "tầng dưới")
	end)

	t.test("thể lực có thuốc: hệ số 1 giữ nguyên bảng, hệ số khác nhân đúng ba số", function()
		local base = { max = 100, regenFull = 10, regenEmpty = 4, resprintAt = 20 }
		t.ok(CharStats.stamina(base, 1, 1) == base, "không thuốc thì dùng lại đúng bảng gốc")
		local out = CharStats.stamina(base, 1.2, 1.5)
		t.eq(out.max, 120)
		t.eq(out.regenFull, 15)
		t.eq(out.regenEmpty, 6)
		t.eq(out.resprintAt, 20)
		t.eq(base.max, 100, "bảng gốc không bị sửa")
	end)
end
