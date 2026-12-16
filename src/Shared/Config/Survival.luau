--!strict
-- Đói và khát (Cơ chế cốt lõi, phần "Bổ sung: đói và khát"; phiếu A8, Tuán duyệt 16/12).
-- TẠM: mọi con số chỉnh khi chơi thử.

return {
	max = 100, -- thanh đói và thanh khát, vào trận đầy
	hungerEmptyAfter = 15 * 60, -- giây từ đầy tới cạn nếu không ăn
	thirstEmptyAfter = 10 * 60, -- giây từ đầy tới cạn nếu không uống
	emptyStaminaMul = 2, -- một thanh cạn: thể lực tốn gấp đôi (thiết kế)
	starveDamagePerSecond = 1, -- cả hai cạn: mất máu dần
	tickInterval = 0.5, -- giây giữa hai lần server tính
	drainTestMul = 1, -- chỉ để thử: đặt 20 để thanh cạn nhanh gấp 20 lần
}
