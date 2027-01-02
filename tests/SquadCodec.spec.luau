--!strict
-- Bản ghi tổ đội lưu ở MemoryStore (GĐ3.2): khóa số thành danh sách, đọc lại kiểm hình dạng.
local Squad = require("../src/Shared/Systems/Squad")
local SquadCodec = require("../src/Shared/Systems/SquadCodec")

local A, B = 100, 200
local EASY: Squad.Pick = { map = "map08", level = "easy", mode = "pve" }

-- Giả lập JSON: khóa số của bảng thưa thành khóa chuỗi.
local function roundTrip(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local isArray = #value > 0 or next(value) == nil
	local out = {}
	for key, item in value do
		out[if isArray then key else tostring(key)] = roundTrip(item)
	end
	return out
end

return function(t)
	t.test("ghi rồi đọc lại giữ đủ tổ đội, sẵn sàng, đang trong trận", function()
		local squad = Squad.new("s1", A, EASY)
		Squad.add(squad, B, 2)
		Squad.setReady(squad, B, true, true)
		squad.away[A] = true
		local back = SquadCodec.decode(roundTrip(SquadCodec.encode(squad)))
		t.ok(back)
		if back then
			t.eq(back.id, "s1")
			t.eq(back.leader, A)
			t.eq(table.concat(back.members, ","), `{A},{B}`)
			t.eq(back.ready[B], true)
			t.eq(back.away[A], true)
			t.eq(back.pick.map, "map08")
		end
	end)

	t.test("bản hỏng thì bỏ", function()
		t.eq(SquadCodec.decode(nil), nil)
		t.eq(SquadCodec.decode({ id = "s", leader = A, members = {} }), nil)
		t.eq(
			SquadCodec.decode({ id = "s", leader = A, members = { B }, pick = EASY }),
			nil,
			"trưởng ngoài tổ đội"
		)
		t.eq(SquadCodec.decode({ id = "s", leader = A, members = { A, A }, pick = EASY }), nil, "trùng")
		t.eq(
			SquadCodec.decode({ id = "s", leader = A, members = { A }, pick = { map = "m", level = "x", mode = "pve" } }),
			nil
		)
		local ok = SquadCodec.decode({ id = "s", leader = A, members = { A }, ready = { A, 999 }, pick = EASY })
		t.ok(ok, "người lạ trong ready bị bỏ, trưởng không sẵn sàng")
		t.eq(ok and ok.ready[A], nil)
	end)
end
