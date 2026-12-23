--!strict
-- Thẻ đồng đội và chấm trên bản đồ nhỏ (bản vẽ GĐ3.1-3).
local MateView = require("../src/Shared/Util/MateView")

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return function(t)
	t.test("còn sống: thẻ có thanh máu, không có chữ", function()
		local card = MateView.card("alive")
		t.eq(card.tone, "alive")
		t.eq(card.key, nil)
	end)

	t.test("gục: thẻ đỏ đếm giây làm tròn lên", function()
		local card = MateView.card("down", 41.2)
		t.eq(card.tone, "down")
		t.eq(card.key, "down.mate")
		t.eq((card.args :: any).seconds, 42)
		t.eq((MateView.card("down", -3).args :: any).seconds, 0)
	end)

	t.test("chết hay đã rút: thẻ xám", function()
		t.eq(MateView.card("dead").tone, "gone")
		t.eq(MateView.card("dead").key, "mate.dead")
		t.eq(MateView.card("out").key, "mate.out")
	end)

	t.test("máu theo phần, không vượt 0..1", function()
		t.ok(near(MateView.health(25, 100), 0.25))
		t.eq(MateView.health(150, 100), 1)
		t.eq(MateView.health(10, 0), 0)
	end)

	t.test("chấm trong vòng giữ nguyên, ngoài vòng bám mép", function()
		local x, y, clamped = MateView.clamp(10, -20, 50)
		t.eq(x, 10)
		t.eq(y, -20)
		t.eq(clamped, false)
		x, y, clamped = MateView.clamp(300, 400, 50)
		t.ok(clamped)
		t.ok(near(x, 30) and near(y, 40), `{x}, {y}`)
	end)

	t.test("chữ cái đại diện", function()
		t.eq(MateView.initial("minh_92"), "M")
		t.eq(MateView.initial(""), "?")
		t.eq(MateView.initial("Đức"), "Đ")
	end)
end
