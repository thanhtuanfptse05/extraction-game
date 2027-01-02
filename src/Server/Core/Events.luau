--!strict
-- Bus sự kiện của lõi phía server (docs/kien-truc.md nguyên lý 5 và mục 3.5, phiếu GĐ0.7).
-- Lõi phát bản tin sau khi đã ghi trạng thái; hệ thống vệ tinh và phần hiển thị tự nghe. Người phát không biết ai nghe.
--   Events.on("HealthChanged", function(info) ... end)
--   Events.emit("HealthChanged", { ... })
-- Mỗi người nghe chạy trong luồng riêng (task.spawn), như các hàm đăng ký `onX` trước đây: người nghe được phép chờ
-- và một người nghe lỗi không chặn người khác. Tên sự kiện và dữ liệu kèm theo: bảng ở mục 3.5 của docs/kien-truc.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EventBus = require(ReplicatedStorage.Shared.Core.EventBus)
local Log = require(ReplicatedStorage.Shared.Util.Log)

local bus = EventBus.new(function(event: string, message: string)
	Log.error(`Sự kiện {event}: {message}`)
end, function(handler: EventBus.Handler, payload: any)
	task.spawn(handler, payload)
end)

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

return Events
