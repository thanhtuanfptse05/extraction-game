--!strict
-- Kiểm thử logic thuần Giao dịch ở Quán rượu GĐ4.6 (D-015, D-062, D-070 K2, CX-022).
local InventoryConfig = require("../src/Shared/Config/Inventory")
local TradeConfig = require("../src/Shared/Config/Trade")
local Items = require("../src/Shared/Data/Items")
local Inventory = require("../src/Shared/Util/Inventory")
local Profile = require("../src/Shared/Util/Profile")
local Trade = require("../src/Shared/Util/Trade")
local Transaction = require("../src/Shared/Util/Transaction")

local function makePlayer(money: number)
	local data = Profile.template()
	data.money = money
	local inv = Inventory.new()
	return data, inv
end

return function(t)
	t.test("09.03: hủy sau khi đã chuyển đồ phải trả lại hai ví và hai khay", function()
		local da, ia = makePlayer(1000)
		local db, ib = makePlayer(1000)
		local a, b = Trade.newSide(), Trade.newSide()
		a.cash, b.cash = 75, 70
		local sa = Inventory.newStack(Items.byId.med_ct4, 1)
		local sb = Inventory.newStack(Items.byId.med_ct4, 1)
		table.insert(a.items, sa)
		table.insert(b.items, sb)
		local result = Transaction.run({
			reason = "abort trade",
			wallet = da,
			partnerWallet = db,
			places = {
				{ name = "A", kind = "inventory", ref = ia },
				{ name = "B", kind = "inventory", ref = ib },
				{ name = "a", kind = "stacks", ref = a.items },
				{ name = "b", kind = "stacks", ref = b.items },
			},
			apply = function(tx)
				assert(Trade.transferItems(tx, ia, da.mailbox, da, a, ib, db.mailbox, db, b))
				assert(da.money ~= 1000 and db.money ~= 1000, "cả hai ví phải đổi trong giao dịch")
				return false, "cancel"
			end,
		})
		t.eq(result, "aborted")
		t.eq(da.money, 1000)
		t.eq(db.money, 1000)
		t.eq(a.items[1].uid, sa.uid)
		t.eq(b.items[1].uid, sb.uid)
		t.eq(next(ia.cells), nil)
		t.eq(next(ib.cells), nil)
	end)

	t.test("09.02: chênh lệch sát 30% theo cả hai chiều, không nới ngưỡng với ví lớn", function()
		for _, total in { 10000, 2000000000 } do
			for offset = -1, 1 do
				local other = total / 10 * 7 + offset
				for _, swap in { false, true } do
					local a, b = Trade.newSide(), Trade.newSide()
					a.cash = if swap then other else total
					b.cash = if swap then total else other
					local e = Trade.evaluate(a, b, total * 2, total * 2)
					t.eq(e.ok, offset >= 0)
					t.eq(e.reason, if offset < 0 then "diff" else nil)
				end
			end
		end
	end)

	t.test("09.01: thay tiền hoặc rút món xóa cả hai xác nhận, hoàn đúng UID và độ bền", function()
		local data, inv = makePlayer(2000)
		local a, b = Trade.newSide(), Trade.newSide()
		local med = Inventory.newStack(Items.byId.med_ct4, 1)
		med.durability = 23
		inv.cells[1] = med
		t.ok(Trade.addFromBag(inv, a, b, med.uid))
		a.ready, b.ready = true, true
		t.ok(Trade.setCash(a, b, data.money, 10))
		t.eq(a.ready, false)
		t.eq(b.ready, false)
		t.eq(Trade.setCash(a, b, data.money, math.huge), false)
		a.ready, b.ready = true, true
		t.ok(Trade.removeItem(inv, data.mailbox, a, b, 1))
		t.eq(a.ready, false)
		t.eq(b.ready, false)
		t.eq(inv.cells[1].uid, med.uid)
		t.eq(inv.cells[1].durability, 23)
		t.eq(#a.items, 0)
	end)

	t.test(
		"chặn đồ mác khóa, đồ nhiệm vụ và cận chiến; cho đặt đồ thường tối đa 8 ô",
		function()
			local _, inv = makePlayer(1000)
			local a = Trade.newSide()
			local b = Trade.newSide()

			local locked = Inventory.newStack(Items.byId.item_gd4_mn28, 1)
			locked.lock = "starter"
			inv.cells[1] = locked
			local okLocked, whyLocked = Trade.addFromBag(inv, a, b, locked.uid)
			t.eq(okLocked, false)
			t.eq(whyLocked, "untradeable")

			local melee = Inventory.newStack(Items.byId.wpn_knife, 1)
			inv.cells[2] = melee
			local okMelee = Trade.addFromBag(inv, a, b, melee.uid)
			t.eq(okMelee, false)

			local normal = Inventory.newStack(Items.byId.item_gd4_mn28, 1)
			inv.cells[3] = normal
			a.ready = true
			b.ready = true
			local okNormal = Trade.addFromBag(inv, a, b, normal.uid)
			t.eq(okNormal, true)
			t.eq(inv.cells[3], nil)
			t.eq(#a.items, 1)
			-- D-070 K2: đổi đồ trên bàn xóa Ready cả hai bên
			t.eq(a.ready, false)
			t.eq(b.ready, false)
		end
	)

	t.test(
		"chênh lệch giá trị ≤ 30% (bỏ tặng 1 chiều) và phí 5% chia đôi tối thiểu 1 tiền",
		function()
			local a = Trade.newSide()
			local b = Trade.newSide()

			-- Tặng 1 chiều (bên B = 0) bị chặn
			a.cash = 1000
			local eEmpty = Trade.evaluate(a, b, 2000, 2000)
			t.eq(eEmpty.ok, false)
			t.eq(eEmpty.reason, "empty")

			-- Lệch 40% (1000 vs 600) > 30% bị chặn
			b.cash = 600
			local eDiff = Trade.evaluate(a, b, 2000, 2000)
			t.eq(eDiff.ok, false)
			t.eq(eDiff.reason, "diff")

			-- Lệch đúng 30% (1000 vs 700) hợp lệ; tổng 1700 -> phí 2,5% mỗi bên = ceil(42.5) = 43
			b.cash = 700
			local eOk = Trade.evaluate(a, b, 2000, 2000)
			t.eq(eOk.ok, true)
			t.eq(eOk.feeEach, 43)

			-- Thiếu tiền trả phí 2,5% bị chặn
			local ePoor = Trade.evaluate(a, b, 1042, 2000)
			t.eq(ePoor.ok, false)
			t.eq(ePoor.reason, "funds_a")

			-- Món quá rẻ: phí tối thiểu 1 tiền mỗi bên
			a.cash = 10
			b.cash = 10
			local eMin = Trade.evaluate(a, b, 50, 50)
			t.eq(eMin.ok, true)
			t.eq(eMin.feeEach, TradeConfig.minFeeEach)
		end
	)

	t.test(
		"chốt giao dịch nguyên tử 2 bên: đổi đồ, trừ phí 5% chia đôi, tràn đồ vào mailbox",
		function()
			local dataA, invA = makePlayer(1000)
			local dataB, invB = makePlayer(1000)
			local sideA = Trade.newSide()
			local sideB = Trade.newSide()

			-- Mỗi bên một MN28, bên B thêm 100 tiền.
			local barA = Inventory.newStack(Items.byId.item_gd4_mn28, 1)
			invA.cells[1] = barA
			t.eq(Trade.addFromBag(invA, sideA, sideB, barA.uid), true)

			local barB = Inventory.newStack(Items.byId.item_gd4_mn28, 1)
			invB.cells[1] = barB
			t.eq(Trade.addFromBag(invB, sideB, sideA, barB.uid), true)
			t.eq(Trade.setCash(sideB, sideA, dataB.money, 100), true)

			-- Lấp đầy balo A để kiểm đồ nhận từ B tràn sang mailboxA
			for i = 1, InventoryConfig.baseCells do
				invA.cells[i] = Inventory.newStack(Items.byId.med_ct4, 1)
			end

			local eval = Trade.evaluate(sideA, sideB, dataA.money, dataB.money)
			t.eq(eval.ok, true)

			local outcome = Transaction.run({
				reason = "tavern_trade",
				places = {
					{ name = "bodyA", kind = "inventory", ref = invA },
					{ name = "trayA", kind = "stacks", ref = sideA.items },
					{ name = "mailA", kind = "stacks", ref = dataA.mailbox },
					{ name = "bodyB", kind = "inventory", ref = invB },
					{ name = "trayB", kind = "stacks", ref = sideB.items },
					{ name = "mailB", kind = "stacks", ref = dataB.mailbox },
				},
				wallet = dataA,
				partnerWallet = dataB,
				apply = function(tx)
					return Trade.transferItems(tx, invA, dataA.mailbox, dataA, sideA, invB, dataB.mailbox, dataB, sideB)
				end,
			})
			t.eq(outcome, "ok")
			-- Đồ bên B tràn sang mailboxA; đồ bên A vào balo B
			t.eq(#dataA.mailbox, 1)
			t.eq(dataA.mailbox[1].uid, barB.uid)
			t.eq(Inventory.countOf(invB, "item_gd4_mn28"), 1)
			-- Tổng tiền hai bên giảm đúng bằng 2 * feeEach (phí 5% chia đôi)
			t.eq(dataA.money + dataB.money, 2000 - 2 * eval.feeEach)
			t.eq(dataA.money, 1000 + 100 - eval.feeEach)
			t.eq(dataB.money, 1000 - 100 - eval.feeEach)
		end
	)

	t.test("hủy giao dịch trả đồ về balo trước rồi tới mailbox", function()
		local dataA, invA = makePlayer(500)
		local sideA = Trade.newSide()
		local sideB = Trade.newSide()
		local watch = Inventory.newStack(Items.byId.item_gd4_mn25, 1)
		invA.cells[1] = watch
		t.eq(Trade.addFromBag(invA, sideA, sideB, watch.uid), true)
		for i = 1, InventoryConfig.baseCells do
			invA.cells[i] = Inventory.newStack(Items.byId.med_ct4, 1)
		end
		Trade.restore(invA, sideA.items, dataA.mailbox)
		t.eq(#sideA.items, 0)
		t.eq(#dataA.mailbox, 1)
		t.eq(dataA.mailbox[1].uid, watch.uid)
	end)
end
