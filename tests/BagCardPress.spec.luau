--!strict
-- Bấm ra ngoài thẻ món thì thẻ đóng (GĐ1.1). Lỗi P1 tìm thấy khi chạy thử GĐ2 ngày 22/12: vị trí bấm bị cộng thêm
-- độ cao thanh trên của Roblox (58 px) nên bấm vào phần dưới thẻ, chỗ có nút Vứt/Xóa, bị tính là bấm ra ngoài.
-- InputObject.Position và AbsolutePosition cùng tính từ dưới thanh trên, kể cả khi ScreenGui bỏ qua thanh đó.
local BagView = require("../src/Shared/Util/BagView")

local ORIGIN = { x = 100, y = 200 }
local SIZE = { x = 300, y = 400 }

return function(t)
	t.test("bấm sát mép dưới thẻ (chỗ nút Vứt/Xóa) là bấm trong thẻ", function()
		t.eq(BagView.pressInside({ x = 250, y = 590 }, ORIGIN, SIZE), true)
		t.eq(BagView.pressInside({ x = 250, y = 545 }, ORIGIN, SIZE), true)
	end)

	t.test("bấm sát mép trên thẻ là bấm trong thẻ", function()
		t.eq(BagView.pressInside({ x = 250, y = 205 }, ORIGIN, SIZE), true)
	end)

	t.test("bấm ngoài bốn mép là bấm ra ngoài", function()
		t.eq(BagView.pressInside({ x = 250, y = 610 }, ORIGIN, SIZE), false)
		t.eq(BagView.pressInside({ x = 250, y = 190 }, ORIGIN, SIZE), false)
		t.eq(BagView.pressInside({ x = 90, y = 300 }, ORIGIN, SIZE), false)
		t.eq(BagView.pressInside({ x = 410, y = 300 }, ORIGIN, SIZE), false)
	end)
end
