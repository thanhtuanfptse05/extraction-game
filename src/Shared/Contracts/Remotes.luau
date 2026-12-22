--!strict
-- Tên và tham số của mọi Remote. Chỉ khai báo ở đây (CLAUDE.md, luật code).
-- Server tạo RemoteEvent trong ReplicatedStorage.Remotes theo bảng này (Util/Net).
-- Client -> server: server kiểm kiểu, tần suất, khoảng cách, trạng thái; không tin client.

export type Direction = "toServer" | "toClient"

export type RemoteSpec = {
	direction: Direction,
	-- Mô tả tham số theo thứ tự, để đọc; kiểm kiểu thật nằm ở Service nhận.
	args: { string },
	-- Số lần gọi tối đa mỗi giây cho một người chơi (chỉ toServer).
	rate: number?,
}

local Remotes: { [string]: RemoteSpec } = {
	-- Chiến đấu (A4)
	Fire = { direction = "toServer", args = { "origin: Vector3", "direction: Vector3 (đơn vị)" }, rate = 15 },
	Reload = { direction = "toServer", args = {}, rate = 4 },
	Melee = { direction = "toServer", args = { "direction: Vector3 (đơn vị)" }, rate = 4 },
	Equip = { direction = "toServer", args = { 'slot: "gun1" | "gun2" | "melee"' }, rate = 8 },
	Roll = { direction = "toServer", args = {}, rate = 4 },
	ShotFired = {
		direction = "toClient",
		args = { "shooter: Instance?", "origin: Vector3", "direction: Vector3", "speed: number", "range: number" },
	},
	-- GĐ1.0: thêm `penetrated` (D-019) để dấu trúng báo xuyên hay bị giáp chặn. Thiếu nghĩa là xuyên.
	HitConfirm = {
		direction = "toClient",
		args = { "headshot: boolean", "killed: boolean", "penetrated: boolean?" },
	},
	-- GĐ1.0: thêm `ammo` (id đạn chọn cho lần thay tới), `magAmmo` (id đạn trong băng), `fireMode`,
	-- `drawLeft` (giây còn lại tới khi cầm lên xong, như `reloadLeft`).
	-- GĐ1.6 (bản vẽ 4a, không tăng version): `ammo` là món lần thay tới sẽ thật sự nạp (CombatMath.nextLoad);
	-- `reserve` là số viên của chính món đó trong balo, không còn là tổng mọi cấp cùng loại. Trường tùy chọn
	-- `unloaded = { ammo, count, dropped }` chỉ có trong lần gửi ngay sau lần thay đạn đã trả đạn cũ khỏi băng
	-- (đổi cấp): `dropped` viên không vừa balo đã vào rương đồ rơi.
	WeaponState = {
		direction = "toClient",
		args = {
			"state: { slot, item, mag, magazine, reserve, reloadLeft, ammo, magAmmo, fireMode, drawLeft, unloaded? }",
		},
	},

	-- Lục đồ và túi đồ (A6)
	Interact = { direction = "toServer", args = { "target: Instance" }, rate = 6 },
	CancelAction = { direction = "toServer", args = {}, rate = 10 },
	CloseContainer = { direction = "toServer", args = {}, rate = 10 },
	TakeItem = { direction = "toServer", args = { "index: number" }, rate = 20 },
	TakeAll = { direction = "toServer", args = {}, rate = 4 },
	PutItem = {
		direction = "toServer",
		args = { 'from: "cell" | "equip" | "safe" | "quick"', "key: number | string" },
		rate = 20,
	},
	EquipItem = { direction = "toServer", args = { "cell: number" }, rate = 10 },
	UnequipItem = { direction = "toServer", args = { "slot: string" }, rate = 10 },
	DropItem = {
		direction = "toServer",
		args = { 'from: "cell" | "equip" | "safe" | "quick"', "key: number | string" },
		rate = 10,
	},
	-- Phím 4, 5, 6...: dùng món nằm trong ngăn dùng nhanh `slot` (hợp đồng v5: ngăn chứa đồ thật, D-084).
	UseQuick = { direction = "toServer", args = { "slot: number (1..Config.Inventory.quickMax)" }, rate = 6 },
	-- Nút Dùng trong màn túi đồ (GĐ1.1, bản vẽ GĐ1.6 bản 1): dùng một món theo id, như ô dùng nhanh.
	UseItem = { direction = "toServer", args = { "item: string" }, rate = 6 },
	Inventory = {
		direction = "toClient",
		args = { "inventory: Inventory", "info: { cells, capacity, weight, quick (số ngăn dùng nhanh) }" },
	},
	ActionProgress = {
		direction = "toClient",
		args = { "action: { kind, labelKey, duration, startedAt }?" },
	},
	-- Thể lực tính ở máy người chơi (A2), nên server báo máy người chơi tự cộng thể lực khi dùng đồ.
	ItemEffect = { direction = "toClient", args = { "effect: { stamina: number }" } },
	-- Báo ngắn từ server (GĐ1.2 đồ sửa giáp; mọi luồng dùng chung): client hiện bằng UI/Toast góc trên trái.
	-- `key` là khóa chuỗi (hud.notice.*); `args` là tham số có tên của chuỗi, số được định dạng ở client.
	Notice = { direction = "toClient", args = { "notice: { key: string, args: { [string]: number | string }? }" } },
	ContainerView = {
		direction = "toClient",
		args = { "view: { titleKey, items: { Stack }, target: Instance }?" },
	},

	-- Túi đồ đầy đủ (GĐ1.1, D-026): kéo thả giữa các chỗ, tách chồng, chuyển nhanh.
	-- Chỗ: "cell" ô balo (key số), "equip" ô trang bị (key EquipSlot), "safe" ô an toàn (key số),
	-- "quick" ngăn dùng nhanh (key số, hợp đồng v5), "container" vật đang mở (key số, theo thứ tự trong ContainerView).
	MoveItem = {
		direction = "toServer",
		args = {
			'from: "cell" | "equip" | "safe" | "quick" | "container"',
			"key: number | string",
			'to: "cell" | "equip" | "safe" | "quick" | "container"',
			"toKey: number | string | nil (nil = ô trống đầu tiên hợp lệ)",
		},
		rate = 20,
	},
	SplitStack = {
		direction = "toServer",
		args = {
			'from: "cell" | "safe" | "quick" | "container"',
			"key: number",
			"count: number (1..số trong chồng - 1)",
			'to: "cell" | "safe" | "quick" | "container" | nil (nil = ô trống đầu tiên cùng chỗ)',
			"toKey: number | nil (có to thì bắt buộc)",
		},
		rate = 10,
	},
	QuickMove = {
		direction = "toServer",
		args = { 'from: "cell" | "equip" | "safe" | "quick" | "container"', "key: number | string" },
		rate = 20,
	},

	-- Giáp, đạn và súng (GĐ1.2, GĐ1.3, D-020, D-022, D-054): nút đổi cấp đạn và nút đổi chế độ bắn là hai nút.
	-- `tier` nil = sang cấp kế tiếp đang có trong balo cho khẩu đang cầm (phím trên PC);
	-- có số = chọn đúng cấp đó (kéo nút thay đạn trên điện thoại, D-027). Thay đạn lần tới nạp cấp đã chọn.
	SwitchAmmo = { direction = "toServer", args = { "tier: number?" }, rate = 6 },
	SwitchFireMode = { direction = "toServer", args = {}, rate = 6 },

	-- Đèn (GĐ1.5, D-014, D-083): bật tắt đèn đang cầm hoặc mũ có đèn đang đội.
	ToggleLight = { direction = "toServer", args = {}, rate = 4 },

	-- Trạng thái xấu (GĐ1.4, D-021): các trạng thái đang có; `left` = giây còn lại với trạng thái tự hết,
	-- thiếu là kéo dài tới khi chữa. `stunLeft` = giây choáng còn lại (thiếu là không choáng).
	StatusState = {
		direction = "toClient",
		args = { "statuses: { StatusEntry }", "stunLeft: number?" },
	},

	-- Rút, chết, tổng kết (A7)
	NewRaid = { direction = "toServer", args = {}, rate = 1 },
	-- Nút sau trận khi game có hai place (GĐ0.5 đợt 2): về căn cứ. Server chỉ nhận khi trận của người đó
	-- đã hết (rút hoặc chết) và chưa đang chuyển place.
	ReturnToBase = { direction = "toServer", args = {}, rate = 1 },
	-- Đang đứng trong vòng rút: thời điểm rút xong theo giờ server (workspace:GetServerTimeNow); nil = ra khỏi vòng.
	ExtractState = { direction = "toClient", args = { "endsAt: number?", "duration: number" } },
	RaidEnded = { direction = "toClient", args = { "summary: RaidSummary" } },
	RaidStarted = { direction = "toClient", args = {} },
}

-- Đóng băng để không ai sửa bảng lúc chạy.
for _, spec in Remotes do
	table.freeze(spec.args)
	table.freeze(spec)
end

return table.freeze(Remotes)
