--!strict
-- Rương kho trong phòng riêng (phiếu GĐ2.2; D-012, D-018). Logic thuần, test bằng tests/Stash.spec.luau.
--
-- Luật cất, lấy, xếp chồng, đầy thì không cất thêm nằm ở Shared/Core/InventoryMove với `containerCells` (hợp đồng GĐ2.0):
-- ô rương giống hệt ô balo. File này chỉ giữ phần riêng của rương kho:
--   * Số ô của rương theo loại rương (Data/RoomObjects, `cells`).
--   * Đổi giữa dạng trong hồ sơ (`data.chests[uid].cells`, ô khóa chuỗi vì DataStore lưu JSON) và dạng lúc mở
--     (bảng thưa khóa số cho InventoryMove), qua Profile.unpackCells, Profile.packCells.
--   * Kiểm mọi rương của một người (khóa ô, uid không trùng giữa các rương, số lượng).
-- Món id lạ (không còn trong Data) vẫn nằm yên trong ô của nó, không bao giờ tự xóa.

local Grid = require("../Core/Grid")
local Profile = require("../Core/Profile")
local Types = require("../Contracts/Types")

type Chest = Profile.Chest
type Stack = Types.Stack
type Defs = { [string]: Types.ItemDef }
type ObjectDefs = { [string]: Types.RoomObjectDef } -- Data/RoomObjects.byId

local Stash = {}

function Stash.new(kind: string): Chest
	return { kind = kind, cells = {} }
end

-- Số ô của rương theo loại. Loại lạ hay không phải rương: 0 (không cất thêm được; lúc mở, đồ đang có nằm ngoài
-- giới hạn nên bên gọi cất vào orphans như Profile.unpackCells).
function Stash.limit(chest: Chest, objects: ObjectDefs): number
	local def = objects[chest.kind]
	if def and def.kind == "chest" and def.cells then
		return def.cells
	end
	return 0
end

-- Dạng lúc mở: (bảng thưa khóa số 1..số ô, các món nằm ở ô hỏng hay ngoài giới hạn, số ô, súng lớn không còn chỗ 2 ô
-- để gửi vào hòm nhận đồ, D-178).
-- Bảng trả về là bản sao (Profile.unpackCells). Có `defs` thì món quá giới hạn hiện tại của Data được đưa về đúng.
function Stash.open(chest: Chest, objects: ObjectDefs, defs: Defs?): ({ [number]: Stack }, { Stack }, number, { Stack })
	local limit = Stash.limit(chest, objects)
	local list, orphans = Profile.unpackCells(chest.cells, limit)
	local overflow: { Stack } = {}
	if defs then
		Profile.fitCells(list, limit, defs, orphans, overflow)
	end
	return list, orphans, limit, overflow
end

-- Ghi bảng lúc mở trở lại hồ sơ (gọi sau mỗi giao dịch xong có rương tham gia).
function Stash.save(chest: Chest, list: { [number]: Stack })
	chest.cells = Profile.packCells(list)
end

-- Số ô đang có đồ.
function Stash.used(chest: Chest): number
	local count = 0
	for _ in chest.cells do
		count += 1
	end
	return count
end

-- Kiểm một rương ở dạng hồ sơ: khóa ô "1".."n" trong giới hạn, uid có và không trùng, id có thật, số lượng đúng.
-- `seen` (tùy chọn) dùng chung giữa nhiều rương để bắt một uid nằm ở hai rương.
function Stash.validate(chest: Chest, defs: Defs, limit: number, seen: { [string]: boolean }?): { string }
	local problems: { string } = {}
	local uids = seen or {}
	for key, stack in chest.cells do
		local index = tonumber(key)
		local where = `ô rương {key}`
		if
			type(key) ~= "string"
			or index == nil
			or index < 1
			or index ~= math.floor(index)
			or tostring(index) ~= key
		then
			table.insert(problems, `{where}: khóa ô sai`)
		elseif index > limit then
			table.insert(problems, `{where}: ngoài giới hạn {limit}`)
		end
		if type(stack.uid) ~= "string" or stack.uid == "" then
			table.insert(problems, `{where}: thiếu uid`)
		elseif uids[stack.uid] then
			table.insert(problems, `{where}: uid trùng {stack.uid}`)
		else
			uids[stack.uid] = true
		end
		local def = defs[stack.id]
		if def == nil then
			table.insert(problems, `{where}: id lạ {stack.id}`)
		elseif stack.count < 1 or stack.count > def.stack or stack.count ~= math.floor(stack.count) then
			table.insert(problems, `{where}: số lượng sai {stack.count}`)
		end
	end
	if #problems == 0 and not Grid.valid((Profile.unpackCells(chest.cells, limit)), defs, Grid.BOX, limit) then
		table.insert(problems, "rương: có món đè lên nhau hoặc tràn ra ngoài")
	end
	return problems
end

return Stash
