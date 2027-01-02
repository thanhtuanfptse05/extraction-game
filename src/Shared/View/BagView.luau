--!strict
-- Logic thuần của màn túi đồ và lục đồ (GĐ1.1 đợt 2; bản vẽ GĐ1.6 bản 1 và bản 2 đã duyệt 19/12/2026,
-- docs/design/GD1/). Không dựng Instance: màn (src/Client/UI/BagScreen) chỉ đọc kết quả ở đây.
-- Test bằng Lune (tests/BagView.spec.luau).
--   * Ô đồ: số cấp góc trên trái cho món có cấp (giáp, giáp đầu, đạn, đồ sửa giáp), vạch bậc ở chân ô cho
--     mọi món trừ súng (D-020, D-054), góc dưới phải là số chồng, độ bền (giáp, đèn) hay số viên trong băng.
--   * Bảng giữa: các dòng thông tin và các nút làm được với món đang chọn, nút bị khóa có lý do.
--   * Kéo thả: đoán trước thả vào đâu thì được (ô sáng viền xanh lá) bằng chính Shared/Core/InventoryMove chạy trên
--     bản sao, nên màn và server luôn cùng một luật.
--   * Xác lính: món trang bị hiện ở hàng ô trang bị như của mình (bản vẽ 2a), còn lại là balo của xác.
--   * Căn cứ (GĐ2.1, bản vẽ GĐ2.6 bảng 1): nút Vứt thành Xóa (thùng rác, Shared/Systems/Trash); rương kho là lưới ô cố định
--     (`containerCells`), hòm nhận đồ chỉ lấy ra (`containerTakeOnly`), cùng luật với server.

local Types = require("../Contracts/Types")
local Armor = require("../Core/Armor")
local Headset = require("../Systems/Headset")
local Inventory = require("../Core/Inventory")
local InventoryMove = require("../Core/InventoryMove")
local RepairKit = require("../Core/RepairKit")
local Stamina = require("../Core/Stamina")
local Trash = require("../Systems/Trash")

type Stack = Types.Stack
type ItemDef = Types.ItemDef
type Defs = { [string]: ItemDef }

export type Ratio = { value: number, max: number }

-- Những gì một ô đồ hiện.
export type CellInfo = {
	id: string,
	nameKey: string,
	chip: number?, -- số cấp góc trên trái
	rank: number?, -- màu vạch bậc ở chân ô
	count: number?, -- số chồng góc dưới phải
	ratio: Ratio?, -- độ bền hay số viên trong băng, góc dưới phải
	-- Độ bền thấp: "low" dưới 25% (số màu cam), "broken" hết độ bền (số đỏ, vết nứt). Bản vẽ 1b khung 1.
	wear: string?,
	locked: boolean, -- món khởi đầu, món nhiệm vụ: không bán, không trao đổi (D-012, D-052)
	plus: number?, -- túi đeo ngực: số ngăn thêm, chip "+N" góc dưới phải (bản vẽ GĐ1.6 bản 6 ô 1)
}

export type RowKind =
	"tier"
	| "rank"
	| "pouches"
	| "cells"
	| "capacity"
	| "stamina" -- phần trăm thể lực tốn thêm (âm là bớt)
	| "hearing" -- phần trăm nghe xa thêm
	| "points"
	| "durability"
	| "maxDurability"
	| "magazine"
	| "count"
	| "useTime"
	| "weight"
	| "value"

-- Một dòng của bảng giữa: tên dòng là khóa `bag.row.<kind>`; số do màn định dạng.
export type Row = {
	kind: RowKind,
	value: number,
	max: number?, -- độ bền: tối đa hiện tại; độ bền tối đa: lúc còn mới (khác thì hiện "(mới: x)")
}

