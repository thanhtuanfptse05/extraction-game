--!strict
-- Cách đánh của năm con quái Hồ Marlow (GĐ5.6, D-183 đến D-188, D-191, D-192; bản thiết kế docs/design/GD5/quai.md).
-- MỌI SỐ LÀ TẠM, chỉnh khi chơi thử. Máu, tốc độ, sát thương đòn chính, tầm nhìn nằm ở Data/Enemies.
-- Đơn vị: stud, giây, stud mỗi giây, độ. "Với" là khoảng cách từ tâm quái tới tâm người trên mặt phẳng.

return table.freeze({
	-- Bầy sói (Sói và Sói đầu đàn): vây vòng quanh, thay phiên lao vào.
	pack = {
		ring = 14, -- bán kính vòng vây
		leaderRing = 20, -- đầu đàn đứng phía sau bầy
		slack = 6, -- lệch khỏi vòng vây chưa quá chừng này thì được lao vào
		small = 3, -- bầy còn chừng này con trở xuống thì mỗi lúc một con lao vào
		slotsSmall = 1,
		slots = 2,
		slotsFrenzy = 4, -- sau tiếng hú
		stepAngle = 35, -- mỗi lượt nghĩ nhắm tới điểm cách chừng này độ trên vòng
		gapRatio = 0.45, -- con phía trước gần hơn chừng này phần quãng tới con phía sau thì đổi chiều, để bầy giãn đều
		turnHold = 0.8, -- vừa đổi chiều thì giữ chừng này giây, khỏi quay qua quay lại
		rest = { min = 1.2, max = 2.4 }, -- nghỉ giữa hai lần cắn của một con
		leaderRest = { min = 4, max = 6 }, -- đầu đàn chỉ thỉnh thoảng mới lao vào
		panicTime = 4, -- đầu đàn chết: bầy lùi ra chừng này
		panicRing = 30,
		panicTurns = { 0, 40, -40, 80, -80 }, -- đường lùi thẳng bị chắn thì thử lệch sang bên chừng này độ
		denReach = 5, -- con bỏ chạy tới gần ổ chừng này là tới nơi
	},
	-- Cắn lướt: đứng gầm, lao thẳng, đớp một cái khi chạy ngang, chạy vượt qua.
	bite = {
		ready = 0.4,
		speed = 26,
		past = 9, -- chạy quá mục tiêu chừng này
		side = 1.4, -- nhắm lệch sang bên để chạy ngang qua người, không húc thẳng vào người
		reach = 2.6,
		maxTime = 1.6,
	},
	-- Lợn rừng húc thẳng. Cự ly và thời gian nghỉ ở Data/Enemies (chargeRange, chargeCooldown).
	charge = {
		ready = 0.8,
		speed = 30,
		past = 14,
		reach = 3,
		maxTime = 2.2,
		stun = 3, -- đâm vào cây, đá, tường
		turn = 0.8, -- trượt dài rồi quay lại
	},
	-- Lợn rừng hất nanh khi bị áp sát.
	toss = {
		ready = 0.4,
		range = 5, -- áp sát tới mức này thì hất
		reach = 6.5,
		arc = 150,
		damage = 15,
		push = 8,
		pushTime = 0.25,
		cooldown = 2.5,
	},
	-- Sói đầu đàn hú. Tầm gọi ở Data/Enemies (callPackRange).
	howl = {
		time = 2,
		frenzy = 8, -- bầy đánh dồn chừng này giây
		cooldown = 25,
	},
	-- Linh miêu vồ từ bụi, rồi ở lại cào.
	pounce = {
		min = 12,
		max = 25,
		ready = 0.6,
		speed = 42,
		past = 1.5,
		reach = 2.8,
		maxTime = 0.9,
		leap = 0.8, -- bật đi ngay với chừng này phần của tốc độ, không lấy đà từ đầu
	},
	claw = { damage = 10, every = 0.6, reach = 4.5 },
	bushSearch = 60, -- tìm bụi để nấp quanh chỗ của nó; không có bụi thì nấp tại chỗ
	bushTall = 1.8, -- bụi cao từ chừng này mới che được nó; trên Hồ Marlow chỉ có dương xỉ (2,14)
	-- Gấu: gầm dọa trước, lùi ra thì tha.
	bear = {
		warn = 40, -- thấy người trong tầm này thì đứng lên gầm
		near = 20, -- tới gần hơn là đánh
		patience = 5, -- đứng lại trong tầm dọa quá chừng này giây là đánh
		leave = 50, -- ra xa hơn là nó thôi
		provoked = 8, -- bị bắn thì đuổi ít nhất chừng này giây dù người bắn đứng ngoài tầm
		rageAt = 0.3, -- dưới 30% máu
		rageMul = 1.25,
	},
	swipe = { ready = 0.6, range = 7, reach = 8, arc = 120 },
	stomp = { ready = 1, range = 10, radius = 12, damage = 25, cooldown = 8 },

	-- Lúc lao, cứ chừng này giây đo một lần xem có bị kẹt không. Lần đầu chờ lâu hơn vì quái còn đang lấy đà.
	jam = { first = 0.5, every = 0.3 },
	recover = 0.5, -- đứng lại một nhịp sau mỗi đòn
	turnSpeed = 420, -- độ mỗi giây, lúc nhắm mục tiêu trước khi ra đòn

	-- Mỗi chỗ quái chỉ một loại. Mỗi trận xáo bộ bài của loại chỗ đó (poolKey của điểm địch) rồi chia lần lượt cho các chỗ
	-- có mặt; nhiều chỗ hơn số lá thì chia tiếp từ lá đầu.
	decks = {
		den = {
			{ { enemy = "enemy_monster_wolf", count = 5 }, { enemy = "enemy_monster_alpha", count = 1 } },
			{ { enemy = "enemy_monster_wolf", count = 5 }, { enemy = "enemy_monster_alpha", count = 1 } },
			{ { enemy = "enemy_monster_boar", count = 3 } },
			{ { enemy = "enemy_monster_bear", count = 1 } },
		},
		forest = {
			{ { enemy = "enemy_monster_wolf", count = 3 } },
			{ { enemy = "enemy_monster_wolf", count = 3 } },
			{ { enemy = "enemy_monster_boar", count = 2 } },
			{ { enemy = "enemy_monster_lynx", count = 1 } },
			{ { enemy = "enemy_monster_lynx", count = 1 } },
		},
	} :: { [string]: { { { enemy: string, count: number } } } },
})
