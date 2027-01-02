--!strict
-- Logic thuần GĐ7.3 & GĐ7.4 (D-023, D-029, D-064, CX-026):
--   * Trích toàn bộ món đồ mất khi chết để bỏ vào Xác người chơi và ghi Nhật ký mất đồ PvP (giữ dao & ô an toàn).
--   * Ghi nhật ký mất đồ theo trận PvP và hoàn trả vào Hòm nhận đồ (mailbox) khi kẻ gian lận bị khóa trong cửa sổ
--     7 ngày gần nhất (TẠM), chống hoàn trùng 2 lần bằng cờ `refunded`.

local Inventory = require("../Core/Inventory")
local Raid = require("../Core/Raid")
local Types = require("../Contracts/Types")

local SECONDS_PER_DAY = 86400

local PvpAntiCheat = {}

-- Trích bản sao mọi món sẽ mất khi chết (không sửa `inv`): trang bị trừ KEEP_ON_DEATH, ô balo và ngăn dùng nhanh.
function PvpAntiCheat.extractLostItems(inv: Types.Inventory): { Types.Stack }
	local out: { Types.Stack } = {}
	for slot, stack in inv.equipment do
		if table.find(Raid.KEEP_ON_DEATH, slot) == nil then
			table.insert(out, Inventory.copyStack(stack))
		end
	end
	local cellKeys: { number } = {}
	for index in inv.cells do
		table.insert(cellKeys, index)
	end
	table.sort(cellKeys)
	for _, index in cellKeys do
		table.insert(out, Inventory.copyStack(inv.cells[index]))
	end
	local quickKeys: { number } = {}
	for index in inv.quick do
		table.insert(quickKeys, index)
	end
	table.sort(quickKeys)
	for _, index in quickKeys do
		table.insert(out, Inventory.copyStack(inv.quick[index]))
	end
	return out
end

-- Phần của `stacks` mà đội khác được lục từ hòm xác người chơi (bản sao, không sửa `stacks`). Đồ mang mác khóa
-- không lục được từ xác (D-052) và mất hẳn khi chết (D-082); đạn khóa trong băng của một khẩu súng thường cũng
-- vậy, nên khẩu súng vào hòm với băng rỗng.
function PvpAntiCheat.lootable(stacks: { Types.Stack }): { Types.Stack }
	local out: { Types.Stack } = {}
	for _, stack in stacks do
		if stack.lock == nil then
			local copy = Inventory.copyStack(stack)
			if copy.magLock ~= nil then
				copy.mag = 0
				copy.magAmmo = nil
				copy.magLock = nil
			end
			table.insert(out, copy)
		end
	end
	return out
end

-- Phần của `stacks` ghi vào sổ hoàn đồ. Món nhiệm vụ đã có đường nhận lại ở NPC (D-074): ghi thêm ở đây thì
-- người chơi nhận lại rồi được hoàn, thành hai món.
function PvpAntiCheat.refundable(stacks: { Types.Stack }): { Types.Stack }
	local out: { Types.Stack } = {}
	for _, stack in stacks do
		if stack.lock ~= "quest" then
			table.insert(out, Inventory.copyStack(stack))
		end
	end
	return out
end

-- Ghi một bản ghi mất đồ khi bị người chơi khác hạ trong trận PvP; tự cắt bớt phần quá cũ theo `maxEntries`.
function PvpAntiCheat.recordLoss(
	ledger: { Types.PvpLossRecord },
	record: Types.PvpLossRecord,
	maxEntries: number
): boolean
	if record.victimId == record.killerId or #record.items == 0 then
		return false
	end
	local copied: { Types.Stack } = {}
	for _, stack in record.items do
		table.insert(copied, Inventory.copyStack(stack))
	end
	table.insert(ledger, {
		id = record.id,
		matchId = record.matchId,
		victimId = record.victimId,
		killerId = record.killerId,
		items = copied,
		at = record.at,
		refunded = record.refunded == true,
	})
	while #ledger > math.max(1, maxEntries) do
		table.remove(ledger, 1)
	end
	return true
end

-- Khi kẻ gian lận `cheaterId` bị khóa: gom mọi món mất trong cửa sổ `windowDays` ngày gần nhất (TẠM),
-- đánh dấu `refunded = true` để không bao giờ hoàn trùng lần 2, trả về bảng `{ [victimId]: { Stack } }`.
function PvpAntiCheat.collectRefunds(
	ledger: { Types.PvpLossRecord },
	cheaterId: number,
	now: number,
	windowDays: number
): ({ [number]: { Types.Stack } }, number)
	local refunds: { [number]: { Types.Stack } } = {}
	local recordCount = 0
	local maxAge = math.max(0, windowDays) * SECONDS_PER_DAY
	for _, rec in ledger do
		if rec.killerId == cheaterId and not rec.refunded and (now - rec.at) <= maxAge and rec.at <= now + 60 then
			rec.refunded = true
			recordCount += 1
			local list = refunds[rec.victimId]
			if list == nil then
				list = {}
				refunds[rec.victimId] = list
			end
			for _, stack in rec.items do
				table.insert(list, Inventory.copyStack(stack))
			end
		end
	end
	return refunds, recordCount
end

return PvpAntiCheat
