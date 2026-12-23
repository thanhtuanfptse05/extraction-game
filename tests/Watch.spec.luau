--!strict
-- Xem theo đồng đội (phiếu GĐ3.6; bản vẽ GĐ3.1 bảng 5).
local Config = require("../src/Shared/Config/Downed")
local Downed = require("../src/Shared/Util/Downed")
local Watch = require("../src/Shared/Util/Watch")

local RULES: Downed.Rules = Config

return function(t)
	t.test("người còn trong trận thì không có bảng xem", function()
		local squad = Downed.new({ "A", "B" })
		t.eq(Watch.offer(squad, "A"), nil)
		Downed.zeroHealth(squad, "A", RULES)
		t.eq(Watch.offer(squad, "A"), nil, "đang gục chưa xem")
	end)

	t.test("rút trước thì được xem đồng đội còn trong trận", function()
		local squad = Downed.new({ "A", "B" })
		Downed.extracted(squad, "A")
		t.eq(Watch.offer(squad, "A"), "B")
	end)

	t.test("đồng đội đang gục vẫn xem được", function()
		local squad = Downed.new({ "A", "B", "C" })
		Downed.zeroHealth(squad, "B", RULES)
		Downed.extracted(squad, "A")
		t.eq(table.concat(Watch.candidates(squad, "A"), ","), "B,C")
	end)

	t.test("đi một mình hay cả tổ đội đã ra: không có bảng, vào thẳng tổng kết", function()
		local solo = Downed.new({ "A" })
		Downed.zeroHealth(solo, "A", RULES)
		t.eq(Watch.offer(solo, "A"), nil)

		local squad = Downed.new({ "A", "B" })
		Downed.zeroHealth(squad, "A", RULES)
		Downed.zeroHealth(squad, "B", RULES)
		t.eq(Watch.offer(squad, "A"), nil)
		t.eq(Watch.offer(squad, "B"), nil)
	end)

	t.test(
		"người đang xem ra khỏi trận thì thôi xem (hai người) hoặc sang người kế (ba người)",
		function()
			local squad = Downed.new({ "A", "B" })
			Downed.extracted(squad, "A")
			t.eq(Watch.follow(squad, "A", "B"), "B")
			Downed.extracted(squad, "B")
			t.eq(Watch.follow(squad, "A", "B"), nil)

			local three = Downed.new({ "A", "B", "C" })
			Downed.extracted(three, "A")
			t.eq(Watch.follow(three, "A", "B"), "B")
			Downed.extracted(three, "B")
			t.eq(Watch.follow(three, "A", "B"), "C")
		end
	)
end
