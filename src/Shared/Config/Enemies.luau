--!strict
-- Hành vi kẻ địch (kế hoạch A5). Thông số tạm, chỉnh khi chơi thử.
-- Chỉ số từng loại địch nằm ở Data/Enemies.

return table.freeze({
	thinkInterval = 0.2, -- giây giữa hai lần nghĩ
	hearRange = 80, -- nghe tiếng súng trong bán kính này khi khẩu súng không ghi độ ồn (GunDef.noise, GĐ1.3)
	hearOffset = 10, -- đi tới gần chỗ phát ra, lệch ngẫu nhiên tới chừng này
	callRange = 30, -- lính gọi đồng bọn trong bán kính này
	-- TẠM: đi tới chỗ nghe súng hay đi về chỗ mà quá chừng này giây chưa tới (đường bị chặn) thì thôi, để không đi mãi.
	walkTimeout = 45,
	loseTrackTime = 8, -- mất dấu chừng này giây thì quay về
	wanderRadius = 18, -- quái đi lang thang quanh chỗ của nó
	patrolRadius = 14, -- lính đi tuần quanh chỗ đứng
	idlePause = { min = 2, max = 5 }, -- đứng nghỉ giữa hai lần đi
	eyeHeight = 1.5,
	monstersPerSpot = 2,
	soldierFaceTime = 0.6, -- lính quay về phía mục tiêu trước khi bắn
	corpseLifetime = 0, -- 0 = xác nằm đến hết trận
	-- Mỗi con nhìn lệch đôi chút so với số gốc trong Data/Enemies (Tuán chọn 16/12; chi tiết từng con làm sau).
	-- 0.1 = tầm nhìn và góc nhìn mỗi con nhân ngẫu nhiên trong khoảng 0,9 đến 1,1 lúc sinh ra.
	visionRangeSpread = 0.1,
	visionAngleSpread = 0.1,
	-- Kỹ thuật, không phải luật chơi (map lớn có vài trăm chỗ địch; TẠM, chỉnh khi đo tải):
	-- kẻ địch chỉ được sinh ra khi có người chơi còn sống tới gần chỗ của nó trong wakeRadius stud. Số này lớn hơn
	-- tầm máy người chơi tải map (320 stud) và tầm nghe tiếng súng to nhất (180), nên người chơi không thấy khác.
	wakeRadius = 350,
	wakePerTick = 6, -- mỗi nhịp nghĩ sinh nhiều nhất chừng này con, tránh khựng máy chủ
	-- Kẻ địch đang nhàn mà mọi người chơi ở xa hơn sleepRadius thì đứng yên, không nghĩ, không tìm đường.
	sleepRadius = 450,
})
