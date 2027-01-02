--!strict
-- Nhãn và hệ số cộng dồn (docs/kien-truc.md nguyên lý 4, phiếu GĐ0.7 đợt 1). Logic thuần, test bằng Lune.
-- Một "hiệu ứng" (chảy máu, giáp nặng, ống tăng lực, bậc cân nặng, phụ kiện súng...) mang cùng lúc nhiều nhãn và nhiều
-- hệ số, có thể có hạn. Nhiều hiệu ứng tồn tại song song; chỉ số cuối luôn tính lại từ gốc nên thứ tự gắn không đổi kết quả:
--   giá trị = kẹp((gốc + tổng cộng thẳng) × (1 + tổng phần trăm) × tích các hệ số nhân riêng, nhỏ nhất, lớn nhất)
--   * "add"     cộng thẳng vào gốc (+10 máu tối đa)
--   * "percent" phần trăm cộng dồn với nhau: 0.3 là +30%, hai cái +30% thành +60%
--   * "mul"     nhân riêng, không cộng dồn: hai cái 0.8 thành 0.64
-- Hiệu ứng cùng `id` thay nhau, không chồng: gắn lại là làm mới.

export type Kind = "add" | "percent" | "mul"

export type Mod = { stat: string, kind: Kind, value: number }

export type Effect = {
	id: string,
	tags: { string }?,
	mods: { Mod }?,
	expiresAt: number?, -- thời điểm hết hạn; nil là còn tới khi gỡ
}

export type Set = { effects: { [string]: Effect } }

export type Breakdown = { add: number, percent: number, mul: number }

local Modifiers = {}

function Modifiers.new(): Set
	return { effects = {} }
end

-- Công thức chuẩn. `min`, `max` bỏ trống là không kẹp phía đó.
function Modifiers.compute(base: number, parts: Breakdown, min: number?, max: number?): number
	local value = (base + parts.add) * (1 + parts.percent) * parts.mul
	if min ~= nil and value < min then
		value = min
	end
	if max ~= nil and value > max then
		value = max
	end
	return value
end

-- Gắn một hiệu ứng, hoặc thay hiệu ứng cùng id.
function Modifiers.apply(set: Set, effect: Effect)
	set.effects[effect.id] = effect
end

-- Gỡ một hiệu ứng. Trả về true nếu nó đang có.
function Modifiers.remove(set: Set, id: string): boolean
	if set.effects[id] == nil then
		return false
	end
	set.effects[id] = nil
	return true
end

function Modifiers.has(set: Set, id: string): boolean
	return set.effects[id] ~= nil
end

-- Gỡ mọi hiệu ứng đã hết hạn tại thời điểm `now`. Trả về id đã gỡ, xếp theo tên.
function Modifiers.expire(set: Set, now: number): { string }
	local removed: { string } = {}
	for id, effect in set.effects do
		if effect.expiresAt ~= nil and effect.expiresAt <= now then
			table.insert(removed, id)
		end
	end
	for _, id in removed do
		set.effects[id] = nil
	end
	table.sort(removed)
	return removed
end

-- Có hiệu ứng nào đang mang nhãn này không.
function Modifiers.hasTag(set: Set, tag: string): boolean
	for _, effect in set.effects do
		if effect.tags and table.find(effect.tags, tag) then
			return true
		end
	end
	return false
end

-- Mọi nhãn đang có, không trùng, xếp theo tên.
function Modifiers.tags(set: Set): { string }
	local seen: { [string]: boolean } = {}
	local out: { string } = {}
	for _, effect in set.effects do
		local tags = effect.tags
		if tags then
			for _, tag in tags do
				if not seen[tag] then
					seen[tag] = true
					table.insert(out, tag)
				end
			end
		end
	end
	table.sort(out)
	return out
end

-- Tổng ba phần của một chỉ số. Duyệt theo id để tích số thực luôn ra cùng một kết quả.
function Modifiers.breakdown(set: Set, stat: string): Breakdown
	local ids: { string } = {}
	for id in set.effects do
		table.insert(ids, id)
	end
	table.sort(ids)
	local parts: Breakdown = { add = 0, percent = 0, mul = 1 }
	for _, id in ids do
		local mods = set.effects[id].mods
		if mods then
			for _, mod in mods do
				if mod.stat == stat then
					if mod.kind == "add" then
						parts.add += mod.value
					elseif mod.kind == "percent" then
						parts.percent += mod.value
					else
						parts.mul *= mod.value
					end
				end
			end
		end
	end
	return parts
end

-- Giá trị thực của một chỉ số, tính lại từ gốc.
function Modifiers.value(set: Set, stat: string, base: number, min: number?, max: number?): number
	return Modifiers.compute(base, Modifiers.breakdown(set, stat), min, max)
end

return Modifiers
