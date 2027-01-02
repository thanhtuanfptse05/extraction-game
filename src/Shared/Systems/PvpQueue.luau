--!strict
-- Logic thuần cho hàng chờ ghép trận PvP (GĐ7.1, D-023, D-027, D-029, D-060, D-073, CX-026). Test bằng Lune.
--   * Cụm hàng chờ theo (map, level, platform): tách hẳn PC và điện thoại.
--   * Tổ đội lẫn PC và điện thoại không vào PvP được (chỉ chơi PvE).
--   * Đi một mình và tổ đội nhiều người chung hàng chờ.
--   * Mở trận ngay khi đủ số tổ đội của map HOẶC tổ đội chờ lâu nhất hết `waitSeconds` (kể cả chỉ 1 tổ đội).

local Fsm = require("../Core/Fsm")
local Types = require("../Contracts/Types")

export type Entry = {
	squadId: string,
	map: string,
	level: Types.RaidLevel,
	platform: Types.Platform,
	members: { number },
	queuedAt: number,
}

export type ReadyMatch = {
	bucket: string,
	map: string,
	level: Types.RaidLevel,
	platform: Types.Platform,
	entries: { Entry },
	reason: "full" | "timeout",
}

export type State = {
	bySquad: { [string]: Entry },
	buckets: { [string]: { Entry } },
}

local PvpQueue = {}

-- Một tổ đội với hàng chờ PvP (docs/kien-truc.md mục 3.4): chưa xếp hàng; đang chờ ghép; đã ghép và đang được đưa
-- vào trận. Đưa xong hay không đưa được đều về lại từ đầu.
PvpQueue.phases = Fsm.define({
	name = "PvpQueue",
	initial = "idle",
	transitions = {
		idle = { "queued" },
		queued = { "idle", "launching" },
		launching = { "idle" },
	},
})

function PvpQueue.new(): State
	return {
		bySquad = {},
		buckets = {},
	}
end

function PvpQueue.bucketKey(map: string, level: Types.RaidLevel, platform: Types.Platform): string
	return `{map}|{level}|{platform}`
end

-- Kiểm tra đồng nhất nền tảng của tổ đội (D-027, D-029): toàn bộ PC -> "pc", toàn bộ ĐT -> "mobile", lẫn -> nil.
function PvpQueue.resolvePlatform(platforms: { Types.Platform }): (Types.Platform?, string?)
	if #platforms == 0 then
		return nil, "empty"
	end
	local first = platforms[1]
	if first ~= "pc" and first ~= "mobile" then
		return nil, "invalid"
	end
	for i = 2, #platforms do
		if platforms[i] ~= first then
			return nil, "mixed_platform"
		end
	end
	return first, nil
end

function PvpQueue.enqueue(state: State, entry: Entry): boolean
	if state.bySquad[entry.squadId] then
		return false
	end
	local key = PvpQueue.bucketKey(entry.map, entry.level, entry.platform)
	local bucket = state.buckets[key]
	if bucket == nil then
		bucket = {}
		state.buckets[key] = bucket
	end
	table.insert(bucket, entry)
	state.bySquad[entry.squadId] = entry
	return true
end

function PvpQueue.dequeue(state: State, squadId: string): Entry?
	local existing = state.bySquad[squadId]
	if existing == nil then
		return nil
	end
	state.bySquad[squadId] = nil
	local key = PvpQueue.bucketKey(existing.map, existing.level, existing.platform)
	local bucket = state.buckets[key]
	if bucket then
		for i, item in bucket do
			if item.squadId == squadId then
				table.remove(bucket, i)
				break
			end
		end
		if #bucket == 0 then
			state.buckets[key] = nil
		end
	end
	return existing
end

function PvpQueue.get(state: State, squadId: string): Entry?
	return state.bySquad[squadId]
end

-- Rút các trận đã sẵn sàng mở: đủ số tổ đội tối đa của map, hoặc tổ đội đầu hàng chờ quá `waitSeconds` (kể cả 1 đội).
function PvpQueue.popReadyMatches(
	state: State,
	now: number,
	maxSquadsOf: (string) -> number,
	waitSeconds: number
): { ReadyMatch }
	local matches: { ReadyMatch } = {}
	local keys: { string } = {}
	for key in state.buckets do
		table.insert(keys, key)
	end
	table.sort(keys)

	for _, key in keys do
		local bucket = state.buckets[key]
		while bucket and #bucket > 0 do
			local head = bucket[1]
			local limit = math.max(1, maxSquadsOf(head.map))
			local reason: ("full" | "timeout")? = nil
			if #bucket >= limit then
				reason = "full"
			elseif now - head.queuedAt >= waitSeconds then
				reason = "timeout"
			end
			if reason == nil then
				break
			end
			local take = math.min(limit, #bucket)
			local chosen: { Entry } = {}
			for _ = 1, take do
				local item = table.remove(bucket, 1) :: Entry
				state.bySquad[item.squadId] = nil
				table.insert(chosen, item)
			end
			table.insert(matches, {
				bucket = key,
				map = head.map,
				level = head.level,
				platform = head.platform,
				entries = chosen,
				reason = reason,
			})
			if #bucket == 0 then
				state.buckets[key] = nil
				break
			end
		end
	end
	return matches
end

return PvpQueue
