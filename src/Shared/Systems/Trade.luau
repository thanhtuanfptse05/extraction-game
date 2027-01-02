--!strict
-- Logic thuần Giao dịch ở Quán rượu GĐ4.6 (D-015, D-062, D-065, D-070 K2, CX-022).
-- Không đụng engine Roblox; kiểm thử trực tiếp bằng Lune (tests/Trade.spec.luau).

local InventoryConfig = require("../Config/Inventory")
local TradeConfig = require("../Config/Trade")
local Items = require("../Data/Items")
local Types = require("../Contracts/Types")
local Grid = require("../Core/Grid")
local Inventory = require("../Core/Inventory")
local Shop = require("./Shop")
local Fsm = require("../Core/Fsm")
local Transaction = require("../Core/Transaction")

type Stack = Types.Stack

export type Side = {
	items: { Stack },
	cash: number,
	ready: boolean,
}

export type Evaluation = {
	valueA: number,
	valueB: number,
	totalValue: number,
	diffRatio: number,
	feeEach: number,
	ok: boolean,
	reason: ("empty" | "diff" | "funds_a" | "funds_b")?,
}

local Trade = {}

-- Giai đoạn của một phiên ở bàn trao đổi (docs/kien-truc.md mục 3.4): đang xếp đồ; cả hai đã sẵn sàng và đang đếm
-- ngược; đã đổi xong; đã đóng (có người đứng dậy, rời game, chết, hoặc không chốt được). Ai đổi khay hay bỏ sẵn sàng
-- lúc đang đếm thì về lại xếp đồ.
Trade.phases = Fsm.define({
	name = "Trade",
	initial = "editing",
	transitions = {
		editing = { "countdown", "closed" },
		countdown = { "editing", "done", "closed" },
		done = {},
		closed = {},
	},
})

function Trade.newSide(): Side
	return { items = {}, cash = 0, ready = false }
end

-- Giá trị tính giao dịch của một chồng đồ (giá NPC mua lại có xét độ mòn, hoặc giá tính phí riêng D-062).
-- Trả về 0 nếu món không được phép giao dịch (đồ mác khóa, đồ nhiệm vụ, vũ khí cận chiến...).
function Trade.itemValue(stack: Stack): number
	local def = Items.byId[stack.id]
	if def == nil or stack.lock ~= nil or stack.quest ~= nil or def.kind == "melee" then
		return 0
	end
	local offer = Shop.offer(stack)
	if offer > 0 then
		return offer
	end
	local special = TradeConfig.specialValues[stack.id]
	if special and special > 0 then
		return math.floor(special * stack.count)
	end
	return 0
end

function Trade.canOffer(stack: Stack): boolean
	return Trade.itemValue(stack) > 0
end

function Trade.sideValue(side: Side): number
	local total = math.max(0, math.floor(side.cash))
	for _, stack in side.items do
		total += Trade.itemValue(stack)
	end
	return total
end

-- Đánh giá hợp lệ của hai bên theo CX-022:
--   * Cả hai bên phải có Value > 0 (bỏ tặng không 1 chiều).
--   * Chênh lệch |A - B| / max(A, B) <= 30%.
--   * Phí 5% tổng giá trị chia đôi trừ ví mỗi bên (làm tròn lên, tối thiểu 1 tiền mỗi bên).
function Trade.evaluate(a: Side, b: Side, walletA: number, walletB: number): Evaluation
	local valueA = Trade.sideValue(a)
	local valueB = Trade.sideValue(b)
	local totalValue = valueA + valueB
	local maxVal = math.max(valueA, valueB)
	local diffRatio = if maxVal > 0 then math.abs(valueA - valueB) / maxVal else 1
	local feeEach = if totalValue > 0
		then math.max(TradeConfig.minFeeEach, math.ceil(totalValue * (TradeConfig.feeRate / 2)))
		else 0

	if valueA <= 0 or valueB <= 0 then
		return {
			valueA = valueA,
			valueB = valueB,
			totalValue = totalValue,
			diffRatio = diffRatio,
			feeEach = feeEach,
			ok = false,
			reason = "empty",
		}
	end
	if diffRatio > TradeConfig.maxDiffRatio then
		return {
			valueA = valueA,
			valueB = valueB,
			totalValue = totalValue,
			diffRatio = diffRatio,
			feeEach = feeEach,
			ok = false,
			reason = "diff",
		}
	end
	if walletA < a.cash + feeEach then
		return {
			valueA = valueA,
			valueB = valueB,
			totalValue = totalValue,
			diffRatio = diffRatio,
			feeEach = feeEach,
			ok = false,
			reason = "funds_a",
		}
	end
	if walletB < b.cash + feeEach then
		return {
			valueA = valueA,
			valueB = valueB,
			totalValue = totalValue,
			diffRatio = diffRatio,
			feeEach = feeEach,
			ok = false,
			reason = "funds_b",
		}
	end
	return {
		valueA = valueA,
		valueB = valueB,
		totalValue = totalValue,
		diffRatio = diffRatio,
		feeEach = feeEach,
		ok = true,
		reason = nil,
	}
end

-- Xóa xác nhận của cả hai bên mỗi khi có thay đổi trên bàn (D-070 K2).
function Trade.clearReady(a: Side, b: Side)
	a.ready = false
	b.ready = false
