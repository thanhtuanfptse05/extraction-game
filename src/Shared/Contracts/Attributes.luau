--!strict
-- Tên thuộc tính (Instance:SetAttribute) đặt trên model nhân vật (và từ GĐ3.0 vài tên trên Player) mà nhiều luồng
-- cùng dùng (GĐ1.0).
-- Mỗi tên có đúng một bên ĐẶT; các bên khác chỉ ĐỌC. Cần tên mới thì nhắn luồng điều phối.
-- Thuộc tính đặt ở server nên tự sang máy người chơi; máy người chơi không bao giờ đặt các tên này.

local Attributes = {
	GunInspectStart = "GunInspectStart", -- thời điểm máy chủ trên HeldItem
	InspectCode = "InspectCode", -- InspectService, mã đã xác thực trong túi
	InspectStart = "InspectStart",
	HearingMul = "HearingMul", -- CX-029, Player
	-- Phe của nhân vật: "player" | "enemy" | "dummy". Đặt: CombatService.register.
	Side = "Side",
	-- Đang lăn né tới thời điểm này (os.clock của server). Đặt: CombatService (Remote Roll).
	RollUntil = "RollUntil",

	-- true: đang ngồi (D-106). Thiếu là đứng. Đặt: StanceService (Remote Crouch). Đọc: CrouchController của mọi máy
	-- (vẽ tư thế ngồi).
	Crouching = "Crouching",
	-- true: đang ngắm. Đặt: StanceService (Remote Aim). Đọc: GunAnimController của mọi máy (giơ súng lên mặt).
	Aiming = "Aiming",

	-- Món đang cầm trên tay (D-022, D-083): "gun1" | "gun2" | "melee" | "light" | "" (tay không).
	-- Đặt: WeaponService (luồng giáp, đạn và súng). Đọc: LightService, GearVisualService, máy người chơi.
	Held = "Held",
	-- uid của món đang cầm (súng, dao hay đèn pin lấy từ balo); "" khi tay không. Đặt: WeaponService.
	HeldItem = "HeldItem",
	-- Còn đang cầm súng lên tới thời điểm này (os.clock của server); trước đó chưa bắn được (D-022).
	-- Đặt: WeaponService.
	DrawUntil = "DrawUntil",
	-- Cả lần cất món cũ và cầm súng lên dài bấy nhiêu giây (GĐ4-SÚNG). Đặt: WeaponService. Đọc: GunAnimController.
	DrawFor = "DrawFor",
	-- true: nòng M134 đang quay hay đang bắn (đi chậm, không chạy, không lăn). Đặt: WeaponService. Đọc: CombatService
	-- (không cho lăn né), GunAnimController của mọi máy.
	Spinning = "Spinning",
	-- Đang thay đạn: cả lần thay dài bấy nhiêu giây; thiếu là không thay. ReloadEmpty: băng đã rỗng lúc bắt đầu thay.
	-- Đặt: WeaponService. Đọc: GunAnimController của mọi máy (hoạt ảnh thay đạn co giãn theo số giây này).
	ReloadFor = "ReloadFor",
	ReloadEmpty = "ReloadEmpty",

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
	-- true: đang ngồi ghế giao dịch ở quán rượu (D-181): không đi, không lăn, không cúi, không cầm súng, không dùng đồ;
	-- camera vẫn xoay, thân không xoay theo. Đặt: TradeService. Đọc: MovementController, CameraController, WeaponService,
	-- ItemUseService, StanceService, InspectService, TradeController.
	Seated = "Seated",

	-- Hướng nhìn (radian quanh trục đứng, cùng quy ước với CFrame.Angles(0, yaw, 0)) server muốn camera quay về sau khi
	-- đặt nhân vật ở điểm vào trận. Đặt: MapService. Đọc: CameraController (đặt lại hướng camera mỗi lần đổi).
	FaceYaw = "FaceYaw",

	-- Gục và cứu (hợp đồng GĐ3.0, D-101, D-102). Đặt: DownService (luồng gục, cứu và đồng đội). Đọc: CombatService
	-- (người gục không nhận sát thương, không bắn), EnemyService (địch bỏ qua người gục), RaidService (gục không rút
	-- được), máy người chơi (màn gục, dấu gục, thẻ đồng đội).
	-- true: đang gục. Thiếu là không gục.
	Downed = "Downed",
	-- Giờ server (workspace:GetServerTimeNow) khi hết 90 giây còn cứu được; 0 khi đồng hồ đang dừng (đang được cứu).
	DownEndsAt = "DownEndsAt",
	-- Giây còn lại của đồng hồ 90 giây, cập nhật mỗi lần đồng hồ dừng hay chạy lại.
	DownLeft = "DownLeft",
	-- Số lần đã gục trong trận này (tối đa 2; hết máu lần thứ ba là chết, D-101).
	DownCount = "DownCount",
	-- userId của người đang cứu; 0 hoặc thiếu là không ai cứu.
	ReviveBy = "ReviveBy",
	-- Giờ server khi cứu xong nếu không thả (7 giây, D-101).
	ReviveEndsAt = "ReviveEndsAt",

	-- Hai tên dưới đây đặt trên đối tượng Player, không phải nhân vật: nhân vật mất khi rút hay chết mà đồng đội vẫn
	-- cần thấy trạng thái.
	-- id tổ đội; "" hoặc thiếu là đi một mình. Đặt: SquadService ở căn cứ, RaidTicketService ở server trận.
	Squad = "Squad",
	-- Trạng thái trong trận như đồng đội thấy (Types.MateState): "alive" | "down" | "dead" | "out".
	-- Đặt: DownService (luồng gục, cứu và đồng đội). Thiếu là chưa vào trận.
	MateState = "MateState",

	-- D-112 / CX-027: Thuộc tính buff từ Ống tiêm tăng sức (TS1–TS9), đồ tăng lực và Mệt (ConsumableBuffService đặt).
	-- Thiếu nghĩa là 1 (hệ số) hoặc false (cờ).
	BuffCapacityMul = "BuffCapacityMul", -- TS1 (1.20), TS2 (1.35)
	BuffStaminaMaxMul = "BuffStaminaMaxMul", -- TS4 (1.20)
	BuffStaminaRegenMul = "BuffStaminaRegenMul", -- TS3 (1.25), TS4 (1.40), Mệt (0.75)
	BuffStaminaCostMul = "BuffStaminaCostMul", -- CT5/CT9/NU6/NU7 (0.70 trong 30s)
	BuffSpreadMul = "BuffSpreadMul", -- TS7/TS8 (0.85)
	BuffReloadMul = "BuffReloadMul", -- TS8 (0.85)
	BuffPainGuard = "BuffPainGuard", -- TS5: miễn nhiễm đau + gãy xương vẫn chạy nhanh được (vẫn không lăn)
	BuffClotting = "BuffClotting", -- TS6: miễn nhiễm chảy máu
	BuffFatigued = "BuffFatigued", -- true trong 60s Mệt sau khi hết sạch ống TS
	-- Kẻ địch GĐ5.1 (CX-024). Đặt: EnemyService / CombatService. Đọc: CombatService, EnemyOverheadController.
	EnemyFaction = "EnemyFaction", -- "soldier" | "monster" (cho phép đánh nhau hạn chế giữa hai phe, D-008)
	EnemyAlert = "EnemyAlert", -- "idle" | "suspicious" (?) | "alerted" (!)
	EnemyLastHit = "EnemyLastHit", -- workspace:GetServerTimeNow() lúc trúng đòn gần nhất (hiện thanh máu 5s, D-025)
	EnemyArmorTier = "EnemyArmorTier", -- cấp giáp thân hiện tại của lính (0 hoặc thiếu = không giáp)
	EnemyShellTier = "EnemyShellTier", -- cấp vỏ thân vĩnh viễn của quái (0 hoặc thiếu = không vỏ, đầu luôn xuyên 100%)
	-- Động tác quái đang làm (GĐ5.6): "bite_ready", "bite", "howl", "warn", "stunned"... Thiếu là bình thường.
	-- Đặt: MonsterBrain. Đọc: MonsterPoseController (dáng của khối tạm, vòng báo cú dậm).
	EnemyAct = "EnemyAct",
	RewardTier = "RewardTier", -- "normal" | "elite" | "boss" (TẠM)
	RewardXp = "RewardXp", -- XP thưởng khi hạ (TẠM)
	IsBoss = "IsBoss", -- true nếu là Trùm (khung chờ thiết kế Trùm sau)
	-- GĐ7 · Khung cơ chế PvP (CX-026, D-023, D-026, D-027).
	-- Nền tảng thiết bị đặt trên Player: "pc" | "mobile". Đặt: PvpQueueService.
	Platform = "Platform",
	-- Chế độ trận hiện tại đặt trên ReplicatedStorage: "pve" | "pvp". Đặt: RaidService.
	RaidMode = "RaidMode",
	-- Thời điểm hết giờ trận PvP (workspace:GetServerTimeNow) đặt trên ReplicatedStorage. Đặt: RaidService.
	PvpEndsAt = "PvpEndsAt",
	-- Chuỗi danh sách chỉ số điểm rút riêng của tổ đội ("2,4") đặt trên Player. Đặt: MapService.
	PvpExtractIndices = "PvpExtractIndices",
	-- id tổ đội của xác người chơi (đồng đội không lục được, D-023). Đặt: ContainerService.
	CorpseSquad = "CorpseSquad",
	-- true khi nhân vật đang chạy nhanh (để máy khác phát tiếng bước chân trong PvP, D-026). Đặt: PvpController -> server.
	Sprinting = "Sprinting",
}

return table.freeze(Attributes)
