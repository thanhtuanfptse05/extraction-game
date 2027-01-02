--!strict
-- Kiểm thử logic thuần hệ thống nhiệm vụ GĐ4.2 (D-015, D-016, D-052, D-074, CX-020).
local InventoryConfig = require("../src/Shared/Config/Inventory")
local QuestsConfig = require("../src/Shared/Config/Quests")
local Items = require("../src/Shared/Data/Items")
local QuestsData = require("../src/Shared/Data/Quests")
local Strings = require("../src/Shared/Localization/Strings")
local Inventory = require("../src/Shared/Core/Inventory")
local Profile = require("../src/Shared/Core/Profile")
local Quests = require("../src/Shared/Systems/Quests")
local Transaction = require("../src/Shared/Core/Transaction")

local NOW_DAY1 = 1798459200 -- 2026-12-28 12:00:00 UTC (Monday)
local NOW_DAY2 = NOW_DAY1 + 86400 -- 2026-12-29 12:00:00 UTC (Tuesday)
local NOW_WEEK2 = NOW_DAY1 + 7 * 86400 -- 2027-01-04 12:00:00 UTC (Next Monday)

local function makeContext()
	local data = Profile.template()
	local inv = Inventory.new()
	data.chests["chest_1"] = { kind = "room_chest_small", cells = {} }
	return data, inv
end

local function runTx(
	data: Profile.Data,
	inv: any,
	reason: string,
	apply: (tx: Transaction.Tx) -> (boolean, string?)
): (Transaction.Outcome, string?)
	local places: { Transaction.Place } = {
		{ name = "body", kind = "inventory", ref = inv },
		{ name = "mailbox", kind = "stacks", ref = data.mailbox },
	}
	for uid, chest in data.chests do
		table.insert(places, { name = `chest:{uid}`, kind = "stacks", ref = chest.cells })
	end
	local outcome, why = Transaction.run({
		reason = reason,
		places = places,
		wallet = data,
		apply = apply,
		validate = function(place)
			if place.kind == "inventory" then
				return Inventory.validate(place.ref, Items.byId, InventoryConfig.baseCells, InventoryConfig.safeCells)
			end
			return {}
		end,
	})
	return outcome, why
end

