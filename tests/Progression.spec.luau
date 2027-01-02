--!strict
-- Kiểm logic thuần cho GĐ4.3: Kinh nghiệm, Cấp độ, Sách XP & Khung Cây kỹ năng tỏa tròn.

local Config = require("../src/Shared/Config/Progression")
local EnemyConfig = require("../src/Shared/Config/Enemies")
local Items = require("../src/Shared/Data/Items")
local Strings = require("../src/Shared/Localization/Strings")
local Inventory = require("../src/Shared/Core/Inventory")
local Profile = require("../src/Shared/Core/Profile")
local Progression = require("../src/Shared/Systems/Progression")
local Transaction = require("../src/Shared/Core/Transaction")

return function(t)
	t.test("khung sơ đồ tỏa tròn có 3 nhánh × 6 nút hợp lệ và đủ chuỗi en/vi", function()
		t.eq(#Config.branches, 3)
		t.eq(#Config.nodes, 18)
		local totalMax = 0
		for _, node in Config.nodes do
			totalMax += node.maxRank
			t.eq(Strings[node.nameKey] ~= nil, true, node.nameKey)
			t.eq(Strings[node.descKey] ~= nil, true, node.descKey)
			if node.requires then
				local parent = Config.nodeById[node.requires]
				t.eq(parent ~= nil, true, `thiếu nút cha {node.requires}`)
				if parent then
					t.eq(parent.branch, node.branch)
				end
			end
		end
		t.eq(totalMax, 54)
		t.eq(Progression.branchMax("combat"), 18)
		t.eq(Progression.branchMax("survival"), 18)
		t.eq(Progression.branchMax("scavenging"), 18)
	end)

	t.test("cộng XP tự lên nhiều cấp, hỗ trợ hệ số nhân và dừng ở cấp tối đa", function()
		local data = Profile.template()
		-- Lv1->2 cần 200, Lv2->3 cần 350 -> tổng 550; cho 300 × 2 = 600 -> lên Lv3, dư 50 XP, 2 điểm.
		local gained, levels = Progression.addXp(data.progress, 300, 2)
		t.eq(gained, 600)
		t.eq(levels, 2)
		t.eq(data.progress.level, 3)
		t.eq(data.progress.xp, 50)
		t.eq(data.progress.skillPoints, 2)

		-- Đẩy lên cấp tối đa (30)
		Progression.addXp(data.progress, 999999)
		t.eq(data.progress.level, Config.maxLevel)
		t.eq(data.progress.xp, 0)
		t.eq(data.progress.skillPoints, Config.maxLevel - 1)

		-- Đã max level thì không cộng thêm
		local extra, extraLv = Progression.addXp(data.progress, 500)
		t.eq(extra, 0)
		t.eq(extraLv, 0)
	end)

	t.test("cộng điểm kiểm đúng điều kiện nút cha, bậc tối đa và điểm còn lại", function()
		local data = Profile.template()
		data.progress.skillPoints = 4

		-- Chưa mở combat_1 thì không cộng được combat_2
		local okLock, errLock = Progression.allocate(data.progress, "combat_2")
		t.eq(okLock, false)
		t.eq(errLock, "skills.err.prereq")

		-- Mở combat_1 (1 điểm) -> mở được combat_2
		local ok1 = Progression.allocate(data.progress, "combat_1")
		t.eq(ok1, true)
		local ok2 = Progression.allocate(data.progress, "combat_2")
		t.eq(ok2, true)
		t.eq(Progression.branchSpent(data.progress, "combat"), 2)
		t.eq(data.progress.skillPoints, 2)

		-- Nâng combat_1 tới max (3) rồi thử cộng thêm
		t.eq(Progression.allocate(data.progress, "combat_1"), true)
		t.eq(Progression.allocate(data.progress, "combat_1"), true)
		t.eq(Progression.rankOf(data.progress, "combat_1"), 3)
		data.progress.skillPoints = 1
		local okMax, errMax = Progression.allocate(data.progress, "combat_1")
		t.eq(okMax, false)
		t.eq(errMax, "skills.err.max_rank")
	end)

	t.test("respec kiểm tiền, trừ tiền qua Transaction.run và hoàn toàn bộ điểm", function()
		local data = Profile.template()
		data.progress.skillPoints = 3
		Progression.allocate(data.progress, "combat_1")
		Progression.allocate(data.progress, "survival_1")
		t.eq(Progression.respecCost(data.progress), 400)

		-- Không đủ tiền
		data.money = 300
		local canPoor, errPoor = Progression.canRespec(data.progress, data.money)
		t.eq(canPoor, false)
		t.eq(errPoor, "skills.err.not_enough_money")

		-- Đủ tiền -> trừ tiền qua Transaction.run
		data.money = 1000
		local cost = Progression.respecCost(data.progress)
		local refunded = 0
		local outcome = Transaction.run({
			reason = "skills_respec",
			places = {},
			wallet = data,
			apply = function(tx)
				data.money -= cost
				tx:money(-cost, "respec")
				refunded = Progression.applyRespec(data.progress)
				return true
			end,
			validate = function()
				return {}
			end,
			now = 1,
		})
		t.eq(outcome, "ok")
		t.eq(refunded, 2)
		t.eq(data.money, 600)
		t.eq(data.progress.skillPoints, 3)
		t.eq(Progression.spentPoints(data.progress), 0)
	end)

	t.test("3 bậc Sách XP tồn tại, cất được ô an toàn và tiêu thụ được trong balo", function()
		local inv = Inventory.new()
		for _, id in Config.xpBookOrder do
			local def = Items.byId[id]
			t.eq(def ~= nil, true, id)
			if def then
				t.eq(Inventory.safeAllows(def), true, id)
				local stack = Inventory.newStack(def, 1)
				Inventory.insert(inv, Items.byId, 16, stack)
			end
		end
		local books = Progression.countBooksInBag(inv)
		t.eq(#books, 3)
		t.eq(books[1].id, "item_xp_book_small")
		t.eq(books[1].xp, 150)
		t.eq(books[2].id, "item_xp_book_medium")
		t.eq(books[2].xp, 500)
		t.eq(books[3].id, "item_xp_book_large")
		t.eq(books[3].xp, 1500)

		local cell = Progression.findBookInBag(inv, "item_xp_book_medium")
		t.eq(cell ~= nil, true)
	end)

	t.test(
		"kinh nghiệm dự phòng khi hạ địch khớp bảng thưởng của kẻ địch (thiết kế GD5: thường 40, Trùm 250)",
		function()
			t.eq(Config.raidXp.killEnemy, EnemyConfig.rewardXp.normal)
			t.eq(Config.raidXp.killBoss, EnemyConfig.rewardXp.boss)
			t.eq(Config.raidXp.killBoss, 250)
		end
	)
end
