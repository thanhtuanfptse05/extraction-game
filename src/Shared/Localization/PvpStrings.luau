--!strict
-- Bảng chuỗi dịch cho khung cơ chế PvP GĐ7 (CX-026).

local PvpStrings: { [string]: { en: string, vi: string, context: string? } } = {
	["pvp.clock"] = {
		en = "PvP {time}",
		vi = "PvP {time}",
		context = "Đồng hồ đếm ngược ở giữa mép trên màn hình trong trận PvP",
	},
	["pvp.corpse_title"] = {
		en = "Player corpse",
		vi = "Xác người chơi",
		context = "Tiêu đề vật chứa khi lục xác người chơi tổ đội khác trong PvP",
	},
	["pvp.entry_recheck_failed"] = {
		en = "Queue cancelled: a squad member no longer meets the map gear rules.",
		vi = "Đã rời hàng chờ: có thành viên không còn đủ điều kiện đồ vào map.",
		context = "Báo ngắn khi xét lại điều kiện đồ lúc mở trận PvP bị rớt (D-073)",
	},
	["pvp.mixed_platform"] = {
		en = "Mixed PC and mobile squads cannot join PvP (PvE only).",
		vi = "Tổ đội lẫn PC và điện thoại không vào PvP được (chỉ chơi PvE).",
		context = "Báo ngắn khi tổ đội có cả PC và điện thoại bấm vào hàng chờ PvP (D-027, D-029)",
	},
	["pvp.no_loot_teammate"] = {
		en = "You cannot loot a teammate's corpse.",
		vi = "Không thể lục xác đồng đội.",
		context = "Báo ngắn khi bấm mở xác đồng đội trong PvP (D-023)",
	},
	["pvp.queue_banner"] = {
		en = "PvP Queue ({platform}) · {time}",
		vi = "Đang chờ PvP ({platform}) · {time}",
		context = "Thanh trạng thái hàng chờ PvP ở căn cứ (đi lại mua bán tự do)",
	},
	["pvp.queue_cancel"] = {
		en = "Cancel",
		vi = "Hủy chờ",
		context = "Nút hủy hàng chờ PvP ở căn cứ",
	},
	["pvp.queue_joined"] = {
		en = "Joined PvP queue. You may walk and shop freely in base.",
		vi = "Đã vào hàng chờ PvP. Bạn có thể đi lại, mua bán tự do trong căn cứ.",
		context = "Báo ngắn khi vào hàng chờ PvP (D-060, CX-026)",
	},
	["pvp.queue_left"] = {
		en = "Left PvP queue.",
		vi = "Đã rời hàng chờ PvP.",
		context = "Báo ngắn khi hủy hàng chờ PvP",
	},
	["pvp.refund_delivered"] = {
		en = "Returned {count} item(s) lost to a banned cheater into your mailbox.",
		vi = "Đã hoàn {count} món đồ bị mất vì kẻ gian lận vào Hòm nhận đồ.",
		context = "Báo ngắn ở căn cứ khi nhận đồ hoàn chống gian lận (D-029, CX-026)",
	},
	["pvp.summary_players"] = {
		en = "Players eliminated: {count}",
		vi = "Người chơi đã hạ: {count}",
		context = "Dòng riêng trên màn tổng kết cho số người chơi tổ đội khác đã hạ (D-056)",
	},
	["pvp.time_up"] = {
		en = "Match timer expired — failed to extract.",
		vi = "Hết giờ trận PvP — rút không kịp.",
		context = "Báo ngắn khi đồng hồ PvP về 0 và người chơi bị tính là chết (D-023)",
	},
}

return PvpStrings
