--!strict
-- Gục và cứu (phiếu GĐ3.5; D-101, D-102): luật Tuán chốt 23/12.
local Config = require("../src/Shared/Config/Downed")
local Downed = require("../src/Shared/Util/Downed")
local Remotes = require("../src/Shared/Contracts/Remotes")

local RULES: Downed.Rules = Config

local function kinds(events: { Downed.Event }): string
	local parts = {}
	for _, e in events do
		table.insert(parts, `{e.kind}:{e.id}` .. (if e.reason then `:{e.reason}` else ""))
	end
	return table.concat(parts, ",")
end

-- Chạy `seconds` giây theo nhịp 0,1 giây, gom mọi sự kiện.
local function run(squad: Downed.Squad, seconds: number): { Downed.Event }
	local all = {}
	for _ = 1, math.round(seconds * 10) do
		for _, e in Downed.step(squad, 0.1, RULES) do
			table.insert(all, e)
		end
	end
	return all
end

return function(t)
	t.test("số Tuán chốt: 90 giây, cứu 7 giây, 25% máu, gục tối đa 2 lần", function()
		t.eq(Config.bleedOut, 90)
		t.eq(Config.reviveTime, 7)
		t.eq(Config.reviveHealth, 0.25)
		t.eq(Config.maxDowns, 2)
		t.eq(Downed.reviveHealth(100, RULES), 25)
	end)

	t.test("đi một mình: hết máu là chết ngay", function()
		local squad = Downed.new({ "A" })
		t.eq(kinds(Downed.zeroHealth(squad, "A", RULES)), "dead:A:alone")
		t.eq(Downed.state(squad, "A"), "dead")
	end)

	t.test("tổ đội: hết máu thì gục, không bắn, không dùng đồ, không rút", function()
		local squad = Downed.new({ "A", "B" })
		t.eq(kinds(Downed.zeroHealth(squad, "A", RULES)), "down:A")
		t.eq(Downed.state(squad, "A"), "down")
		t.ok(not Downed.canAct(squad, "A"), "người gục không làm gì được")
		t.ok(Downed.canAct(squad, "B"))
		t.eq(Downed.secondsLeft(squad, "A"), 90)
		t.eq(#Downed.extracted(squad, "A"), 0, "người gục không rút được")
		t.eq(Downed.state(squad, "A"), "down")
	end)

	t.test(
		"người gục không mất máu thêm: hết máu lần nữa khi đang gục không đổi gì",
		function()
			local squad = Downed.new({ "A", "B" })
			Downed.zeroHealth(squad, "A", RULES)
			t.eq(#Downed.zeroHealth(squad, "A", RULES), 0)
			t.eq(Downed.state(squad, "A"), "down")
			t.eq(squad.members.A.downs, 1)
		end
	)

	t.test("hết 90 giây không ai cứu thì chết", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		t.eq(#run(squad, 89.9), 0)
		t.eq(Downed.secondsLeft(squad, "A"), 1)
		t.eq(kinds(run(squad, 0.1)), "dead:A:bleed_out")
		t.ok(Downed.canAct(squad, "B"), "người đứng không sao")
	end)

	t.test("cứu đủ 7 giây thì đứng dậy, đồng hồ 90 giây dừng khi đang cứu", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		run(squad, 30)
		t.ok(Downed.startRevive(squad, "B", "A"))
		t.eq(#run(squad, 6.9), 0)
		t.eq(Downed.secondsLeft(squad, "A"), 60, "đồng hồ đứng yên khi đang được cứu")
		t.ok(math.abs(Downed.reviveProgress(squad, "A", RULES) - 6.9 / 7) < 1e-6)
		local events = run(squad, 0.1)
		t.eq(kinds(events), "revived:A")
		t.eq(events[1].by, "B")
		t.ok(Downed.canAct(squad, "A"))
	end)

	t.test(
		"thả ra giữa chừng: đồng hồ chạy tiếp từ chỗ đó, lần sau cứu lại từ đầu",
		function()
			local squad = Downed.new({ "A", "B" })
			Downed.zeroHealth(squad, "A", RULES)
			run(squad, 10)
			Downed.startRevive(squad, "B", "A")
			run(squad, 5)
			t.eq(kinds(Downed.stopRevive(squad, "A")), "revive_stopped:A")
			t.eq(Downed.reviveProgress(squad, "A", RULES), 0)
			t.eq(Downed.secondsLeft(squad, "A"), 80)
			run(squad, 20)
			t.eq(Downed.secondsLeft(squad, "A"), 60)
			Downed.startRevive(squad, "B", "A")
			t.eq(#run(squad, 6.9), 0, "phải cứu lại đủ 7 giây")
			t.eq(kinds(run(squad, 0.1)), "revived:A")
		end
	)

	t.test("người cứu đứng yên: nhích quá 1 stud hay ra xa thì không giữ được", function()
		local start = { x = 0, y = 0, z = 0 }
		local target = { x = 3, y = 0, z = 0 }
		t.ok(Downed.reviveHolds(start, start, target, RULES))
		t.ok(Downed.reviveHolds(start, { x = 0.5, y = 2, z = 0.5 }, target, RULES), "nhảy tại chỗ vẫn giữ")
		t.ok(not Downed.reviveHolds(start, { x = -1.2, y = 0, z = 0 }, target, RULES), "nhích đi")
		t.ok(not Downed.reviveHolds(start, start, { x = 8, y = 0, z = 0 }, RULES), "người gục quá xa")
	end)

	t.test("chỉ người đứng cứu được người gục; một người cứu một người", function()
		local squad = Downed.new({ "A", "B" })
		t.ok(not Downed.startRevive(squad, "B", "A"), "A chưa gục")
		Downed.zeroHealth(squad, "A", RULES)
		t.ok(not Downed.startRevive(squad, "A", "A"), "không tự cứu")
		t.ok(not Downed.startRevive(squad, "A", "B"))
		t.ok(Downed.startRevive(squad, "B", "A"))
		t.ok(Downed.startRevive(squad, "B", "A"), "giữ tiếp cùng người cứu vẫn được")
	end)

	t.test(
		"gục tối đa 2 lần: hết máu lần thứ ba là chết ngay, được cứu không hồi số lần",
		function()
			local squad = Downed.new({ "A", "B" })
			for round = 1, 2 do
				t.eq(kinds(Downed.zeroHealth(squad, "A", RULES)), "down:A", `lần gục {round}`)
				Downed.startRevive(squad, "B", "A")
				run(squad, 7)
				t.eq(Downed.state(squad, "A"), "up")
			end
			t.eq(squad.members.A.downs, 2)
			t.eq(kinds(Downed.zeroHealth(squad, "A", RULES)), "dead:A:max_downs")
		end
	)

	t.test("cả hai cùng gục thì cả hai chết", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		t.eq(kinds(Downed.zeroHealth(squad, "B", RULES)), "dead:B:alone,dead:A:mates_gone")
	end)

	t.test("người cứu hết máu giữa lúc cứu: dừng cứu, cả hai chết", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		Downed.startRevive(squad, "B", "A")
		run(squad, 3)
		t.eq(kinds(Downed.zeroHealth(squad, "B", RULES)), "dead:B:alone,revive_stopped:A,dead:A:mates_gone")
	end)

	t.test("đồng đội rút đi hay thoát game thì người gục chết", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		t.eq(kinds(Downed.extracted(squad, "B")), "dead:A:mates_gone")
		t.eq(Downed.state(squad, "B"), "out")

		local other = Downed.new({ "A", "B" })
		Downed.zeroHealth(other, "A", RULES)
		t.eq(kinds(Downed.die(other, "B", "left")), "dead:B:left,dead:A:mates_gone")
	end)

	t.test("người gục thoát game thì chết; đồng đội vẫn đứng", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		t.eq(kinds(Downed.die(squad, "A", "left")), "dead:A:left")
		t.ok(Downed.canAct(squad, "B"))
	end)

	t.test("đồng đội đã chết hay đã rút: người còn lại hết máu là chết ngay", function()
		local squad = Downed.new({ "A", "B" })
		Downed.extracted(squad, "B")
		t.eq(kinds(Downed.zeroHealth(squad, "A", RULES)), "dead:A:alone")

		local other = Downed.new({ "A", "B" })
		Downed.die(other, "B", "left")
		t.eq(kinds(Downed.zeroHealth(other, "A", RULES)), "dead:A:alone")
	end)

	t.test("giữ phím bỏ cuộc đủ 2 giây liên tục thì chết; thả ra thì đếm lại", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		for _ = 1, 15 do
			Downed.holdGiveUp(squad, "A", true, 0.1, RULES)
		end
		Downed.holdGiveUp(squad, "A", false, 0.1, RULES)
		t.eq(Downed.state(squad, "A"), "down")
		local events = {}
		for _ = 1, 20 do
			for _, e in Downed.holdGiveUp(squad, "A", true, 0.1, RULES) do
				table.insert(events, e)
			end
		end
		t.eq(kinds(events), "dead:A:give_up")
		t.eq(#Downed.holdGiveUp(squad, "B", true, 5, RULES), 0, "người đứng không bỏ cuộc được")
	end)

	t.test("người gục bỏ cuộc khi đang được cứu: dừng cứu rồi chết", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		Downed.startRevive(squad, "B", "A")
		t.eq(kinds(Downed.holdGiveUp(squad, "A", true, 2, RULES)), "revive_stopped:A,dead:A:give_up")
	end)

	t.test("cứu dậy rồi gục lại: đồng hồ 90 giây mới", function()
		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		run(squad, 50)
		Downed.startRevive(squad, "B", "A")
		run(squad, 7)
		Downed.zeroHealth(squad, "A", RULES)
		t.eq(Downed.secondsLeft(squad, "A"), 90)
	end)

	t.test("vào trận muộn: thêm người đứng; chuyển tổ đội giữ nguyên trạng thái", function()
		local solo = Downed.new({ "A" })
		local squad = Downed.new({ "B" })
		Downed.add(squad, "A", Downed.remove(solo, "A"))
		t.eq(table.concat(squad.order, ","), "B,A")
		t.eq(Downed.state(solo, "A"), nil)
		t.eq(kinds(Downed.zeroHealth(squad, "A", RULES)), "down:A", "có B đứng thì gục")
		Downed.startRevive(squad, "B", "A")
		local moved = Downed.remove(squad, "B")
		t.ok(moved ~= nil)
		t.eq(squad.members.A.reviver, nil, "người cứu rời tổ đội thì lần cứu dừng")
		Downed.add(squad, "C")
		t.eq(Downed.state(squad, "C"), "up")
		t.eq(squad.members.C.downs, 0)
	end)

	t.test("trạng thái đồng đội thấy theo hợp đồng: alive, down, dead, out", function()
		t.eq(Downed.mateState("up"), "alive")
		t.eq(Downed.mateState("down"), "down")
		t.eq(Downed.mateState("dead"), "dead")
		t.eq(Downed.mateState("out"), "out")
	end)

	t.test(
		"người gục không đụng túi đồ: server chặn mọi Remote của balo và vật chứa (Tuán 23/12, sửa G9)",
		function()
			local blocked: { [string]: boolean } = {}
			for _, name in Config.blockedRemotes do
				t.ok(Remotes[name] ~= nil, `{name} có trong Contracts/Remotes`)
				t.eq(Remotes[name].direction, "toServer", name)
				blocked[name] = true
			end
			for _, name in
				{
					"TakeItem",
					"TakeAll",
					"PutItem",
					"DropItem",
					"MoveItem",
					"SplitStack",
					"QuickMove",
					"Interact",
					"UseItem",
				}
			do
				t.ok(blocked[name] == true, `chặn {name} khi gục`)
			end
			for _, name in { "GiveUpHold", "CloseContainer", "CancelAction", "WatchMate" } do
				t.ok(blocked[name] == nil, `người gục vẫn gửi được {name}`)
			end
		end
	)
end
