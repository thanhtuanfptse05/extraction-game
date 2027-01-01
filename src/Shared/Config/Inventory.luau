--!strict
-- Thông số túi đồ và lục đồ (kế hoạch A6). Thông số tạm, chỉnh khi chơi thử.

return table.freeze({
	shopLines = 100, -- TAM: server limit, tray scrolls horizontally
	baseCells = 6, -- không balo
	-- Số cột lưới (D-178): súng lớn chiếm 2 ô liền nhau nên lưới phải giống nhau ở server, máy tính và điện thoại.
	columns = 4, -- balo
	boxColumns = 5, -- rương, hòm, xác
	safeCells = 2, -- ô an toàn mặc định 2 ô (D-012, số của thiết kế, không phải số tạm)
	-- GĐ4 trang-bi.md: 2 ô mặc định, túi ngực thêm từ 1 đến 5 ô.
	quickSlots = 2,
	-- Tối đa số ngăn dùng nhanh kể cả túi đeo ngực: phím 4, 5, 6, 7, 8, 9, 0. TẠM.
	quickMax = 7,
	openTime = 1.5, -- giây chờ khi mở vật chứa
	interactRange = 7, -- stud, phải đứng gần thế này mới lục, nhặt
	closeRange = 10, -- đi xa hơn thì màn chuyển đồ tự đóng
	reachHeight = 8, -- TẠM: stud chênh cao tối đa giữa người và thứ lục được (không lục xuyên sàn)
	stillTolerance = 1.5, -- stud, nhúc nhích quá thì hủy mở
	useWalkMul = 0.5, -- đi chậm lại khi đang dùng đồ
	dropDistance = 3, -- vứt đồ ra trước mặt
	-- GĐ1.1, TẠM (thiết kế chưa có số): đồ vứt trong bán kính này gom chung một rương đồ rơi (D-026, D-030)
	dropChestRadius = 6,
	-- GĐ1.1, TẠM: góc lệch (độ) coi như cùng hướng khi xếp thứ tự chọn giữa nhiều thứ lục được (D-026)
	lootPickAngleStep = 20,
	historySize = 200, -- số giao dịch gần nhất giữ trong bộ nhớ cho mỗi người chơi (GĐ0.3)
})
