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
	-- TẠM: thời gian gục và phạm vi cứu của đồng đội NPC trong cùng nhóm.
	rescue = { downSeconds = 22, holdSeconds = 3, allyRange = 30, reach = 4, healthFraction = 0.3 },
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

	-- GĐ5.1 (CX-024) — TOÀN BỘ các con số dưới đây là TẠM để chạy cơ chế, cân bằng lại sau khi nối đủ item thật.
	healthBarDuration = 5, -- giây hiện thanh máu địch sau khi trúng đòn (D-025, TẠM)
	factionAggroRange = 22, -- stud: cự ly gần Lính và Quái đánh nhau khi chưa thấy người chơi (D-008, TẠM)
	sniperFocusTime = 8, -- giây lính giữ hướng quan sát & nấp khi bị bắn từ ngoài tầm nhìn (TẠM)
	coverSearchMin = 12, -- stud: bán kính tối thiểu tìm vật nấp thật (TẠM)
	coverSearchMax = 20, -- stud: bán kính tối đa tìm vật nấp thật (TẠM)
	coverRest = 0.8, -- TẠM: giây ẩn sau vật nấp trước khi ló ra.
	coverPeekBurst = 2.2, -- giây ló bắn rồi thụt/đổi nhịp khi đang nấp (TẠM)
	flankAngleMin = 45, -- độ: góc bọc sườn tối thiểu (TẠM)
	flankAngleMax = 75, -- độ: góc bọc sườn tối đa (TẠM)
	flankStandOff = 22, -- stud: khoảng cách mục tiêu khi bọc sườn (TẠM)
	grenadeDodgeRadius = 10, -- stud: lính tản chạy nếu lựu đạn nổ rơi gần hơn mức này (TẠM)
	fireDodgeMargin = 3, -- stud: khoảng đệm thoát ra ngoài bán kính vùng lửa (TẠM)
	rewardXp = {
		normal = 40, -- TẠM
		elite = 90, -- TẠM
		boss = 250, -- TẠM (khung chờ Trùm thiết kế sau)
	},

	-- Phân bổ tạm 3 kiểu Quái tại điểm quái (TẠM, CX-024: cân bằng lại theo từng khu map sau).
	monsterWeights = {
		{ weight = 60, enemy = "enemy_monster_basic" },
		{ weight = 28, enemy = "enemy_monster_boar" },
		{ weight = 12, enemy = "enemy_monster_alpha" },
	},

	-- Tỷ lệ tạm lính cấp 1 xuất hiện dưới vai Lính Trinh sát SMG bọc sườn (TẠM, CX-024).
	scoutSwapChance = 0.35,

	-- Mỗi người lính bốc một bộ đồ lúc sinh ra, cấp càng cao càng hiếm; cấp 4 là lính tinh anh (D-104).
	-- TẠM cả bảng: cân bằng lại sau khi nối đủ item thật.
	soldierOutfits = {
		{
			weight = 40,
			enemy = "enemy_soldier_basic",
			armor = "gear_armor_t1",
			helmet = "gear_helmet_t1",
			ammo = "ammo_rifle_t1",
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
			{ item = "med_ct4", chance = 0.3 },
			{ item = "med_ct7", chance = 0.1 },
			{ item = "item_da9", chance = 0.15 },
			{ item = "item_nu2", chance = 0.15 },
			{ item = "gear_repair_armor_t1", chance = 0.05 },
			{ item = "gear_repair_helmet_t1", chance = 0.05 },
			{ item = "gear_rig_tn1a", chance = 0.06 },
			{ item = "gear_rig_tn1b", chance = 0.05 },
			{ item = "gear_rig_tn2a", chance = 0.04 },
			{ item = "gear_rig_tn2b", chance = 0.04 },
			{ item = "gear_rig_tn3a", chance = 0.03 },
			{ item = "gear_rig_tn3b", chance = 0.03 },
			{ item = "gear_rig_tn4a", chance = 0.02 },
			{ item = "gear_rig_tn4b", chance = 0.02 },
			{ item = "gear_rig_tn5a", chance = 0.01 },
			{ item = "gear_rig_tn5b", chance = 0.01 },
			{ item = "gear_backpack_bl1", chance = 0.05 },
			{ item = "gear_backpack_bl8", chance = 0.02 },
		},
	},
})