-- Xem trước một lần sửa bằng đồ sửa giáp đang chọn (bản vẽ 1b khung 5): sửa món đang mặc thì độ bền, độ bền
-- tối đa đổi ra sao, hoặc vì sao không sửa được. Chạy đúng phép tính của server (Shared/Core/RepairKit, Shared/Core/Armor).
export type RepairPreview = {
	target: string, -- RepairSpec.target: "armor" | "helmet"
	tier: number?, -- cấp món đang mặc; nil là chưa mặc món đúng loại
	reason: string?, -- RepairKit.Reason khi không sửa được; nil là sửa được
	durability: number?, -- độ bền và độ bền tối đa hiện tại của món đang mặc
	maxDurability: number?,
	after: number?, -- độ bền và độ bền tối đa sau khi sửa (khi sửa được)
	afterMax: number?,
	maxLoss: number?, -- độ bền tối đa mất đi
	pointsLeft: number?, -- điểm còn lại trong đồ sửa sau lần sửa
}

-- "take" | "wear" | "equip" | "unequip" | "use" | "split" | "drop" | "trash". Kiểu chuỗi trơn vì luau-lsp nới
-- hợp các chuỗi cố định trong bảng thành string.
export type ActionName = string

-- Một nút của bảng giữa. `reasonKey`: lý do nút bị khóa (hiện dưới các nút).
export type Action = { name: ActionName, enabled: boolean, reasonKey: string?, reasonArgs: { [string]: any }? }

-- "cell" | "safe" | "equip" | "container" như InventoryMove.Place; chuỗi trơn cho phía UI vì luau-lsp nới hợp
-- các chuỗi cố định trong bảng thành string. Ép về Place ngay trước khi gọi InventoryMove.
export type Area = string
type Place = InventoryMove.Place

export type WeightInfo = { level: number, key: string, fraction: number }

-- Bố cục xác lính: chỉ số trong danh sách của vật chứa theo ô trang bị, còn lại theo thứ tự.
export type BodyLayout = { equipment: { [string]: number }, rest: { number } }

local BagView = {}

-- Nhóm món có "cấp" (sức chặn, sức xuyên, cấp đồ sửa): hiện số cấp trên ô (bản vẽ 1a chú thích 2).
local HAS_TIER: { [string]: boolean } = { armor = true, helmet = true, ammo = true, repair = true }

-- Món dùng được (đồ y tế, đồ ăn uống, đồ sửa giáp): có nút Dùng, phím dùng nhanh dùng được. Ngăn dùng
-- nhanh nhận mọi món như ô balo (D-085); phím vào món không dùng được thì không làm gì.
BagView.usable = InventoryMove.usable

-- Số phím của ngăn dùng nhanh thứ `slot`: 4, 5, 6, 7, 8, 9, 0 (Config/Inventory.quickMax = 7).
function BagView.quickKey(slot: number): number
	return (slot + 3) % 10
end

-- Dưới phần này của độ bền tối đa thì ô báo độ bền thấp (bản vẽ GĐ1.6 1b khung 1: "Độ bền dưới 25%").
BagView.LOW_DURABILITY = 0.25

function BagView.cell(def: ItemDef, stack: Stack, magazine: number?): CellInfo
	local info: CellInfo = {
		id = stack.id,
		nameKey = def.shortKey or def.nameKey,
		chip = if HAS_TIER[def.kind] then def.rank else nil,
		rank = if def.kind ~= "gun" then def.rank else nil,
		count = nil,
		ratio = nil,
		locked = stack.lock ~= nil,
		plus = if def.kind == "rig" then def.pouches else nil,
	}
	if def.kind == "gun" and magazine then
		info.ratio = { value = stack.mag or 0, max = magazine }
	elseif def.repair then
		info.ratio = { value = math.ceil(RepairKit.pointsOf(stack, def)), max = def.repair.points }
	elseif def.durability and stack.durability then
		local max = stack.maxDurability or def.durability
		info.ratio = { value = math.floor(stack.durability), max = math.floor(max) }
		if stack.durability <= 0 then
			info.wear = "broken"
		elseif max > 0 and stack.durability < max * BagView.LOW_DURABILITY then
			info.wear = "low"
		end
	elseif def.stack > 1 or stack.count > 1 then
		info.count = stack.count
	end
	return info
end

