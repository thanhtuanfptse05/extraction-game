--!strict
-- Biển tên khu ở căn cứ chồng nhau khi nhìn từ bãi xe (chạy thử GĐ2 22/12): giữ biển gần, ẩn biển xa bị đè.
local LabelDeclutter = require("../src/Shared/Util/LabelDeclutter")

local function sign(id: string, x: number, y: number, depth: number, onScreen: boolean?): LabelDeclutter.Sign
	return { id = id, x = x, y = y, width = 200, height = 40, depth = depth, onScreen = onScreen ~= false }
end

return function(t)
	t.test("hai biển chồng nhau: giữ biển gần camera, ẩn biển xa", function()
		local shown = LabelDeclutter.visible({ sign("range", 500, 100, 120), sign("starter", 520, 110, 60) }, 4)
		t.eq(shown.starter, true)
		t.eq(shown.range, nil)
	end)

	t.test("biển cách nhau đủ xa thì đều hiện", function()
		local shown =
			LabelDeclutter.visible({ sign("a", 100, 100, 50), sign("b", 400, 100, 80), sign("c", 100, 300, 90) }, 4)
		t.eq(shown.a, true)
		t.eq(shown.b, true)
		t.eq(shown.c, true)
	end)

	t.test("biển ngoài màn hình hay sau camera không chiếm chỗ", function()
		local shown = LabelDeclutter.visible({
			sign("behind", 100, 100, -10),
			sign("off", 100, 100, 20, false),
			sign("far", 105, 100, 150),
		}, 4)
		t.eq(shown.behind, nil)
		t.eq(shown.off, nil)
		t.eq(shown.far, true)
	end)

	t.test("khung chữ trống chỗ: đè một phần là không trống, chạm mép thì được", function()
		local others = { { x = 10, y = 10, w = 50, h = 20 } }
		t.eq(LabelDeclutter.free({ x = 40, y = 20, w = 50, h = 20 }, others), false)
		t.eq(LabelDeclutter.free({ x = 60, y = 10, w = 50, h = 20 }, others), true)
		t.eq(LabelDeclutter.free({ x = 10, y = 30, w = 50, h = 20 }, others), true)
		t.eq(LabelDeclutter.free({ x = 0, y = 0, w = 5, h = 5 }, {}), true)
	end)

	t.test(
		"chuỗi ba biển: biển giữa bị ẩn thì biển thứ ba chỉ so với biển đã giữ",
		function()
			-- a gần nhất; b chồng a nên ẩn; c chồng b nhưng không chồng a nên vẫn hiện.
			local shown =
				LabelDeclutter.visible({ sign("a", 100, 100, 10), sign("b", 250, 100, 20), sign("c", 420, 100, 30) }, 4)
			t.eq(shown.a, true)
			t.eq(shown.b, nil)
			t.eq(shown.c, true)
		end
	)
end
