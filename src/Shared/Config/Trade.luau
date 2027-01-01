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
	-- Khoảng bấm của chủ quán và của từng ghế (stud, TẠM); server cộng thêm `interactSlack` cho lệch mạng.
	interactRange = 10,
	seatRange = 6,
	interactSlack = 3,
	-- Ghế ngồi giao dịch (D-181): 6 bàn, mỗi bàn hai ghế đối diện. Số là độ lệch x, z so với mốc `trade_table` của map
	-- (đo trên Cửa Hầm 16B, mốc ở -88, 158), nên dời cả quán thì chỉ cần dời mốc. Ghế đã có hình sẵn trong map; server
	-- đặt thêm một Seat vô hình lên mỗi ghế.
	tableNpcId = "trade_table",
	seatTag = "TradeSeat",
	seatY = -0.8, -- tâm Seat so với mốc (mặt ghế cao 2,0 so với sàn, mốc cao 2,7)
	seatSize = { x = 2, y = 0.2, z = 2 },
	tables = {
		{ { x = -3.0, z = -2.8 }, { x = -2.7, z = 6.5 } },
		{ { x = -3.2, z = -8.3 }, { x = -3.5, z = -17.5 } },
		{ { x = -3.8, z = -24.9 }, { x = -4.1, z = -34.1 } },
		{ { x = 18.5, z = -0.8 }, { x = 18.9, z = 8.5 } },
		{ { x = 17.6, z = -27.5 }, { x = 17.3, z = -36.7 } },
		{ { x = 6.2, z = -48.7 }, { x = -2.8, z = -48.4 } },
	},
	keeperNpcId = "tavern_keeper",
	-- Giá tính phí riêng cho món không có giá NPC mua lại (vd skin Robux, D-062). TẠM rỗng tới GĐ8.
	specialValues = {} :: { [string]: number },
}

return table.freeze(TradeConfig)
