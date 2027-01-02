--!strict
-- Lưới ô của phòng riêng (phiếu GĐ2.2; D-018: phòng dạng lưới ô, người chơi tự sắp xếp; rương chiếm ô nên
-- diện tích phòng giới hạn số rương). Logic thuần, không cần engine, test bằng tests/RoomGrid.spec.luau.
--
-- Luật:
--   * Đồ neo ở ô góc nhỏ nhất (x, y), chiếm size.x x size.y ô (Data/RoomObjects); xoay 90 độ mỗi nấc (turn 0..3),
--     nấc lẻ thì đổi hai cạnh.
--   * Mọi ô của một món phải nằm trong lưới, không món nào chồng lên món khác, không món nào nằm trên ô trước cửa
--     thang máy (Config/Room.doorCells, bản vẽ GĐ2.6 bản 3a: không chặn lối ra cửa).
--   * Không hợp lệ thì không đổi gì và trả về (false, lý do). Lý do là mã nội bộ; Service đổi sang khóa chuỗi.
-- Hồ sơ lưu phòng ở `data.room` (Shared/Core/Profile, kiểu Room và RoomObject); hàm ở đây sửa thẳng bảng đó.

local Config = require("../Config/Room")
local Profile = require("../Core/Profile")
local Types = require("../Contracts/Types")

type Room = Profile.Room
type RoomObject = Profile.RoomObject
type ObjectDef = Types.RoomObjectDef
type Defs = { [string]: ObjectDef } -- Data/RoomObjects.byId

export type Size = { width: number, depth: number }
-- Lý do không hợp lệ (mã nội bộ): "unknown_kind", "bad_turn", "outside", "overlap", "door", "missing", "duplicate".
export type Reason = string

local RoomGrid = {}

local function isWhole(value: any): boolean
	return type(value) == "number" and value == math.floor(value)
end

-- Cỡ lưới của bậc phòng; bậc chưa có trong Config thì lấy bậc cao nhất có (không bao giờ nhỏ hơn bậc 1).
function RoomGrid.size(level: number): Size
	local best: Size = Config.levels[1]
	local bestLevel = 1
	for candidate, size in Config.levels do
		if candidate <= level and candidate > bestLevel then
			best = size
			bestLevel = candidate
		end
	end
	return best
end

-- Số ô một món chiếm theo x và y sau khi xoay.
function RoomGrid.footprint(def: ObjectDef, turn: number): (number, number)
	if turn % 2 == 1 then
		return def.size.y, def.size.x
	end
	return def.size.x, def.size.y
end

local function cellKey(x: number, y: number): string
	return `{x},{y}`
end

local DOOR: { [string]: boolean } = {}
for _, cell in Config.doorCells do
	DOOR[cellKey(cell.x, cell.y)] = true
end

-- Ô (x, y) có phải ô trước cửa thang máy (không đặt món lên được) không.
function RoomGrid.isDoor(x: number, y: number): boolean
	return DOOR[cellKey(x, y)] == true
end

-- Các ô một món chiếm, dạng "x,y".
function RoomGrid.cellsOf(object: RoomObject, def: ObjectDef): { string }
	local w, d = RoomGrid.footprint(def, object.turn)
	local result: { string } = {}
	for dy = 0, d - 1 do
		for dx = 0, w - 1 do
			table.insert(result, cellKey(object.x + dx, object.y + dy))
		end
	end
	return result
end

-- Ô nào đang có món nào (uid), bỏ qua món `ignore`.
function RoomGrid.occupancy(room: Room, defs: Defs, ignore: string?): { [string]: string }
	local taken: { [string]: string } = {}
	for _, object in room.objects do
		local def = defs[object.kind]
		if def and object.uid ~= ignore then
			for _, key in RoomGrid.cellsOf(object, def) do
				taken[key] = object.uid
			end
		end
	end
	return taken
end

-- Hàng `y` để nhân vật hiện ra khi vào phòng: đi thẳng từ cửa vào, xa nhất `reach` ô mà chưa vướng món nào. Đứng sát cửa
-- thì camera sau lưng bị ép vào tường và đầu nhân vật che màn hình.
function RoomGrid.entryRow(room: Room, defs: Defs, size: Size, x: number, reach: number): number
	local taken = RoomGrid.occupancy(room, defs)
	local row = 1
	for y = 2, math.min(reach, size.depth) do
		if taken[cellKey(x, y)] then
			break
		end
		row = y
	end
	return row
end

-- Món `kind` đặt ở (x, y, turn) có hợp lệ không, so với các món khác trong phòng (trừ `ignore`).
function RoomGrid.fits(
	room: Room,
	defs: Defs,
	size: Size,
	kind: string,
	x: any,
	y: any,
	turn: any,
	ignore: string?
): (boolean, Reason?)
	local def = defs[kind]
	if def == nil then
		return false, "unknown_kind"
	end
	if not isWhole(turn) or turn < 0 or turn > 3 then
		return false, "bad_turn"
	end
	if not isWhole(x) or not isWhole(y) then
		return false, "outside"
	end
	local w, d = RoomGrid.footprint(def, turn)
	if x < 1 or y < 1 or x + w - 1 > size.width or y + d - 1 > size.depth then
		return false, "outside"
	end
	local taken = RoomGrid.occupancy(room, defs, ignore)
	for dy = 0, d - 1 do
		for dx = 0, w - 1 do
			local key = cellKey(x + dx, y + dy)
			if DOOR[key] then
				return false, "door"
			end
			if taken[key] then
				return false, "overlap"
			end
		end
	end
	return true, nil
