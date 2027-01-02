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
	Fire = { direction = "toServer", args = { "origin: Vector3", "direction: Vector3 (đơn vị)" }, rate = 30 },
	-- GĐ4-SÚNG: bóp cò, nhả cò. Server đo thời gian giơ súng lúc đang chạy và quay nòng M134 từ lúc bóp cò.
	Trigger = { direction = "toServer", args = { "held: boolean" }, rate = 40 },
	Reload = { direction = "toServer", args = {}, rate = 4 },
	Melee = { direction = "toServer", args = { "direction: Vector3 (đơn vị)" }, rate = 4 },
	Equip = { direction = "toServer", args = { 'slot: "gun1" | "gun2" | "melee"' }, rate = 8 },
	Roll = { direction = "toServer", args = {}, rate = 4 },
	Crouch = { direction = "toServer", args = { "crouching: boolean" }, rate = 8 }, -- GĐ3.10 (D-106)
	Aim = { direction = "toServer", args = { "aiming: boolean" }, rate = 10 }, -- người khác thấy giơ súng lên mặt
	ShotFired = {
		direction = "toClient",
		-- Chỉ đường đầu mang {id, muted, both, pump} trong tầm nghe. false là viên chì tiếp theo.
		args = {
			"shooter: Instance?",
			"origin: Vector3",
			"direction: Vector3",
			"speed: number",
			"range: number",
			"audio: (table | boolean)?",
		},
	},
	GunSound = { direction = "toClient", args = { "key: string", "position: Vector3?" } },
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
			"state: { slot, item, mag, magazine, reserve, reloadLeft, reloadTotal, ammo, magAmmo, fireMode, drawLeft, unloaded?, trial? }",
		},
	},

	-- GĐ5.6: bị đẩy (lợn rừng hất nanh). Máy người chơi giữ quyền di chuyển nên tự áp cú đẩy.
	Shove = {
		direction = "toClient",
		args = { "direction: Vector3 (đơn vị, nằm ngang)", "distance: number", "duration: number" },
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
	GunAttachment = {
		direction = "toServer",
		args = { "gunUid: string", "slot: string", "partUid: string?", "mountedUid: string?" },
		rate = 6,
	},
	GunAttachmentResult = { direction = "toClient", args = { "gunUid: string", "ok: boolean", "installed: boolean?" } },
	UnequipItem = { direction = "toServer", args = { "slot: string" }, rate = 10 },
	DropItem = {
		direction = "toServer",
		args = { 'from: "cell" | "equip" | "safe" | "quick"', "key: number | string" },
		rate = 10,
	},
	-- Phím 4, 5, 6...: dùng món nằm trong ngăn dùng nhanh `slot` (hợp đồng v5: ngăn chứa đồ thật, D-084).
	StaminaLow = { direction = "toServer", args = { "low: boolean" }, rate = 6 },
	UseQuick = { direction = "toServer", args = { "slot: number (1..Config.Inventory.quickMax)" }, rate = 6 },
	-- Nút Dùng trong màn túi đồ (GĐ1.1, bản vẽ GĐ1.6 bản 1): dùng một món theo id, như ô dùng nhanh.
	InspectGun = { direction = "toServer", args = { "model: Model", "active: boolean" }, rate = 6 },
	InspectItem = { direction = "toServer", args = { "uid: string" }, rate = 2 },
	UseItem = { direction = "toServer", args = { "item: string" }, rate = 6 },
	Inventory = {
		direction = "toClient",
		args = {
			"inventory: Inventory",
			"info: { cells, capacity, weight, quick (số ngăn dùng nhanh), staminaMul (balo đang đeo) }",
		},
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
	-- GĐ2.0 (không tăng version, chỉ thêm trường tùy chọn): vật chứa của nguồn bên ngoài
	-- (ContainerService.registerSource) gửi thêm `kind` ("chest", "mailbox"...), `takeOnly` (chỉ lấy ra),
	-- và với lưới ô cố định (rương kho): `cells` (số ô) cùng `slots` (số ô của từng món trong `items`,
	-- cùng thứ tự; Remote không giữ được bảng thưa nên không gửi thẳng lưới).
	ContainerView = {
		direction = "toClient",
		args = {
			"view: { titleKey, items: { Stack }, target: Instance, kind: string?, cells: number?, slots: { number }?, takeOnly: boolean?, rack: RackView? }?",
		},
	},

	-- Túi đồ đầy đủ (GĐ1.1, D-026): kéo thả giữa các chỗ, tách chồng, chuyển nhanh.
	-- Chỗ: "cell" ô balo (key số), "equip" ô trang bị (key EquipSlot), "safe" ô an toàn (key số),
	-- "quick" ngăn dùng nhanh (key số, hợp đồng v5), "container" vật đang mở (key số, theo thứ tự trong ContainerView;
	-- vật có `cells` thì key là số ô 1..cells, và TakeItem cũng nhận số ô), "rack" ô của giá treo đang mở
	-- (key là tên ô: head, armor, rig, backpack, gun1, gun2; chỉ MoveItem và QuickMove, GĐ2.0).
	MoveItem = {
		direction = "toServer",
		args = {
			'from: "cell" | "equip" | "safe" | "quick" | "container" | "rack"',
			"key: number | string",
			'to: "cell" | "equip" | "safe" | "quick" | "container" | "rack"',
			"toKey: number | string | nil (nil = ô trống đầu tiên hợp lệ)",
			"rot: boolean? (D-178, món 2 ô: true là đang xoay dọc; nil = giữ hướng, không vừa thì game tự xoay)",
		},
		rate = 20,
	},
	-- Nút Xoay trong thẻ món (D-178): đổi hướng món 2 ô tại chỗ.
	RotateItem = {
		direction = "toServer",
		args = { 'from: "cell" | "container"', "key: number" },
		rate = 10,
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
		args = { 'from: "cell" | "equip" | "safe" | "quick" | "container" | "rack"', "key: number | string" },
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
	-- Ở căn cứ (GĐ2.1): nút "Vào trận" của bảng ở bãi xe (bản vẽ GĐ2.6-4b ô 5); server kiểm còn sống, đứng gần
	-- xe, không đang chuyển place.
	NewRaid = { direction = "toServer", args = {}, rate = 1 },
	-- Nút sau trận khi game có hai place (GĐ0.5 đợt 2): về căn cứ. Server chỉ nhận khi trận của người đó
	-- đã hết (rút hoặc chết) và chưa đang chuyển place.
	ReturnToBase = { direction = "toServer", args = {}, rate = 1 },
	-- Đang đứng trong vòng rút: thời điểm rút xong theo giờ server (workspace:GetServerTimeNow); nil = ra khỏi vòng.
	ExtractState = { direction = "toClient", args = { "endsAt: number?", "duration: number" } },
	RaidEnded = { direction = "toClient", args = { "summary: RaidSummary" } },
	RaidStarted = { direction = "toClient", args = {} },

	-- Căn cứ và phòng riêng (hợp đồng GĐ2.0). Mọi Remote dưới đây chỉ có Service nhận ở place căn cứ.
	-- Thùng rác (D-089): món bỏ vào bị xóa hẳn trong một giao dịch. Nhận: luồng căn cứ và vòng trận.
	-- "container": món trong vật đang mở (bản vẽ GĐ2.6-1b ô 2), key như MoveItem (số ô với vật có `cells`).
	ShopAction = {
		direction = "toServer",
		args = { "token: string", "action: string", "arg: any", "count: number?" },
		rate = 15,
	},
	DevItems = { direction = "toServer", args = { "action: string", "payload: string?", "count: number?" }, rate = 8 },
	DevEconomyState = {
		direction = "toClient",
		args = {
			"draft: table",
			"ready: boolean",
			"canSave: boolean",
			"slots: {number}",
			"selected: number",
			"enabled: boolean",
		},
	},
	DevItemResult = { direction = "toClient", args = { "result: string" } },

	-- Giao dịch ở Quán rượu (GĐ4.6, CX-022): chỉ chạy ở place căn cứ.
	-- D-181: ngồi xuống một ghế (Seat có tag TradeSeat), đứng dậy.
	TradeSit = { direction = "toServer", args = { "seat: Instance" }, rate = 3 },
	TradeStand = { direction = "toServer", args = {}, rate = 3 },
	TradeAction = {
		direction = "toServer",
		args = { "op: string", "arg: any?" },
		rate = 12,
	},
	TradeState = { direction = "toClient", args = { "view: table?" } },
	-- GĐ4.0: 8 món đồ ném (D-127, N1..N8).
	ThrowItem = {
		direction = "toServer",
		args = { 'from: "quick" | "cell"', "key: number", "direction: Vector3" },
		rate = 4,
	},
	ThrowEffect = {
		direction = "toClient",
		args = { "kind: string", "pos: Vector3", "radius: number", "duration: number", "stun: number?" },
	},
	ShopView = { direction = "toClient", args = { "view: table?" } },
	TrashItem = {
		direction = "toServer",
		args = { 'from: "cell" | "equip" | "safe" | "quick" | "container"', "key: number | string" },
		rate = 10,
	},
	-- Thang máy (D-013, D-089). Nhận: RoomService (luồng phòng riêng và rương kho).
	-- ElevatorOpen: xin danh sách phòng vào được (server kiểm đang đứng gần thang máy hoặc cửa phòng).
	ElevatorOpen = { direction = "toServer", args = {}, rate = 2 },
	-- people: người đang ở cùng căn cứ cho phần mời vào phòng (bản vẽ GĐ2.6-3b); nil khi không cần phần đó.
	ElevatorList = {
		direction = "toClient",
		args = { "rooms: { RoomEntry }? (nil = đóng bảng)", "people: { RoomPerson }?" },
	},
	-- owner: userId của chủ phòng muốn vào; nil = ra sảnh thang máy.
	ElevatorGo = { direction = "toServer", args = { "owner: number?" }, rate = 2 },
	-- Chủ phòng mời hoặc thôi mời một người đang ở cùng căn cứ (người lạ phải được mời mới vào được).
	RoomInvite = { direction = "toServer", args = { "target: number (userId)" }, rate = 2 },
	RoomUninvite = { direction = "toServer", args = { "target: number (userId)" }, rate = 2 },
	-- Phòng người chơi đang đứng trong: bậc phòng, cỡ lưới và đồ đặt trên lưới; nil = đã ra khỏi phòng.
	RoomState = {
		direction = "toClient",
		args = {
			"state: { owner: number, access: RoomAccess, level: number, width: number, depth: number, objects: { RoomObject }, money: number? (chỉ chủ phòng) }?",
		},
	},
	-- Chủ phòng dời hoặc xoay một món trên lưới phòng (D-018). turn: số lần xoay 90 độ.
	LearnBlueprint = { direction = "toServer", args = { "from: string", "key: number", "uid: string" }, rate = 4 },
	BenchRepair = { direction = "toServer", args = { "from: string", "key: string | number" }, rate = 4 },
	-- Hệ thống nhiệm vụ (GĐ4.2, CX-020).
	-- QuestOpen: xin mở Bảng Nhiệm Vụ (chỉ căn cứ, server kiểm khoảng cách).
	QuestZoneInteract = { direction = "toServer", args = { "holding: boolean" }, rate = 8 },
	QuestOpen = { direction = "toServer", args = {}, rate = 3 },
	-- QuestAction: thao tác "accept" | "claim" | "reclaim" | "abandon" | "pin" | "sync".
	-- Ở trận chỉ nhận "pin" và "sync"; thao tác nhận/trả/nhận lại/hủy chỉ ở căn cứ gần Bảng Nhiệm Vụ.

	-- GĐ4.3: Kinh nghiệm, Cấp độ, Sách XP & Khung Cây kỹ năng tỏa tròn.

	-- Khu y tế (GĐ4.5, CX-021): chỉ chạy ở place căn cứ.
	ClinicOpen = { direction = "toServer", args = {}, rate = 3 },
	ClinicTreat = { direction = "toServer", args = { "selected: { string }" }, rate = 4 },
	ClinicState = { direction = "toClient", args = { "view: table?" } },
	BedUpgrade = { direction = "toServer", args = {}, rate = 2 },
	ProgressAction = {
		direction = "toServer",
		args = { 'action: "sync" | "allocate" | "respec" | "use_book"', "arg: string?" },
		rate = 8,
	},
	ProgressState = {
		direction = "toClient",
		args = { "state: { xp, level, maxLevel, needXp, skillPoints, skills, money, isBase, respecCost, books }" },
	},
	QuestAction = {
		direction = "toServer",
		args = { "action: string", "questId: string?" },
		rate = 8,
	},
	-- Trạng thái nhiệm vụ gửi cho client (đang làm, đã xong, quan hệ, ghim, nhiệm vụ bàn cấp 3, openBoard).
	QuestState = { direction = "toClient", args = { "state: table" } },
	MailboxCount = { direction = "toClient", args = { "count: number", "justAdded: number" } },
	RoomUpgrade = { direction = "toServer", args = {}, rate = 2 },
	CraftAction = {
		direction = "toServer",
		args = { "mode: string", "target: string", "action: string", "selection: string?", "count: number?" },
		rate = 8,
	},
	-- view.repair (chỉ Bàn trang bị, mode craft): { money: number, rows: { BenchRepair.Row } } cho thẻ Sửa.
	CraftView = { direction = "toClient", args = { "view: table?" } },
	RoomBuildStation = {
		direction = "toServer",
		args = { "kind: string", "x: number", "y: number", "turn: number" },
		rate = 5,
	},
	RoomBuildResult = { direction = "toClient", args = { "message: string" } },
	RoomMoveObject = {
		direction = "toServer",
		args = { "uid: string", "x: number", "y: number", "turn: number (0..3)" },
		rate = 10,
	},
	-- Nằm giường hồi máu (D-018): on = true nằm xuống (server kiểm đang đứng gần giường trong phòng mình), false dậy.
	BedRest = { direction = "toServer", args = { "on: boolean" }, rate = 2 },
	-- Giá treo bộ đồ (D-089): đổi bộ đang mặc với bộ trên giá `uid`.
	RackWear = { direction = "toServer", args = { "uid: string" }, rate = 2 },
	-- Gói khởi đầu ở NPC khởi đầu (D-012, D-066, bản vẽ GĐ2.6-4a, 4b). StarterOpen: bấm F ở NPC, server kiểm
	-- đứng gần rồi gửi StarterView (nil = đóng bảng). StarterClaim: nhận, server kiểm đứng gần và quyền nhận.
	StarterOpen = { direction = "toServer", args = {}, rate = 2 },
	StarterView = { direction = "toClient", args = { "view: StarterView?" } },
	StarterClaim = { direction = "toServer", args = {}, rate = 1 },

	-- Tổ chức trận PvE (hợp đồng GĐ3.0). Server kiểm mọi thứ: hồ sơ đã tải, còn sống, đúng place, quyền trưởng,
	-- lời mời còn hạn, khoảng cách tới bãi xe. Báo ngắn (mời bị từ chối, căn cứ đầy...) đi qua Notice với khóa squad.*.
	-- Ở căn cứ. Nhận: SquadService (luồng tổ đội và bảng điều khiển).
	-- Mở bảng điều khiển ở xe (thay bảng "Vào trận" GĐ2): server kiểm đứng gần cổng rồi gửi SquadState.
	RaidPanelOpen = { direction = "toServer", args = {}, rate = 2 },
	-- Tổ đội và bảng của người này; server gửi lại mỗi khi có gì đổi. nil = đóng bảng (đi xa xe vẫn giữ tổ đội).
	SquadState = { direction = "toClient", args = { "squad: SquadView?", "open: boolean (bảng đang mở)" } },
	-- Trưởng (hay người đi một mình) chọn map, mức độ, chế độ. Đổi lựa chọn thì mọi người mất sẵn sàng.
	SquadPick = {
		direction = "toServer",
		args = { 'pick: { map: string, level: "easy" | "normal" | "hard", mode: "pve" | "pvp" }' },
		rate = 4,
	},
	-- Thành viên bấm Sẵn sàng hay Hủy sẵn sàng; chỉ nhận khi đứng ở bãi xe (D-102).
	SquadReady = { direction = "toServer", args = { "on: boolean" }, rate = 4 },
	-- Danh sách mời (hai thẻ Bạn bè, Cùng căn cứ). InviteListOpen xin, InviteList trả (nil = đóng).
	InviteListOpen = { direction = "toServer", args = {}, rate = 1 },
	InviteList = { direction = "toClient", args = { "targets: { InviteTarget }?" } },
	-- Mời một người (bạn bè ở bất kỳ căn cứ nào, hay người cùng căn cứ); lời mời hết hạn sau Config (30 giây, D-101).
	SquadInvite = { direction = "toServer", args = { "target: number (userId)" }, rate = 2 },
	-- Lời mời người này đang nhận (nil = hết hạn, bị hủy hay đã trả lời).
	SquadInviteShow = { direction = "toClient", args = { "invite: SquadInviteView?" } },
	-- Trả lời lời mời của `from`. Nhận lời từ căn cứ khác thì server chuyển người đó sang căn cứ của người mời.
	SquadAnswer = { direction = "toServer", args = { "from: number (userId)", "accept: boolean" }, rate = 4 },
	SquadLeave = { direction = "toServer", args = {}, rate = 2 },
	SquadGiveLead = { direction = "toServer", args = { "target: number (userId)" }, rate = 2 },
	-- NewRaid (đã có) nay là nút "Vào trận" của trưởng: server kiểm cả tổ đội đủ điều kiện, có mặt, sẵn sàng, rồi
	-- đưa cả tổ đội vào cùng một server trận riêng.

	-- Trong trận. Nhận: DownService (luồng gục, cứu và đồng đội).
	-- Đồng đội trong trận: tên, trạng thái, máu (thẻ đồng đội, bản vẽ GĐ3.1-3). Gửi khi vào trận và mỗi khi đổi.
	MateList = {
		direction = "toClient",
		args = { "mates: { { userId: number, name: string, state: MateState } }" },
	},
	-- Giữ F (điện thoại: giữ nút tương tác) gần đồng đội gục: on = true bắt đầu, false thả. `target` là userId người
	-- gục. Server đếm 7 giây (D-101), kiểm khoảng cách và đứng yên; thả, nhích đi hay ra xa là dừng.
	ReviveHold = { direction = "toServer", args = { "on: boolean", "target: number? (userId)" }, rate = 6 },
	-- Người gục giữ phím bỏ cuộc: on = true bắt đầu, false thả. Server đếm Config (2 giây, TẠM) rồi cho chết hẳn.
	GiveUpHold = { direction = "toServer", args = { "on: boolean" }, rate = 6 },
	-- Chết hay rút trước: xem đồng đội `target` (userId), nil = thôi xem. Server đặt ReplicationFocus. Về căn cứ thì
	-- dùng ReturnToBase như cũ.
	WatchMate = { direction = "toServer", args = { "target: number? (userId)" }, rate = 4 },

	-- GĐ4-SÚNG: menu chỉnh súng, chỉ ở game Dev và Studio (GunTuningService; game chính không nhận lệnh này).
	--   "hello": xin trạng thái; "enable": id = bật hay tắt số đã chỉnh; "take": đưa khẩu vào tay.
	--   "nudge": id = mã chỉ số, value = số bước; "set": value = số mới; "reset": về gốc một chỉ số.
	--   "item": lắp hay tháo phụ kiện id; "select": id = bản (0 là bản gốc); "new", "save": lưu bản.
	TuneGun = {
		direction = "toServer",
		args = { "action: string", "gun: string?", "id: (string | number | boolean)?", "value: number?" },
		rate = 25,
	},
	-- `guns` chỉ có khẩu vừa đổi (lần đầu: mọi khẩu khác bản gốc). Người không được phép chỉ nhận số đang dùng.
	TuneState = {
		direction = "toClient",
		args = { "state: { allowed, enabled, loaded, canSave, guns: { [gunId]: TuningSets.Sets } }" },
	},

	DevConfigCommand = {
		direction = "toServer",
		args = { "action: string", "key: string?", "value: number?", "revision: number?" },
		rate = 6,
	},
	DevCombatTelemetry = { direction = "toClient", args = { "damage: number", "distance: number" } },
	DevConfigState = { direction = "toClient", args = { "diff: table", "revision: number" } },
	DevQuick = { direction = "toServer", args = { "action: string", "token: string?" }, rate = 4 },
	DevQuickState = { direction = "toClient", args = { "result: string", "token: string?", "count: number?" } },
	SettingsSave = { direction = "toServer", args = { "settings: PlayerSettings" }, rate = 4 },
	SettingsState = { direction = "toClient", args = { "settings: PlayerSettings" } },
	PingCreate = {
		direction = "toServer",
		args = { "position: Vector3", 'kind: "location" | "danger"' },
		rate = 4,
	},
	PingUpdate = {
		direction = "toClient",
		args = { "ping: { ownerId: number, ownerName: string, position: Vector3, kind: string, expiresAt: number }?" },
	},
	SoundCue = {
		direction = "toClient",
		args = { "pos: Vector3", "loudness: number", "kind: string" },
	},
	DamageNumber = {
		direction = "toClient",
		args = { "pos: Vector3", "amount: number", "headshot: boolean", "penetrated: boolean" },
	},
	DamageDirection = {
		direction = "toClient",
		args = { "sourcePos: Vector3", "amount: number" },
	},

	-- GĐ7 · Khung cơ chế PvP (CX-026, D-023, D-026, D-027, D-060, D-073).
	-- Client báo thiết bị để tách hàng chờ PC và điện thoại; server vẫn chuẩn hóa về "pc" | "mobile".
	SetPlatform = { direction = "toServer", args = { 'platform: "pc" | "mobile"' }, rate = 2 },
	-- Hàng chờ PvP ở căn cứ: vào hàng chờ (sau khi đã đứng bãi xe bật Sẵn sàng), hủy bất cứ lúc nào.
	PvpQueueJoin = { direction = "toServer", args = {}, rate = 2 },
	PvpQueueLeave = { direction = "toServer", args = {}, rate = 2 },
	PvpQueueState = { direction = "toClient", args = { "state: PvpQueueStatus?" } },
	-- Báo trạng thái chạy nhanh trong trận PvP để máy khác phát tiếng bước chân 3D (D-026).
}

-- Đóng băng để không ai sửa bảng lúc chạy.
for _, spec in Remotes do
	table.freeze(spec.args)
	table.freeze(spec)
end

return table.freeze(Remotes)
