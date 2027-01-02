--!strict
-- Thông số chiến đấu (kế hoạch A4). Thông số tạm, chỉnh khi chơi thử.
-- Chỉ số từng vũ khí nằm ở Data/Weapons.

return table.freeze({
	maxHealth = 100,
	headshotMul = 1.5, -- trúng đầu tăng 50% (Tuán đặt)
	-- Ngắm: góc nhìn thứ nhất như PUBG (D-091): camera về mắt nhân vật, ẩn thân mình, góc nhìn hẹp; đi chậm 40%.
	-- aimFirstPerson = false thì về kiểu cũ: camera gần lại theo aimDistanceMul.
	aimFirstPerson = true,
	aimDistanceMul = 0.6,
	aimWalkMul = 0.6,
	aimFov = 55,
	normalFov = 65, -- D-095
	-- Server kiểm lệnh bắn: nòng súng cách đầu nhân vật tối đa bao nhiêu stud
	maxOriginOffset = 8,
	-- Cho phép bắn nhanh hơn nhịp súng một chút vì độ trễ mạng
	fireIntervalTolerance = 0.8,
	-- Lăn né: server coi là đang lăn trong khoảng này (giây), đạn và đòn không trúng
	rollInvulnerable = 0.4,
	rollCooldown = 0.9,
	-- TẠM: server tự tính thể lực cho lăn né (Shared/Core/RollGuard); thiếu dưới chừng này vẫn cho qua vì độ trễ mạng.
	rollSlack = 5,
	-- Hình nộm thử bắn: hồi đầy máu sau bao lâu không bị bắn
	dummyRegenDelay = 3,
	dummyDistance = 14,
	-- TẠM (GĐ1, phiếu GĐ1.2 mục 7): hàng hình nộm thử giáp cấp 1..count, cách nhau `gap` stud,
	-- cách điểm vào trận `distance` stud (xa hơn hình nộm không giáp).
	armorDummies = table.freeze({ count = 7, gap = 4, distance = 22 }),
	-- TẠM (GĐ4-SÚNG): đang ngắm thì độ nở tâm chỉ tính chừng này (mô phỏng cân bằng dùng cùng số).
	aimBloomMul = 0.4,
	-- TẠM (GĐ4-SÚNG): súng nạp từng viên mất thêm chừng này giây mở đầu trước viên thứ nhất.
	shellReloadOpen = 0.9,
	-- Bắn cả hai nòng một lần: sát thương mỗi viên chia đôi (Tuán 26/12).
	bothBarrelsMul = 0.5,
	-- TẠM (GĐ4-SÚNG): vừa bắn xong trong khoảng này (giây) thì súng còn giơ, bắn tiếp khi đang chạy không phải chờ lại.
	raisedFor = 0.6,
	-- Server: đã nhả cò rồi thì viên còn lại của loạt (hay viên chờ giơ súng) phải tới trong khoảng này (giây).
	triggerGrace = 1.2,
	-- TẠM (GĐ4-SÚNG): M134 đang quay nòng hay bắn thì tốc độ đi nhân thêm số này (Tuán 26/12: đi chậm, không chạy, không lăn).
	spinWalkMul = 0.5,
	-- Vệt đạn
	tracerLength = 6,
	tracerWidth = 0.12,
	-- Tâm ngắm: độ rộng nhỏ nhất (pixel)
	crosshairMinGap = 4,

	-- Giáp gặp đòn và sửa giáp (D-019, phiếu GĐ1.2). Phép tính ở Shared/Core/Armor.
	armor = table.freeze({
		-- TẠM (GĐ1): đạn bằng cấp giáp thì 80% sát thương lọt qua (D-019: "trừ đi một chút").
		equalPass = 0.8,
		-- TẠM (GĐ4-SÚNG): đạn thấp hơn giáp 1, 2, 3, 4, 5, 6 cấp thì lọt qua 55%, 35%, 20%, 12%, 7%, 4%
		-- (Tuán chọn 26/12: nhẹ lúc đầu, càng kém càng nặng; kém một cấp thì bắn giỏi vẫn thắng).
		belowPass = table.freeze({ 0.55, 0.35, 0.2, 0.12, 0.07, 0.04 }),
		-- TẠM (GĐ1): độ bền giáp mất trên mỗi điểm sát thương gốc, theo cấp xuyên 1..7
		-- (D-019: cấp càng cao giáp càng mòn nhiều). Viên 25 sát thương cấp 1 làm mòn 7,5; cấp 7 làm mòn 25.
		wearPerDamage = table.freeze({ 0.3, 0.4, 0.5, 0.6, 0.7, 0.85, 1 }),
		-- TẠM (GĐ1, D-053): sửa 10 điểm độ bền bằng đồ cùng cấp thì độ bền tối đa giảm 1.
		repairMaxLoss = 0.1,
		brokenRepairMul = 2, -- D-019 (Tuán đặt): để giáp hết hẳn độ bền rồi mới sửa thì mất gấp đôi
		kitTierStep = 1 / 3, -- D-019 (Tuán đặt): đồ sửa thấp hơn mỗi cấp, hồi giảm 1/3, phần mất tăng 1/3
		kitMaxGap = 3, -- D-019 (Tuán đặt): thấp hơn 3 cấp trở lên thì không sửa được
	}),
	-- TẠM (GĐ1, D-053): cấp xuyên chung của mọi vũ khí cận chiến của người chơi, ở mức thấp (D-019).
	meleePenTier = 1,
	-- TẠM (GĐ1): cấp xuyên đòn cắn của quái khi loại quái chưa được gán cấp (D-019 gán theo từng loại quái).
	monsterPenTier = 1,
	-- TẠM (GĐ1, phiếu GĐ1.3 mục 3): súng có đặc tính xuyên người (GunDef.pierce): mỗi người viên đạn đi qua
	-- thì sát thương còn lại nhân hệ số này. Viên bị giáp chặn thì dừng.
	pierceDamageMul = 0.6,
	-- TẠM (GĐ1, phiếu GĐ1.3 mục 8): tư thế cầm món trên tay. Tạm dùng tư thế cầm đồ mặc định của Roblox cho R15
	-- (hoạt ảnh "toolnone" của script Animate: tay phải giơ ra trước) tới khi có hoạt ảnh riêng. `fade`: giây chuyển.
	holdPose = table.freeze({ animation = "rbxassetid://507768375", fade = 0.15 }),
})
