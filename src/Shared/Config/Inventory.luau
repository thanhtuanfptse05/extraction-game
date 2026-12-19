--!strict
-- Thông số túi đồ và lục đồ (kế hoạch A6). Thông số tạm, chỉnh khi chơi thử.

return table.freeze({
	baseCells = 6, -- không balo
	safeCells = 2, -- ô an toàn mặc định 2 ô (D-012, số của thiết kế, không phải số tạm)
	quickSlots = 4, -- phím 4 đến 7
	openTime = 1.5, -- giây chờ khi mở vật chứa
	interactRange = 7, -- stud, phải đứng gần thế này mới lục, nhặt
	closeRange = 10, -- đi xa hơn thì màn chuyển đồ tự đóng
	stillTolerance = 1.5, -- stud, nhúc nhích quá thì hủy mở
	useWalkMul = 0.5, -- đi chậm lại khi đang dùng đồ
	dropDistance = 3, -- vứt đồ ra trước mặt
	-- GĐ1.1, TẠM (thiết kế chưa có số): đồ vứt trong bán kính này gom chung một rương đồ rơi (D-026, D-030)
	dropChestRadius = 6,
	-- GĐ1.1, TẠM: góc lệch (độ) coi như cùng hướng khi xếp thứ tự chọn giữa nhiều thứ lục được (D-026)
	lootPickAngleStep = 20,
	historySize = 200, -- số giao dịch gần nhất giữ trong bộ nhớ cho mỗi người chơi (GĐ0.3)
})
