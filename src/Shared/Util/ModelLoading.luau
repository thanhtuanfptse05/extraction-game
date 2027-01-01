--!strict
-- Không thử lại các lỗi thiếu quyền, mã sai hoặc hình học không khớp.
local Loading = {}
function Loading.transient(message: string): boolean
	local s = string.lower(message)
	local code = string.match(s, "%f[%d]([45]%d%d)%f[%D]")
	if code then
		return code == "429" or code == "408" or code == "500" or code == "502" or code == "503" or code == "504"
	end
	return string.find(s, "too many requests", 1, true) ~= nil
		or string.find(s, "timed out", 1, true) ~= nil
		or string.find(s, "timeout", 1, true) ~= nil
		or string.find(s, "throttl", 1, true) ~= nil
end

function Loading.key(color: string, transparent: boolean): string?
	local id = string.match(color, "^rbxassetid://(%d+)$")
	if not id then
		return nil
	end
	return "M" .. id .. (if transparent then "T" else "")
end

-- Giữ riêng từng yêu cầu. Chỉ luồng điều phối chờ giữa hai lượt khởi chạy.
type Job = { run: () -> (), next: Job? }
function Loading.queue(limit: number, step: number, defer: (() -> ()) -> (), sleep: (number) -> (), clock: () -> number)
	local head: Job? = nil
	local tail: Job? = nil
	local active = 0
	local scheduled = false
	local after = 0
	local function pump()
		if scheduled or head == nil or active >= limit then
			return
		end
		scheduled = true
		defer(function()
			while head and active < limit do
				while after > clock() do
					sleep(math.max(0, after - clock()))
				end
				local current = head :: Job
				head = current.next
				if not head then
					tail = nil
				end
				active += 1
				after = clock() + step
				defer(function()
					local ok, err = pcall(function()
						current.run()
						return true
					end)
					active -= 1
					pump()
					if not ok then
						error(err)
					end
				end)
			end
			scheduled = false
		end)
	end
	return function(run: () -> (), pause: number?)
		local job: Job = { run = run, next = nil }
		if tail then
			tail.next = job
		else
			head = job
		end
		tail = job
		if pause then
			after = math.max(after, clock() + pause)
		end
		pump()
	end
end
return Loading
