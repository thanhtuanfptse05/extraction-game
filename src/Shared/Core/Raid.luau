--!strict
-- Logic thuần của rút, chết, tổng kết (bản giao phần 6, D-010; kế hoạch A7). Test bằng Lune.
--   * Đứng trong vòng rút đủ thời gian thì rút; ra khỏi vòng thì đếm lại từ đầu.
--   * Chết: mất hết đồ trừ vũ khí cận chiến (ô melee) và đồ trong ô an toàn (D-010, D-012).
--   * Tổng kết: số địch đã hạ, giá trị đồ kiếm thêm so với lúc vào trận (chết thì 0), thời gian trận.
--     Đồ mang vào trận không tính (Tuán chọn 16/12).

local Inventory = require("./Inventory")
local RaidLayout = require("./RaidLayout")
local Types = require("../Contracts/Types")

export type Point = { x: number, z: number }

local Raid = {}

-- Ô trang bị còn giữ khi chết (D-010: mất hết trừ dao).
Raid.KEEP_ON_DEATH = { "melee" }

-- Vị trí (x, z) có nằm trong vòng rút nào không. Trả về số thứ tự vòng, hoặc nil.
function Raid.insideAny(x: number, z: number, points: { RaidLayout.Extract }, radius: number): number?
	for index, p in points do
		local dx, dz = x - p.x, z - p.z
		if dx * dx + dz * dz <= radius * radius then
			return index
		end
	end
	return nil
end

-- Một nhịp đếm rút. `waited` là số giây đã đứng trong vòng (nil = đang ngoài vòng).
-- Trả về số giây mới (nil khi ra khỏi vòng) và true khi đã đủ để rút.
function Raid.stepExtract(waited: number?, inside: boolean, dt: number, need: number): (number?, boolean)
	if not inside then
		return nil, false
	end
	local now = (waited or 0) + dt
	return now, now >= need - 1e-6 -- chừa sai số khi cộng dồn số lẻ
end

-- Trích bản sao mọi món sẽ mất khi chết (không sửa `inv`): trang bị trừ KEEP_ON_DEATH, ô balo và ngăn dùng nhanh.
function Raid.lostOnDeath(inv: Types.Inventory): { Types.Stack }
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
function Raid.corpseLoot(stacks: { Types.Stack }): { Types.Stack }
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

-- Chết: bỏ mọi thứ trừ các ô trang bị trong KEEP_ON_DEATH và ô an toàn. Sửa thẳng túi đồ, trả về số món đã mất.
function Raid.loseOnDeath(inv: Types.Inventory): number
	local lost = 0
	for slot in inv.equipment do
		if table.find(Raid.KEEP_ON_DEATH, slot) == nil then
			inv.equipment[slot] = nil
			lost += 1
		end
	end
	for index in inv.cells do
		inv.cells[index] = nil
		lost += 1
	end
	-- Ngăn dùng nhanh chứa đồ thật (D-087 T5): mất như ô balo, kể cả túi đeo ngực (ô trang bị ở trên).
	for index in inv.quick do
		inv.quick[index] = nil
		lost += 1
	end
	return lost
end

-- Giá trị phần chênh lệch so với lúc vào trận: mỗi loại đồ chỉ tính số đang có nhiều hơn lúc vào.
-- Đồ mang vào trận (kể cả đã dùng hết) không cộng, không trừ.
function Raid.gainValue(
	now: { [string]: number },
	start: { [string]: number },
	defs: { [string]: Types.ItemDef }
): number
	local total = 0
	for id, count in now do
		local gained = count - (start[id] or 0)
		local def = defs[id]
		if gained > 0 and def then
			total += def.value * gained
		end
	end
	return total
end

function Raid.summary(
	outcome: "extracted" | "dead",
	kills: number,
	duration: number,
	value: number,
	pvpKills: number?
): Types.RaidSummary
	return {
		outcome = outcome,
		kills = kills,
		pvpKills = if pvpKills and pvpKills > 0 then pvpKills else nil,
		value = if outcome == "extracted" then value else 0,
		duration = math.max(0, math.floor(duration)),
		xp = nil, -- chừa khung kinh nghiệm và cấp
	}
end

-- Tách số giây thành phút và giây để hiện "14:32".
function Raid.clock(seconds: number): (number, number)
	local total = math.max(0, math.floor(seconds))
	return total // 60, total % 60
end

return Raid
