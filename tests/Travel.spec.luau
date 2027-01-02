--!strict
-- Chuyển người chơi giữa hai place (GĐ0.5 đợt 2): place đích, khi nào chuyển được, khi nào thử lại.
local fs = require("@lune/fs")

local Config = require("../src/Shared/Config/Places")
local Travel = require("../src/Shared/Core/Travel")

local BASE = Config.dev.base
local RAID = Config.dev.raid

local function withMain(base: number, raid: number): any
	local config = table.clone(Config)
	config.main = { base = base, raid = raid }
	return config
end

return function(t)
	t.test("10.02: hai chiều Dev và vé Marlow Lake áp dụng cho cả ba người", function()
		local cfg = require("../src/Shared/Config/Places")
		local maps = require("../src/Shared/Config/RaidMaps")
		local squad = require("../src/Shared/Systems/Squad")
		local ticket = require("../src/Shared/Core/RaidTicket")
		local base, raid = 132677191436065, 136080559577270
		t.eq(Travel.targetOf(cfg, base, "raid"), raid)
		t.eq(Travel.targetOf(cfg, raid, "base"), base)
		t.eq(Travel.enabled(cfg, base, true, false), false)
		t.eq(Travel.enabled(cfg, base, true, true), true)
		t.eq(Travel.enabled(cfg, 0, true, true), false)
		t.eq(maps.defaultPick.map, "map08_new")
		for _, level in { "normal", "hard" } do
			local s = squad.new("party", 1, { map = maps.defaultPick.map, level = level, mode = "pve" })
			local max = maps.catalog[s.pick.map].levels[level].maxSquad
			t.ok(squad.add(s, 2, max))
			t.ok(squad.add(s, 3, max))
			local issued = ticket.make(s, "raid", 1, 100)
			for user = 1, 3 do
				local valid = ticket.validate(issued, user, 101, 60)
				t.ok(valid)
				t.eq(valid.pick.map, "map08_new")
				t.eq(valid.pick.level, level)
			end
			t.eq(ticket.validate(issued, 4, 101, 60), nil)
		end
	end)

	t.test("place đích trong cùng game Dev", function()
		t.eq(RAID, 136080559577270) -- Marlow Lake
		t.eq(Travel.targetOf(Config, BASE, "raid"), RAID)
		t.eq(Travel.targetOf(Config, RAID, "base"), BASE)
		t.eq(Travel.targetOf(Config, BASE, "base"), BASE)
		t.eq(Travel.targetOf(Config, BASE, "lobby"), nil)
	end)

	t.test("place lạ, place chưa publish (0): không có đích", function()
		t.eq(Travel.targetOf(Config, 0, "raid"), nil)
		t.eq(Travel.targetOf(Config, 555, "raid"), nil)
		t.eq(Travel.targetOf(Config, 555, "base"), nil)
	end)

	t.test("game chính thiếu một place: không có đích, không nhảy sang game Dev", function()
		local config = withMain(777, 0)
		t.eq(Travel.targetOf(config, 777, "raid"), nil)
		t.eq(Travel.targetOf(config, 777, "base"), 777)
		t.eq(Travel.enabled(config, 777, false), false)
		config = withMain(777, 888)
		t.eq(Travel.targetOf(config, 888, "base"), 777)
		t.eq(Travel.enabled(config, 888, false), true)
	end)

	t.test("chuyển được: server thật của game đủ hai place", function()
		t.eq(Travel.enabled(Config, BASE, false), true)
		t.eq(Travel.enabled(Config, RAID, false), true)
		t.eq(Travel.enabled(Config, 0, false), false)
		t.eq(Travel.enabled(Config, 555, false), false)
	end)

	t.test("Studio: không chuyển, trừ khi bật travelInStudio", function()
		t.eq(Config.travelInStudio, false, "mặc định Studio chơi thẳng place trận như chặng A")
		t.eq(Travel.enabled(Config, RAID, true), false)
		t.eq(Travel.enabled(Config, BASE, true, true), true)
		t.eq(Travel.enabled(Config, RAID, true, true), true)
		t.eq(Travel.enabled(Config, 0, true, true), false)
		local config = table.clone(Config)
		config.travelInStudio = true
		t.eq(Travel.enabled(config, RAID, true), true)
		t.eq(Travel.enabled(config, 0, true), false)
	end)

	t.test("server riêng của game: có PrivateServerId, không có chủ", function()
		t.eq(Travel.isReserved("abc", 0), true)
		t.eq(Travel.isReserved("", 0), false, "server công khai")
		t.eq(Travel.isReserved("abc", 12345), false, "server riêng có chủ (VIP)")
	end)

	t.test(
		"place trận: chuyển được thì chỉ nhận server riêng; không chuyển được thì nhận hết",
		function()
			t.eq(Travel.raidAccepts(true, true), true)
			t.eq(Travel.raidAccepts(true, false), false)
			t.eq(Travel.raidAccepts(false, false), true, "Studio, chặng A")
			t.eq(Travel.raidAccepts(false, true), true)
		end
	)

	t.test("thử lại: đủ số lần thì thôi; Flooded chờ lâu hơn", function()
		local retries = Config.teleportRetries
		t.ok(retries >= 1, "phải thử lại ít nhất một lần")
		t.eq(Travel.retryDelay(Config, 1, "Failure"), Config.teleportRetryDelay)
		t.eq(Travel.retryDelay(Config, 1, "Error"), Config.teleportRetryDelay)
		t.eq(Travel.retryDelay(Config, 1, "Flooded"), Config.teleportFloodedDelay)
		t.eq(Travel.retryDelay(Config, retries, "GameFull"), Config.teleportRetryDelay)
		t.eq(Travel.retryDelay(Config, retries + 1, "Failure"), nil)
		t.ok(Config.teleportFloodedDelay > Config.teleportRetryDelay, "Flooded phải chờ lâu hơn")
	end)

	t.test("lỗi không sửa được bằng thử lại: thôi ngay", function()
		t.eq(Travel.retryDelay(Config, 1, "Unauthorized"), nil)
		t.eq(Travel.retryDelay(Config, 1, "GameNotFound"), nil)
	end)

	t.test("không gửi gì qua TeleportData", function()
		-- TeleportData đi qua máy người chơi, không mã hóa: server đích chỉ đọc hồ sơ.
		local found = {}
		for _, folder in { "src/Server", "src/Client", "src/Shared" } do
			local stack = { folder }
			while #stack > 0 do
				local dir = table.remove(stack) :: string
				for _, name in fs.readDir(dir) do
					local path = `{dir}/{name}`
					if fs.isDir(path) then
						table.insert(stack, path)
					elseif string.match(name, "%.luau$") then
						local source = fs.readFile(path)
						if
							string.find(source, "SetTeleportData", 1, true)
							or string.find(source, "GetJoinData", 1, true)
						then
							table.insert(found, path)
						end
					end
				end
			end
		end
		t.eq(#found, 0, table.concat(found, ", "))
	end)
	t.test("game Dev: Studio hay place của game Dev; game chính thì không", function()
		local config = {
			dev = { base = 11, raid = 12 },
			main = { base = 21, raid = 22 },
			fallbackRole = "raid",
			teleportRetries = 3,
			teleportRetryDelay = 2,
			teleportFloodedDelay = 15,
			travelInStudio = false,
		}
		t.eq(Travel.isDev(config :: any, 0, true), true)
		t.eq(Travel.isDev(config :: any, 11, false), true)
		t.eq(Travel.isDev(config :: any, 12, false), true)
		t.eq(Travel.isDev(config :: any, 21, false), false)
		t.eq(Travel.isDev(config :: any, 0, false), false)
	end)
end
