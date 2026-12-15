--!strict
-- Sổ ghi lỗi gần nhất, logic thuần (test được bằng Lune).
-- Giữ tối đa `capacity` lỗi mới nhất; lỗi trùng nội dung chỉ tăng bộ đếm.

export type Entry = {
	message: string,
	trace: string,
	source: string,
	count: number,
	firstAt: number,
	lastAt: number,
}

export type ErrorLog = {
	add: (self: ErrorLog, message: string, trace: string, source: string, now: number) -> Entry,
	recent: (self: ErrorLog) -> { Entry },
	total: (self: ErrorLog) -> number,
}

local ErrorLog = {}

function ErrorLog.new(capacity: number): ErrorLog
	assert(capacity >= 1, "capacity phải >= 1")
	local entries: { Entry } = {}
	local byKey: { [string]: Entry } = {}
	local totalCount = 0

	local log = {}

	function log.add(_self: ErrorLog, message: string, trace: string, source: string, now: number): Entry
		totalCount += 1
		local key = `{source}\0{message}`
		local existing = byKey[key]
		if existing then
			existing.count += 1
			existing.lastAt = now
			return existing
		end
		local entry: Entry = {
			message = message,
			trace = trace,
			source = source,
			count = 1,
			firstAt = now,
			lastAt = now,
		}
		table.insert(entries, entry)
		byKey[key] = entry
		if #entries > capacity then
			local dropped = table.remove(entries, 1) :: Entry
			byKey[`{dropped.source}\0{dropped.message}`] = nil
		end
		return entry
	end

	function log.recent(_self: ErrorLog): { Entry }
		return table.clone(entries)
	end

	function log.total(_self: ErrorLog): number
		return totalCount
	end

	return (log :: any) :: ErrorLog
end

return ErrorLog
