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
	-- TẠM: người chơi rời chỗ quá chừng này stud thì lính đang đuổi tính lại đường, không chạy tới chỗ cũ rồi mới quay.
	chaseDrift = 8,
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

	-- Mỗi người lính bốc một bộ đồ lúc sinh ra, cấp càng cao càng hiếm; cấp 4 là lính tinh anh (D-104).
	-- TẠM cả bảng: hệ thống đồ chưa làm thật, sau này thay ở đây.
	soldierOutfits = {
		{
			weight = 40,
			enemy = "enemy_soldier_basic",
			armor = "gear_armor_t1",
			helmet = "gear_helmet_t1",
			ammo = "ammo_rifle_sample",
		},
		{
			weight = 30,
			enemy = "enemy_soldier_basic",
			armor = "gear_armor_t2",
			helmet = "gear_helmet_t2",
			ammo = "ammo_rifle_t2",
		},
		{
			weight = 20,
			enemy = "enemy_soldier_basic",
			armor = "gear_armor_t3",
			helmet = "gear_helmet_t3",
			ammo = "ammo_rifle_t3",
		},
		{
			weight = 10,
			enemy = "enemy_soldier_heavy",
			armor = "gear_armor_t4",
			helmet = "gear_helmet_t3",
			ammo = "ammo_rifle_t4",
		},
	},
	-- Món lính đang mang còn lại trong xác với tỷ lệ này, không phải lúc nào cũng đủ (D-105). TẠM cả bảng.
	-- Đồ bán trong balo của xác bốc theo bảng loot_soldier_corpse (Data/LootTables), không theo bảng này.
	corpseKeep = {
		weapon = 0.35,
		armor = 0.5,
		helmet = 0.5,
		ammo = 0.7,
		ammoCount = { min = 10, max = 25 },
		pocket = {
			{ item = "med_bandage", chance = 0.3 },
			{ item = "med_first_aid", chance = 0.1 },
			{ item = "item_canned_food", chance = 0.15 },
			{ item = "item_water_bottle", chance = 0.15 },
			{ item = "gear_repair_armor_t1", chance = 0.05 },
			{ item = "gear_repair_helmet_t1", chance = 0.05 },
			{ item = "gear_rig_light", chance = 0.06 },
			{ item = "gear_rig_tn1b", chance = 0.05 },
			{ item = "gear_rig_tn2a", chance = 0.04 },
			{ item = "gear_rig_tn2b", chance = 0.04 },
			{ item = "gear_rig_standard", chance = 0.03 },
			{ item = "gear_rig_tn3b", chance = 0.03 },
			{ item = "gear_rig_tn4a", chance = 0.02 },
			{ item = "gear_rig_tn4b", chance = 0.02 },
			{ item = "gear_rig_heavy", chance = 0.01 },
			{ item = "gear_rig_tn5b", chance = 0.01 },
			{ item = "gear_backpack_small", chance = 0.05 },
			{ item = "gear_backpack_large", chance = 0.02 },
			{ item = "gear_flashlight", chance = 0.05 },
		},
	},
})
