--!strict
-- Cấp hòm theo mức độ của trận (Tuán chốt 01/01/2027, cụ thể hóa D-140 và bản yêu cầu đặt hòm 25/12).
--   * Một map dùng chung chỗ hòm cho mọi mức. Mỗi mức có `shift`: mọi hòm được cộng chừng đó cấp.
--     Hồ Marlow: Dễ 1, 2, 3; Thường 2, 3, 4; Khó 3, 4, 5.
--   * Điểm trúng hòm xịn (Layout.topCrates, RaidPlan.pickTopCrates) cũng cộng `shift`: Dễ 4, Thường 5, Khó 6.
--   * `peak`: số điểm trúng mỗi trận được thêm một cấp nữa. Thường: đúng một hòm cấp 6; Khó: đúng một hòm cấp 7.
--   * Mẫu hòm (Config/CrateLooks) đổi theo cấp mới: mỗi cấp có ba mẫu, mẫu thứ mấy của cấp cũ thì lấy mẫu thứ ấy
--     của cấp mới, để một khu vẫn có đủ ba kiểu hòm.
-- Logic thuần, test bằng Lune (tests/CrateTiers.spec.luau). MapService gọi khi dựng trận.

local CrateLooks = require("../Config/CrateLooks")

local CrateTiers = {}

export type Rule = { shift: number, peak: number }
type RandInt = (min: number, max: number) -> number
-- Phần của một hòm đặt theo tọa độ (RaidLayout.Crate) mà tệp này đọc.
type Crate = { tier: number?, look: string?, top: number?, topLook: string? }

CrateTiers.MAX = 7

local NONE: Rule = table.freeze({ shift = 0, peak = 0 })

-- Tên mẫu của từng cấp, xếp theo tên để thứ tự không đổi giữa các lần chạy.
local byTier: { [number]: { string } } = {}
for name, look in CrateLooks do
	local list = byTier[look.tier]
	if list == nil then
		list = {}
		byTier[look.tier] = list
	end
	table.insert(list, name)
end
for _, list in byTier do
	table.sort(list)
end

-- Luật của `level` trong bảng của map. Map không có bảng, hay không ghi mức đó: không nâng cấp nào.
function CrateTiers.rule(levels: { [string]: Rule }?, level: string?): Rule
	return if levels and level and levels[level] then levels[level] else NONE
end

function CrateTiers.shifted(tier: number?, rule: Rule): number?
	if tier == nil then
		return nil
	end
	return math.min(tier + rule.shift, CrateTiers.MAX)
end

-- Mẫu của cấp `tier` ứng với mẫu `look`. nil: không có mẫu (hòm là khối xám).
function CrateTiers.look(look: string?, tier: number): string?
	local shape = if look then CrateLooks[look] else nil
	local to = byTier[tier]
	if look == nil or shape == nil or to == nil then
		return nil
	end
	if shape.tier == tier then
		return look
	end
	local at = table.find(byTier[shape.tier], look) or 1
	return to[(at - 1) % #to + 1]
end

-- Các điểm trúng được thêm một cấp. Duyệt hòm theo thứ tự điểm địch để cùng hạt giống ra cùng kết quả.
function CrateTiers.pickPeak<T>(
	sites: { { crates: { T }? } },
	present: { number },
	hits: { [T]: boolean },
	count: number,
	randInt: RandInt
): { [T]: boolean }
	local pool: { T } = {}
	for _, index in present do
		local crates: { T } = sites[index].crates or {}
		for _, crate in crates do
			if hits[crate] then
				table.insert(pool, crate)
			end
		end
	end
	local picked: { [T]: boolean } = {}
	for _ = 1, math.min(count, #pool) do
		picked[table.remove(pool, randInt(1, #pool)) :: T] = true
	end
	return picked
end

-- Cấp và mẫu cuối cùng của một hòm trong trận. `topTier`: cấp hòm xịn của map ở mức Dễ (Layout.topCrates.tier).
function CrateTiers.resolve(crate: Crate, rule: Rule, topTier: number?, hit: boolean, peak: boolean): (number?, string?)
	local tier: number?
	local look: string?
	if hit and topTier then
		tier = math.min(topTier + rule.shift + (if peak then 1 else 0), CrateTiers.MAX)
		look = crate.topLook
	else
		tier = CrateTiers.shifted(crate.tier, rule)
		look = crate.look
	end
	if tier == nil then
		return nil, look
	end
	return tier, CrateTiers.look(look, tier) or look
end

return CrateTiers
