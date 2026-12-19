--!strict
-- Đồ sửa giáp (D-019, phiếu GĐ1.2 mục 8): chọn đồ sửa trong balo, tính một lần sửa món đang mặc, ghi kết quả.
-- Logic thuần, test bằng tests/RepairKit.spec.luau. Phép tính hồi và mất độ bền tối đa ở Util/Armor.
--
-- Đồ sửa giáp thân sửa ô `armor`, đồ sửa giáp đầu sửa ô `head` (chỉ khi ô đó là giáp đầu, không phải mũ đặc biệt).
-- Sửa thừa thì điểm thừa ở lại trong đồ sửa để dùng tiếp (Tuán chọn 2026-12-19): `Stack.points`, nil là còn nguyên.
-- Hết điểm thì đồ sửa mất khỏi túi.

local Types = require("../Contracts/Types")
local Armor = require("./Armor")

type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Inventory = Types.Inventory
type Defs = { [string]: ItemDef }

-- Lý do không sửa: "no_piece" không mặc món đúng loại, "full" món còn nguyên, "tier_low" đồ sửa thấp hơn món
-- quá nhiều cấp, "no_gain" sửa không thêm được (độ bền tối đa đã về 0), "empty" không còn đồ sửa có điểm.
export type Reason = string

export type Plan = {
	slot: string, -- ô trang bị của món được sửa
	piece: Stack,
	kit: Stack,
	kitCell: number, -- ô balo của đồ sửa
	repair: Armor.Repair,
	pointsLeft: number, -- điểm còn lại trong đồ sửa sau lần sửa; 0 là đồ sửa hết
}

local RepairKit = {}

-- Ô trang bị theo `RepairSpec.target`.
RepairKit.SLOTS = table.freeze({ armor = "armor", helmet = "head" })

local function round2(value: number): number
	return math.floor(value * 100 + 0.5) / 100
end

-- Điểm sửa còn lại của một đồ sửa.
function RepairKit.pointsOf(stack: Stack, def: ItemDef): number
	local spec = def.repair
	if spec == nil then
		return 0
	end
	local points = stack.points
	if points == nil then
		return spec.points
	end
	return math.clamp(points, 0, spec.points)
end

-- Đồ sửa loại `def` trong balo sẽ được dùng: cái còn ít điểm nhất (cái dùng dở hết trước, đỡ chiếm ô).
-- Cùng điểm thì ô nhỏ hơn. `uid` cho trước thì chỉ lấy đúng món đó.
function RepairKit.pick(inv: Inventory, def: ItemDef, uid: string?): (Stack?, number?)
	local best: Stack? = nil
	local bestCell: number? = nil
	local bestPoints = math.huge
	for cell, stack in inv.cells do
		if stack.id ~= def.id or (uid ~= nil and stack.uid ~= uid) then
			continue
		end
		local points = RepairKit.pointsOf(stack, def)
		if points <= 0 then
			continue
		end
		if points < bestPoints or (points == bestPoints and bestCell ~= nil and cell < bestCell) then
			best, bestCell, bestPoints = stack, cell, points
		end
	end
	return best, bestCell
end

-- Tính một lần sửa bằng đồ sửa loại `def`. Trả về kế hoạch, hoặc nil và lý do.
-- `kitUid` cho trước (lúc dùng xong thanh tiến trình) thì phải đúng đồ sửa đã chọn lúc bắt đầu.
function RepairKit.plan(
	inv: Inventory,
	def: ItemDef,
	defs: Defs,
	tuning: Armor.Tuning,
	kitUid: string?
): (Plan?, Reason?)
	local spec = def.repair
	if spec == nil then
		return nil, "no_piece"
	end
	local slot = RepairKit.SLOTS[spec.target]
	local piece = if slot then inv.equipment[slot] else nil
	local pieceDef = if piece then defs[piece.id] else nil
	if
		slot == nil
		or piece == nil
		or pieceDef == nil
		or pieceDef.kind ~= spec.target
		or piece.durability == nil
		or piece.maxDurability == nil
	then
		return nil, "no_piece"
	end
	local durability = piece.durability :: number
	local maxDurability = piece.maxDurability :: number
	local kit, kitCell = RepairKit.pick(inv, def, kitUid)
	if kit == nil or kitCell == nil then
		return nil, "empty"
	end
	if durability >= maxDurability then
		return nil, if maxDurability <= 0 then "no_gain" else "full"
	end
	local armorTier = pieceDef.rank or 1
	local kitTier = def.rank or 1
	if Armor.kitFactors(armorTier, kitTier, tuning) == nil then
		return nil, "tier_low"
	end
	local points = RepairKit.pointsOf(kit, def)
	local result = Armor.repair(
		{ tier = armorTier, durability = durability, maxDurability = maxDurability },
		kitTier,
		points,
		tuning
	)
	if result == nil then
		return nil, "no_gain"
	end
	local left = round2(points - result.pointsUsed)
	if left < 0.01 then
		left = 0
	end
	return {
		slot = slot,
		piece = piece,
		kit = kit,
		kitCell = kitCell,
		repair = result,
		pointsLeft = left,
	},
		nil
end

-- Ghi kế hoạch vào túi (gọi trong giao dịch). Trả về true khi đồ sửa hết điểm và đã bỏ khỏi balo.
function RepairKit.apply(inv: Inventory, plan: Plan): boolean
	plan.piece.durability = plan.repair.durability
	plan.piece.maxDurability = plan.repair.maxDurability
	if plan.pointsLeft <= 0 then
		if inv.cells[plan.kitCell] == plan.kit then
			inv.cells[plan.kitCell] = nil
		end
		return true
	end
	plan.kit.points = plan.pointsLeft
	return false
end

return RepairKit
