--!strict
-- Lý do khi một chỗ tương tác chưa dùng được (Tuán 01/01/2027: mỗi lần bị từ chối phải có lý do). Dùng chung cho cửa
-- hàng, khu y tế, giường, thang máy, bàn chế và ghế giao dịch.
local strings: { [string]: { en: string, vi: string, context: string? } } = {
	["interact.notice.far"] = {
		en = "You are too far away. Move closer.",
		vi = "Bạn đang đứng xa quá, lại gần hơn nhé.",
	},
	["interact.notice.loading"] = {
		en = "Your data is still loading. Try again in a moment.",
		vi = "Dữ liệu của bạn đang tải, thử lại sau ít giây.",
	},
	["interact.notice.unavailable"] = {
		en = "You can't use this right now.",
		vi = "Lúc này chưa dùng được.",
	},
	["interact.notice.screen_open"] = {
		en = "Close the open screen first.",
		vi = "Đóng màn đang mở trước đã.",
	},
	["room.notice.no_access"] = {
		en = "You can't enter that room anymore.",
		vi = "Bạn không còn vào được phòng đó.",
	},
}

return strings