function BagView.rows(def: ItemDef, stack: Stack, magazine: number?): { Row }
	local rows: { Row } = {}
	if def.rank then
		table.insert(rows, { kind = if HAS_TIER[def.kind] then "tier" else "rank", value = def.rank })
	end
	if def.kind == "rig" and def.pouches then
		table.insert(rows, { kind = "pouches", value = def.pouches })
	end
	if def.kind == "backpack" then
		table.insert(rows, { kind = "cells", value = def.cells or 0 })
		table.insert(rows, { kind = "capacity", value = def.capacity or 0 })
		if def.staminaMul then
			table.insert(rows, { kind = "stamina", value = math.round((def.staminaMul - 1) * 100) })
		end
	elseif def.kind == "helmet" then
		local mul = Headset.multiplierForHelmet(stack, { [def.id] = def })
		table.insert(rows, { kind = "hearing", value = math.round((mul - 1) * 100) })
	end
	if def.repair then
		-- Điểm sửa còn lại (sửa thừa thì điểm thừa ở lại, Tuán chọn 19/12). Làm tròn lên: còn 0,4 điểm vẫn là còn.
		table.insert(
			rows,
			{ kind = "points", value = math.ceil(RepairKit.pointsOf(stack, def)), max = def.repair.points }
		)
	end
	if def.durability then
		local max = stack.maxDurability or def.durability
		table.insert(rows, { kind = "durability", value = math.floor(stack.durability or max), max = math.floor(max) })
		table.insert(rows, { kind = "maxDurability", value = math.floor(max), max = def.durability })
	end
	if def.kind == "gun" and magazine then
		table.insert(rows, { kind = "magazine", value = stack.mag or 0, max = magazine })
	end
	if def.stack > 1 then
		table.insert(rows, { kind = "count", value = stack.count, max = def.stack })
	end
	if def.use then
		table.insert(rows, { kind = "useTime", value = def.use.duration })
	end
	table.insert(rows, { kind = "weight", value = def.weight * stack.count })
	table.insert(rows, { kind = "value", value = def.value * stack.count })
	return rows
end

-- Xem trước sửa giáp bằng đồ sửa `stack` cho món đang mặc trong `inv`. nil khi món không phải đồ sửa giáp.
-- `inBag`: đồ sửa đang ở balo, bấm Dùng thì server chọn đồ sửa cùng loại còn ít điểm nhất (RepairKit.pick), nên
-- xem trước đúng món sẽ được dùng. Ở chỗ khác (ô an toàn, vật đang lục) thì xem như dùng chính món này.
function BagView.repairPreview(
	inv: Types.Inventory,
	stack: Stack,
	def: ItemDef,
	defs: Defs,
	tuning: Armor.Tuning,
	inBag: boolean?
): RepairPreview?
	local spec = def.repair
	if spec == nil then
		return nil
	end
	local preview: RepairPreview = { target = spec.target }
	local slot = RepairKit.SLOTS[spec.target]
	local piece = if slot then (inv.equipment :: any)[slot] :: Stack? else nil
	local pieceDef = if piece then defs[piece.id] else nil
	if piece and pieceDef and pieceDef.kind == spec.target then
		preview.tier = pieceDef.rank or 1
		preview.durability = piece.durability
		preview.maxDurability = piece.maxDurability
	end
	local plan, reason
	if inBag then
		plan, reason = RepairKit.plan(inv, def, defs, tuning, nil)
	else
		-- Túi tạm chỉ có món đang mặc và chính đồ sửa này.
		local probe = Inventory.new()
		probe.equipment = inv.equipment
		probe.cells = { [1] = stack }
		plan, reason = RepairKit.plan(probe, def, defs, tuning, stack.uid)
	end
	if plan == nil then
		preview.reason = reason or "no_piece"
		return preview
	end
	preview.after = plan.repair.durability
	preview.afterMax = plan.repair.maxDurability
	preview.maxLoss = plan.repair.maxLoss
	preview.pointsLeft = plan.pointsLeft
	return preview
end

