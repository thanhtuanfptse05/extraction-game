--!strict
-- Thông số tầm nhìn giới hạn (bản giao phần 1, D-005).
-- TẠM: mọi con số ở đây là thông số chỉnh khi test, Tuán chưa cho số. Sửa ở đây, không sửa trong code.

local Vision = {
	-- Bật hay tắt cả hệ thống vùng nhìn của người chơi.
	-- Tắt từ 22/12: Tuán bỏ việc hạn chế tầm nhìn của người chơi, thiết kế map lo phần che khuất bằng cách
	-- đặt vật và địa hình. Tắt thì thế giới sáng theo Lighting của place, không ẩn vật sau vật cản, mọi vật
	-- trong tầm tương tác đều coi là thấy được. Tầm nhìn của kẻ địch (Shared/Core/VisionMath) không đổi.
	enabled = false,

	-- Mắt nhân vật cao hơn tâm thân (HumanoidRootPart) bao nhiêu stud.
	eyeHeight = 1.5,

	-- Vùng nhìn rõ phía trước (ban ngày): đèn hình nón. Roblox giới hạn tầm đèn tối đa 60 stud.
	coneRange = 60,
	coneAngle = 110, -- độ, cả bề rộng của nón (Tuán chọn 110 sau lần chơi thử 22/12; trước 85, trước nữa 70)
	coneBrightness = 3,
	coneTiltDown = 8, -- độ, chúc nón xuống đất một chút

	-- Vòng nhìn thấy sát quanh thân.
	bodyRadius = 8,
	bodyBrightness = 2,

	-- Bên ngoài vùng nhìn rõ: tối dần theo khoảng cách.
	fadeRange = 60,

	-- Vật động nằm sau vật cản thì ẩn hẳn. Số lần kiểm tra mỗi giây.
	occlusionChecksPerSecond = 10,

	-- Sương đen ở xa để chân trời không sáng (khối đứng yên ở xa không lộ bóng trên nền trời).
	-- Độ sáng chung của thế giới theo ngày và đêm: xem Config/DayNight.
	horizonDensity = 0.6,
	-- Độ phủ của sương đen lên phần trời sát chân trời (0 là trời giữ nguyên màu).
	horizonHaze = 0,
}

return Vision
