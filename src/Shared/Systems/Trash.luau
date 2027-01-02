--!strict
-- Thùng rác ở căn cứ (D-089, bản vẽ GĐ2.6 bảng 1a, 1b). Logic thuần, test bằng Lune.
--   * Món bỏ vào bị xóa hẳn, cả chồng. Server làm trong một giao dịch và ghi nhật ký (tx:destroy).
--   * Đồ nhiệm vụ không xóa được (nhóm đồ "quest" hay món có khóa "quest"); đồ khởi đầu có khóa vẫn xóa được.
--   * Lấy món ra như vứt (Inventory.removeAt): balo hay túi đeo ngực đang đeo mà đồ bên trong không còn chỗ thì
--     không xóa được. Món trong vật đang mở (rương kho, hòm nhận đồ) cũng xóa được, kể cả hòm chỉ lấy ra.

local Types = require("../Contracts/Types")
local Inventory = require("../Core/Inventory")
local InventoryMove = require("../Core/InventoryMove")

local Trash = {}

-- Lý do không xóa được món này (khóa chuỗi), nil là xóa được.
function Trash.reason(def: Types.ItemDef, stack: Types.Stack): string?
	if def.kind == "quest" or stack.lock == "quest" then
		return "bag.reason.quest_trash"
	end
	return nil
end

local function isIndex(key: any): boolean
	return type(key) == "number" and key >= 1 and key == math.floor(key)
end

-- Gỡ món ở (from, key) ra khỏi túi hay vật đang mở để xóa. Trả về món đã gỡ, nil nếu không có hay không xóa
-- được (không đổi gì). Gọi trong một giao dịch rồi tx:destroy(món.id, món.count, ...).
function Trash.take(ctx: InventoryMove.Context, from: string, key: any): Types.Stack?
	local stack: Types.Stack? = nil
	if from == "container" then
		local list = ctx.container
		if list == nil or not isIndex(key) then
			return nil
		end
		stack = list[key]
	elseif from == "equip" then
		stack = if type(key) == "string" then ctx.inv.equipment[key] else nil
	elseif isIndex(key) then
		if from == "cell" then
			stack = ctx.inv.cells[key]
		elseif from == "safe" then
			stack = ctx.inv.safe[key]
		elseif from == "quick" then
			stack = ctx.inv.quick[key]
		end
	end
	if stack == nil then
		return nil
	end
	local def = ctx.defs[stack.id]
	if def == nil or Trash.reason(def, stack) ~= nil then
		return nil
	end
	if from == "container" then
		local list = ctx.container :: { Types.Stack }
		if ctx.containerCells then
			list[key] = nil :: any -- lưới ô cố định: ô đó trống, món khác nằm yên
		else
			table.remove(list, key)
		end
		return stack
	end
	return Inventory.removeAt(ctx.inv, ctx.defs, ctx.baseCells, from, key)
end

return Trash
