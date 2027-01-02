--!strict
-- Ghế giao dịch ở quán rượu (D-181).
local Config = require("../src/Shared/Config/Trade")
local Seats = require("../src/Shared/Systems/TradeSeats")

return function(t)
	t.test("D-181: một người ngồi thì chưa có cặp, đủ hai người mới có", function()
		local s = Seats.new(2)
		t.ok(Seats.sit(s, 11, 1, 2))
		t.eq(Seats.pair(s, 1), nil)
		t.eq(Seats.partner(s, 11), nil)
		t.ok(Seats.sit(s, 22, 1, 1))
		local a, b = Seats.pair(s, 1)
		t.eq(a, 22)
		t.eq(b, 11)
		t.eq(Seats.partner(s, 11), 22)
		t.eq(Seats.partner(s, 22), 11)
	end)

	t.test(
		"D-181: ghế có người, đang ngồi ghế khác hay ghế lạ thì bị từ chối và không đổi gì",
		function()
			local s = Seats.new(2)
			t.ok(Seats.sit(s, 11, 1, 1))
			local function refused(id: number, row: number, seat: number, want: string)
				local ok, reason = Seats.sit(s, id, row, seat)
				t.eq(ok, false)
				t.eq(reason, want)
			end
			refused(22, 1, 1, "taken")
			refused(11, 1, 2, "seated")
			refused(11, 2, 1, "seated")
			refused(22, 3, 1, "missing")
			refused(22, 1, 3, "missing")
			t.eq(Seats.who(s, 1, 1), 11)
			t.eq(Seats.who(s, 1, 2), nil)
			t.eq(s.at[22], nil)
		end
	)

	t.test(
		"D-181: một người đứng dậy thì người kia vẫn ngồi chờ, ghế trống nhận người mới",
		function()
			local s = Seats.new(1)
			Seats.sit(s, 11, 1, 1)
			Seats.sit(s, 22, 1, 2)
			local place = Seats.leave(s, 11)
			t.eq(place and place.seat, 1)
			t.eq(Seats.leave(s, 11), nil)
			t.eq(Seats.pair(s, 1), nil)
			t.eq(Seats.who(s, 1, 2), 22)
			t.ok(Seats.sit(s, 33, 1, 1))
			t.eq(Seats.partner(s, 22), 33)
		end
	)

	t.test("D-181: hai bàn cùng lúc không lẫn nhau", function()
		local s = Seats.new(2)
		Seats.sit(s, 1, 1, 1)
		Seats.sit(s, 2, 1, 2)
		Seats.sit(s, 3, 2, 1)
		Seats.sit(s, 4, 2, 2)
		Seats.leave(s, 1)
		t.eq(Seats.partner(s, 2), nil)
		t.eq(Seats.partner(s, 3), 4)
	end)

	t.test("D-181: bảng ghế trong Config: 6 bàn, hai ghế đối diện cách nhau khoảng 9 stud", function()
		t.eq(#Config.tables, 6)
		for _, row in Config.tables do
			t.eq(#row, 2)
			local gap = math.sqrt((row[1].x - row[2].x) ^ 2 + (row[1].z - row[2].z) ^ 2)
			t.ok(gap > 8.5 and gap < 10, `khoảng cách {gap}`)
		end
	end)
end
