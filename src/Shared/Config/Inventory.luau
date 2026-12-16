--!strict
-- Thông số túi đồ và lục đồ (kế hoạch A6). Thông số tạm, chỉnh khi chơi thử.

return table.freeze({
	baseCells = 6, -- không balo
	quickSlots = 4, -- phím 4 đến 7
	openTime = 1.5, -- giây chờ khi mở vật chứa
	interactRange = 7, -- stud, phải đứng gần thế này mới lục, nhặt
	closeRange = 10, -- đi xa hơn thì màn chuyển đồ tự đóng
	stillTolerance = 1.5, -- stud, nhúc nhích quá thì hủy mở
	useWalkMul = 0.5, -- đi chậm lại khi đang dùng đồ
	dropDistance = 3, -- vứt đồ ra trước mặt
})