-- Mức trọng lượng (D-005), như HUD trong trận: chỉ số mức, khóa tên mức, phần đã dùng (0..1, chặn ở 1).
function BagView.weight(weight: number, capacity: number, tiers: { Stamina.Tier }): WeightInfo
	local fraction = if capacity > 0 then weight / capacity else 1
	local level = #tiers
	for index, tier in tiers do
		if fraction < tier.below then
			level = index
			break
		end
	end
	return { level = level, key = tiers[level].key, fraction = math.clamp(fraction, 0, 1) }
end

-- Bản sao để thử một thao tác mà không đổi túi thật.
local function copyContext(ctx: InventoryMove.Context): InventoryMove.Context
	local container: { Stack }? = nil
	if ctx.container then
		local list: { Stack } = {}
		for index, stack in ctx.container do
			list[index] = Inventory.copyStack(stack)
		end
		container = list
	end
	return {
		inv = Inventory.clone(ctx.inv),
		defs = ctx.defs,
		baseCells = ctx.baseCells,
		safeCells = ctx.safeCells,
		container = container,
		containerCells = ctx.containerCells,
		containerTakeOnly = ctx.containerTakeOnly,
		rack = if ctx.rack then Inventory.clone(ctx.rack) else nil,
	}
end

-- Kéo (from, key) thả vào (to, toKey) có được không (toKey nil = chỗ hợp lệ đầu tiên).
-- `rot`: hướng đang cầm của món 2 ô (D-178), như tham số của MoveItem.
function BagView.canMove(ctx: InventoryMove.Context, from: Area, key: any, to: Area, toKey: any, rot: boolean?): boolean
	return InventoryMove.move(copyContext(ctx), from :: Place, key, to :: Place, toKey, rot)
end

-- Nút Xoay của món 2 ô: có chỗ để đổi hướng không.
function BagView.canRotate(ctx: InventoryMove.Context, from: Area, key: any): boolean
	return InventoryMove.rotate(copyContext(ctx), from, key)
end

function BagView.canSplit(
	ctx: InventoryMove.Context,
	from: Area,
	key: any,
	count: number,
	to: Area?,
	toKey: any
): boolean
	return InventoryMove.split(copyContext(ctx), from :: Place, key, count, to :: Place?, toKey)
end

function BagView.canQuickMove(ctx: InventoryMove.Context, from: Area, key: any): boolean
	return InventoryMove.quickMove(copyContext(ctx), from :: Place, key)
end

-- Chuyển nhanh không có chỗ thì báo gì (khóa chuỗi, ví dụ "bag.quick_full"); nil khi có chỗ hoặc không cần báo.
function BagView.quickMoveNotice(ctx: InventoryMove.Context, from: Area, key: any): string?
	local to, _, reason = InventoryMove.quickTarget(ctx, from :: Place, key)
	return if to == nil then reason else nil
end

-- Món ở (area, key) của túi đồ và vật đang mở; nil khi ô trống hay chưa mở gì. Màn (BagScreen) và controller
-- (LootController) dùng chung, để thêm một loại chỗ mới (giá treo "rack") thì không bên nào sót.
function BagView.stackIn(
	inv: Types.Inventory,
	container: { items: { [any]: Stack }, rack: Types.RackView? }?,
	area: string,
	key: any
): Stack?
	if area == "cell" then
		return inv.cells[key]
	elseif area == "safe" then
		return inv.safe[key]
	elseif area == "quick" then
		return inv.quick[key]
	elseif area == "equip" then
		return inv.equipment[key]
	elseif container == nil then
		return nil
	elseif area == "rack" then
		return if container.rack then container.rack.equipment[key] else nil
	end
	return container.items[key]
end

local function stackAt(ctx: InventoryMove.Context, area: Area, key: any): Stack?
	if area == "cell" then
		return ctx.inv.cells[key]
	elseif area == "safe" then
		return ctx.inv.safe[key]
	elseif area == "quick" then
		return ctx.inv.quick[key]
	elseif area == "equip" then
		return ctx.inv.equipment[key]
	elseif area == "rack" then
		return if ctx.rack then ctx.rack.equipment[key] else nil
	elseif ctx.container then
		return ctx.container[key]
	end
	return nil
