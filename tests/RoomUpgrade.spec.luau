--!strict
local CraftingConfig = require("../src/Shared/Config/Crafting")
local RoomConfig = require("../src/Shared/Config/Room")
local RoomGrid = require("../src/Shared/Systems/RoomGrid")
local RoomUpgrade = require("../src/Shared/Systems/RoomUpgrade")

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

	t.test("RoomUpgrade.card: thẻ phòng của chế độ Xây dựng (bản vẽ L6)", function()
		local ready = RoomUpgrade.card(2, 18400)
		t.eq(ready.state, "ready")
		t.eq(ready.level, 2)
		t.eq(ready.maxLevel, 5)
		t.eq(`{ready.width}x{ready.depth}`, "7x6")
		t.eq(ready.nextLevel, 3)
		t.eq(`{ready.nextWidth}x{ready.nextDepth}`, "8x7")
		t.eq(ready.addedTiles, 14)
		t.eq(ready.cost, 15000)
		t.eq(ready.short, 0)

		local poor = RoomUpgrade.card(2, 11800)
		t.eq(poor.state, "no_money")
		t.eq(poor.short, 3200)
		t.eq(poor.cost, 15000)

		local top = RoomUpgrade.card(5, 999999)
		t.eq(top.state, "max_level")
		t.eq(top.nextLevel, nil)
		t.eq(top.cost, nil)
		t.eq(`{top.width}x{top.depth}`, "10x9")
		t.eq(top.short, 0)
	end)

	t.test("RoomUpgrade.benchMarks: bậc phòng nào mở cấp bàn nào (D-176)", function()
		local marks = RoomUpgrade.benchMarks(CraftingConfig.roomLevel)
		t.eq(marks[2], 2)
		t.eq(marks[4], 3)
		t.eq(marks[1], nil)
		t.eq(marks[3], nil)
		t.eq(marks[5], nil)
	end)
end
