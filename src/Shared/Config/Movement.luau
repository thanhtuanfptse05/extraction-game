--!strict
-- Thông số camera, di chuyển, thể lực, trọng lượng (bản giao phần 1, D-005; phiếu A2).
-- TẠM: mọi con số là thông số chỉnh khi test, Tuán chưa cho số. Sửa ở đây, không sửa trong code.

local Types = require("../Util/Stamina")

local Movement = {
	camera = {
		distance = 11, -- khoảng cách ban đầu
		zoomMin = 8,
		zoomMax = 14,
		zoomStep = 1,
		shoulder = 1.5, -- lệch sang phải
		height = 2, -- điểm nhìn cao hơn tâm thân
		sensitivity = 0.25, -- độ xoay (độ) cho mỗi điểm ảnh chuột
		pitchMin = -70,
		pitchMax = 50,
		fadeBelow = 4, -- camera gần hơn số này (do tường) thì nhân vật mờ dần
	},

	walkSpeed = 12,
	sprintSpeed = 20,
	sprintCost = 15, -- thể lực mỗi giây

	rollDistance = 10,
	rollDuration = 0.4,
	rollCost = 30,
	-- Hệ số thể lực tốn khi chạy nhanh và lăn theo place (Tuán 22/12: "trong căn cứ thì chạy nhanh hay lăn ko mất
	-- thể lực"). Place không có ở đây thì hệ số 1. Thời gian chờ lăn và chậm khi quá tải vẫn giữ.
	staminaCostByPlace = { base = 0 } :: { [string]: number },
	rollCooldown = 0.6,

	stamina = {
		max = 100,
		-- Hồi chậm dần khi thể lực thấp (Tuán chọn 16/12, thay cho hai nấc 20/8 ở ngưỡng 30%).
		regenFull = 20, -- mỗi giây khi gần đầy
		regenEmpty = 8, -- mỗi giây khi cạn; ở giữa đổi dần theo phần trăm còn lại
		resprintAt = 20, -- cạn rồi thì hồi tới mức này mới chạy lại được
	} :: Types.Config,

	carryCapacity = 30, -- kg, balo cộng thêm ở A6
	-- Nhẹ dưới 50%, Trung bình dưới 80%, Nặng tới 100%, Quá tải trên 100%.
	tiers = {
		{ key = "hud.weight_tier.light", below = 0.5, speed = 1, cost = 1 },
		{ key = "hud.weight_tier.medium", below = 0.8, speed = 0.95, cost = 1.25 },
		{ key = "hud.weight_tier.heavy", below = 1.000001, speed = 0.8, cost = 1.6 },
		{ key = "hud.weight_tier.overloaded", below = math.huge, speed = 0.4, cost = 2.5 },
	} :: { Types.Tier },
}

return Movement
