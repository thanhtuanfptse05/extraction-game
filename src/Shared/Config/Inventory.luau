--!strict
-- Thông số túi đồ và lục đồ (kế hoạch A6). Thông số tạm, chỉnh khi chơi thử.

return table.freeze({
	shopLines = 100, -- TAM: server limit, tray scrolls horizontally
	baseCells = 6, -- không balo
	safeCells = 2, -- ô an toàn mặc định 2 ô (D-012, số của thiết kế, không phải số tạm)
	-- Ngăn dùng nhanh cố định khi không đeo túi đeo ngực (D-086). TẠM: thiết kế chỉ nói "vài ô"; 4 để giữ
	-- bản vẽ GĐ1.6 (phím 4 đến 7). Túi đeo ngực thêm ngăn sau các ô này (ItemDef.pouches, D-087).
	quickSlots = 4,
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
