--!strict
-- Kiểm thử khung cơ chế PvP GĐ7 (CX-026, D-023..D-029, D-056, D-060, D-064, D-073).

local CombatMath = require("../src/Shared/Core/CombatMath")
local Inventory = require("../src/Shared/Core/Inventory")
local PvpAntiCheat = require("../src/Shared/Systems/PvpAntiCheat")
local PvpConfig = require("../src/Shared/Config/Pvp")
local PvpMatch = require("../src/Shared/Systems/PvpMatch")
local PvpQueue = require("../src/Shared/Systems/PvpQueue")
local Raid = require("../src/Shared/Core/Raid")
local Types = require("../src/Shared/Contracts/Types")

return function(t)
	t.test("PvpQueue tách hẳn PC và điện thoại, chặn tổ đội lẫn hai thiết bị", function()
		local pPc, err1 = PvpQueue.resolvePlatform({ "pc", "pc" })
		t.eq(pPc, "pc")
		t.eq(err1, nil)

		local pMob, err2 = PvpQueue.resolvePlatform({ "mobile" })
		t.eq(pMob, "mobile")
		t.eq(err2, nil)

		local mixed, err3 = PvpQueue.resolvePlatform({ "pc", "mobile" })
		t.eq(mixed, nil)
		t.eq(err3, "mixed_platform")
	end)

	t.test(
		"PvpQueue gom solo & tổ đội cùng cụm, mở khi đủ đội hoặc hết giờ chờ (kể cả 1 đội)",
		function()
			local q = PvpQueue.new()
			t.eq(
				PvpQueue.enqueue(q, {
					squadId = "sq_a",
					map = "map08",
					level = "easy",
					platform = "pc",
					members = { 1 },
					queuedAt = 100,
				}),
				true
			)
			t.eq(
				PvpQueue.enqueue(q, {
					squadId = "sq_b",
					map = "map08",
					level = "easy",
					platform = "pc",
					members = { 2, 3 },
					queuedAt = 105,
				}),
				true
			)
			t.eq(
				PvpQueue.enqueue(q, {
					squadId = "sq_mob",
					map = "map08",
					level = "easy",
					platform = "mobile",
					members = { 4 },
					queuedAt = 100,
				}),
				true
			)

			-- Chưa đủ đội (max=2) chưa quá giờ với mobile, nhưng cụm PC đã đủ 2 đội -> mở ngay "full"
			local ready1 = PvpQueue.popReadyMatches(q, 110, function()
				return 2
			end, 45)
			t.eq(#ready1, 1)
			t.eq(ready1[1].platform, "pc")
			t.eq(ready1[1].reason, "full")
			t.eq(#ready1[1].entries, 2)

			-- Cụm mobile chỉ có 1 đội: quá 45s -> mở trận "timeout" với 1 đội (D-023)
			local ready2 = PvpQueue.popReadyMatches(q, 150, function()
				return 4
			end, 45)
			t.eq(#ready2, 1)
			t.eq(ready2[1].platform, "mobile")
			t.eq(ready2[1].reason, "timeout")
			t.eq(#ready2[1].entries, 1)

			-- Hủy hàng chờ xóa sạch khỏi bảng
			PvpQueue.enqueue(q, {
				squadId = "sq_c",
				map = "map08",
				level = "easy",
				platform = "pc",
				members = { 5 },
				queuedAt = 200,
			})
			t.eq(PvpQueue.dequeue(q, "sq_c") ~= nil, true)
			t.eq(PvpQueue.get(q, "sq_c"), nil)
		end
	)

	t.test(
		"CombatMath.canDamage PvP cho bắn đội khác, tắt bắn nhầm đồng đội, giữ nguyên PvE",
		function()
			-- PvE (hoặc thiếu raidMode): người chơi không bắn nhau
			t.eq(CombatMath.canDamage("raid", false, "player", "player"), false)
			t.eq(CombatMath.canDamage("raid", false, "player", "player", nil, nil, "pve", false), false)

			-- PvP: khác tổ đội bắn nhau được; cùng tổ đội tắt hẳn (CX-026)
			t.eq(CombatMath.canDamage("raid", false, "player", "player", nil, nil, "pvp", false), true)
			t.eq(CombatMath.canDamage("raid", false, "player", "player", nil, nil, "pvp", true), false)

			-- Căn cứ và tự bắn luôn bị chặn
			t.eq(CombatMath.canDamage("base", false, "player", "player", nil, nil, "pvp", false), false)
			t.eq(CombatMath.canDamage("raid", true, "player", "player", nil, nil, "pvp", false), false)
		end
	)

	t.test(
		"PvpMatch chia điểm vào/rút riêng không trùng, chặn rút ké và chặn lục xác đồng đội",
		function()
			local spawns = {
				{ x = -100, z = -100, extracts = { 2 } },
				{ x = 100, z = 100, extracts = { 1 } },
				{ x = -100, z = 100 },
			}
			local extracts = {
				{ x = -100, z = -100 },
				{ x = 100, z = 100 },
				{ x = 100, z = -100 },
			}
			local assigned = PvpMatch.assignSpawns({ "sq1", "sq2", "sq3" }, spawns, extracts)
			t.eq(assigned.sq1.spawnIndex ~= assigned.sq2.spawnIndex, true)
			t.eq(assigned.sq2.spawnIndex ~= assigned.sq3.spawnIndex, true)
			t.eq(PvpMatch.canUseExtract(assigned.sq1.extractIndices, 2), true)
			t.eq(PvpMatch.canUseExtract(assigned.sq1.extractIndices, 1), false)

			-- Mã hóa / giải mã chuỗi chỉ số điểm rút gửi qua Attribute
			local encoded = PvpMatch.encodeIndices({ 2, 4 })
			local decoded = PvpMatch.decodeIndices(encoded)
			t.eq(#decoded, 2)
			t.eq(decoded[1], 2)
			t.eq(decoded[2], 4)

			-- Xác người chơi: đồng đội không lục được, đội khác và người đi một mình lục được (D-023)
			t.eq(PvpMatch.canLootCorpse("sq1", "sq1"), false)
			t.eq(PvpMatch.canLootCorpse("sq2", "sq1"), true)
			t.eq(PvpMatch.canLootCorpse("", "sq1"), true)
			t.eq(PvpMatch.canLootCorpse("sq1", ""), true)

			-- Đồng hồ hết giờ
			t.eq(PvpMatch.isExpired(1000, 999), false)
			t.eq(PvpMatch.isExpired(1000, 1000), true)
			t.eq(PvpMatch.isExpired(nil, 1000), false)
		end
	)

	t.test(
		"PvpAntiCheat trích đúng đồ mất khi chết và hoàn đồ trong cửa sổ 7 ngày không hoàn trùng",
		function()
			local inv = Inventory.new()
			inv.equipment.melee = { uid = "u_knife", id = "melee_knife", count = 1 }
			inv.equipment.armor = { uid = "u_armor", id = "armor_t2", count = 1, durability = 80 }
			inv.cells[1] = { uid = "u_gun", id = "gun_m4", count = 1 }
			inv.quick[1] = { uid = "u_med", id = "med_band", count = 2 }
			inv.safe[1] = { uid = "u_safe", id = "loot_gold", count = 1 }

			local lost = PvpAntiCheat.extractLostItems(inv)
			t.eq(#lost, 3, "mất giáp, súng, băng gạc; giữ dao và ô an toàn")
			for _, s in lost do
				t.eq(s.id ~= "melee_knife", true)
				t.eq(s.id ~= "loot_gold", true)
			end

			local ledger: { Types.PvpLossRecord } = {}
			local now = 1_700_000_000
			-- Bản ghi trong cửa sổ 7 ngày -> được hoàn
			t.eq(
				PvpAntiCheat.recordLoss(ledger, {
					id = "r1",
					matchId = "m1",
					victimId = 10,
					killerId = 99,
					items = lost,
					at = now - 2 * 86400,
					refunded = false,
				}, PvpConfig.antiCheatMaxLogEntries),
				true
			)
			-- Bản ghi quá 7 ngày (10 ngày trước) -> không hoàn
			t.eq(
				PvpAntiCheat.recordLoss(ledger, {
					id = "r2",
					matchId = "m2",
					victimId = 10,
					killerId = 99,
					items = lost,
					at = now - 10 * 86400,
					refunded = false,
				}, PvpConfig.antiCheatMaxLogEntries),
				true
			)

			local refunds1, count1 = PvpAntiCheat.collectRefunds(ledger, 99, now, PvpConfig.antiCheatRefundWindowDays)
			t.eq(count1, 1)
			t.eq(refunds1[10] ~= nil and #refunds1[10] == 3, true)

			-- Gọi lần 2 không bao giờ hoàn trùng
			local refunds2, count2 = PvpAntiCheat.collectRefunds(ledger, 99, now, PvpConfig.antiCheatRefundWindowDays)
			t.eq(count2, 0)
			t.eq(refunds2[10], nil)

			-- RaidSummary ghi riêng pvpKills (D-056)
			local sum = Raid.summary("extracted", 4, 300, 1500, 2)
			t.eq(sum.kills, 4)
			t.eq(sum.pvpKills, 2)
		end
	)
	t.test("Marlow không chia sẻ lối rút ở 4 đội và giữ gán cũ", function()
		for _, layout in { require("../src/Shared/Config/Map08Sites"), require("../src/Shared/Config/Map08NewSites") } do
			for seed = 1, 50 do
				local assigned = PvpMatch.assignSpawns(
					{ "a", "b", "c", "d" },
					layout.spawns,
					layout.extracts,
					function(_, n)
						return (seed % n) + 1
					end
				)
				local seen = {}
				for _, id in { "a", "b", "c", "d" } do
					local ex = assigned[id].extractIndices[1]
					t.eq(seen[ex], nil)
					seen[ex] = true
				end
			end
		end
	end)

	t.test(
		"P2: hòm xác người chơi ở PvP không chứa đồ mác khóa; đạn khóa trong băng của súng thường cũng không theo súng (D-052, D-082)",
		function()
			local inv = Inventory.new()
			inv.equipment.armor = { uid = "u_armor", id = "armor_t2", count = 1, durability = 80 }
			inv.equipment.primary = { uid = "u_starter_gun", id = "gun_m4", count = 1, lock = "starter" }
			inv.cells[1] = { uid = "u_quest", id = "item_quest_beacon", count = 1, lock = "quest", quest = "q_x" }
			inv.cells[2] =
				{ uid = "u_gun", id = "gun_m4", count = 1, mag = 20, magAmmo = "ammo_rifle_t1", magLock = "starter" }
			inv.cells[3] = { uid = "u_gun2", id = "gun_m4", count = 1, mag = 12, magAmmo = "ammo_rifle_t2" }
			inv.quick[1] = { uid = "u_med", id = "med_band", count = 2 }

			local lost = PvpAntiCheat.extractLostItems(inv)
			t.eq(#lost, 6, "mọi món mất đều được trích, kể cả đồ khóa")

			local corpse = PvpAntiCheat.lootable(lost)
			local byUid: { [string]: Types.Stack } = {}
			for _, stack in corpse do
				byUid[stack.uid] = stack
				t.eq(stack.lock, nil, "hòm xác không được có món mác khóa")
				t.eq(stack.magLock, nil, "hòm xác không được có đạn khóa trong băng")
			end
			t.eq(#corpse, 4, "giáp, hai khẩu súng thường và băng gạc")
			t.eq(byUid.u_starter_gun, nil)
			t.eq(byUid.u_quest, nil)
			t.eq(byUid.u_gun.mag, 0, "đạn khóa trong băng mất hẳn, súng vẫn lục được")
			t.eq(byUid.u_gun.magAmmo, nil)
			t.eq(byUid.u_gun2.mag, 12, "đạn thường trong băng theo súng")
			t.eq(byUid.u_gun2.magAmmo, "ammo_rifle_t2")
			-- Bản trích gốc không bị sửa.
			t.eq(lost[1].uid ~= nil, true)
			for _, stack in lost do
				if stack.uid == "u_gun" then
					t.eq(stack.mag, 20)
					t.eq(stack.magLock, "starter")
				end
			end

			-- Sổ hoàn đồ: không ghi món nhiệm vụ (nhận lại ở NPC, D-074), để không hoàn thành hai món.
			local refundable = PvpAntiCheat.refundable(lost)
			t.eq(#refundable, 5)
			for _, stack in refundable do
				t.eq(stack.lock ~= "quest", true)
			end
		end
	)
end
