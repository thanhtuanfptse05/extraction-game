--!strict
-- Thông số camera, di chuyển, thể lực, trọng lượng (bản giao phần 1, D-005; phiếu A2).
-- TẠM: mọi con số là thông số chỉnh khi test, Tuán chưa cho số. Sửa ở đây, không sửa trong code.

local ConfigTypes = require("../Contracts/ConfigTypes")

local Movement = {
	-- Camera theo D-095 (bản của bên làm map, Tuán chọn 22/12): sau lưng 4 stud, lệch phải 1,25, góc nhìn 65 độ
	-- (Config/Combat.normalFov). TẠM cho demo Map1: thu phóng hay cố định chưa chốt, đang để cố định 4 stud.
	camera = {
		distance = 4, -- khoảng cách sau lưng
		zoomMin = 4,
		zoomMax = 4,
		zoomStep = 1,
		shoulder = 1.25, -- lệch sang phải
		height = 2, -- điểm nhìn cao hơn tâm thân
		eyeHeight = 1.5, -- mắt nhân vật cao hơn tâm thân: chỗ đặt camera khi ngắm góc nhìn thứ nhất (D-091)
		sensitivity = 0.25, -- độ xoay (độ) cho mỗi điểm ảnh chuột
		pitchMin = -70,
		pitchMax = 50,
		-- Camera bị tường đẩy gần hơn số này thì nhân vật mờ dần. Camera chỉ cách 4 stud nên phải nhỏ hơn hẳn,
		-- không thì chạm vật nhỏ nhất đã mờ (bản giao map, mục 6).
		fadeBelow = 1.82, -- TẠM QS15, bắt đầu chuyển khi tường ép camera
		hideBelow = 1.32, -- TẠM QS15, ẩn hẳn trước khi camera chạm lớp vai trên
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

	-- Ngồi (D-106: núp thấp sau vật chắn, bắn chuẩn hơn, đi chậm; tầm phát hiện của địch không đổi). Mọi số TẠM.
	crouch = {
		drop = 1.1, -- người thấp xuống bao nhiêu stud (cả thân, đầu và mắt)
		walkMul = 0.5, -- đi chậm còn một nửa; đang ngắm thì lấy số chậm hơn trong hai số
		spreadMul = 0.7, -- độ lệch khi bắn còn 70%
		seconds = 0.2, -- thời gian chuyển giữa đứng và ngồi
		legSwing = 0.4, -- chân đung đưa theo hoạt ảnh đi còn bấy nhiêu phần, để bàn chân không lún sâu dưới đất
	},

	-- Đứng dưới đất, không leo lên đồ vật (Shared/Core/Ground, GroundController). Mọi số TẠM, đơn vị stud.
	ground = {
		step = 0.5, -- vật cao hơn chừng này thì chặn như tường (sàn nhà, sàn bến cao 0,4 vẫn bước lên được); phải thấp hơn limit, nếu không người bị nâng lên rồi kéo về liên tục, thấy như rung
		limit = 0.6, -- chân cao hơn mặt sàn map quá chừng này thì đưa về chỗ đứng gần nhất (sàn nhà, sàn bến cao 0,4; để 1,9 thì kẹt trên sườn đá)
		maxSlope = 45,
		patience = 0.4, -- giây
		teleport = 8,
	},

	-- Súng trước camera khi ngắm góc nhìn thứ nhất (D-106, giống PUBG). Số TẠM, đơn vị stud (Shared/View/AimView).
	aimView = {
		gap = 0.1, -- đỉnh súng thấp hơn tâm màn
		rear = 0.7, -- đuôi súng cách camera
		rise = 0.5, -- lúc mới đưa lên thấp hơn chỗ cuối
	},

	stamina = {
		max = 100,
		-- Hồi chậm dần khi thể lực thấp (Tuán chọn 16/12, thay cho hai nấc 20/8 ở ngưỡng 30%).
		regenFull = 20, -- mỗi giây khi gần đầy
		regenEmpty = 8, -- mỗi giây khi cạn; ở giữa đổi dần theo phần trăm còn lại
		resprintAt = 20, -- cạn rồi thì hồi tới mức này mới chạy lại được
	} :: ConfigTypes.StaminaConfig,

	carryCapacity = 30, -- kg, balo cộng thêm ở A6
	-- Nhẹ dưới 50%, Trung bình dưới 80%, Nặng tới 100%, Quá tải trên 100%.
	tiers = {
		{ key = "hud.weight_tier.light", below = 0.5, speed = 1, cost = 1 },
		{ key = "hud.weight_tier.medium", below = 0.8, speed = 0.95, cost = 1.25 },
		{ key = "hud.weight_tier.heavy", below = 1.000001, speed = 0.8, cost = 1.6 },
		{ key = "hud.weight_tier.overloaded", below = math.huge, speed = 0.4, cost = 2.5 },
	} :: { ConfigTypes.WeightTier },

	-- Server soát tốc độ chạy và thể lực khi chạy nhanh (D-219, phiếu GĐ0.8 phần D; Shared/Systems/MoveGuard).
	-- Mọi số TẠM: cần số thật từ buổi chơi thử nhiều người, nhất là điện thoại mạng chậm, trước khi tin.
	guard = {
		interval = 0.25, -- giây giữa hai lần đo
		slack = 0.25, -- quãng đường được nới thêm 25% so với tốc độ luật cho phép
		strikes = 4, -- vượt chừng này lần đo liên tiếp (1 giây) thì ghi lại
		staminaSlack = 8, -- sau khi cạn, thanh của server được thiếu chừng này điểm so với mức chạy lại (resprintAt) mà chưa coi là vượt; phải nhỏ hơn resprintAt
		settle = 0.5, -- giây bỏ qua sau khi server tự dời nhân vật, chờ máy người chơi nhận chỗ mới
		rollMargin = 0.25, -- giây nới trước và sau cú lăn
		enforce = false, -- D-219 (Tuán 02/01/2027): quá tốc độ chỉ ghi lại. Bật thì kéo nhân vật về chỗ hợp lệ gần nhất.
	} :: ConfigTypes.MoveGuardConfig,
}

return Movement