end

function RoomGrid.find(room: Room, uid: string): RoomObject?
	for _, object in room.objects do
		if object.uid == uid then
			return object
		end
	end
	return nil
end

-- Thêm một món mới vào phòng (đặt sẵn lúc tạo phòng; GĐ4 thêm rương vừa chế). Trả về (true) hoặc (false, lý do).
function RoomGrid.place(room: Room, defs: Defs, size: Size, object: RoomObject): (boolean, Reason?)
	if RoomGrid.find(room, object.uid) then
		return false, "duplicate"
	end
	local ok, reason = RoomGrid.fits(room, defs, size, object.kind, object.x, object.y, object.turn)
	if not ok then
		return false, reason
	end
	table.insert(room.objects, { uid = object.uid, kind = object.kind, x = object.x, y = object.y, turn = object.turn })
	return true, nil
end

-- Dời và xoay một món đã có (một lần gọi làm cả hai). Không hợp lệ thì món nằm yên.
function RoomGrid.move(room: Room, defs: Defs, size: Size, uid: string, x: any, y: any, turn: any): (boolean, Reason?)
	local object = RoomGrid.find(room, uid)
	if object == nil then
		return false, "missing"
	end
	local ok, reason = RoomGrid.fits(room, defs, size, object.kind, x, y, turn, uid)
	if not ok then
		return false, reason
	end
	object.x = x
	object.y = y
	object.turn = turn
	return true, nil
end

-- Chỗ trống đầu tiên cho một món `kind` (quét từ y nhỏ, x nhỏ; thử turn 0 rồi 1). nil: phòng hết chỗ.
function RoomGrid.firstFree(room: Room, defs: Defs, size: Size, kind: string): (number?, number?, number?)
	for _, turn in { 0, 1 } do
		for y = 1, size.depth do
			for x = 1, size.width do
				if RoomGrid.fits(room, defs, size, kind, x, y, turn) then
					return x, y, turn
				end
			end
		end
	end
	return nil, nil, nil
end

-- Tọa độ tâm của món tính từ góc lưới (stud, trục x và z của Roblox) và góc xoay quanh trục đứng (độ).
-- Service cộng thêm gốc của phòng trong thế giới.
function RoomGrid.center(object: RoomObject, def: ObjectDef, cellSize: number): (number, number, number)
	local w, d = RoomGrid.footprint(def, object.turn)
	local cx = ((object.x - 1) + w / 2) * cellSize
	local cz = ((object.y - 1) + d / 2) * cellSize
	return cx, cz, object.turn * 90
end

-- Đặt phòng mặc định vào một phòng chưa có món nào. `newUid` cấp uid cho từng món (server dùng nguồn uid
-- của Shared/Core/Inventory). Trả về các món vừa đặt (rỗng nếu phòng đã có đồ).
function RoomGrid.seed(room: Room, defs: Defs, placements: { Config.Placement }, newUid: () -> string): { RoomObject }
	local added: { RoomObject } = {}
	if #room.objects > 0 then
		return added
	end
	local size = RoomGrid.size(room.level)
	for _, placement in placements do
		local object: RoomObject =
			{ uid = newUid(), kind = placement.kind, x = placement.x, y = placement.y, turn = placement.turn }
		if RoomGrid.place(room, defs, size, object) then
			table.insert(added, object)
		end
	end
	return added
end

-- Kiểm cả phòng: loại đồ có thật, uid có và không trùng, xoay đúng nấc, nằm trong lưới, không chồng lấn.
function RoomGrid.validate(room: Room, defs: Defs): { string }
	local problems: { string } = {}
	local size = RoomGrid.size(room.level)
	local seen: { [string]: boolean } = {}
	local taken: { [string]: string } = {}
	for index, object in room.objects do
		local where = `món {index} ({object.kind})`
		if type(object.uid) ~= "string" or object.uid == "" then
			table.insert(problems, `{where}: thiếu uid`)
		elseif seen[object.uid] then
			table.insert(problems, `{where}: uid trùng {object.uid}`)
		else
			seen[object.uid] = true
		end
		local def = defs[object.kind]
		if def == nil then
			table.insert(problems, `{where}: loại lạ`)
		elseif not isWhole(object.turn) or object.turn < 0 or object.turn > 3 then
			table.insert(problems, `{where}: xoay sai {object.turn}`)
		else
			local w, d = RoomGrid.footprint(def, object.turn)
			if object.x < 1 or object.y < 1 or object.x + w - 1 > size.width or object.y + d - 1 > size.depth then
				table.insert(problems, `{where}: ra ngoài lưới`)
			end
			for _, key in RoomGrid.cellsOf(object, def) do
				if DOOR[key] then
					table.insert(problems, `{where}: chặn lối ra cửa ở ô {key}`)
				end
				local other = taken[key]
				if other and other ~= object.uid then
					table.insert(problems, `{where}: chồng lên {other} ở ô {key}`)
				end
				taken[key] = object.uid
			end
		end
	end
	return problems
end

return RoomGrid
