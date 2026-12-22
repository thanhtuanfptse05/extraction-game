--!strict
-- Tên thuộc tính (Instance:SetAttribute) đặt trên model nhân vật mà nhiều luồng cùng dùng (GĐ1.0).
-- Mỗi tên có đúng một bên ĐẶT; các bên khác chỉ ĐỌC. Cần tên mới thì nhắn luồng điều phối.
-- Thuộc tính đặt ở server nên tự sang máy người chơi; máy người chơi không bao giờ đặt các tên này.

local Attributes = {
	-- Phe của nhân vật: "player" | "enemy" | "dummy". Đặt: CombatService.register.
	Side = "Side",
	-- Đang lăn né tới thời điểm này (os.clock của server). Đặt: CombatService (Remote Roll).
	RollUntil = "RollUntil",

	-- Món đang cầm trên tay (D-022, D-083): "gun1" | "gun2" | "melee" | "light" | "" (tay không).
	-- Đặt: WeaponService (luồng giáp, đạn và súng). Đọc: LightService, GearVisualService, máy người chơi.
	Held = "Held",
	-- uid của món đang cầm (súng, dao hay đèn pin lấy từ balo); "" khi tay không. Đặt: WeaponService.
	HeldItem = "HeldItem",
	-- Còn đang cầm súng lên tới thời điểm này (os.clock của server); trước đó chưa bắn được (D-022).
	-- Đặt: WeaponService.
	DrawUntil = "DrawUntil",

	-- Hệ số do trạng thái xấu đặt (D-021, D-033). Thiếu nghĩa là 1 hoặc false.
	-- Đặt: StatusService (luồng trạng thái xấu). Đọc: MovementController, CombatController, WeaponService.
	StatusSpeedMul = "StatusSpeedMul", -- nhân tốc độ di chuyển (gãy xương)
	StatusStaminaMul = "StatusStaminaMul", -- nhân thể lực tốn cho mọi hành động (đau)
	StatusSpreadMul = "StatusSpreadMul", -- nhân độ lệch khi bắn (choáng)
	StatusNoSprint = "StatusNoSprint", -- true: không chạy nhanh được (gãy xương trong trận)
	StatusNoRoll = "StatusNoRoll", -- true: không lăn né được (gãy xương trong trận)

	-- Đèn đang bật (D-014: bật đèn thì phát sáng và lộ vị trí). Đặt: LightService. Đọc: EnemyService.
	LightOn = "LightOn",

	-- Căn cứ (hợp đồng GĐ2.0, D-089).
	-- true: nhân vật đang đứng trong khu tập bắn, rút súng và bắn bia được, không tốn đạn. Thiếu là ngoài khu.
	-- Đặt: Service khu tập bắn (luồng căn cứ và vòng trận, GĐ2.7). Đọc: WeaponService, máy người chơi.
	InShootingRange = "InShootingRange",
	-- userId của chủ phòng riêng mà nhân vật đang đứng trong; 0 hoặc thiếu là ngoài phòng.
	-- Đặt: RoomService (luồng phòng riêng và rương kho). Đọc: mọi Service ở căn cứ, máy người chơi.
	RoomOwner = "RoomOwner",
	-- true: đang nằm giường hồi máu (D-018). Đặt: RoomService. Đọc: MovementController, máy người chơi.
	Resting = "Resting",

	-- Hướng nhìn (radian quanh trục đứng, cùng quy ước với CFrame.Angles(0, yaw, 0)) server muốn camera quay về sau khi
	-- đặt nhân vật ở điểm vào trận. Đặt: MapService. Đọc: CameraController (đặt lại hướng camera mỗi lần đổi).
	FaceYaw = "FaceYaw",
}

return table.freeze(Attributes)
