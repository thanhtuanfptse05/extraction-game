--!strict
-- Lựa chọn trận trong bảng điều khiển ở bãi xe (phiếu GĐ3.3; D-002, D-003, D-013, D-014). Logic thuần, test bằng
-- tests/RaidPick.spec.luau. Danh mục map và luật của từng mức độ nằm ở Config/RaidMaps.
--
-- Luật thiết kế:
--   * Chọn map, mức độ và chế độ (PvE hoặc PvP); đi một mình cũng qua đúng bảng này (D-002, D-003, D-013).
--   * Ba mức độ: dễ, thường, khó; mỗi map có những mức nào tùy thiết kế của map (D-014). Map và mức độ không phải
--     mở khóa (D-014).
--   * PvP làm ở GĐ7: trong bảng hiện nhưng khóa (phiếu GĐ3).
-- Cách làm Claude theo (bản vẽ GĐ3.1, đề xuất 1 đã duyệt): "Map thử" chỉ hiện ở game Dev (`devOnly`).
-- Server không tin client (SYSTEMS-R02): mọi lựa chọn gửi lên đi qua `fromClient` rồi `validate`.

local Squad = require("./Squad")

local RaidPick = {}

-- Luật vào trận của một map ở một mức độ (GĐ3.4). Thiếu trường nào thì không có luật đó.
export type LevelRules = {
	maxSquad: number, -- số người tối đa của tổ đội
	tierMax: number?, -- cấp tối đa của giáp, đạn, đồ sửa giáp mang theo (cả ô an toàn)
	tierMin: number?, -- cấp tối thiểu của giáp thân đang mặc
	valueCap: number?, -- trần giá trị trang bị
	valueFloor: number?, -- sàn giá trị trang bị
}

export type MapEntry = {
	levels: { [string]: LevelRules }, -- khóa là Squad.Level
	devOnly: boolean?,
}

export type Catalog = {
	maps: { [string]: MapEntry },
	panel: { string }, -- thứ tự map trong bảng điều khiển
}

export type Reason = "map" | "level" | "mode" | "locked"

local LEVELS: { Squad.Level } = { "easy", "normal", "hard" }
local MODES: { Squad.Mode } = { "pve", "pvp" }
RaidPick.LEVELS = table.freeze(LEVELS)
RaidPick.MODES = table.freeze(MODES)
-- Chế độ chưa mở (PvP là GĐ7).
RaidPick.LOCKED_MODES = table.freeze({ pvp = true } :: { [string]: boolean })

local function isLevel(value: any): boolean
	return value == "easy" or value == "normal" or value == "hard"
end

local function isMode(value: any): boolean
	return value == "pve" or value == "pvp"
end

-- Map hiện trong bảng, theo thứ tự `panel`. Map chỉ có ở game Dev thì ẩn ở game chính.
function RaidPick.visible(catalog: Catalog, isDev: boolean): { string }
	local result: { string } = {}
	for _, id in catalog.panel do
		local entry = catalog.maps[id]
		if entry and (isDev or not entry.devOnly) and next(entry.levels) ~= nil then
			table.insert(result, id)
		end
	end
	return result
end

-- Các mức độ map có, theo thứ tự dễ, thường, khó.
function RaidPick.levelsOf(catalog: Catalog, map: string): { Squad.Level }
	local result: { Squad.Level } = {}
	local entry = catalog.maps[map]
	if entry == nil then
		return result
	end
	for _, level in LEVELS do
		if entry.levels[level] then
			table.insert(result, level)
		end
	end
	return result
end

-- Lựa chọn mặc định khi bảng mở lần đầu: map đầu tiên hiện được, mức thấp nhất của nó, PvE.
function RaidPick.default(catalog: Catalog, isDev: boolean): Squad.Pick?
	local map = RaidPick.visible(catalog, isDev)[1]
	if map == nil then
		return nil
	end
	local levels: { Squad.Level } = RaidPick.levelsOf(catalog, map)
	local level: Squad.Level? = levels[1]
	if level == nil then
		return nil
	end
	local pick: Squad.Pick = { map = map, level = level, mode = "pve" }
	return pick
end

-- Đọc lựa chọn client gửi lên. nil khi sai kiểu. Chưa xét map có thật hay không (xem `validate`).
function RaidPick.fromClient(value: any): Squad.Pick?
	if type(value) ~= "table" then
		return nil
	end
	local map, level, mode = value.map, value.level, value.mode
	if type(map) ~= "string" or #map == 0 or #map > 40 or not isLevel(level) or not isMode(mode) then
		return nil
	end
	return { map = map, level = level, mode = mode }
end

-- Lựa chọn có chơi được không: map hiện được, map có mức đó, chế độ đã mở.
function RaidPick.validate(catalog: Catalog, pick: Squad.Pick, isDev: boolean): (boolean, Reason?)
	local entry = catalog.maps[pick.map]
	if entry == nil or (entry.devOnly and not isDev) or table.find(catalog.panel, pick.map) == nil then
		return false, "map"
	end
	if entry.levels[pick.level] == nil then
		return false, "level"
	end
	if not isMode(pick.mode) then
		return false, "mode"
	end
	if RaidPick.LOCKED_MODES[pick.mode] then
		return false, "locked"
	end
	return true, nil
end

-- Luật vào trận của lựa chọn; nil khi map hay mức độ không có.
function RaidPick.rules(catalog: Catalog, pick: Squad.Pick): LevelRules?
	local entry = catalog.maps[pick.map]
	return entry and entry.levels[pick.level]
end

-- Số người tối đa của lựa chọn; lựa chọn không có thật thì 1 (chỉ đi một mình).
function RaidPick.maxSquad(catalog: Catalog, pick: Squad.Pick): number
	local rules = RaidPick.rules(catalog, pick)
	return if rules then rules.maxSquad else 1
end

return RaidPick