end

-- Lý do không mặc, không cởi được của món làm đổi số ô: balo (ô balo), túi đeo ngực (ngăn dùng nhanh).
local FIT_REASON: { [string]: string } = {
	backpack = "bag.reason.backpack_fit",
	rig = "bag.reason.rig_fit",
}

-- Các nút của bảng giữa cho món ở (area, key), theo bản vẽ 1a, 1b, 2a:
--   vật chứa: Lấy (F), Mặc (món trang bị); ô trang bị: Cởi ra, Vứt; ô balo, ô an toàn và ngăn dùng nhanh:
--   Mặc (món trang bị), Dùng (món dùng được), Tách (chồng nhiều hơn 1), Vứt.
-- `atBase`: ở căn cứ Vứt thành Xóa (bản vẽ GĐ2.6 bảng 1a chú thích 6); đồ nhiệm vụ thì Xóa mờ, có lý do.
function BagView.actions(ctx: InventoryMove.Context, area: Area, key: any, atBase: boolean?): { Action }
	local stack = stackAt(ctx, area, key)
	local def = if stack then ctx.defs[stack.id] else nil
	if stack == nil or def == nil then
		return {}
	end
	local actions: { Action } = {}
	local wearable = #Inventory.slotsFor(def.kind) > 0
	-- Món trên giá treo (bản vẽ GĐ2.6 bảng 2a): Lấy về balo, Mặc; không vứt, không tách.
	if area == "rack" then
		local canTake = BagView.canMove(ctx, area, key, "cell", nil)
		table.insert(
			actions,
			{ name = "take", enabled = canTake, reasonKey = if canTake then nil else "bag.reason.full" }
		)
		table.insert(actions, { name = "wear", enabled = BagView.canMove(ctx, area, key, "equip", nil) })
		return actions
	end
	if area == "container" then
		local canTake = BagView.canMove(ctx, area, key, "cell", nil)
		table.insert(
			actions,
			{ name = "take", enabled = canTake, reasonKey = if canTake then nil else "bag.reason.full" }
		)
		if wearable then
			-- Ô trống đầu tiên hợp với món, không có thì món đang mặc đổi chỗ sang ô của món vừa lấy
			-- (bản vẽ 2a chú thích 5; InventoryMove chọn ô như vậy khi toKey là nil).
			table.insert(actions, { name = "wear", enabled = BagView.canMove(ctx, area, key, "equip", nil) })
		end
		return actions
	end
	if area == "equip" then
		local canUnequip = BagView.canMove(ctx, area, key, "cell", nil)
		local reason = nil
		if not canUnequip then
			reason = FIT_REASON[def.kind] or "bag.reason.full"
		end
		table.insert(actions, { name = "unequip", enabled = canUnequip, reasonKey = reason })
		-- Vứt balo hay túi đeo ngực đang đeo: như Cởi ra, đồ trong ô hay ngăn thừa không rơi theo; không có chỗ
		-- thì khóa (Inventory.removeAt, D-087 T7).
		local canDrop = Inventory.removeAt(Inventory.clone(ctx.inv), ctx.defs, ctx.baseCells, "equip", key) ~= nil
		local blocked = if atBase then Trash.reason(def, stack) else nil
		table.insert(actions, {
			name = if atBase then "trash" else "drop",
			enabled = canDrop and blocked == nil,
			reasonKey = blocked or (if canDrop then nil else FIT_REASON[def.kind] or "bag.reason.full"),
		})
		return actions
	end
	if wearable then
		local canEquip = BagView.canMove(ctx, area, key, "equip", nil)
		table.insert(actions, {
			name = "equip",
			enabled = canEquip,
			reasonKey = if canEquip then nil else FIT_REASON[def.kind],
		})
	end
	if BagView.usable(def) then
		table.insert(actions, { name = "use", enabled = true })
	end
	if def.stack > 1 and stack.count > 1 then
		local canSplit = BagView.canSplit(ctx, area, key, 1)
		table.insert(
			actions,
			{ name = "split", enabled = canSplit, reasonKey = if canSplit then nil else "bag.reason.full" }
		)
	end
	if atBase then
		local blocked = Trash.reason(def, stack)
		table.insert(actions, { name = "trash", enabled = blocked == nil, reasonKey = blocked })
	else
		table.insert(actions, { name = "drop", enabled = true })
	end
	return actions
