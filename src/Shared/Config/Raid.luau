--!strict
-- Thông số rút, chết, tổng kết (bản giao phần 6, D-010; kế hoạch A7).
-- TẠM: chỉnh khi chơi thử. Vòng rút nằm ở bảng map (extractionRadius, Config/TestMap và Config/Map08).

return {
	extractTime = 10, -- giây đứng trong vòng rút thì tự rút (kế hoạch A7)
	checkInterval = 0.1, -- giây giữa hai lần server kiểm ai đang trong vòng rút
	deathScreenDelay = 2, -- giây từ lúc chết tới khi hiện màn tổng kết (TẠM, để thấy nhân vật ngã)
	extractScreenDelay = 0.5, -- giây từ lúc rút xong tới khi hiện màn tổng kết (TẠM)
	-- Bản đồ nhỏ trên PC (góc trên phải). Cỡ đo trên bản vẽ GĐ1.6-3a (Tuán chọn lại 23/12, D-099): đường kính cả viền
	-- khoảng 137 px ở màn 1600 x 900 (trước là 170 của bản vẽ chặng A).
	minimapSize = 136, -- px ở màn cao 900
	minimapPadding = 8, -- px chừa quanh map trong khung
}
