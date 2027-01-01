--!strict
-- Logic thuần tính tầm nghe của Tai nghe gắn sẵn trong Mũ (D-114, CX-029). Test bằng Lune.

local Config = require("../Config/Headset")
local Types = require("../Contracts/Types")

local Headset = {}

-- Hệ số tầm nghe của một món mũ. Không đội mũ hoặc không phải `kind == "helmet"` trả về 1.0.
-- Theo CX-029 A2: mũ mòn về 0 độ bền vẫn giữ nguyên tác dụng tai nghe.
function Headset.multiplierForHelmet(stack: Types.Stack?, defs: { [string]: Types.ItemDef }): number
	if stack == nil then
		return 1
	end
	local def = defs[stack.id]
	if def == nil or def.kind ~= "helmet" or def.rank == nil then
		return 1
	end
	if not Config.worksAtZeroDurability and (stack.durability or 0) <= 0 then
		return 1
	end
	local tier = math.clamp(math.floor(def.rank), 1, 7)
	return Config.byTier[tier] or 1
end

-- Lấy hệ số tầm nghe từ túi đồ của người chơi (đọc ô `equipment.head`).
function Headset.fromInventory(inv: Types.Inventory?, defs: { [string]: Types.ItemDef }): number
	if inv == nil then
		return 1
	end
	return Headset.multiplierForHelmet(inv.equipment.head, defs)
end

-- Quy đổi tầm nghe thực tế cho 3 loại âm thanh ("gunshot" | "monster" | "footstep").
function Headset.effectiveRange(baseRange: number, hearingMul: number?, soundKind: Config.SoundKind): number
	local range = math.max(0, baseRange)
	if not Config.appliesTo[soundKind] then
		return range
	end
	local mul = if type(hearingMul) == "number" and hearingMul > 0 then hearingMul else 1
	return range * mul
end

return Headset