end

-- Khay xếp được hết không: lưới TradeConfig.columns cột, súng lớn 2 ô (D-178). Chỉ cần đếm ô, vì Trade.layout xếp súng lớn
-- trước theo từng cặp ô của hàng nên không bao giờ bị lẻ chỗ.
function Trade.slotsUsed(items: { Stack }): number
	return Grid.used(items :: any, Items.byId)
end

-- Ô neo của từng món trên khay, theo thứ tự trong `items` (súng lớn nằm ngang trước, rồi món 1 ô).
function Trade.layout(items: { Stack }): { number }
	local at: { number } = {}
	local taken: { [number]: boolean } = {}
	for _, big in { true, false } do
		for order, stack in items do
			if Grid.big(Items.byId[stack.id]) == big then
				local index = 1
				while taken[index] or (big and (taken[index + 1] or index % TradeConfig.columns == 0)) do
					index += 1
				end
				at[order] = index
				taken[index] = true
				if big then
					taken[index + 1] = true
				end
			end
		end
	end
	return at
end

-- Đặt một món từ ô Balo lên khay tạm của bên đó.
function Trade.addFromBag(inv: Types.Inventory, side: Side, partner: Side, uid: string): (boolean, string?)
	for index, stack in inv.cells do
		if stack.uid == uid then
			if not Trade.canOffer(stack) then
				return false, "untradeable"
			end
			if Trade.slotsUsed(side.items) + Grid.span(Items.byId[stack.id]) > TradeConfig.maxSlots then
				return false, "full"
			end
			stack.rot = nil
			inv.cells[index] = nil
			table.insert(side.items, stack)
			Trade.clearReady(side, partner)
			return true, nil
		end
	end
	return false, "missing"
end

-- Trả đồ từ khay tạm về Balo trước, phần không vừa chuyển sang Hòm nhận đồ (mailbox).
function Trade.restore(inv: Types.Inventory, items: { Stack }, mailbox: { Stack }, index: number?)
	for i = index or #items, index or 1, -1 do
		local stack = table.remove(items, i)
		if stack then
			local _, placed = Inventory.insert(inv, Items.byId, InventoryConfig.baseCells, stack, false)
			if not placed and stack.count > 0 then
				table.insert(mailbox, stack)
			end
		end
	end
end

-- Gỡ một món khỏi bàn trả về Balo / mailbox và xóa Ready của hai bên.
function Trade.removeItem(inv: Types.Inventory, mailbox: { Stack }, side: Side, partner: Side, index: number): boolean
	if index < 1 or index > #side.items or index ~= math.floor(index) then
		return false
	end
	Trade.restore(inv, side.items, mailbox, index)
	Trade.clearReady(side, partner)
	return true
end

-- Đặt số tiền mặt đưa lên bàn (không âm, không vượt quá ví hiện có).
function Trade.setCash(side: Side, partner: Side, walletMoney: number, amount: number): boolean
	if
		type(amount) ~= "number"
		or amount ~= amount
		or amount == math.huge
		or amount < 0
		or amount ~= math.floor(amount)
	then
		return false
	end
	local clamped = math.min(amount, math.max(0, math.floor(walletMoney)))
	if side.cash == clamped then
		return true
	end
	side.cash = clamped
	Trade.clearReady(side, partner)
	return true
end

-- Chuyển toàn bộ đồ giữa hai bên trong một Transaction.run cùng cả hai ví.
function Trade.transferItems(
	tx: Transaction.Tx,
	invA: Types.Inventory,
	mailboxA: { Stack },
	walletA: Transaction.Wallet,
	sideA: Side,
	invB: Types.Inventory,
	mailboxB: { Stack },
	walletB: Transaction.Wallet,
	sideB: Side
): (boolean, string?)
	local eval = Trade.evaluate(sideA, sideB, walletA.money, walletB.money)
	if not eval.ok then
		return false, eval.reason or "invalid"
	end
	-- Giao đồ bên A cho bên B, bên B cho bên A (balo trước, dư sang mailbox).
	local fromA = table.clone(sideA.items)
	local fromB = table.clone(sideB.items)
	table.clear(sideA.items)
	table.clear(sideB.items)
	for _, stack in fromA do
		local _, placed = Inventory.insert(invB, Items.byId, InventoryConfig.baseCells, stack, false)
		if not placed and stack.count > 0 then
			table.insert(mailboxB, stack)
		end
	end
	for _, stack in fromB do
		local _, placed = Inventory.insert(invA, Items.byId, InventoryConfig.baseCells, stack, false)
		if not placed and stack.count > 0 then
			table.insert(mailboxA, stack)
		end
	end

	local deltaA = sideB.cash - sideA.cash - eval.feeEach
	local deltaB = sideA.cash - sideB.cash - eval.feeEach
	if walletA.money + deltaA < 0 or walletB.money + deltaB < 0 then
		return false, "funds"
	end
	walletA.money += deltaA
	walletB.money += deltaB
	tx:money(deltaA, "tavern_trade", deltaB)
	sideA.cash = 0
	sideB.cash = 0
	sideA.ready = false
	sideB.ready = false
	return true, nil
end

return Trade
