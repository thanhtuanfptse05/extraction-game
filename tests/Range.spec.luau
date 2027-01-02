--!strict
-- Khu tập bắn ở căn cứ (GĐ2.7, D-089, D-214): trong hay ngoài khu, trúng đầu bia, băng tập tách khỏi khẩu thật.
local fs = require("@lune/fs")

local Base = require("../src/Shared/Config/Base")
local BaseLayout = require("../src/Shared/Systems/BaseLayout")
local Range = require("../src/Shared/Systems/Range")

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

	t.test(
		"bắn vơi băng, băng rỗng thì không bắn được; nút đạn vô hạn của menu dev thì không vơi",
		function()
			t.eq(Range.canFire(0, true), false)
			t.eq(Range.canFire(1, true), true)
			t.eq(Range.afterShot(12, true), 11)
			t.eq(Range.canFire(0, false), true)
			t.eq(Range.afterShot(12, false), 12)
		end
	)

	t.test("băng tập: vào khu là đầy, bắn và đổi đạn không đụng khẩu thật (D-214)", function()
		local real: any = {
			uid = "a",
			id = "wpn_x",
			count = 1,
			mag = 7,
			magAmmo = "ammo_3",
			magLock = "quest",
			ammoPick = "ammo_4",
			fireMode = "auto",
			attachments = { scope = { uid = "s", id = "att_s" } },
		}
		local clip: any = Range.practice(real, nil, 30, "ammo_3")
		t.eq(clip.uid, "a")
		t.eq(clip.mag, 30)
		t.eq(clip.magAmmo, "ammo_3")
		t.eq(clip.magLock, nil)
		t.eq(clip.fireMode, "auto")
		t.eq(clip.attachments, real.attachments)

		clip.mag = 4
		clip.magAmmo = "ammo_1"
		clip.fireMode = "semi"
		real.attachments = nil
		local again: any = Range.practice(real, clip, 20, "ammo_3")
		t.eq(again.mag, 4, "băng tập giữ số viên đang còn")
		t.eq(again.magAmmo, "ammo_1")
		t.eq(again.fireMode, "semi")
		t.eq(again.attachments, nil, "tháo phụ kiện thì bản tập tháo theo")
		t.eq(real.mag, 7)
		t.eq(real.magAmmo, "ammo_3")
		t.eq(real.magLock, "quest")
		t.eq(real.ammoPick, "ammo_4")
		t.eq(real.fireMode, "auto")

		clip.mag = 30
		t.eq(Range.practice(real, clip, 20, "ammo_3").mag, 20, "tháo băng lớn: không quá sức chứa mới")
		local other: any = { uid = "b", id = "wpn_x", count = 1, mag = 0 }
		t.eq(Range.practice(other, clip, 20, "ammo_1").mag, 20, "khẩu khác có băng riêng")
		t.eq(other.mag, 0)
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

	-- Phiếu GĐ0.8 phần E: bãi tập là một tính năng nối vào lõi, đường bắn của lõi không biết tới nó.
	t.test("WeaponService không còn chữ nào về bãi tập", function()
		local source = fs.readFile("src/Server/Core/WeaponService.luau")
		for _, word in { "practice", "Practice", "InShootingRange", "RangeTarget", "ShootingRange" } do
			t.eq(string.find(source, word, 1, true), nil, word)
		end
		local range = fs.readFile("src/Server/Systems/RangeService.luau")
		t.ok(
			string.find(range, "WeaponService.setLoaner", 1, true) ~= nil,
			"RangeService phải đăng ký nguồn cho mượn"
		)
		t.ok(
			string.find(range, '"BulletHitPart"', 1, true) ~= nil,
			"RangeService phải nghe bước đạn chạm vật"
		)
	end)
end
