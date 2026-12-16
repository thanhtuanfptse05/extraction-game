--!strict
-- Thông số chiến đấu (kế hoạch A4). Thông số tạm, chỉnh khi chơi thử.
-- Chỉ số từng vũ khí nằm ở Data/Weapons.

return table.freeze({
	maxHealth = 100,
	headshotMul = 1.5, -- trúng đầu tăng 50% (Tuán đặt)
	-- Ngắm: camera gần lại, đi chậm 40%
	aimDistanceMul = 0.6,
	aimWalkMul = 0.6,
	aimFov = 55,
	normalFov = 70,
	-- Server kiểm lệnh bắn: nòng súng cách đầu nhân vật tối đa bao nhiêu stud
	maxOriginOffset = 8,
	-- Cho phép bắn nhanh hơn nhịp súng một chút vì độ trễ mạng
	fireIntervalTolerance = 0.8,
	-- Lăn né: server coi là đang lăn trong khoảng này (giây), đạn và đòn không trúng
	rollInvulnerable = 0.4,
	rollCooldown = 0.9,
	-- Hình nộm thử bắn: hồi đầy máu sau bao lâu không bị bắn
	dummyRegenDelay = 3,
	dummyDistance = 14,
	-- Giật súng: camera tự hạ về dần sau loạt bắn (độ/giây)
	recoilRecover = 8,
	-- Vệt đạn
	tracerLength = 6,
	tracerWidth = 0.12,
	-- Tâm ngắm: độ rộng nhỏ nhất (pixel)
	crosshairMinGap = 4,
})