return function(t)
	t.test(
		"dữ liệu nhiệm vụ hợp lệ: mã duy nhất, khóa chuỗi en/vi, vật phẩm tồn tại",
		function()
			local seen: { [string]: boolean } = {}
			for _, def in QuestsData.list do
				t.eq(seen[def.id], nil, `trùng mã {def.id}`)
				seen[def.id] = true
				t.eq(QuestsData.byId[def.id], def)
				t.ok(Strings[def.titleKey] ~= nil, `thiếu chuỗi {def.titleKey}`)
				t.ok(Strings[def.descKey] ~= nil, `thiếu chuỗi {def.descKey}`)
				t.ok(#def.objectives > 0, `{def.id} thiếu mục tiêu`)
				for _, obj in def.objectives do
					t.ok(Strings[obj.descKey] ~= nil, `thiếu chuỗi {obj.descKey}`)
					t.ok(obj.target >= 1, `{def.id}/{obj.id}`)
					if obj.itemId then
						t.ok(Items.byId[obj.itemId] ~= nil, `thiếu item {obj.itemId}`)
					end
				end
				if def.questItemGrant then
					t.ok(Items.byId[def.questItemGrant.id] ~= nil, `thiếu questItemGrant {def.questItemGrant.id}`)
				end
				if def.rewards.items then
					for _, item in def.rewards.items do
						t.ok(Items.byId[item.id] ~= nil, `thiếu reward item {item.id}`)
					end
				end
			end
		end
	)

	t.test(
		"chuỗi khởi đầu: nhận, tăng tiến độ, trả nguyên tử, tràn đồ vào hòm nhận đồ",
		function()
			local data, inv = makeContext()
			local q1 = QuestsData.byId.q_start_01
			local q2 = QuestsData.byId.q_start_02
			t.eq(Quests.status(data, q1, NOW_DAY1, inv), "available")
			t.eq(Quests.status(data, q2, NOW_DAY1, inv), "locked")

			-- Nhận q1
			local out = runTx(data, inv, "accept_q1", function(tx)
				return Quests.accept(tx, data, inv, q1, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end)
			t.eq(out, "ok")
			t.eq(Quests.status(data, q1, NOW_DAY1, inv), "active")
			t.eq(data.quests.pinned, "q_start_01")

			-- Hoàn thành mục tiêu base_action
			local updates = Quests.recordProgress(data, "base_action", { action = "claim_starter" })
			t.eq(#updates, 1)
			t.eq(updates[1].ready, true)
			t.eq(Quests.status(data, q1, NOW_DAY1, inv), "ready")

			-- Trả q1: cộng tiền + XP, mở khóa q2, trả lặp lại bị từ chối
			local outClaim = runTx(data, inv, "claim_q1", function(tx)
				return Quests.claim(tx, data, inv, q1, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end)
			t.eq(outClaim, "ok")
			t.eq(data.money, 150)
			t.eq(data.progress.xp, 50)
			t.eq(Quests.status(data, q1, NOW_DAY1, inv), "completed")
			t.eq(Quests.status(data, q2, NOW_DAY1, inv), "available")

			local outDup = runTx(data, inv, "claim_q1_dup", function(tx)
				return Quests.claim(tx, data, inv, q1, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end)
			t.eq(outDup, "aborted")
			t.eq(data.money, 150)

			-- Lấp đầy balo rồi trả q2 (thưởng med_ct4) -> tràn sang mailbox
			for i = 1, InventoryConfig.baseCells do
				inv.cells[i] = Inventory.newStack(Items.byId.med_ct4, 1)
			end
			t.eq(
				runTx(data, inv, "accept_q2", function(tx)
					return Quests.accept(tx, data, inv, q2, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
				end),
				"ok"
			)
			Quests.onRaidExtract(data, {}, {}, "map08", Items.byId)
			t.eq(Quests.status(data, q2, NOW_DAY1, inv), "ready")
			data.progress.xp = 150
			t.eq(
				runTx(data, inv, "claim_q2", function(tx)
					return Quests.claim(tx, data, inv, q2, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
				end),
				"ok"
			)
			t.eq(#data.mailbox, 1)
			t.eq(data.mailbox[1].id, "med_ct4")
			t.eq(data.progress.level, 2)
			t.eq(data.progress.skillPoints, 1)
			t.eq(data.progress.xp, 50)
		end
	)

	t.test(
		"loot_raid chỉ tính đồ nhặt mới trong trận; deliver trừ balo rồi tới rương kho",
		function()
			local data, inv = makeContext()
			data.quests.done.q_start_01 = true
			data.quests.done.q_start_02 = true

			local q3 = QuestsData.byId.q_start_03
			t.eq(
				runTx(data, inv, "accept_q3", function(tx)
					return Quests.accept(tx, data, inv, q3, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
				end),
				"ok"
			)
			-- Mang sẵn 2 sắt vụn từ căn cứ vào trận rồi rút ra không nhặt thêm -> không tính loot_raid
			Quests.onRaidExtract(data, { item_scrap_metal = 2 }, { item_scrap_metal = 2 }, "map08", Items.byId)
			t.eq(Quests.objectiveCount(data, q3, q3.objectives[1], inv), 0)

			-- Nhặt thêm 2 vật liệu trong trận rồi rút -> đạt 2/2
			Quests.onRaidExtract(data, { item_scrap_metal = 2 }, { item_scrap_metal = 4 }, "map08", Items.byId)
			t.eq(Quests.objectiveCount(data, q3, q3.objectives[1], inv), 2)

			Quests.recordProgress(data, "base_action", { action = "stash_item" })
			t.eq(Quests.status(data, q3, NOW_DAY1, inv), "ready")
			t.eq(
				runTx(data, inv, "claim_q3", function(tx)
					return Quests.claim(tx, data, inv, q3, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
				end),
				"ok"
			)

			-- q4: bán 1 món + deliver 2 sắt vụn (1 ở balo, 1 ở rương kho)
			local q4 = QuestsData.byId.q_start_04
			t.eq(
				runTx(data, inv, "accept_q4", function(tx)
					return Quests.accept(tx, data, inv, q4, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
				end),
				"ok"
			)
			inv.cells[1] = Inventory.newStack(Items.byId.item_scrap_metal, 1)
			data.chests["chest_1"].cells["1"] = Inventory.newStack(Items.byId.item_scrap_metal, 1)
			Quests.recordProgress(data, "base_action", { action = "sell_item" })
			t.eq(Quests.status(data, q4, NOW_DAY1, inv), "ready")
			t.eq(
				runTx(data, inv, "claim_q4", function(tx)
					return Quests.claim(tx, data, inv, q4, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
				end),
				"ok"
			)
			t.eq(Quests.countOwned(inv, data.chests, "item_scrap_metal"), 0)
			t.eq(data.quests.unlocks and data.quests.unlocks.traders_and_repeatables, true)
		end
	)

	t.test("quan hệ NPC (GĐ4.1), resetOnDeath và luật đồ nhiệm vụ D-074", function()
		local data, inv = makeContext()
		data.quests.done.q_start_04 = true

		-- 1) Standing NPC Vũ Khí: 1 -> 2
		local qRep = QuestsData.byId.q_sample_weapons_rep
		t.eq(Quests.standing(data, "weapons"), 1)
		t.eq(
			runTx(data, inv, "accept_rep", function(tx)
				return Quests.accept(tx, data, inv, qRep, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		Quests.recordProgress(data, "kill", { enemyKind = "soldier", amount = 3 })
		t.eq(
			runTx(data, inv, "claim_rep", function(tx)
				return Quests.claim(tx, data, inv, qRep, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		t.eq(Quests.standing(data, "weapons"), 2)

		-- 2) resetOnDeath: vào khu nhiệm vụ rồi chết -> tiến độ về 0
		local qZone = QuestsData.byId.q_sample_zone
		t.eq(
			runTx(data, inv, "accept_zone", function(tx)
				return Quests.accept(tx, data, inv, qZone, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		t.eq(Quests.needsQuestZone(data), true)
		Quests.recordProgress(data, "extract", {})
		t.eq(Quests.objectiveCount(data, qZone, qZone.objectives[2], inv), 0)
		Quests.recordProgress(data, "visit_zone", { zoneId = "quest_zone" })
		t.eq(Quests.needsQuestZone(data), false)
		Quests.recordProgress(data, "extract", {})
		t.eq(Quests.objectiveCount(data, qZone, qZone.objectives[2], inv), 1)
		t.eq(Quests.objectiveCount(data, qZone, qZone.objectives[1], inv), 1)
		local reset = Quests.onDeath(data)
		t.eq(#reset, 1)
		t.eq(Quests.objectiveCount(data, qZone, qZone.objectives[1], inv), 0)

		-- 3) D-074 đồ nhiệm vụ NPC giao: nhận -> mang vào -> mất khi chết -> nhận lại miễn phí -> vào khu hoàn thành
		local qItem = QuestsData.byId.q_sample_qitem
		t.eq(
			runTx(data, inv, "accept_qitem", function(tx)
				return Quests.accept(tx, data, inv, qItem, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		t.eq(Quests.hasQuestItem(inv, data.chests, data.mailbox, qItem.id, "item_quest_beacon"), true)
		-- Đang giữ rồi thì không nhận lại lần hai
		t.eq(
			runTx(data, inv, "reclaim_dup", function(tx)
				return Quests.reclaimItem(tx, data, inv, qItem, Items.byId, InventoryConfig.baseCells)
			end),
			"aborted"
		)
		-- Giả lập chết mất đồ trong balo
		table.clear(inv.cells)
		t.eq(Quests.hasQuestItem(inv, data.chests, data.mailbox, qItem.id, "item_quest_beacon"), false)
		-- Không mang đồ vào khu -> không tính
		Quests.recordProgress(data, "quest_item", { zoneId = "quest_zone", inv = inv })
		t.eq(Quests.objectiveCount(data, qItem, qItem.objectives[1], inv), 0)
		-- Ra bảng nhận lại miễn phí
		t.eq(
			runTx(data, inv, "reclaim_ok", function(tx)
				return Quests.reclaimItem(tx, data, inv, qItem, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		t.eq(Quests.hasQuestItem(inv, data.chests, data.mailbox, qItem.id, "item_quest_beacon"), true)
		-- Chỉ tiêu hao một lần khi đã giữ xong.
		t.eq(Quests.canPlace(data, inv), true)
		t.eq(
			runTx(data, inv, "quest_place", function(tx)
				return Quests.placeBeacon(tx, data, inv, "map08_new")
			end),
			"ok"
		)
		t.eq(Quests.canPlace(data, inv), false)
		t.eq(Quests.hasQuestItem(inv, data.chests, data.mailbox, qItem.id, "item_quest_beacon"), false)
		t.eq(runTx(data, inv, "reclaim_after", function(tx)
			return Quests.reclaimItem(tx, data, inv, qItem, Items.byId, InventoryConfig.baseCells)
		end) == "ok", false)
		t.eq(Quests.status(data, qItem, NOW_DAY1, inv), "ready")
		t.eq(
			runTx(data, inv, "claim_qitem", function(tx)
				return Quests.claim(tx, data, inv, qItem, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		-- Trả xong thì đồ nhiệm vụ được thu hồi sạch
		t.eq(Quests.hasQuestItem(inv, data.chests, data.mailbox, qItem.id, "item_quest_beacon"), false)
	end)

	t.test("nhiệm vụ lặp Daily/Weekly reset đúng chu kỳ UTC và cho phép hủy", function()
		local data, inv = makeContext()
		data.quests.done.q_start_04 = true

		local qDaily = QuestsData.byId.q_daily_loot
		local qWeekly = QuestsData.byId.q_weekly_combat
		t.eq(Quests.dayPeriod(NOW_DAY1) ~= Quests.dayPeriod(NOW_DAY2), true)
		t.eq(Quests.weekPeriod(NOW_DAY1), Quests.weekPeriod(NOW_DAY2))
		t.eq(Quests.weekPeriod(NOW_DAY1) ~= Quests.weekPeriod(NOW_WEEK2), true)

		-- Nhận rồi hủy Daily được phép
		t.eq(
			runTx(data, inv, "accept_d", function(tx)
				return Quests.accept(tx, data, inv, qDaily, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		t.eq(
			runTx(data, inv, "abandon_d", function(tx)
				return Quests.abandon(tx, data, inv, qDaily)
			end),
			"ok"
		)
		t.eq(Quests.status(data, qDaily, NOW_DAY1, inv), "available")

		-- Làm xong Daily trong ngày 1 -> cùng ngày 1 bị khóa ("completed"), sang ngày 2 mở lại ("available")
		t.eq(
			runTx(data, inv, "accept_d2", function(tx)
				return Quests.accept(tx, data, inv, qDaily, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		Quests.onRaidExtract(data, {}, { item_scrap_metal = 3 }, "map08", Items.byId)
		t.eq(
			runTx(data, inv, "claim_d2", function(tx)
				return Quests.claim(tx, data, inv, qDaily, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		t.eq(Quests.status(data, qDaily, NOW_DAY1, inv), "completed")
		t.eq(Quests.status(data, qDaily, NOW_DAY2, inv), "available")

		-- Weekly: xong trong tuần 1 -> ngày 2 cùng tuần vẫn completed, tuần 2 mới available
		t.eq(
			runTx(data, inv, "accept_w", function(tx)
				return Quests.accept(tx, data, inv, qWeekly, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		Quests.recordProgress(data, "kill", { amount = 10 })
		Quests.recordProgress(data, "extract", { amount = 2 })
		t.eq(
			runTx(data, inv, "claim_w", function(tx)
				return Quests.claim(tx, data, inv, qWeekly, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		t.eq(Quests.status(data, qWeekly, NOW_DAY2, inv), "completed")
		t.eq(Quests.status(data, qWeekly, NOW_WEEK2, inv), "available")

		-- Chuỗi khởi đầu không hủy được
		local q1 = QuestsData.byId.q_start_01
		t.eq(
			runTx(data, inv, "accept_q1", function(tx)
				return Quests.accept(tx, data, inv, q1, NOW_DAY1, Items.byId, InventoryConfig.baseCells)
			end),
			"ok"
		)
		t.eq(
			runTx(data, inv, "abandon_q1", function(tx)
				return Quests.abandon(tx, data, inv, q1)
			end),
			"aborted"
		)
	end)

	t.test("đồng bộ nhiệm vụ bàn cấp 3 (GĐ4.4) và ghim tối đa 1 nhiệm vụ", function()
		local data, inv = makeContext()
		data.room.stations = {
			bench_med = { level = 2, mission = { r1 = true, r2 = true } },
		}
		local bench = Quests.benchMissions(data)
		t.eq(#bench, 1)
		t.eq(bench[1].kind, "bench_med")
		t.eq(bench[1].done, 2)
		t.eq(bench[1].total, QuestsConfig.benchMissionGoal)

		t.eq(Quests.pin(data, "q_start_01"), false)
		t.eq(
			runTx(data, inv, "accept_q1", function(tx)
				return Quests.accept(
					tx,
					data,
					inv,
					QuestsData.byId.q_start_01,
					NOW_DAY1,
					Items.byId,
					InventoryConfig.baseCells
				)
			end),
			"ok"
		)
		t.eq(Quests.pin(data, "q_start_01"), true)
		t.eq(data.quests.pinned, "q_start_01")
		t.eq(Quests.pin(data, nil), true)
		t.eq(data.quests.pinned, nil)
	end)
end
