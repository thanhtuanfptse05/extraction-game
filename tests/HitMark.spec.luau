--!strict
-- Dấu trúng quanh tâm ngắm (D-019, bản vẽ GĐ1.6-3b ô 3).
local HitMark = require("../src/Shared/Util/HitMark")

local function hit(headshot: boolean, killed: boolean, penetrated: boolean): HitMark.Hit
	return { headshot = headshot, killed = killed, penetrated = penetrated }
end

return function(t)
	t.test("loại dấu: hạ gục, xuyên, bị giáp chặn", function()
		t.eq(HitMark.kindOf(hit(false, false, true)), "pen")
		t.eq(HitMark.kindOf(hit(false, false, false)), "block")
		t.eq(HitMark.kindOf(hit(false, true, false)), "kill", "hạ gục thắng cả khi viên cuối bị chặn")
	end)

	t.test("trúng đầu thêm vòng tròn, kể cả khi giáp đầu chặn", function()
		local mark = HitMark.add(nil, hit(true, false, false), 1, 0.1, false)
		t.eq(mark.kind, "block")
		t.eq(mark.head, true)
		t.eq(mark.count, 1)
	end)

	t.test("súng săn: viên trong 0,1 giây gộp một dấu, có viên xuyên thì là xuyên", function()
		local mark = HitMark.add(nil, hit(false, false, false), 10, 0.1, true)
		mark = HitMark.add(mark, hit(false, false, true), 10.03, 0.1, true)
		mark = HitMark.add(mark, hit(true, false, false), 10.08, 0.1, true)
		t.eq(mark.count, 3)
		t.eq(mark.kind, "pen")
		t.eq(mark.head, true, "một viên trúng đầu là có vòng tròn")
		t.eq(mark.first, 10)
		t.eq(mark.last, 10.08)
		local later = HitMark.add(mark, hit(false, false, false), 10.2, 0.1, true)
		t.eq(later.count, 1, "quá 0,1 giây từ viên đầu: dấu mới")
		t.eq(later.kind, "block")
	end)

	t.test("súng một viên: mỗi viên một dấu, không cộng số", function()
		local mark = HitMark.add(nil, hit(false, false, true), 5, 0.1, false)
		mark = HitMark.add(mark, hit(false, false, false), 5.05, 0.1, false)
		t.eq(mark.count, 1)
		t.eq(mark.kind, "block", "dấu mới theo viên mới")
	end)

	t.test("hiện rõ 0,25 giây từ viên cuối rồi mờ dần, mờ hẳn thì ẩn", function()
		local mark = HitMark.add(nil, hit(false, false, true), 0, 0.1, false)
		t.eq(HitMark.transparency(mark, 0.2, 0.25, 0.15), 0)
		local mid = HitMark.transparency(mark, 0.325, 0.25, 0.15)
		assert(mid, "đang mờ dần thì vẫn hiện")
		t.ok(math.abs(mid - 0.5) < 1e-9, "giữa lúc mờ dần")
		t.eq(HitMark.transparency(mark, 0.4, 0.25, 0.15), nil)
		t.eq(HitMark.transparency(nil, 0, 0.25, 0.15), nil)
	end)

	t.test("bắn liên tục: dấu đứng yên, không tắt bật", function()
		local mark: HitMark.Mark? = nil
		for shot = 0, 9 do
			local now = shot * 0.1
			mark = HitMark.add(mark, hit(false, false, true), now, 0.1, false)
			t.eq(HitMark.transparency(mark, now + 0.09, 0.25, 0.15), 0, "giữa hai viên vẫn rõ")
		end
	end)
end
