--!strict
local Downed = require("../src/Shared/Util/Downed")
local DownedConfig = require("../src/Shared/Config/Downed")
local Watch = require("../src/Shared/Util/Watch")

return function(t)
	t.test(
		"Tổ đội 3 người CX-029 A3: chỉ 1 người cứu 1 người gục tại một thời điểm",
		function()
			local sq = Downed.new({ "A", "B", "C" })
			local ev = Downed.zeroHealth(sq, "A", DownedConfig)
			t.eq(ev[1].kind, "down")

			-- B bắt đầu cứu A -> thành công
			t.eq(Downed.startRevive(sq, "B", "A"), true)
			-- C bấm cứu A cùng lúc -> bị từ chối (chỉ 1 người cứu, C đứng canh địch)
			t.eq(Downed.startRevive(sq, "C", "A"), false)
			t.eq(sq.members.A.reviver, "B")
		end
	)

	t.test(
		"Tổ đội 3 người CX-029 A4: 2 người gục vẫn sống miễn còn 1 người đứng; cứu từng người hoặc chết sạch khi người thứ 3 gục",
		function()
			local sq = Downed.new({ "A", "B", "C" })
			-- A gục, rồi B gục -> C vẫn đứng nên cả A và B đều sống
			Downed.zeroHealth(sq, "A", DownedConfig)
			Downed.zeroHealth(sq, "B", DownedConfig)
			t.eq(Downed.state(sq, "A"), "down")
			t.eq(Downed.state(sq, "B"), "down")
			t.eq(Downed.state(sq, "C"), "up")

			-- C không thể cứu 2 người cùng lúc
			t.eq(Downed.startRevive(sq, "C", "A"), true)
			t.eq(Downed.startRevive(sq, "C", "B"), false)

			-- C cứu xong A (7s) rồi sang cứu B (7s) -> cả 3 cùng đứng lại
			local evRevA = Downed.step(sq, DownedConfig.reviveTime, DownedConfig)
			t.eq(evRevA[1].kind, "revived")
			t.eq(Downed.state(sq, "A"), "up")
			t.eq(Downed.startRevive(sq, "C", "B"), true)
			local evRevB = Downed.step(sq, DownedConfig.reviveTime, DownedConfig)
			t.eq(evRevB[1].kind, "revived")
			t.eq(Downed.state(sq, "B"), "up")

			-- Kịch bản toàn diệt: A và B cùng gục, rồi người đứng cuối C gục -> cả 3 chết sạch!
			local sq2 = Downed.new({ "A", "B", "C" })
			Downed.zeroHealth(sq2, "A", DownedConfig)
			Downed.zeroHealth(sq2, "B", DownedConfig)
			Downed.zeroHealth(sq2, "C", DownedConfig)
			t.eq(Downed.state(sq2, "A"), "dead")
			t.eq(Downed.state(sq2, "B"), "dead")
			t.eq(Downed.state(sq2, "C"), "dead")
		end
	)

	t.test("Đổi người cứu phải tính lại đủ thời gian", function()
		local q = Downed.new({ "A", "B", "C" })
		Downed.zeroHealth(q, "A", DownedConfig)
		t.eq(Downed.startRevive(q, "B", "A"), true)
		Downed.step(q, DownedConfig.reviveTime - 0.25, DownedConfig)
		Downed.stopRevive(q, "A")
		t.eq(Downed.startRevive(q, "C", "A"), true)
		t.eq(#Downed.step(q, 0.5, DownedConfig), 0)
		local e = Downed.step(q, DownedConfig.reviveTime - 0.5, DownedConfig)
		t.eq(#e, 1)
		t.eq(e[1].by, "C")
	end)
	for _, case in { "killed", "left", "out" } do
		t.test("Người cuối rời đội đang gục và đổi mục tiêu xem " .. case, function()
			local q = Downed.new({ "A", "B", "C" })
			Downed.zeroHealth(q, "A", DownedConfig)
			Downed.zeroHealth(q, "B", DownedConfig)
			local function leave(s: Downed.Squad, id: string)
				if case == "out" then
					return Downed.extracted(s, id)
				end
				return Downed.die(s, id, case)
			end
			local events = leave(q, "C")
			t.eq(events[#events].reason, "mates_gone")
			t.eq(events[#events - 1].reason, "mates_gone")
			local w = Downed.new({ "A", "B", "C" })
			Downed.die(w, "A", "killed")
			t.eq(Watch.offer(w, "A"), "B")
			leave(w, "B")
			t.eq(Watch.follow(w, "A", "B"), "C")
			leave(w, "C")
			t.eq(Watch.follow(w, "A", "C"), nil)
		end)
	end
end
