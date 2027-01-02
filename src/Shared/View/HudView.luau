--!strict
-- Số liệu cho cụm vũ khí và thẻ giáp trên HUD (bản vẽ GĐ1.6 bản 8, Tuán duyệt 22/12). Logic thuần, test bằng
-- tests/HudView.spec.luau: màn hình chỉ vẽ lại những gì các hàm này trả về.

local Types = require("../Contracts/Types")

type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Inventory = Types.Inventory
type Defs = { [string]: ItemDef }

-- Trạng thái thẻ giáp: "none" không mặc; "ok" xanh; "low" dưới ngưỡng, cam; "broken" hết độ bền, đỏ;
-- "plain" món đội đầu không có độ bền (mũ đặc biệt): chỉ hình và tên.
export type ArmorPill = {
	state: string,
	item: string?,
	tier: number?,
	current: number?, -- độ bền còn, làm tròn lên (còn 0,2 vẫn hiện 1, chỉ hết hẳn mới hiện 0)
	max: number?,
	fraction: number?, -- 0..1, bề dài vạch độ bền
}

export type WeaponSlot = {
	slot: string, -- "gun1" | "gun2" | "melee"
	item: string?,
	mag: number?, -- số viên trong băng; nil với món không phải súng
	held: boolean,
}

local HudView = {}

HudView.WEAPON_SLOTS = table.freeze({ "gun1", "gun2", "melee" })

-- Thẻ giáp của một ô trang bị (`armor` hoặc `head`).
function HudView.armorPill(stack: Stack?, defs: Defs, lowFraction: number): ArmorPill
	local def = if stack then defs[stack.id] else nil
	if stack == nil or def == nil then
		return { state = "none" }
	end
	local durability, maxDurability = stack.durability, stack.maxDurability
	if durability == nil or maxDurability == nil then
		return { state = "plain", item = stack.id, tier = def.rank }
	end
	local current = math.max(0, math.ceil(durability - 1e-6))
	local max = math.max(0, math.ceil(maxDurability - 1e-6))
	local fraction = if maxDurability > 0 then math.clamp(durability / maxDurability, 0, 1) else 0
	local state = if durability <= 0 then "broken" elseif fraction < lowFraction then "low" else "ok"
	return {
		state = state,
		item = stack.id,
		tier = def.rank or 1,
		current = current,
		max = max,
		fraction = fraction,
	}
end

-- Băng sắp hết (số viên chuyển đỏ nhạt): dưới `threshold` của sức chứa băng.
function HudView.magLow(mag: number?, magazine: number?, threshold: number): boolean
	if mag == nil or magazine == nil or magazine <= 0 then
		return false
	end
	return mag / magazine < threshold
end

-- Ba ô của thanh vũ khí theo thứ tự phím 1, 2, 3. `heldSlot`: ô đang cầm trên tay ("" khi cầm thứ khác, ví dụ đèn).
function HudView.weaponSlots(inv: Inventory, heldSlot: string, defs: Defs): { WeaponSlot }
	local result: { WeaponSlot } = {}
	for _, slot in HudView.WEAPON_SLOTS do
		local stack = inv.equipment[slot]
		local def = if stack then defs[stack.id] else nil
		table.insert(result, {
			slot = slot,
			item = if stack and def then stack.id else nil,
			mag = if stack and def and def.kind == "gun" then stack.mag or 0 else nil,
			held = slot == heldSlot,
		})
	end
	return result
end

return HudView
