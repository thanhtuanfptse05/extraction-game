--!strict
-- Thông số tầm nhìn giới hạn (bản giao phần 1, D-005).
-- TẠM: mọi con số ở đây là thông số chỉnh khi test, Tuán chưa cho số. Sửa ở đây, không sửa trong code.

local Vision = {
	-- Bật hay tắt cả hệ thống vùng nhìn.
	enabled = true,

	-- Mắt nhân vật cao hơn tâm thân (HumanoidRootPart) bao nhiêu stud.
	eyeHeight = 1.5,

	-- Vùng nhìn rõ phía trước: đèn hình nón. Roblox giới hạn tầm đèn tối đa 60 stud.
	coneRange = 60,
	coneAngle = 70, -- độ, cả bề rộng của nón
	coneBrightness = 3,
	coneTiltDown = 8, -- độ, chúc nón xuống đất một chút

	-- Vòng nhìn thấy sát quanh thân.
	bodyRadius = 8,
	bodyBrightness = 2,

	-- Bên ngoài vùng nhìn rõ: tối dần theo khoảng cách.
	fadeRange = 60,
	fadeBrightness = 0.12, -- rất yếu, để vật đang chạy còn nhận ra

	-- Vật động nằm sau vật cản thì ẩn hẳn. Số lần kiểm tra mỗi giây.
	occlusionChecksPerSecond = 10,

	-- Thế giới tối (A3 sẽ thay bằng ngày và đêm). Màu xám 0 đến 255.
	worldAmbient = 8,
	worldOutdoorAmbient = 18,
	-- Sương đen ở xa để chân trời không sáng (khối đứng yên ở xa không lộ bóng trên nền trời).
	horizonDensity = 0.6,

	-- Bãi thử xám chỉ dựng khi chạy trong Studio.
	testScene = true,
}

return Vision
