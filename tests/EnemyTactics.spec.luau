--!strict
-- Kiểm logic thuần cho khung cơ chế Kẻ địch GĐ5.1 (CX-024):
--   * 6 kiểu địch (3 Lính, 3 Quái) + vỏ thân vĩnh viễn + khung chờ Trùm.
--   * Phát hiện (? / !), thanh máu 5s, tương tác Lính–Quái hạn chế (đánh xong rồi vòng sau ưu tiên người chơi).
--   * Chia vai bọc sườn 45°–75° khi >= 2 lính, tìm vật nấp, phản ứng khói / lửa / lựu đạn, húc thẳng của Heo.

local CombatConfig = require("../src/Shared/Config/Combat")
local Config = require("../src/Shared/Config/Enemies")
local Enemies = require("../src/Shared/Data/Enemies")
local LootTables = require("../src/Shared/Data/LootTables")
local Strings = require("../src/Shared/Localization/Strings")
local Armor = require("../src/Shared/Core/Armor")
local CombatMath = require("../src/Shared/Core/CombatMath")
local EnemyTactics = require("../src/Shared/Systems/EnemyTactics")

return function(t)
	t.test(
		"đủ 3 kiểu Lính (GĐ5.1) và 5 con Quái (GĐ5.6), đủ tên en/vi và bảng loot tồn tại",
		function()
			local soldiers, monsters = 0, 0
			for _, def in Enemies.byId do
				t.ok(Strings[def.nameKey] ~= nil, `thiếu chuỗi {def.nameKey}`)
				t.ok(LootTables.byId[def.loot] ~= nil, `thiếu bảng loot {def.loot}`)
				if def.kind == "soldier" then
					soldiers += 1
				else
					monsters += 1
				end
			end
			t.eq(soldiers, 3)
			t.eq(monsters, 5)
			t.ok(LootTables.byId.loot_boss_corpse ~= nil)
		end
	)

	t.test(
		"trạng thái dấu trên đầu: nhìn thấy là !, nghe/tìm là ?, thanh máu hiện 5s sau trúng",
		function()
			t.eq(EnemyTactics.alertOf("combat"), "alerted")
			t.eq(EnemyTactics.alertOf("investigate"), "suspicious")
			t.eq(EnemyTactics.alertOf("idle"), "idle")
			t.eq(EnemyTactics.alertOf("return"), "idle")

			t.eq(EnemyTactics.showHealthBar(10, nil, 5), false)
			t.eq(EnemyTactics.showHealthBar(10, 7, 5), true)
			t.eq(EnemyTactics.showHealthBar(15, 10, 5), true)
			t.eq(EnemyTactics.showHealthBar(15.1, 10, 5), false)
		end
	)

	t.test(
		"Lính–Quái đánh nhau hạn chế (CX-024): đánh xong trận dở, vòng sau ưu tiên người chơi",
		function()
			-- Cùng phe địch không làm hại nhau; khác phe (soldier vs monster) đánh được nhau trong trận
			t.eq(CombatMath.canDamage("raid", false, "enemy", "enemy", "soldier", "soldier"), false)
			t.eq(CombatMath.canDamage("raid", false, "enemy", "enemy", "monster", "monster"), false)
			t.eq(CombatMath.canDamage("raid", false, "enemy", "enemy", "soldier", "monster"), true)
			t.eq(CombatMath.canDamage("raid", false, "enemy", "enemy", "monster", "soldier"), true)
			t.eq(CombatMath.canDamage("base", false, "enemy", "enemy", "soldier", "monster"), false)

			-- Đang đánh nhau dở với phe khác còn sống -> giữ mục tiêu đó đánh cho xong
			t.eq(EnemyTactics.shouldFinishCurrentDuel(true, true, true, true), true)
			t.eq(EnemyTactics.shouldFinishCurrentDuel(true, false, true, true), false)

			-- Chọn mục tiêu mới: luôn ưu tiên người chơi dù quái đứng gần hơn
			local pick1 = EnemyTactics.pickTarget({
				{ id = "monster_near", dist = 10, isPlayer = false },
				{ id = "player_far", dist = 40, isPlayer = true },
			}, Config.factionAggroRange)
			t.eq(pick1 and pick1.id, "player_far")

			-- Không có người chơi: chỉ đánh phe khác trong factionAggroRange (22 stud)
			local pick2 = EnemyTactics.pickTarget({
				{ id = "monster_far", dist = 35, isPlayer = false },
				{ id = "monster_close", dist = 18, isPlayer = false },
			}, Config.factionAggroRange)
			t.eq(pick2 and pick2.id, "monster_close")

			local pickNone = EnemyTactics.pickTarget({
				{ id = "monster_far", dist = 35, isPlayer = false },
			}, Config.factionAggroRange)
			t.eq(pickNone, nil)
		end
	)

	t.test("vỏ thân Quái vĩnh viễn giảm sát thương thân, trúng đầu xuyên 100%", function()
		local boar = Enemies.byId.enemy_monster_boar
		t.eq(boar.shellTier, 2)
		-- Đạn cấp 1 bắn vào thân vỏ cấp 2 bị giảm sát thương; bắn vào đầu (không có vỏ) xuyên 100% + x1.5 headshot
		local bodyHit = Armor.resolve(
			30,
			1,
			{ tier = boar.shellTier :: number, durability = 1000 },
			false,
			CombatConfig.headshotMul,
			CombatConfig.armor
		)
		local headHit = Armor.resolve(30, 1, nil, true, CombatConfig.headshotMul, CombatConfig.armor)
		t.ok(bodyHit.damage < 30, "vỏ thân phải giảm sát thương đạn thấp cấp")
		t.eq(headHit.damage, 45)
		t.eq(headHit.penetrated, true)
	end)

	t.test(
		"chia vai nhóm Lính (bọc sườn 45°–75° khi >= 2 lính) và phản ứng khói / lửa / lựu đạn",
		function()
			t.eq(EnemyTactics.assignSquadRole("scout", 1, 0), "cover")
			t.eq(EnemyTactics.assignSquadRole("scout", 2, 0), "flank")
			t.eq(EnemyTactics.assignSquadRole("heavy", 3, 0), "cover")
			t.eq(EnemyTactics.assignSquadRole("rifleman", 3, 1), "cover")

			local fx, fz = EnemyTactics.flankPoint(0, 20, 0, 0, 1, 60, 20)
			local dist = math.sqrt(fx * fx + fz * fz)
			t.ok(math.abs(dist - 20) < 0.01)

			-- Màn khói chặn tia nhìn đi qua tâm cầu, không chặn tia bên ngoài
			t.eq(EnemyTactics.segmentIntersectsSphere(0, 2, 0, 0, 2, 30, 0, 2, 15, 6), true)
			t.eq(EnemyTactics.segmentIntersectsSphere(0, 2, 0, 0, 2, 30, 20, 2, 15, 6), false)

			-- Tản chạy ra ngoài bán kính vùng lửa / lựu đạn
			local ex, ez = EnemyTactics.escapePoint(3, 0, 0, 0, 13)
			t.ok(math.abs(ex - 13) < 0.01 and math.abs(ez) < 0.01)

			-- Heo bọc giáp lao húc ở 12–18 stud và hồi chiêu
			t.eq(EnemyTactics.canCharge(15, 12, 18, 10, 0, 6), true)
			t.eq(EnemyTactics.canCharge(8, 12, 18, 10, 0, 6), false)
			t.eq(EnemyTactics.canCharge(15, 12, 18, 10, 7, 6), false)

			-- 3 tầng XP thưởng TẠM
			t.eq(EnemyTactics.rewardXp("normal", Config.rewardXp), 40)
			t.eq(EnemyTactics.rewardXp("elite", Config.rewardXp), 90)
			t.eq(EnemyTactics.rewardXp("boss", Config.rewardXp), 250)
		end
	)
end
