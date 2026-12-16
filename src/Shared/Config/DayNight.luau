--!strict
-- Ngày và đêm trong một trận (bản giao phần 2, D-006; kế hoạch chặng A, A3).
-- TẠM: mọi con số là thông số chỉnh khi test.

local DayNight = {
	cycleMinutes = 12, -- một vòng ngày đêm
	startClock = 8, -- trận bắt đầu lúc 8 giờ sáng

	-- Mốc giờ: sáng hẳn từ dayStart tới duskStart, tối hẳn từ nightStart tới dawnStart, giữa là chuyển dần.
	dawnStart = 5,
	dayStart = 7,
	duskStart = 17,
	nightStart = 20,

	-- Vùng nhìn: ban ngày lấy theo Config/Vision, ban đêm co lại tới các số dưới.
	coneRangeNight = 30,
	fadeRangeNight = 35,
	fadeBrightnessDay = 0.3,
	fadeBrightnessNight = 0.12,

	-- Ánh sáng chung của thế giới (xám 0 đến 255).
	ambientDay = 60,
	ambientNight = 8,
	outdoorAmbientDay = 85,
	outdoorAmbientNight = 18,

	-- Kẻ địch là lính nhìn ngắn đi ban đêm (A5 dùng), quái hoang không bị ảnh hưởng.
	soldierVisionNight = 0.6,
}

return DayNight
