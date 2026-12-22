--!strict
-- Khu tập bắn ở căn cứ (GĐ2.7, D-089, Tuán 22/12: "tập bắn ko tốn đạn"): trong hay ngoài khu, trúng đầu bia,
-- bắn không tốn đạn ở căn cứ còn trong trận vẫn tốn.
local Base = require("../src/Shared/Config/Base")
local BaseLayout = require("../src/Shared/Util/BaseLayout")
local Range = require("../src/Shared/Util/Range")

return function(t)
	t.test("trong khối: cả ba trục trong nửa kích thước; mặt khối tính là trong", function()
		local size = { x = 40, y = 10, z = 60 }
		t.eq(Range.inside({ x = 0, y = 0, z = 0 }, size), true)
		t.eq(Range.inside({ x = 20, y = 5, z = -30 }, size), true, "đúng trên mặt khối")
		t.eq(Range.inside({ x = 20.1, y = 0, z = 0 }, size), false)
		t.eq(Range.inside({ x = 0, y = 0, z = 30.5 }, size), false)
		t.eq(Range.inside({ x = 0, y = -6, z = 0 }, size), false, "dưới sàn")
	end)

	t.test("bia: phần trên cùng là đầu, phần dưới là thân", function()
		-- Bia cao 5, tâm ở 2,5 (đứng trên sàn): đầu là đoạn từ 5 - headHeight tới 5.
		local head = Base.range.headHeight
		t.eq(Range.isHeadshot(4.9, 2.5, 5, head), true)
		t.eq(Range.isHeadshot(5 - head, 2.5, 5, head), true, "đúng mép đầu")
		t.eq(Range.isHeadshot(5 - head - 0.1, 2.5, 5, head), false)
		t.eq(Range.isHeadshot(1, 2.5, 5, head), false)
		t.eq(Range.isHeadshot(0.5, 0.5, 1, 3), true, "đầu cao hơn cả bia: cả bia là đầu")
	end)

	t.test("căn cứ không tốn đạn, băng rỗng vẫn bắn; trận tốn đạn như cũ", function()
		local free = Range.usesAmmo("base")
		t.eq(free, false)
		t.eq(Range.canFire(0, free), true)
		t.eq(Range.canFire(nil, free), true)
		t.eq(Range.afterShot(12, free), 12, "băng không vơi")
		t.eq(Range.afterShot(0, free), 0)

		local raid = Range.usesAmmo("raid")
		t.eq(raid, true)
		t.eq(Range.canFire(0, raid), false)
		t.eq(Range.canFire(1, raid), true)
		t.eq(Range.afterShot(12, raid), 11)
	end)

	t.test("bia và khối phủ khu nằm trong khu tập bắn của Config/Base", function()
		local zone = BaseLayout.zone(Base, "range")
		t.ok(zone ~= nil, "có khu tập bắn")
		local rect = BaseLayout.zoneRect(zone :: any)
		for _, target in Base.range.targets do
			t.ok(BaseLayout.containsPoint(rect, target.x, target.z), "bia trong khu")
		end
		t.ok(Base.range.checkEvery > 0 and Base.range.checkEvery <= 1, "xét trong ngoài khu ít nhất mỗi giây")
		t.ok(Base.range.headHeight > 0 and Base.range.headHeight < Base.range.targetSize.y)
	end)
end
