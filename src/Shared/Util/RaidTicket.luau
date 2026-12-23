--!strict
-- Thông tin trận server căn cứ gửi sang server trận (hợp đồng GĐ3.0): phần logic thuần.
-- Không đụng engine, test bằng tests/RaidTicket.spec.luau. Phần đọc ghi MemoryStore ở Server/Services/RaidTicketService.
--   * Mỗi người một bản, khóa theo userId. Mọi người cùng `raid` (ReservedServerId) vào cùng một server riêng.
--   * Không gửi qua TeleportData: dữ liệu đó đi qua máy người chơi (CLAUDE.md, luật code). Server trận vẫn kiểm
--     lại hình dạng bản đọc được, vì MemoryStore có thể còn bản cũ hay hỏng.

local Types = require("../Contracts/Types")

local RaidTicket = {}

local LEVELS = { easy = true, normal = true, hard = true }
local MODES = { pve = true, pvp = true }

-- Khóa của một người trong MemoryStore.
function RaidTicket.key(userId: number): string
	return `ticket_{userId}`
end

-- Bản thông tin trận cho cả tổ đội (mọi thành viên cùng một bản).
function RaidTicket.make(squad: Types.Squad, raid: string, homeBase: number?, now: number): Types.RaidTicket
	return {
		raid = raid,
		squad = squad.id,
		leader = squad.leader,
		members = table.clone(squad.members),
		pick = { map = squad.pick.map, level = squad.pick.level, mode = squad.pick.mode },
		homeBase = homeBase,
		issued = now,
	}
end

local function isId(value: any): boolean
	return type(value) == "number" and value == math.floor(value) and value ~= 0
end

local function isText(value: any): boolean
	return type(value) == "string" and #value > 0 and #value <= 64
end

-- Bản đọc được có dùng được cho `userId` không: đúng hình dạng, người đó có trong tổ đội, trưởng là thành viên,
-- chưa quá `maxAge` giây. Trả về bản đã chép sạch (chỉ các trường của hợp đồng), hoặc nil và lý do (để ghi log).
function RaidTicket.validate(value: any, userId: number, now: number, maxAge: number): (Types.RaidTicket?, string?)
	if type(value) ~= "table" then
		return nil, "không có"
	end
	if not isText(value.raid) or not isText(value.squad) then
		return nil, "thiếu raid hay squad"
	end
	if not isId(value.leader) or type(value.issued) ~= "number" then
		return nil, "thiếu leader hay issued"
	end
	if now - value.issued > maxAge or value.issued - now > maxAge then
		return nil, "quá hạn"
	end
	local members = value.members
	if type(members) ~= "table" or #members == 0 or #members > 8 then
		return nil, "danh sách thành viên sai"
	end
	local list: { number } = {}
	local seen: { [number]: boolean } = {}
	for _, member in ipairs(members) do
		if not isId(member) or seen[member] then
			return nil, "thành viên sai hay lặp"
		end
		seen[member] = true
		table.insert(list, member)
	end
	if #list ~= #members then
		return nil, "danh sách thành viên có lỗ"
	end
	if not seen[userId] then
		return nil, "người này không có trong tổ đội"
	end
	if not seen[value.leader] then
		return nil, "trưởng không có trong tổ đội"
	end
	local pick = value.pick
	if type(pick) ~= "table" or not isText(pick.map) or not LEVELS[pick.level] or not MODES[pick.mode] then
		return nil, "lựa chọn trận sai"
	end
	local homeBase = value.homeBase
	if homeBase ~= nil and not isId(homeBase) then
		return nil, "số căn cứ sai"
	end
	return {
		raid = value.raid,
		squad = value.squad,
		leader = value.leader,
		members = list,
		pick = { map = pick.map, level = pick.level, mode = pick.mode },
		homeBase = homeBase,
		issued = value.issued,
	},
		nil
end

-- Server trận đã nhận trận `current` (bản đầu tiên đọc được); bản của người tới sau có cùng trận không.
-- current nil: server chưa nhận trận nào, bản nào cũng được.
function RaidTicket.accepts(current: string?, ticket: Types.RaidTicket): boolean
	return current == nil or current == ticket.raid
end

-- Hai người có cùng tổ đội trong trận này không (cả hai bản phải cùng trận và cùng tổ đội).
function RaidTicket.sameSquad(a: Types.RaidTicket?, b: Types.RaidTicket?): boolean
	return a ~= nil and b ~= nil and a.raid == b.raid and a.squad == b.squad
end

-- Bản dùng khi không chuyển place được (Studio, game chưa đủ hai place): mỗi người một tổ đội riêng, hoặc
-- mọi người trong server là một tổ đội khi thử hai người trong Studio (thuộc tính Workspace StudioSquad).
function RaidTicket.offline(
	userIds: { number },
	userId: number,
	together: boolean,
	pick: Types.RaidPick,
	now: number
): Types.RaidTicket
	local members = if together then table.clone(userIds) else { userId }
	if not table.find(members, userId) then
		table.insert(members, userId)
	end
	table.sort(members)
	return {
		raid = "local",
		squad = if together then "local" else `local_{userId}`,
		leader = members[1],
		members = members,
		pick = { map = pick.map, level = pick.level, mode = pick.mode },
		homeBase = nil,
		issued = now,
	}
end

return RaidTicket
