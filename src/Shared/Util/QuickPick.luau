--!strict
-- Nút dùng nhanh trên điện thoại (GĐ2.9, bản vẽ GĐ1.6-9b số 7): chọn "món đang cần nhất" trong các ngăn dùng nhanh.
-- Luật chọn chưa có trong thiết kế: thứ tự và ngưỡng là thông số TẠM trong Config/Touch.quickPick.
--   1. Trạng thái xấu đang có (theo thứ tự server gửi) mà một ngăn có món chữa riêng trạng thái đó.
--   2. Máu dưới lowHealth: món hồi máu.  3. Khát dưới lowThirst: món giải khát.  4. Đói dưới lowHunger: món ăn.
--   Khát, đói: lấy món bù nhiều nhất (chạy thử 23/12: khát mà nút chọn đồ hộp ở ngăn trước, bỏ qua chai nước).
--   Bốn trường hợp trên là "gấp": nút có viền đỏ và chữ việc sẽ làm.
--   5. Không gấp: món hồi máu đầu tiên, không có thì món đầu tiên trong ngăn.
-- Logic thuần, test bằng Lune (tests/QuickPick.spec.luau).

local Types = require("../Contracts/Types")

export type Needs = {
	statuses: { string }, -- trạng thái xấu đang có
	health: number, -- phần máu 0 đến 1
	hunger: number, -- phần thanh đói 0 đến 1 (1 là no)
	thirst: number, -- phần thanh khát 0 đến 1
}

export type Limits = { lowHealth: number, lowThirst: number, lowHunger: number }

-- `slot`: số ngăn (1..). `urgent`: có viền đỏ và chữ. `reason`: "cure" | "heal" | "drink" | "eat" | nil;
-- `status`: trạng thái được chữa khi reason là "cure".
export type Pick = { slot: number, urgent: boolean, reason: string?, status: string? }

local QuickPick = {}

local function useOf(stack: Types.Stack?, defs: { [string]: Types.ItemDef }): Types.ItemUse?
	local def = if stack and stack.count > 0 then defs[stack.id] else nil
	return if def then def.use else nil
end

local function firstWith(
	quick: { [number]: Types.Stack },
	count: number,
	defs: { [string]: Types.ItemDef },
	test: (Types.ItemUse) -> boolean
): number?
	for slot = 1, count do
		local use = useOf(quick[slot], defs)
		if use and test(use) then
			return slot
		end
	end
	return nil
end

-- Ngăn có món bù nhiều nhất; bằng nhau thì ngăn đứng trước.
local function mostWith(
	quick: { [number]: Types.Stack },
	count: number,
	defs: { [string]: Types.ItemDef },
	amount: (Types.ItemUse) -> number
): number?
	local best: number? = nil
	local most = 0
	for slot = 1, count do
		local use = useOf(quick[slot], defs)
		local value = if use then amount(use) else 0
		if value > most then
			best, most = slot, value
		end
	end
	return best
end

-- `quick`: các ngăn (Inventory.quick), `count`: số ngăn đang có. Không có món nào thì nil.
function QuickPick.pick(
	quick: { [number]: Types.Stack },
	count: number,
	defs: { [string]: Types.ItemDef },
	needs: Needs,
	limits: Limits
): Pick?
	for _, status in needs.statuses do
		local slot = firstWith(quick, count, defs, function(use)
			return use.cures ~= nil and table.find(use.cures, status) ~= nil
		end)
		if slot then
			return { slot = slot, urgent = true, reason = "cure", status = status }
		end
	end
	local function heals(use: Types.ItemUse): boolean
		return (use.health or 0) > 0
	end
	if needs.health < limits.lowHealth then
		local slot = firstWith(quick, count, defs, heals)
		if slot then
			return { slot = slot, urgent = true, reason = "heal" }
		end
	end
	if needs.thirst < limits.lowThirst then
		local slot = mostWith(quick, count, defs, function(use)
			return use.thirst or 0
		end)
		if slot then
			return { slot = slot, urgent = true, reason = "drink" }
		end
	end
	if needs.hunger < limits.lowHunger then
		local slot = mostWith(quick, count, defs, function(use)
			return use.hunger or 0
		end)
		if slot then
			return { slot = slot, urgent = true, reason = "eat" }
		end
	end
	local calm = firstWith(quick, count, defs, heals)
	if calm then
		return { slot = calm, urgent = false }
	end
	for slot = 1, count do
		local stack = quick[slot]
		if stack and stack.count > 0 then
			return { slot = slot, urgent = false }
		end
	end
	return nil
end

return table.freeze(QuickPick)
