--!strict
-- Đồ sửa giáp (D-019, phiếu GĐ1.2 mục 8): chọn đồ sửa trong balo hay ngăn dùng nhanh (hợp đồng v5), tính một lần
-- sửa món đang mặc, ghi kết quả.
-- Logic thuần, test bằng tests/RepairKit.spec.luau. Phép tính hồi và mất độ bền tối đa ở Shared/Core/Armor.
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
	kitPlace: string, -- chỗ của đồ sửa: "cell" (ô balo) hay "quick" (ngăn dùng nhanh)
	kitKey: number, -- số ô hay số ngăn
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

-- Đồ sửa loại `def` sẽ được dùng, trong ô balo và ngăn dùng nhanh (hợp đồng v5): cái còn ít điểm nhất (cái dùng
-- dở hết trước, đỡ chiếm ô). Cùng điểm thì ô balo trước ngăn, rồi số nhỏ hơn. `uid` cho trước thì chỉ lấy đúng
-- món đó. Trả về món, chỗ ("cell" hay "quick") và số ô.
function RepairKit.pick(inv: Inventory, def: ItemDef, uid: string?): (Stack?, string?, number?)
	local best: Stack? = nil
	local bestPlace: string? = nil
	local bestKey: number? = nil
	local bestRank = math.huge
	local bestPoints = math.huge
	for rank, place in { "cell", "quick" } do
		local list: { [number]: Stack } = if place == "cell" then inv.cells else inv.quick
		for key, stack in list do
			if stack.id ~= def.id or (uid ~= nil and stack.uid ~= uid) then
				continue
			end
			local points = RepairKit.pointsOf(stack, def)
			if points <= 0 then
				continue
			end
			local better = points < bestPoints
				or (
					points == bestPoints
					and (rank < bestRank or (rank == bestRank and bestKey ~= nil and key < bestKey))
				)
			if better then
				best, bestPlace, bestKey, bestRank, bestPoints = stack, place, key, rank, points
			end
		end
	end
	return best, bestPlace, bestKey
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
	local kit, kitPlace, kitKey = RepairKit.pick(inv, def, kitUid)
	if kit == nil or kitPlace == nil or kitKey == nil then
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
		kitPlace = kitPlace,
		kitKey = kitKey,
		repair = result,
		pointsLeft = left,
	},
		nil
end

-- Ghi kế hoạch vào túi (gọi trong giao dịch). Trả về true khi đồ sửa hết điểm và đã bỏ khỏi ô balo hay ngăn.
function RepairKit.apply(inv: Inventory, plan: Plan): boolean
	plan.piece.durability = plan.repair.durability
	plan.piece.maxDurability = plan.repair.maxDurability
	if plan.pointsLeft <= 0 then
		local list: { [number]: Stack } = if plan.kitPlace == "quick" then inv.quick else inv.cells
		if list[plan.kitKey] == plan.kit then
			list[plan.kitKey] = nil
		end
		return true
	end
	plan.kit.points = plan.pointsLeft
	return false
end

return RepairKit
