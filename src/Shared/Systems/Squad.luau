--!strict
-- Một tổ đội trận (phiếu GĐ3.2, GĐ3.3; D-013, D-101, luật Tuán chốt 23/12/2026). Logic thuần trên một bản ghi tổ
-- đội, không đụng engine, test bằng tests/Squad.spec.luau. Mọi người chơi tính theo userId.
--
-- Bản ghi sống qua các lần đổi server (căn cứ sang trận rồi về), nên chỉ chứa dữ liệu thuần, chép được.
-- Đi một mình là tổ đội 1 người: bảng điều khiển và việc vào trận dùng chung một đường.
--
-- Luật thiết kế:
--   * Tổ đội tối đa theo map và mức độ (dễ 2; thường và khó 3, làm sau GĐ3). Số đọc ở Config/RaidMaps.
--   * Trưởng chọn map, mức độ, chế độ và bấm vào trận. Trao quyền trưởng được. Trưởng thoát game, kể cả khi đang
--     trong trận, thì quyền chuyển ngay cho người còn lại (D-013, Tuán 23/12).
--   * Có bước sẵn sàng. Phải đứng ở bãi xe mới sẵn sàng được; đi khỏi bãi xe thì mất sẵn sàng (Tuán 23/12).
--   * Hết trận tổ đội giữ nguyên. Người chết hoặc rút trước về căn cứ thì phải chờ đồng đội về mới vào trận mới;
--     muốn đi một mình thì rời tổ đội (Tuán 23/12).
-- Cách làm Claude theo (phiếu GĐ3.3, ghi ở GD3-can-quyet-dinh.md):
--   * Trưởng không bấm sẵn sàng; nút của trưởng là "Vào trận", sáng khi mọi người khác đã sẵn sàng.
--   * Đổi map, mức độ hay chế độ, hoặc đổi trưởng, thì mọi người phải sẵn sàng lại.
--   * Người còn trong trận thì không bấm sẵn sàng được.

local Types = require("../Contracts/Types")

local Squad = {}

export type Level = Types.RaidLevel
export type Mode = Types.RaidMode
-- Trận trưởng đang chọn trong bảng điều khiển.
export type Pick = Types.RaidPick
-- members: theo thứ tự vào tổ đội, trưởng cũng nằm trong đây; ready: thành viên (không phải trưởng) đã bấm sẵn
-- sàng; away: đang trong trận, chưa về căn cứ (hợp đồng GĐ3.0).
export type Squad = Types.Squad

-- Lý do một thao tác bị từ chối. Bảng điều khiển đổi lý do thành khóa chuỗi.
export type Reason =
	"not_member"
	| "member"
	| "full"
	| "not_leader"
	| "self"
	| "leader"
	| "not_at_car"
	| "away"
	| "not_ready"
	| "too_many"

local function indexOf(list: { number }, userId: number): number?
	for index, value in list do
		if value == userId then
			return index
		end
	end
	return nil
end

local function samePick(a: Pick, b: Pick): boolean
	return a.map == b.map and a.level == b.level and a.mode == b.mode
end

function Squad.new(id: string, leader: number, pick: Pick): Squad
	return {
		id = id,
		leader = leader,
		members = { leader },
		ready = {},
		away = {},
		pick = table.clone(pick),
	}
end

function Squad.size(squad: Squad): number
	return #squad.members
end

function Squad.has(squad: Squad, userId: number): boolean
	return indexOf(squad.members, userId) ~= nil
end

function Squad.isLeader(squad: Squad, userId: number): boolean
	return squad.leader == userId
end

-- Người còn lại trong tổ đội (không gồm `userId`), theo thứ tự vào.
function Squad.others(squad: Squad, userId: number): { number }
	local result: { number } = {}
	for _, member in squad.members do
		if member ~= userId then
			table.insert(result, member)
		end
	end
	return result
end

-- Thêm người vào tổ đội (nhận lời mời). `max`: số người tối đa của trận đang chọn.
function Squad.add(squad: Squad, userId: number, max: number): (boolean, Reason?)
	if Squad.has(squad, userId) then
		return false, "member"
	end
	if #squad.members >= max then
		return false, "full"
	end
	table.insert(squad.members, userId)
	return true, nil
end

