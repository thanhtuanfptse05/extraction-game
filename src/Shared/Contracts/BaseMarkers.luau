--!strict
-- Hợp đồng của sảnh căn cứ (place căn cứ): mọi hệ tìm chỗ trong sảnh qua tag CollectionService và thuộc tính trên khối,
-- không đọc tọa độ. Sảnh khối xám của BaseMapService chỉ là một bản dựng mẫu theo đúng hợp đồng này; sảnh dựng tay
-- (folder "BaseMap" trong Workspace) thay được từng phần mà không hỏng phần khác, miễn khối mới mang cùng tag và
-- thuộc tính. Chi tiết, khối nào bắt buộc và thiếu thì sao: docs/base-map.md. Kiểm sảnh: Shared/Systems/BaseMapCheck.
-- Tuán 22/12: "mọi thứ phải làm theo kiểu module hóa... thay thế 1 phần ko làm ảnh hưởng tới các phần khác".
-- Module dùng chung giữa Studio và Lune: không dùng game/script.

local BaseMarkers = {}

-- Tên folder chứa sảnh dựng tay trong Workspace. Có folder này thì BaseMapService không dựng khối xám.
BaseMarkers.Folder = "BaseMap"

BaseMarkers.Tags = {
	-- Điểm hiện (BasePart hoặc Attachment), thuộc tính SpawnKind. Nhân vật đứng trên mặt khối, quay theo LookVector.
	Spawn = "BaseSpawn",
	-- Khối phủ một khu (BasePart, nên trong suốt, không va chạm), thuộc tính ZoneId và NameKey. Nhãn khu ở giữa mép trên
	-- màn hình theo khu người chơi đang đứng; nằm trong nhiều khối thì khối nhỏ nhất thắng.
	Zone = "BaseZone",
	-- Chỗ treo biển tên (BasePart), thuộc tính NameKey và LabelKind.
	Label = "BaseLabel",
	-- Nhắc bấm (ProximityPrompt) vào trận ở xe. Config/Places.gate.tag dùng tên này.
	RaidGate = "RaidGate",
	-- Khối thang máy lên phòng riêng (luồng phòng riêng gắn nhắc bấm vào khối này).
	Elevator = "BaseElevator",
	-- Chỗ người từ phòng riêng về sảnh đứng (BasePart hoặc Attachment), quay theo LookVector. Không có thì đứng trước
	-- khối thang máy.
	LobbyExit = "BaseLobbyExit",
	-- Mốc đặt dãy phòng riêng (BasePart hoặc Attachment). Không có thì theo Config/Room.
	RoomRow = "BaseRoomRow",
	-- Khối NPC nhiệm vụ khởi đầu (nhận gói khởi đầu).
	StarterNpc = "StarterNpc",
	-- Khối phủ khu tập bắn (BasePart, trong suốt, không va chạm). Chỉ trong khối này mới rút súng và bắn được.
	ShootingRange = "ShootingRange",
	-- Bia tập bắn (BasePart). Phần trên cùng cao Config/Base.range.headHeight stud tính là trúng đầu.
	RangeTarget = "RangeTarget",
}

BaseMarkers.Attributes = {
	-- Loại điểm hiện: một trong SpawnKinds.
	SpawnKind = "SpawnKind",
	-- Mã khu (chữ thường, ví dụ "carpark"). Khu "range" là khu tập bắn.
	ZoneId = "ZoneId",
	-- Khóa chuỗi tên hiện cho người chơi (bảng Strings), ví dụ "base.zone.carpark".
	NameKey = "NameKey",
	-- Loại biển tên: một trong LabelKinds.
	LabelKind = "LabelKind",
	-- Hướng mặt của NPC (độ quanh trục đứng, 0 là nhìn về -Z). Không có thì theo Config/Npcs.faceYaw.
	FaceYaw = "FaceYaw",
	-- Khoảng hiện phím F của NPC (stud). Có thuộc tính này thì F chỉ hiện khi đứng trước mặt NPC và nhìn vào NPC
	-- (Shared/Systems/NpcTalk). Không có thì theo khoảng của từng hệ.
	TalkRange = "TalkRange",
}

-- "carpark": sau mỗi trận (rút, chết, thoát giữa trận) và khi chưa có điểm khác. "starter": người mới, cạnh NPC
-- nhiệm vụ khởi đầu. Vào game lại thì hiện trong phòng riêng (luồng phòng riêng cấp điểm).
BaseMarkers.SpawnKinds = { "carpark", "starter" }

-- "zone": tên khu, treo cao, thấy từ xa. "npc": tên NPC, trên đầu, chỉ thấy khi đứng gần.
BaseMarkers.LabelKinds = { "zone", "npc" }

return BaseMarkers
