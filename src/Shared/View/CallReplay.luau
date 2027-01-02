--!strict
-- Thay một bảng hàm (HUD) bằng bản dựng mới mà nơi gọi không biết: mọi lời gọi qua `proxy` đi tới bản hiện tại,
-- và lời gọi gần nhất của mỗi hàm được nhớ để gọi lại trên bản mới khi `swap`. Hàm trong `transient` (báo ngắn,
-- dấu trúng đạn) không nhớ. Dùng cho UI/HudSwap (HUD dựng lại khi máy đổi giữa bàn phím và cảm ứng, lỗi 22/12:
-- chọn máy giả lập sau khi Play thì HUD giữ bố cục máy tính). Logic thuần, test bằng Lune.

export type Replay = {
	proxy: any,
	current: () -> any,
	swap: (target: any) -> (),
}

type Call = { name: string, args: { n: number, [number]: any } }

local CallReplay = {}

function CallReplay.new(target: any, transient: { string }?): Replay
	local current = target
	local calls: { Call } = {}
	local at: { [string]: number } = {}
	local skip: { [string]: boolean } = {}
	if transient then
		for _, name in transient do
			skip[name] = true
		end
	end

	local proxy = setmetatable({}, {
		__index = function(_, key: string): any
			local value = current[key]
			if type(value) ~= "function" then
				return value
			end
			return function(...: any): ...any
				if not skip[key] then
					local call: Call = { name = key, args = table.pack(...) }
					local index = at[key]
					if index then
						calls[index] = call
					else
						table.insert(calls, call)
						at[key] = #calls
					end
				end
				return current[key](...)
			end
		end,
	})

	return {
		proxy = proxy,
		current = function(): any
			return current
		end,
		-- Gọi lại theo thứ tự lần đầu mỗi hàm được gọi (hàm đăng ký như onClick đứng trước các lần cập nhật).
		swap = function(nextTarget: any)
			current = nextTarget
			for _, call in calls do
				local fn = current[call.name]
				if type(fn) == "function" then
					fn(table.unpack(call.args, 1, call.args.n))
				end
			end
		end,
	}
end

return CallReplay
