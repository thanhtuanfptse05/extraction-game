--!strict
local RoomConfig = require("../src/Shared/Config/Room")
local RoomGrid = require("../src/Shared/Util/RoomGrid")
local RoomUpgrade = require("../src/Shared/Util/RoomUpgrade")

return function(t)
	t.test(
		"RoomUpgrade: đủ 5 bậc phòng tăng dần diện tích, chỉ tốn Tiền và chặn ở bậc tối đa",
		function()
			t.eq(RoomUpgrade.maxLevel(), 5)
			for lv = 1, 4 do
				local a = RoomGrid.size(lv)
				local b = RoomGrid.size(lv + 1)
				t.eq(b.width > a.width and b.depth > a.depth, true, `bậc {lv + 1} rộng hơn bậc {lv}`)
				local cost = RoomUpgrade.cost(lv)
				t.eq(cost ~= nil and cost > 0, true)
			end

			local ok1, reason1 = RoomUpgrade.canUpgrade(1, 100)
			t.eq(ok1, false)
			t.eq(reason1, "no_money")

			local ok2, reason2, nextLv, price = RoomUpgrade.canUpgrade(1, RoomConfig.upgradeCosts[2])
			t.eq(ok2, true)
			t.eq(reason2, nil)
			t.eq(nextLv, 2)
			t.eq(price, RoomConfig.upgradeCosts[2])

			local okMax, reasonMax = RoomUpgrade.canUpgrade(5, 9999999)
			t.eq(okMax, false)
			t.eq(reasonMax, "max_level")
		end
	)
end