-- Bỏ người khỏi tổ đội (rời tổ đội, thoát game). Trả về userId của trưởng mới khi quyền trưởng phải chuyển; nil khi
-- trưởng không đổi hoặc tổ đội không còn ai. Quyền chuyển cho người vào sớm nhất trong những người còn lại.
function Squad.remove(squad: Squad, userId: number): number?
	local index = indexOf(squad.members, userId)
	if index == nil then
		return nil
	end
	table.remove(squad.members, index)
	squad.ready[userId] = nil
	squad.away[userId] = nil
	if squad.leader ~= userId then
		return nil
	end
	local nextLeader = squad.members[1]
	if nextLeader == nil then
		return nil
	end
	squad.leader = nextLeader
	table.clear(squad.ready)
	return nextLeader
end

-- Trưởng trao quyền cho một thành viên khác. Mọi người phải sẵn sàng lại.
function Squad.giveLead(squad: Squad, by: number, to: number): (boolean, Reason?)
	if squad.leader ~= by then
		return false, "not_leader"
	end
	if by == to then
		return false, "self"
	end
	if not Squad.has(squad, to) then
		return false, "not_member"
	end
	squad.leader = to
	table.clear(squad.ready)
	return true, nil
end

-- Trưởng đổi trận đang chọn. Kiểm map và mức độ có thật hay không là việc của Shared/Systems/RaidPick (trước khi gọi hàm
-- này). Đổi khác lựa chọn cũ thì mọi người phải sẵn sàng lại.
function Squad.setPick(squad: Squad, by: number, pick: Pick): (boolean, Reason?)
	if squad.leader ~= by then
		return false, "not_leader"
	end
	if not samePick(squad.pick, pick) then
		squad.pick = table.clone(pick)
		table.clear(squad.ready)
	end
	return true, nil
end

-- Thành viên bấm sẵn sàng hoặc hủy. `atCarPark`: server đã kiểm người đó đang đứng ở bãi xe.
-- Hủy sẵn sàng luôn được (kể cả khi đã đi khỏi bãi xe).
function Squad.setReady(squad: Squad, userId: number, ready: boolean, atCarPark: boolean): (boolean, Reason?)
	if not Squad.has(squad, userId) then
		return false, "not_member"
	end
	if squad.leader == userId then
		return false, "leader"
	end
	if not ready then
		squad.ready[userId] = nil
		return true, nil
	end
	if squad.away[userId] then
		return false, "away"
	end
	if not atCarPark then
		return false, "not_at_car"
	end
	squad.ready[userId] = true
	return true, nil
end

-- Người chơi đi khỏi bãi xe: mất sẵn sàng. Trả về true khi có đổi.
function Squad.leftCarPark(squad: Squad, userId: number): boolean
	if squad.ready[userId] then
		squad.ready[userId] = nil
		return true
	end
	return false
end

-- Trưởng bấm vào trận được không. `max`: số người tối đa của trận đang chọn. Khi không được, trả thêm người gây ra
-- (người còn trong trận, người chưa sẵn sàng) để bảng ghi "Chờ {name} ...".
function Squad.canStart(squad: Squad, by: number, max: number): (boolean, Reason?, number?)
	if squad.leader ~= by then
		return false, "not_leader", nil
	end
	if #squad.members > max then
		return false, "too_many", nil
	end
	for _, member in squad.members do
		if squad.away[member] then
			return false, "away", member
		end
	end
	for _, member in squad.members do
		if member ~= squad.leader and not squad.ready[member] then
			return false, "not_ready", member
		end
	end
	return true, nil, nil
end

-- Cả tổ đội đã được đưa vào trận: mọi người tính là đang trong trận, hết sẵn sàng.
function Squad.start(squad: Squad)
	for _, member in squad.members do
		squad.away[member] = true
	end
	table.clear(squad.ready)
end

-- Một người về căn cứ (rút, chết, hết trận). Trả về true khi cả tổ đội đã về.
function Squad.back(squad: Squad, userId: number): boolean
	squad.away[userId] = nil
	return next(squad.away) == nil
end

-- Những người đang có mặt ở căn cứ (`present`) thì không còn trong trận. Dùng khi đọc lại bản ghi từ kho: bản đó có
-- thể cũ hơn lúc họ về (hai người về cùng lúc, mỗi lần ghi là ghi cả bản). Trả về true khi có đổi.
function Squad.arrived(squad: Squad, present: { number }): boolean
	local changed = false
	for _, userId in present do
		if squad.away[userId] then
			squad.away[userId] = nil
			changed = true
		end
	end
	return changed
end

-- Có ai còn trong trận không.
function Squad.anyAway(squad: Squad): boolean
	return next(squad.away) ~= nil
end

return Squad
