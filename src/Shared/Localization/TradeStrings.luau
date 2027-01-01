--!strict
-- Chuỗi đa ngôn ngữ en/vi cho Giao dịch ở Quán rượu GĐ4.6 (CX-022).
local strings: { [string]: { en: string, vi: string, context: string? } } = {
	["npc.trade_table"] = { en = "Trade Table", vi = "Bàn Trao Đổi" },
	["trade.seat.sit"] = { en = "Sit down", vi = "Ngồi xuống" },
	["trade.seat.sit_with"] = {
		en = "Sit opposite {name}",
		vi = "Ngồi đối diện {name}",
		context = "Prompt on an empty chair when someone already sits across the table",
	},
	["trade.seat.stand"] = { en = "Stand up", vi = "Đứng dậy" },
	["trade.seat.waiting"] = {
		en = "Waiting for someone to sit opposite",
		vi = "Đang chờ người ngồi đối diện",
	},
	["trade.prompt.keeper"] = { en = "Rules", vi = "Hỏi luật" },
	["trade.keeper.info"] = {
		en = "Sit at a table. When someone sits opposite you, trading opens. 5% fee split between both players, value difference within 30%.",
		vi = "Ngồi vào bàn, có người ngồi đối diện thì bảng giao dịch mở. Phí 5% chia đôi, chênh lệch giá trị không quá 30%.",
	},

	["trade.title"] = { en = "Tavern Trade", vi = "Giao dịch Quán rượu" },
	["trade.badge"] = { en = "5% Fee Split · Max 30% Diff", vi = "Phí 5% chia đôi · Lệch tối đa 30%" },
	["trade.wallet"] = { en = "Wallet: {amount}", vi = "Ví: {amount}" },
	["trade.you"] = { en = "You ({name})", vi = "Bạn ({name})" },
	["trade.partner"] = { en = "Partner ({name})", vi = "Đối phương ({name})" },
	["trade.partner_empty"] = { en = "Other player", vi = "Người chơi khác" },
	["trade.ready"] = { en = "Ready", vi = "Sẵn sàng" },
	["trade.not_ready"] = { en = "Not Ready", vi = "Chưa sẵn sàng" },
	["trade.cash_offer"] = { en = "Cash Offer", vi = "Tiền đặt lên" },
	["trade.value"] = { en = "Value: {amount}", vi = "Giá trị: {amount}" },
	["trade.fee"] = { en = "Fee (2.5%): {amount}", vi = "Phí (2,5%): {amount}" },
	["trade.diff_ok"] = {
		en = "Value difference: {pct}% (Max 30%) · Trade Balanced",
		vi = "Chênh lệch giá trị: {pct}% (Tối đa 30%) · Hợp lệ",
	},
	["trade.diff_bad"] = {
		en = "Value difference: {pct}% (Max 30%) · Must be within 30%",
		vi = "Chênh lệch giá trị: {pct}% (Tối đa 30%) · Vượt mức cho phép",
	},
	["trade.need_both"] = {
		en = "Both sides must offer items or cash (no one-way gifts).",
		vi = "Cả hai bên phải đặt đồ hoặc tiền (không tặng 1 chiều).",
	},
	["trade.funds_low"] = {
		en = "Both players need enough wallet cash to cover offer + 2.5% fee.",
		vi = "Cả hai bên cần đủ tiền ví trả tiền đặt lên và phí 2,5%.",
	},
	["trade.overflow"] = { en = "Overflow items go to Mailbox", vi = "Đầy balo chuyển vào Hòm nhận đồ" },
	["trade.btn.accept"] = { en = "Accept", vi = "Chấp nhận" },
	["trade.btn.unready"] = { en = "Cancel Ready", vi = "Hủy sẵn sàng" },
	["trade.btn.countdown"] = { en = "Confirming in {sec}s…", vi = "Chốt sau {sec}s…" },
	["trade.btn.cancel"] = { en = "Cancel", vi = "Hủy" },
	["trade.btn.add_item"] = { en = "+ Add from Bag", vi = "+ Thêm từ balo" },
	["trade.picker.title"] = { en = "Select Bag Item", vi = "Chọn đồ từ balo" },
	["trade.picker.empty"] = {
		en = "No tradeable items in backpack.",
		vi = "Không có món giao dịch được trong balo.",
	},

	["trade.notice.blocked"] = {
		en = "Trading is restricted on this account by Roblox policy.",
		vi = "Tài khoản này bị Roblox hạn chế tính năng trao đổi.",
	},
	["trade.notice.taken"] = {
		en = "Someone is already sitting here.",
		vi = "Ghế này có người ngồi rồi.",
	},
	["trade.notice.seated"] = {
		en = "Stand up first.",
		vi = "Đứng dậy trước đã.",
	},
	["trade.notice.partner_left"] = {
		en = "{name} left the table.",
		vi = "{name} đã rời bàn.",
	},
	["trade.notice.partner_left_items"] = {
		en = "{name} left the table. Items on it were returned.",
		vi = "{name} đã rời bàn. Đồ trên bàn đã được trả lại.",
	},
	["trade.notice.cancelled"] = {
		en = "Trade cancelled. Items returned.",
		vi = "Đã hủy giao dịch. Đồ đã được trả lại.",
	},
	["trade.notice.done"] = { en = "Trade completed!", vi = "Giao dịch thành công!" },
}

return strings
