--!strict
-- Hồ sơ người chơi (G2.1): tên kho, nâng cấp phiên bản, cờ đang trong trận.
local Config = require("../src/Shared/Config/Data")
local Profile = require("../src/Shared/Util/Profile")

return function(t)
	t.test("hồ sơ mới: bản hiện tại, không trong trận, số đếm 0", function()
		local data = Profile.template()
		t.eq(data.version, Profile.VERSION)
		t.eq(data.inRaid, false)
		t.eq(data.stats.extracted, 0)
		t.eq(data.stats.died, 0)
		-- Mỗi lần gọi là một bảng mới, không dùng chung.
		Profile.template().stats.died = 5
		t.eq(Profile.template().stats.died, 0)
	end)

	t.test("chưa có game chính: luôn dùng kho Dev", function()
		local config = table.clone(Config)
		config.mainGameId = 0
		t.eq(Profile.storeName(config, 0), "ExtractionGame_Dev_v1")
		t.eq(Profile.storeName(config, 123), "ExtractionGame_Dev_v1")
	end)

	t.test("kho chính chỉ khi đúng GameId của game chính", function()
		local config = table.clone(Config)
		config.mainGameId = 999
		t.eq(Profile.storeName(config, 999), "ExtractionGame_Main_v1")
		t.eq(Profile.storeName(config, 998), "ExtractionGame_Dev_v1")
		t.eq(Profile.storeName(config, 0), "ExtractionGame_Dev_v1")
	end)

	t.test("khóa hồ sơ theo UserId", function()
		t.eq(Profile.key(Config, 42), "Player_42")
	end)

	t.test("hồ sơ đúng bản: không đổi gì", function()
		local data = Profile.template() :: any
		local ok, changed = Profile.migrate(data)
		t.eq(ok, true)
		t.eq(changed, false)
		t.eq(data.version, Profile.VERSION)
	end)

	t.test("nâng cấp từng bước từ bản cũ lên bản mới", function()
		-- Giả lập server bản 3 với hai bước nâng cấp.
		local saved = Profile.VERSION
		Profile.VERSION = 3
		local steps = {
			[1] = function(d)
				d.coins = 0
			end,
			[2] = function(d)
				d.coins += 10
			end,
		}
		local old = { version = 1 } :: any
		local ok, changed = Profile.migrate(old, steps)
		local mid = { version = 2, coins = 5 } :: any
		local ok2 = Profile.migrate(mid, steps)
		Profile.VERSION = saved
		t.eq(ok, true)
		t.eq(changed, true)
		t.eq(old.version, 3)
		t.eq(old.coins, 10)
		t.eq(ok2, true)
		t.eq(mid.coins, 15)
	end)

	t.test("thiếu bước nâng cấp: báo lỗi, không cho chơi", function()
		local saved = Profile.VERSION
		Profile.VERSION = 2
		local ok, reason = Profile.migrate({ version = 1 } :: any, {})
		Profile.VERSION = saved
		t.eq(ok, false)
		t.ok(type(reason) == "string")
	end)

	t.test("hồ sơ mới hơn server: báo lỗi, không lưu đè", function()
		local data = { version = Profile.VERSION + 1 } :: any
		local ok = Profile.migrate(data)
		t.eq(ok, false)
		t.eq(data.version, Profile.VERSION + 1)
	end)

	t.test("version hỏng: báo lỗi", function()
		t.eq((Profile.migrate({ version = "1" } :: any)), false)
		t.eq((Profile.migrate({ version = 0 } :: any)), false)
		t.eq((Profile.migrate({ version = 1.5 } :: any)), false)
	end)

	t.test("vào trận bật cờ, rút thì tắt cờ và đếm rút", function()
		local data = Profile.template()
		Profile.raidStarted(data)
		t.eq(data.inRaid, true)
		Profile.raidEnded(data, "extracted")
		t.eq(data.inRaid, false)
		t.eq(data.stats.extracted, 1)
		t.eq(data.stats.died, 0)
	end)

	t.test("chết thì tắt cờ và đếm chết", function()
		local data = Profile.template()
		Profile.raidStarted(data)
		Profile.raidEnded(data, "dead")
		t.eq(data.inRaid, false)
		t.eq(data.stats.died, 1)
	end)

	t.test("hết trận hai lần chỉ đếm một lần", function()
		local data = Profile.template()
		Profile.raidStarted(data)
		Profile.raidEnded(data, "extracted")
		Profile.raidEnded(data, "dead")
		t.eq(data.stats.extracted, 1)
		t.eq(data.stats.died, 0)
	end)

	t.test("thoát giữa trận: lần vào sau tính là chết, tắt cờ", function()
		local data = Profile.template()
		Profile.raidStarted(data)
		-- Người chơi thoát: hồ sơ được lưu với cờ còn bật.
		t.eq(Profile.resolveQuitInRaid(data), true)
		t.eq(data.inRaid, false)
		t.eq(data.stats.died, 1)
		-- Gọi lại không đếm thêm.
		t.eq(Profile.resolveQuitInRaid(data), false)
		t.eq(data.stats.died, 1)
	end)

	t.test("vào game bình thường: không tính là chết", function()
		local data = Profile.template()
		t.eq(Profile.resolveQuitInRaid(data), false)
		t.eq(data.stats.died, 0)
	end)
end
