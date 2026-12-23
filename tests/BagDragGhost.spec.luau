--!strict
-- Bóng món khi kéo phải nằm đúng dưới con trỏ. Lỗi P2 tìm thấy khi chụp màn PC ngày 23/12: bóng nằm dưới con trỏ
-- khoảng 58 px (độ cao thanh trên của Roblox) vì vị trí của InputObject bị cộng thêm GuiInset. Như lỗi P1 ngày 22/12
-- (tests/BagCardPress.spec.luau): InputObject.Position và AbsolutePosition cùng tính từ dưới thanh trên.
local BagView = require("../src/Shared/Util/BagView")

local ORIGIN = { x = 0, y = 0 }
local SIZE = { x = 1920, y = 1022 }

return function(t)
	t.test("con trỏ ở giữa lớp phủ thì bóng ở giữa, không lệch xuống", function()
		local at = BagView.ghostScale({ x = 960, y = 511 }, ORIGIN, SIZE) :: BagView.Point
		t.eq(at.x, 0.5)
		t.eq(at.y, 0.5)
	end)

	t.test("lớp phủ không ở gốc thì trừ đúng gốc", function()
		local at = BagView.ghostScale({ x = 150, y = 300 }, { x = 100, y = 200 }, { x = 200, y = 400 }) :: BagView.Point
		t.eq(at.x, 0.25)
		t.eq(at.y, 0.25)
	end)

	t.test("lớp phủ chưa có kích thước thì không đặt", function()
		t.eq(BagView.ghostScale({ x = 10, y = 10 }, ORIGIN, { x = 0, y = 0 }), nil)
	end)
end
