--!strict
-- Máy trạng thái loại trừ (docs/kien-truc.md nguyên lý 4, phiếu GĐ0.7 đợt 1).
local Fsm = require("../src/Shared/Core/Fsm")

-- Vòng đời người chơi trong trận theo D-101: đứng, gục, chết, đã rút.
local function life(): Fsm.Def
	return Fsm.define({
		name = "Life",
		initial = "up",
		transitions = {
			up = { "down", "dead", "out" },
			down = { "up", "dead" },
			dead = {},
			out = {},
		},
	})
end

return function(t)
	t.test("máy mới ở trạng thái đầu", function()
		local machine = Fsm.new(life(), 10)
		t.ok(Fsm.is(machine, "up"))
		t.eq(machine.since, 10)
	end)

	t.test("chuyển theo mũi tên cho phép, trả về bản ghi thay đổi", function()
		local machine = Fsm.new(life(), 0)
		local change = Fsm.go(machine, "down", 12)
		t.ok(change ~= nil, "phải chuyển được")
		if change then
			t.eq(change.machine, "Life")
			t.eq(change.from, "up")
			t.eq(change.to, "down")
			t.eq(change.at, 12)
		end
		t.ok(Fsm.is(machine, "down"))
		t.eq(Fsm.elapsed(machine, 20), 8)
	end)

	t.test("không có mũi tên thì từ chối kèm lý do, máy giữ nguyên", function()
		local machine = Fsm.new(life(), 0)
		Fsm.go(machine, "out", 5)
		local change, reason = Fsm.go(machine, "down", 6)
		t.eq(change, nil)
		t.ok(reason ~= nil and string.find(reason, "out") ~= nil, "lý do phải nêu trạng thái đang ở")
		t.ok(Fsm.is(machine, "out"))
		t.eq(machine.since, 5)
	end)

	t.test("trạng thái cuối (chết, đã rút) không đi đâu được nữa", function()
		local machine = Fsm.new(life(), 0)
		Fsm.go(machine, "dead", 1)
		t.eq(#Fsm.targets(machine), 0)
		t.ok(not Fsm.can(machine, "up"))
		t.eq((Fsm.go(machine, "up", 2)), nil)
	end)

	t.test("gục rồi được cứu, rồi gục lại: đi vòng được nhiều lần", function()
		local machine = Fsm.new(life(), 0)
		for round = 1, 3 do
			t.ok(Fsm.go(machine, "down", round) ~= nil)
			t.ok(Fsm.go(machine, "up", round + 0.5) ~= nil)
		end
		t.ok(Fsm.is(machine, "up"))
	end)

	t.test("tự chuyển về chính trạng thái đang ở bị từ chối nếu không khai báo", function()
		local machine = Fsm.new(life(), 0)
		local change, reason = Fsm.go(machine, "up", 1)
		t.eq(change, nil)
		t.ok(reason ~= nil)
	end)

	t.test("trạng thái không có trong định nghĩa bị từ chối", function()
		local machine = Fsm.new(life(), 0)
		local change, reason = Fsm.go(machine, "flying", 1)
		t.eq(change, nil)
		t.ok(reason ~= nil and string.find(reason, "flying") ~= nil)
	end)

	t.test("can và targets không đổi trạng thái", function()
		local machine = Fsm.new(life(), 0)
		t.ok(Fsm.can(machine, "down"))
		t.eq(#Fsm.targets(machine), 3)
		local targets = Fsm.targets(machine)
		table.clear(targets)
		t.eq(#Fsm.targets(machine), 3)
		t.ok(Fsm.is(machine, "up"))
	end)

	t.test("định nghĩa sai bị bắt ngay lúc nạp: trạng thái đầu chưa khai báo", function()
		local ok = pcall(Fsm.define, { name = "Bad", initial = "none", transitions = { a = {} } })
		t.ok(not ok)
	end)

	t.test(
		"định nghĩa sai bị bắt ngay lúc nạp: mũi tên trỏ tới trạng thái chưa khai báo",
		function()
			local ok, message = pcall(Fsm.define, { name = "Bad", initial = "a", transitions = { a = { "b" } } })
			t.ok(not ok)
			t.ok(string.find(tostring(message), "b") ~= nil)
		end
	)

	t.test("hai máy cùng định nghĩa không ảnh hưởng nhau", function()
		local def = life()
		local first = Fsm.new(def, 0)
		local second = Fsm.new(def, 0)
		Fsm.go(first, "dead", 1)
		t.ok(Fsm.is(second, "up"))
	end)
end
