--!strict
-- Bus sự kiện của lõi phía server (docs/kien-truc.md nguyên lý 5 và mục 3.5, phiếu GĐ0.7).
-- Lõi phát bản tin sau khi đã ghi trạng thái; hệ thống vệ tinh và phần hiển thị tự nghe. Người phát không biết ai nghe.
--   Events.on("HealthChanged", function(info) ... end)
--   Events.emit("HealthChanged", { ... })
-- Mỗi người nghe chạy trong luồng riêng (task.spawn), như các hàm đăng ký `onX` trước đây: người nghe được phép chờ
-- và một người nghe lỗi không chặn người khác. Tên sự kiện và dữ liệu kèm theo: bảng ở mục 3.5 của docs/kien-truc.md.
--
-- Bước nối (`Events.onStep`, `Events.step`): dùng khi lõi phải chờ phần việc của hệ thống vệ tinh xong rồi mới đi
-- tiếp, ví dụ chốt nhiệm vụ trước khi ghi hồ sơ cuối trận. Người nghe chạy ngay trong luồng của lõi, lần lượt theo thứ tự
-- đăng ký (thứ tự Init, tức theo tên module); một người nghe lỗi thì ghi log và lõi đi tiếp. Người nghe chỉ được sửa
-- bảng dữ liệu kèm theo khi mục 3.5 ghi rõ trường đó là để điền.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EventBus = require(ReplicatedStorage.Shared.Core.EventBus)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local bus = EventBus.new(function(event: string, message: string)
	Log.error(`Sự kiện {event}: {message}`)
end, function(handler: EventBus.Handler, payload: any)
	task.spawn(handler, payload)
end)

-- Người nghe của các bước nối, theo tên bước. Không dùng EventBus: người nghe ở đây được phép chờ, nên bộ đếm tầng
-- lồng của EventBus (chống vòng lặp) sẽ đếm nhầm các lần chạy song song của nhiều người chơi.
local stepHandlers: { [string]: { EventBus.Handler } } = {}

local Events = {}

Events.bus = bus

-- Nghe một sự kiện. Trả về hàm gỡ.
function Events.on(event: string, handler: EventBus.Handler): () -> ()
	return EventBus.on(bus, event, handler)
end

-- Phát một sự kiện. Trả về số người nghe đã được gọi.
function Events.emit(event: string, payload: any): number
	return EventBus.emit(bus, event, payload)
end

-- Nối một phần việc vào một bước của lõi. Trả về hàm gỡ.
function Events.onStep(event: string, handler: EventBus.Handler): () -> ()
	local list = stepHandlers[event]
	if list == nil then
		list = {}
		stepHandlers[event] = list
	end
	table.insert(list, handler)
	return function()
		local current = stepHandlers[event]
		local index = if current then table.find(current, handler) else nil
		if current and index then
			-- Chép ra bảng mới để lần chạy đang dở (đang giữ bảng cũ) không bị lệch chỉ số.
			local copy = table.clone(current)
			table.remove(copy, index)
			stepHandlers[event] = copy
		end
	end
end

-- Chạy một bước: gọi lần lượt mọi người nghe và chờ từng người xong. Trả về số người nghe đã được gọi.
function Events.step(event: string, payload: any): number
	local list = stepHandlers[event]
	if list == nil then
		return 0
	end
	for _, handler in list do
		local ok, message = pcall(function(): nil
			handler(payload)
			return nil
		end)
		if not ok then
			Log.error(`Bước {event}: {message}`)
		end
	end
	return #list
end

return Events
