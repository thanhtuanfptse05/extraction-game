--!strict
-- Cấu hình Giao dịch ở Quán rượu (GĐ4.6, D-015, D-062, D-065, D-070 K2, CX-022).

local TradeConfig = {
	-- Số ô đồ tối đa mỗi bên trong một phiên giao dịch.
	maxSlots = 8,
	-- Khay xếp thành lưới 4 × 2 (D-178): súng lớn chiếm 2 ô nên mỗi bên đặt được nhiều nhất 4 khẩu.
	columns = 4,
	-- Chênh lệch giá trị tối đa giữa hai bên (30%, CX-022; bỏ tặng không 1 chiều).
	maxDiffRatio = 0.30,
	-- Tổng phí 5% trên tổng giá trị 2 bên, chia đôi trừ ví mỗi bên (2,5% mỗi bên, tối thiểu 1 tiền).
	feeRate = 0.05,
	minFeeEach = 1,
	-- Thời gian đếm ngược sau khi cả hai cùng bấm Accept (giây, CX-022).
	countdownSeconds = 5,
	-- Khoảng cách tương tác bàn trao đổi (stud, TẠM).
	interactRange = 10,
	interactSlack = 3,
	closeDistance = 14,
	-- Nhận diện bàn trao đổi và chủ quán rượu trong khu tavern.
	tableNpcId = "trade_table",
	tableTag = "TradeTable",
	keeperNpcId = "tavern_keeper",
	-- Giá tính phí riêng cho món không có giá NPC mua lại (vd skin Robux, D-062). TẠM rỗng tới GĐ8.
	specialValues = {} :: { [string]: number },
}

return table.freeze(TradeConfig)
