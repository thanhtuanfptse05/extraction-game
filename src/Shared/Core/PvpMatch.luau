--!strict
-- Logic thuần cho trận nhiều tổ đội PvP (GĐ7.2, GĐ7.3, D-023, CX-026). Test bằng Lune.
--   * Chia tổ hợp điểm vào + điểm rút riêng ở phía đối diện cho từng tổ đội, không trùng nhau.
--   * Chỉ tổ đội sở hữu mới rút được ở điểm rút của mình.
--   * Xác người chơi: đồng đội không lục được xác đồng đội; tổ đội khác lục được mọi đồ họ mất.
--   * Đồng hồ PvP về 0 -> chưa rút tính là chết.

local PvpConfig = require("../Config/Pvp")
local RaidLayout = require("./RaidLayout")

export type SquadAssignment = {
	spawnIndex: number,
	extractIndices: { number },
}

local PvpMatch = {}

local function distSq(ax: number, az: number, bx: number, bz: number): number
	local dx = ax - bx
	local dz = az - bz
	return dx * dx + dz * dz
end

-- Xếp danh sách chỉ số điểm rút ưu tiên xa điểm vào nhất (phía đối diện của map, D-023).
local function oppositeExtracts(spawn: RaidLayout.Spawn, extracts: { RaidLayout.Extract }): { number }
	if spawn.extracts and #spawn.extracts > 0 then
		return table.clone(spawn.extracts)
	end
	local scored: { { index: number, d2: number } } = {}
	for i, ex in extracts do
		table.insert(scored, { index = i, d2 = distSq(spawn.x, spawn.z, ex.x, ex.z) })
	end
	table.sort(scored, function(a, b)
		if a.d2 == b.d2 then
			return a.index < b.index
		end
		return a.d2 > b.d2
	end)
	local take = math.min(2, #scored)
	local out: { number } = {}
	for i = 1, take do
		table.insert(out, scored[i].index)
	end
	return out
end

-- Chia tổ hợp (điểm vào, các điểm rút riêng) cho danh sách tổ đội; không tổ đội nào dùng chung điểm vào nếu còn đủ.
function PvpMatch.assignSpawns(
	squadIds: { string },
	spawns: { RaidLayout.Spawn },
	extracts: { RaidLayout.Extract },
	randInt: ((number, number) -> number)?
): { [string]: SquadAssignment }
	local out: { [string]: SquadAssignment } = {}
	if #spawns == 0 or #squadIds == 0 then
		return out
	end
	local pool: { number } = {}
	for i = 1, #spawns do
		table.insert(pool, i)
	end
	-- Trộn Fisher-Yates nếu có randInt
	if randInt then
		for i = #pool, 2, -1 do
			local j = randInt(1, i)
			pool[i], pool[j] = pool[j], pool[i]
		end
	end
	-- Một lối riêng cho mỗi đội, ưu tiên cặp đã định sẵn. Không tái sử dụng khi hết lối.
	local used: { [number]: boolean } = {}
	local nextSquad = 1
	for _, index in pool do
		local id = squadIds[nextSquad]
		if not id then
			break
		end
		for _, exit in oppositeExtracts(spawns[index], extracts) do
			if extracts[exit] and not used[exit] then
				used[exit] = true
				out[id] = { spawnIndex = index, extractIndices = { exit } }
				nextSquad += 1
				break
			end
		end
	end
	return out
end

function PvpMatch.encodeIndices(indices: { number }): string
	local parts: { string } = {}
	for _, idx in indices do
		table.insert(parts, tostring(idx))
	end
	return table.concat(parts, ",")
end

function PvpMatch.decodeIndices(raw: any): { number }
	local out: { number } = {}
	if type(raw) ~= "string" or #raw == 0 then
		return out
	end
	for token in string.gmatch(raw, "%d+") do
		local n = tonumber(token)
		if n and n >= 1 then
			table.insert(out, math.floor(n))
		end
	end
	return out
end

function PvpMatch.canUseExtract(allowedIndices: { number }, extractIndex: number): boolean
	return table.find(allowedIndices, extractIndex) ~= nil
end

-- Luật lục xác người chơi (D-023): đồng đội cùng tổ đội KHÔNG lục được; tổ đội khác lục được hết.
-- Người đi một mình có squadId = "solo:<userId>" nên luôn khác mọi người khác.
function PvpMatch.canLootCorpse(looterSquadId: string?, corpseSquadId: string?): boolean
	if corpseSquadId == nil or corpseSquadId == "" then
		return true
	end
	if looterSquadId == nil or looterSquadId == "" then
		return true
	end
	return looterSquadId ~= corpseSquadId
end

function PvpMatch.isExpired(endsAt: number?, now: number): boolean
	return endsAt ~= nil and now >= endsAt
end

-- Số tổ đội tối đa và thời lượng một trận PvP của một map (bảng ở Config/Pvp; map không ghi riêng thì dùng mặc định).
function PvpMatch.maxSquadsFor(mapId: string): number
	return PvpConfig.maxSquadsByMap[mapId] or PvpConfig.defaultMaxSquads
end

function PvpMatch.matchDurationFor(mapId: string): number
	return PvpConfig.matchDurationByMap[mapId] or PvpConfig.defaultMatchDuration
end

return PvpMatch
