--!strict
-- Bus sự kiện của lõi (docs/kien-truc.md nguyên lý 5, phiếu GĐ0.7 đợt 1). Logic thuần, test bằng Lune.
-- Lõi phát bản tin thuần dữ liệu; hệ thống vệ tinh và phần hiển thị tự nghe. Người phát không biết ai nghe.
--   local bus = EventBus.new()
--   local off = EventBus.on(bus, "Killed", function(info) ... end)
--   EventBus.emit(bus, "Killed", { victim = 12, source = 7 })
--   off()
-- Luật:
--   * Gọi người nghe ngay trong lúc emit, theo thứ tự đăng ký.
--   * Một người nghe lỗi không chặn người nghe khác; lỗi được báo qua `onError` (mặc định: bỏ qua).
--   * Đăng ký trong lúc đang phát thì lần phát đó chưa gọi tới; gỡ trong lúc đang phát thì không bị gọi nữa.
--   * Người nghe được phát tiếp sự kiện khác. Lồng quá `MAX_DEPTH` tầng là vòng lặp: báo lỗi và dừng nhánh đó.
--   * `run` (tùy chọn): cách gọi một người nghe. Mặc định gọi thẳng và bắt lỗi. Trong Roblox, bus của server
--     đưa vào `task.spawn` để mỗi người nghe chạy trong luồng riêng và được phép chờ, như các hàm đăng ký cũ.

export type Handler = (payload: any) -> ()

type Listener = { handler: Handler, active: boolean, once: boolean }

export type Runner = (handler: Handler, payload: any) -> ()

export type Bus = {
	listeners: { [string]: { Listener } },
	depth: number,
	onError: (event: string, message: string) -> (),
	run: Runner?,
}

local EventBus = {}

EventBus.MAX_DEPTH = 32

local function ignore(_event: string, _message: string) end

function EventBus.new(onError: ((event: string, message: string) -> ())?, run: Runner?): Bus
	return { listeners = {}, depth = 0, onError = onError or ignore, run = run }
end

local function add(bus: Bus, event: string, handler: Handler, once: boolean): () -> ()
	local list = bus.listeners[event]
	if list == nil then
		list = {}
		bus.listeners[event] = list
	end
	local listener: Listener = { handler = handler, active = true, once = once }
	table.insert(list, listener)
	return function()
		if not listener.active then
			return
		end
		listener.active = false
		local current = bus.listeners[event]
		if current then
			local index = table.find(current, listener)
			if index then
				-- Chép ra bảng mới để lần phát đang chạy (đang giữ bảng cũ) không bị lệch chỉ số.
				local copy = table.clone(current)
				table.remove(copy, index)
				if #copy > 0 then
					bus.listeners[event] = copy
				else
					bus.listeners[event] = nil
				end
			end
		end
	end
end

-- Nghe một sự kiện. Trả về hàm gỡ; gọi nhiều lần không sao.
function EventBus.on(bus: Bus, event: string, handler: Handler): () -> ()
	return add(bus, event, handler, false)
end

-- Nghe đúng một lần.
function EventBus.once(bus: Bus, event: string, handler: Handler): () -> ()
	return add(bus, event, handler, true)
end

-- Phát một sự kiện. Trả về số người nghe đã được gọi.
function EventBus.emit(bus: Bus, event: string, payload: any): number
	local list = bus.listeners[event]
	if list == nil then
		return 0
	end
	if bus.depth >= EventBus.MAX_DEPTH then
		bus.onError(event, `sự kiện lồng quá {EventBus.MAX_DEPTH} tầng, có thể là vòng lặp`)
		return 0
	end
	bus.depth += 1
	local called = 0
	-- `list` không bị sửa tại chỗ: đăng ký mới nối vào cuối (dừng ở độ dài lúc bắt đầu), gỡ thì thay bảng khác.
	local count = #list
	for index = 1, count do
		local listener = list[index]
		if listener.active then
			if listener.once then
				listener.active = false
			end
			called += 1
			local handler = listener.handler
			local run = bus.run
			if run then
				run(handler, payload)
			else
				local ok, message = pcall(function(): nil
					handler(payload)
					return nil
				end)
				if not ok then
					bus.onError(event, tostring(message))
				end
			end
		end
	end
	bus.depth -= 1
	-- Dọn người nghe một lần đã dùng.
	local current = bus.listeners[event]
	if current then
		local kept: { Listener } = {}
		for _, listener in current do
			if listener.active then
				table.insert(kept, listener)
			end
		end
		if #kept > 0 then
			bus.listeners[event] = kept
		else
			bus.listeners[event] = nil
		end
	end
	return called
end

-- Số người đang nghe một sự kiện.
function EventBus.count(bus: Bus, event: string): number
	local list = bus.listeners[event]
	if list == nil then
		return 0
	end
	local total = 0
	for _, listener in list do
		if listener.active then
			total += 1
		end
	end
	return total
end

return EventBus
