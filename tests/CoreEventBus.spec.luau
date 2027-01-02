--!strict
-- Bus sự kiện của lõi (docs/kien-truc.md nguyên lý 5, phiếu GĐ0.7 đợt 1).
local EventBus = require("../src/Shared/Core/EventBus")

return function(t)
	t.test("phát tới mọi người nghe theo thứ tự đăng ký, kèm dữ liệu", function()
		local bus = EventBus.new()
		local seen: { string } = {}
		EventBus.on(bus, "Killed", function(info)
			table.insert(seen, `a{info.victim}`)
		end)
		EventBus.on(bus, "Killed", function(info)
			table.insert(seen, `b{info.victim}`)
		end)
		t.eq(EventBus.emit(bus, "Killed", { victim = 7 }), 2)
		t.eq(table.concat(seen, ","), "a7,b7")
	end)

	t.test("không ai nghe thì phát không lỗi; sự kiện khác tên không lẫn nhau", function()
		local bus = EventBus.new()
		local hits = 0
		EventBus.on(bus, "Hit", function()
			hits += 1
		end)
		t.eq(EventBus.emit(bus, "Killed", {}), 0)
		t.eq(hits, 0)
		t.eq(EventBus.emit(bus, "Hit", {}), 1)
		t.eq(hits, 1)
	end)

	t.test("gỡ rồi thì không nghe nữa; gỡ hai lần không sao", function()
		local bus = EventBus.new()
		local hits = 0
		local off = EventBus.on(bus, "Hit", function()
			hits += 1
		end)
		EventBus.emit(bus, "Hit", nil)
		off()
		off()
		EventBus.emit(bus, "Hit", nil)
		t.eq(hits, 1)
		t.eq(EventBus.count(bus, "Hit"), 0)
	end)

	t.test("once chỉ nghe đúng một lần", function()
		local bus = EventBus.new()
		local hits = 0
		EventBus.once(bus, "Hit", function()
			hits += 1
		end)
		t.eq(EventBus.count(bus, "Hit"), 1)
		EventBus.emit(bus, "Hit", nil)
		EventBus.emit(bus, "Hit", nil)
		t.eq(hits, 1)
		t.eq(EventBus.count(bus, "Hit"), 0)
	end)

	t.test("một người nghe lỗi không chặn người nghe sau, lỗi được báo qua onError", function()
		local errors: { string } = {}
		local bus = EventBus.new(function(event, message)
			table.insert(errors, `{event}: {message}`)
		end)
		local reached = false
		EventBus.on(bus, "Hit", function()
			error("hỏng")
		end)
		EventBus.on(bus, "Hit", function()
			reached = true
		end)
		t.eq(EventBus.emit(bus, "Hit", nil), 2)
		t.ok(reached, "người nghe thứ hai phải được gọi")
		t.eq(#errors, 1)
		t.ok(string.find(errors[1], "hỏng") ~= nil, "lỗi phải kèm nội dung")
	end)

	t.test("tháo hẳn một hệ thống đang nghe thì bên phát không đổi gì", function()
		local bus = EventBus.new()
		local questCount = 0
		local offQuest = EventBus.on(bus, "RaidExtracted", function()
			questCount += 1
		end)
		t.eq(EventBus.emit(bus, "RaidExtracted", { player = 1 }), 1)
		offQuest()
		t.eq(EventBus.emit(bus, "RaidExtracted", { player = 1 }), 0)
		t.eq(questCount, 1)
	end)

	t.test("đăng ký trong lúc đang phát: lần phát đó chưa gọi tới, lần sau mới gọi", function()
		local bus = EventBus.new()
		local late = 0
		EventBus.on(bus, "Hit", function()
			if late == 0 then
				EventBus.on(bus, "Hit", function()
					late += 1
				end)
			end
		end)
		EventBus.emit(bus, "Hit", nil)
		t.eq(late, 0)
		EventBus.emit(bus, "Hit", nil)
		t.eq(late, 1)
	end)

	t.test("gỡ người nghe khác trong lúc đang phát: người bị gỡ không được gọi", function()
		local bus = EventBus.new()
		local second = 0
		local offSecond: () -> ()
		EventBus.on(bus, "Hit", function()
			offSecond()
		end)
		offSecond = EventBus.on(bus, "Hit", function()
			second += 1
		end)
		local third = 0
		EventBus.on(bus, "Hit", function()
			third += 1
		end)
		EventBus.emit(bus, "Hit", nil)
		t.eq(second, 0)
		t.eq(third, 1)
		t.eq(EventBus.count(bus, "Hit"), 2)
	end)

	t.test("người nghe được phát tiếp sự kiện khác", function()
		local bus = EventBus.new()
		local order: { string } = {}
		EventBus.on(bus, "Killed", function()
			table.insert(order, "killed")
			EventBus.emit(bus, "LootDropped", nil)
		end)
		EventBus.on(bus, "LootDropped", function()
			table.insert(order, "loot")
		end)
		EventBus.emit(bus, "Killed", nil)
		t.eq(table.concat(order, ","), "killed,loot")
	end)

	t.test("có `run` thì bus gọi người nghe qua `run`, đúng thứ tự và đúng dữ liệu", function()
		local ran: { string } = {}
		local bus = EventBus.new(nil, function(handler, payload)
			table.insert(ran, "run")
			handler(payload)
		end)
		EventBus.on(bus, "Hit", function(info)
			table.insert(ran, `a{info.n}`)
		end)
		EventBus.on(bus, "Hit", function(info)
			table.insert(ran, `b{info.n}`)
		end)
		t.eq(EventBus.emit(bus, "Hit", { n = 3 }), 2)
		t.eq(table.concat(ran, ","), "run,a3,run,b3")
	end)

	t.test("vòng lặp sự kiện bị chặn ở độ sâu tối đa và được báo lỗi", function()
		local errors = 0
		local bus = EventBus.new(function()
			errors += 1
		end)
		local calls = 0
		EventBus.on(bus, "Ping", function()
			calls += 1
			EventBus.emit(bus, "Ping", nil)
		end)
		EventBus.emit(bus, "Ping", nil)
		t.eq(calls, EventBus.MAX_DEPTH)
		t.eq(errors, 1)
		-- Sau vòng lặp, bus vẫn dùng được bình thường.
		calls = -1000
		local plain = 0
		EventBus.on(bus, "Other", function()
			plain += 1
		end)
		EventBus.emit(bus, "Other", nil)
		t.eq(plain, 1)
	end)
end