end

-- Kéo món ở (area, key) thả vào thùng rác có được không (ở căn cứ): đồ nhiệm vụ không; balo, túi đeo ngực đang
-- đeo mà đồ bên trong không còn chỗ thì không (như Vứt). Món trong vật đang mở thì được, kể cả hòm chỉ lấy ra.
function BagView.canTrash(ctx: InventoryMove.Context, area: Area, key: any): boolean
	return Trash.take(copyContext(ctx), area, key) ~= nil
end

-- Xác lính: món trang bị vào ô trang bị đầu tiên còn trống hợp với nó, phần còn lại theo thứ tự.
function BagView.bodyLayout(items: { Stack }, defs: Defs): BodyLayout
	local layout: BodyLayout = { equipment = {}, rest = {} }
	for index, stack in items do
		local def = defs[stack.id]
		local placed = false
		if def then
			for _, slot in Inventory.slotsFor(def.kind) do
				if layout.equipment[slot] == nil then
					layout.equipment[slot] = index
					placed = true
					break
				end
			end
		end
		if not placed then
			table.insert(layout.rest, index)
		end
	end
	return layout
end

-- Số ô hiện cho một vật chứa: đủ cho mọi món cộng một ô trống để thả vào, tròn hàng, ít nhất một hàng.
function BagView.containerCells(count: number, columns: number): number
	return math.max(columns, math.ceil((count + 1) / columns) * columns)
end

-- Số món trong vật chứa không còn chỗ trong balo khi lấy hết (báo "Balo hết ô", bản vẽ 2b khung 6).
function BagView.leftOver(ctx: InventoryMove.Context): number
	local list = ctx.container
	-- Lưới ô cố định (rương kho) không có nút lấy hết (bản vẽ GĐ2.6 bảng 1a chú thích 5): không báo.
	if list == nil or ctx.containerCells or #list == 0 then
		return 0
	end
	local copy = copyContext(ctx)
	local container = copy.container :: { Stack }
	local index = 1
	while index <= #container do
		if not InventoryMove.move(copy, "container", index, "cell", nil) then
			index += 1
		end
	end
	return #container
end

-- Giá trị mới của thanh tách chồng sau khi bấm + hay - (giữ trong 1..count - 1).
function BagView.splitStep(current: number, delta: number, count: number): number
	return math.clamp(math.floor(current + delta), 1, math.max(1, count - 1))
end

-- Bấm (vị trí của InputObject) có nằm trong khung (AbsolutePosition, AbsoluteSize) không. Hai số cùng tính từ dưới
-- thanh trên của Roblox, kể cả trong ScreenGui có IgnoreGuiInset: không cộng GuiInset (lỗi P1 ngày 22/12).
export type Point = { x: number, y: number }

function BagView.pressInside(press: Point, origin: Point, size: Point): boolean
	return press.x >= origin.x and press.x <= origin.x + size.x and press.y >= origin.y and press.y <= origin.y + size.y
end

-- Vị trí bóng món khi kéo, theo tỉ lệ của lớp phủ (origin, size: AbsolutePosition, AbsoluteSize của lớp phủ), để
-- UIScale của màn không làm lệch. Vị trí con trỏ dùng nguyên, không cộng GuiInset (lỗi P2 ngày 23/12: bóng nằm dưới
-- con trỏ đúng bằng độ cao thanh trên). nil khi lớp phủ chưa có kích thước.
function BagView.ghostScale(press: Point, origin: Point, size: Point): Point?
	if size.x <= 0 or size.y <= 0 then
		return nil
	end
	return { x = (press.x - origin.x) / size.x, y = (press.y - origin.y) / size.y }
end

return BagView
