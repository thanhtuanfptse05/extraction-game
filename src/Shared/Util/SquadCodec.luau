--!strict
-- Đổi bản ghi tổ đội (Types.Squad) sang dạng lưu được ở MemoryStore và ngược lại (phiếu GĐ3.2). Logic thuần, test
-- bằng tests/SquadCodec.spec.luau. Phần đọc ghi ở Server/Services/SquadStoreService.
--   * MemoryStore lưu JSON: bảng khóa số (`ready`, `away`) sẽ thành khóa chuỗi, nên lưu thành danh sách userId.
--   * Đọc lại thì kiểm hình dạng: bản cũ, hỏng hay do bản game khác ghi thì bỏ, không tin.

local Types = require("../Contracts/Types")

local SquadCodec = {}

export type Stored = {
	id: string,
	leader: number,
	members: { number },
	ready: { number },
	away: { number },
	pick: Types.RaidPick,
}

local MAX_MEMBERS = 8
local LEVELS = { easy = true, normal = true, hard = true }
local MODES = { pve = true, pvp = true }

local function isId(value: any): boolean
	return type(value) == "number" and value == math.floor(value) and value > 0
end

local function isText(value: any, max: number): boolean
	return type(value) == "string" and #value > 0 and #value <= max
end

local function list(set: { [number]: boolean }, members: { number }): { number }
	local result: { number } = {}
	for _, userId in members do
		if set[userId] then
			table.insert(result, userId)
		end
	end
	return result
end

function SquadCodec.encode(squad: Types.Squad): Stored
	return {
		id = squad.id,
		leader = squad.leader,
		members = table.clone(squad.members),
		ready = list(squad.ready, squad.members),
		away = list(squad.away, squad.members),
		pick = { map = squad.pick.map, level = squad.pick.level, mode = squad.pick.mode },
	}
end

-- Đọc lại; nil và lý do khi sai hình dạng.
function SquadCodec.decode(value: any): (Types.Squad?, string?)
	if type(value) ~= "table" then
		return nil, "không phải bảng"
	end
	if not isText(value.id, 64) or not isId(value.leader) then
		return nil, "thiếu id hay leader"
	end
	local members = value.members
	if type(members) ~= "table" or #members == 0 or #members > MAX_MEMBERS then
		return nil, "danh sách thành viên sai"
	end
	local squad: Types.Squad = {
		id = value.id,
		leader = value.leader,
		members = {},
		ready = {},
		away = {},
		pick = { map = "", level = "easy", mode = "pve" },
	}
	local seen: { [number]: boolean } = {}
	for _, userId in members do
		if not isId(userId) or seen[userId] then
			return nil, "thành viên sai hay trùng"
		end
		seen[userId] = true
		table.insert(squad.members, userId)
	end
	if not seen[squad.leader] then
		return nil, "trưởng không ở trong tổ đội"
	end
	for _, pair in { { value.ready, squad.ready }, { value.away, squad.away } } do
		local source = pair[1]
		local target = pair[2] :: { [number]: boolean }
		if source ~= nil and type(source) ~= "table" then
			return nil, "ready hay away sai"
		end
		for _, userId in source or {} do
			if seen[userId] then
				target[userId] = true
			end
		end
	end
	squad.ready[squad.leader] = nil
	local pick = value.pick
	if type(pick) ~= "table" or not isText(pick.map, 40) or not LEVELS[pick.level] or not MODES[pick.mode] then
		return nil, "lựa chọn trận sai"
	end
	squad.pick = { map = pick.map, level = pick.level, mode = pick.mode }
	return squad, nil
end

return SquadCodec
