--!strict
-- Dùng đồ y tế với trạng thái xấu (cách hiểu 11 của phiếu GĐ1.4), dùng chung cho trận và căn cứ (GĐ2.1: ở căn cứ
-- trạng thái tạm dừng nhưng thuốc vẫn chữa được).
local Status = require("../src/Shared/Util/Status")

return function(t)
	t.test(
		"món hồi máu hay chữa hết luôn dùng được; món chỉ chữa trạng thái thì cần có trạng thái đó",
		function()
			local state = Status.new()
			t.eq(Status.medUseful(state, { health = 20 }), true)
			t.eq(Status.medUseful(state, { cureAll = true }), true)
			t.eq(Status.medUseful(state, { cures = { "bleeding" } }), false)
			state.bleeding = true
			t.eq(Status.medUseful(state, { cures = { "bleeding" } }), true)
			t.eq(
				Status.medUseful(nil, { cures = { "bleeding" } }),
				false,
				"chưa biết trạng thái thì không phí món"
			)
			t.eq(Status.medUseful(nil, nil), true)
		end
	)

	t.test("dùng xong chỉ chữa trạng thái món đó chữa", function()
		local state = Status.new()
		state.bleeding = true
		state.fracture = true
		local cured = Status.applyMed(state, { cures = { "bleeding" } })
		t.eq(#cured, 1)
		t.eq(cured[1], "bleeding")
		t.eq(state.bleeding, false)
		t.eq(state.fracture, true)
		local all = Status.applyMed(state, { cureAll = true })
		t.eq(#all, 1)
		t.eq(state.fracture, false)
		t.eq(#Status.applyMed(state, { health = 10 }), 0)
	end)
end
