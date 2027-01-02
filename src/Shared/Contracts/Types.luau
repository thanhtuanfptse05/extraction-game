--!strict
-- Kiểu dữ liệu dùng chung. Claude giữ file này; Codex chỉ đọc.
-- v1 (đợt 2 chặng A): vật phẩm, vũ khí, kẻ địch, bảng tỉ lệ rương, bộ đồ mẫu, túi đồ.
-- Đợt 3 (A7, chỉ thêm, không tăng version): trạng thái một trận và dữ liệu tổng kết.
-- v2 (A8 đói và khát): nhóm "stamina" gộp vào nhóm "food"; ItemUse thêm hunger, thirst.
-- v3 (GĐ0.2): mỗi món là một bản ghi có mã riêng (uid); bậc, độ bền, mác khóa, loại đạn;
--     thêm nhóm đồ và ô trang bị (giáp, đội đầu), ô an toàn.
-- v4 (GĐ1.0): súng thêm nhóm súng, giảm sát thương theo cự ly, độ ồn, thời gian cầm lên, chế độ bắn
--     (bắt buộc); đồ sửa giáp, đèn, đồ y tế chữa trạng thái xấu; kẻ địch mặc giáp; kiểu trúng đòn HitInfo;
--     trạng thái xấu StatusId; món trỏ tới model bằng `model`. Hợp đồng model ở Contracts/Assets, tên thuộc tính
--     nhân vật ở Contracts/Attributes.
-- GĐ3.0 (chỉ thêm): tổ đội, lời mời, lựa chọn trận, luật vào, thông tin trận gửi sang server trận, trạng thái
--     đồng đội.
-- Kiểu cho asset (bảng màu, luật model, file meta) thêm sau khi Tuán duyệt art bible.

-- Kích thước theo stud, trục Roblox: x ngang, y cao, z sâu.
export type Size3 = { x: number, y: number, z: number }

-- Nhóm vật phẩm (D-009, D-014, D-019, D-020, D-055, D-083 trong Bản thiết kế hợp nhất).
--   ammo đạn, med đồ y tế, food đồ ăn và nước (gồm món hồi thể lực, D-011), loot đồ bán,
--   gun súng, melee vũ khí cận chiến, backpack balo, armor giáp thân, helmet giáp đầu,
--   headgear mũ đặc biệt (mũ có đèn...), light đèn pin, repair đồ sửa giáp,
--   material vật liệu chế tạo, cash tiền nhặt trong trận, quest đồ nhiệm vụ.
export type ItemKind =
	"ammo"
	| "med"
	| "food"
	| "loot"
	| "gun"
	| "attachment"
	| "melee"
	| "backpack"
	| "armor"
	| "helmet"
	| "headgear"
	| "light"
	| "rig"
	| "repair"
	| "material"
	| "cash"
	| "quest"
	| "throwable"

-- Trạng thái xấu của tầng game (D-021, D-033): chảy máu, gãy xương, và chấn thương ba mức nặng dần
-- (choáng, đau, vết thương nặng). Map có thể thêm trạng thái riêng nên kiểu là chuỗi; danh sách chuẩn ở
-- STATUS_IDS bên dưới.
export type StatusId = string

-- Một trạng thái xấu đang có. `left` = giây còn lại với trạng thái tự hết; thiếu là kéo dài tới khi chữa.
-- Dùng cho Remote StatusState và cho hồ sơ (trạng thái mang theo người giữa các trận, D-033).
export type StatusEntry = {
	id: StatusId,
	left: number?,
}

-- Tác dụng khi dùng (hồi máu, thể lực, đói, khát), rải đều trong `duration` giây.
-- Đồ y tế (D-021): `cures` là các trạng thái món này chữa; `cureAll` thì chữa mọi trạng thái trong một lần.
export type ItemUse = {
	health: number?,
	stamina: number?,
	hunger: number?,
	thirst: number?,
	duration: number,
	cures: { StatusId }?,
	cureAll: boolean?,
}

-- Đồ sửa giáp (D-019, D-055): sửa giáp thân hay giáp đầu, hồi bao nhiêu độ bền khi cùng cấp với giáp.
-- Cấp của đồ sửa là `rank` của món. Luật giảm độ hồi theo chênh cấp nằm ở Shared/Core/Armor (luồng giáp).
export type RepairSpec = {
	target: "armor" | "helmet",
	points: number,
}

-- Đèn (D-014, D-020, D-083): đèn pin cầm tay (kind light) và mũ có đèn (kind headgear).
-- Độ bền tối đa là `durability` của món; bật đèn thì độ bền hao `drain` mỗi giây.
export type LightSpec = {
	range: number, -- stud
	brightness: number,
	angle: number, -- độ, bề rộng chùm sáng
	drain: number, -- độ bền mỗi giây khi bật
}

export type ThrowableEffect = "frag" | "smoke" | "stun" | "fire"

export type ThrowableSpec = {
	effect: ThrowableEffect,
	fuse: number, -- giây chờ nổ sau khi ném (0 = vỡ ngay khi chạm đất như chai lửa)
	radius: number, -- bán kính tác dụng (stud)
	damage: number, -- sát thương tối đa ở tâm (lựu đạn nổ)
	duration: number, -- giây kéo dài (khói, vùng lửa)
	stun: number, -- giây choáng (lựu đạn choáng)
	dps: number, -- sát thương mỗi giây trong vùng lửa
}

export type ItemDef = {
	id: string, -- đúng quy ước Contracts/Ids
	kind: ItemKind,
	nameKey: string, -- khóa chuỗi, ví dụ "item.ammo_rifle_t1.name"
	shortKey: string?, -- tên ngắn trên ô đồ (khi chưa có icon); thiếu thì dùng nameKey
	weight: number, -- kg mỗi đơn vị
	value: number, -- giá NPC mua lại mỗi đơn vị (D-015); NPC bán ra gấp đôi
	stack: number, -- số tối đa trong một ô; chỉ đạn, tiền nhặt, vật liệu được lớn hơn 1 (D-020)
	-- Bậc 1..7 (D-020, D-054). Mọi món trừ súng đều có. Giáp, giáp đầu, đạn, đồ sửa giáp:
	-- bậc chính là cấp (sức xuyên, sức chặn). Súng không có bậc, không có cấp.
	rank: number?,
	durability: number?, -- độ bền tối đa khi còn mới: chỉ giáp, giáp đầu, mũ đặc biệt, đèn (D-020)
	ammoType: string?, -- đạn: loại đạn, khớp GunDef.ammoType (D-020)
	use: ItemUse?, -- có thì dùng được từ ô dùng nhanh
	weapon: string?, -- kind gun/melee: id trong Data/Weapons
	big: boolean?, -- chiếm 2 ô liền nhau, xoay được (D-178): mọi súng trừ súng lục
	cells: number?, -- kind backpack: số ô thêm
	capacity: number?, -- kind backpack: kg sức mang thêm
	-- kind backpack: nhân thể lực tốn khi lăn và chạy nhanh (trang-bi.md L7): gọn 0,9, tải nặng 1,2; thiếu là 1.
	staminaMul: number?,
	-- kind rig (túi đeo ngực, D-084 đến D-087): số ngăn dùng nhanh thêm vào sau các ô cố định. Túi không có
	-- độ bền, không cộng sức mang, không hiện trên nhân vật. Số ngăn là thông số tạm.
	pouches: number?,
	repair: RepairSpec?, -- kind repair
	light: LightSpec?, -- kind light, và headgear có đèn
	throwable: ThrowableSpec?, -- kind throwable (GĐ4.0, D-127)
	-- Mã model (Contracts/Assets, danh mục src/Shared/Models). nil: khối xám theo nhóm món. Nhiều món dùng chung
	-- được một model; đổi model của món thì chỉ đổi trường này.
	model: string?,
}

-- Độ lệch đạn theo tư thế, đơn vị độ (bản giao phần 3).
export type Spread = {
	stand: number,
	walk: number,
	sprint: number,
	aim: number?, -- độ lệch khi ngắm (GĐ4-SÚNG); thiếu là khẩu không ngắm được (M134)
}

-- Sáu nhóm súng (D-022), mỗi nhóm một loại đạn riêng (D-020).
export type GunGroup = "pistol" | "smg" | "shotgun" | "rifle" | "sniper" | "mg"

-- Chế độ bắn (D-022): phát một, loạt ngắn, liên thanh. Khẩu có nhiều chế độ thì đổi bằng một nút. GĐ4-SÚNG thêm
-- "both" (súng hai nòng bắn cả hai nòng một lần, mỗi viên nửa sát thương) và "pump" (SPAS-12 bơm tay).
export type FireMode = "semi" | "burst" | "auto" | "both" | "pump"

-- Giảm sát thương theo khoảng cách (D-022): đủ sát thương tới `start` stud, giảm đều tới `stop` stud,
-- xa hơn thì nhân `minMul`. Khoảng cách không đổi việc xuyên hay bị chặn (D-051 G6).
export type Falloff = {
	start: number,
	stop: number,
	minMul: number,
}

-- Đặc tính gây trạng thái xấu của một đòn (D-021): súng, dao, quái. Chỉ đòn xuyên giáp hoặc trúng chỗ không
-- giáp mới tung tỉ lệ. "bleeding", "fracture" là trạng thái thẳng; "trauma" là chấn thương, mức (choáng, đau,
-- vết thương nặng) do độ mạnh của đòn quyết định (luật ở Shared/Core/Status, luồng trạng thái xấu).
export type StatusTrait = {
	status: string, -- "bleeding" | "fracture" | "trauma" (chuỗi thường vì luau-lsp nới kiểu chữ trong bảng; test kiểm)
	chance: number, -- 0..1
}

export type GunDef = {
	id: string,
	kind: "gun",
	group: GunGroup,
	damage: number,
	rpm: number,
	magazine: number,
	reloadTime: number, -- giây một lần thay; nạp từng viên thì là giây mỗi viên
	reloadPerShell: boolean?, -- nạp từng viên (Remington 870, SPAS-12), cộng Config/Combat.shellReloadOpen lúc mở đầu
	bulletSpeed: number, -- stud/giây
	range: number, -- stud, đạn bay quá thì mất
	ammoType: string, -- loại đạn của nhóm súng (D-020); mọi món đạn cùng loại đều nạp được
	spread: Spread,
	bloomPerShot: number, -- độ, tản thêm mỗi phát
	bloomMax: number,
	bloomRecover: number, -- độ/giây
	recoilPitch: number, -- độ, giật camera lên mỗi phát khi bắn liên thanh
	recoilYaw: number, -- độ, giật ngang ngẫu nhiên tối đa khi bắn liên thanh
	recoilPitchSemi: number?, -- như trên, khi bắn từng phát hay từng loạt; thiếu thì lấy số liên thanh
	recoilYawSemi: number?,
	recoilRecover: number, -- độ/giây, camera tự hạ về sau loạt bắn
	aimTime: number?, -- giây, nâng súng lên ngắm; thiếu là khẩu không ngắm được
	aimWalkMul: number?, -- nhân tốc độ đi khi ngắm; thiếu thì lấy Config/Combat.aimWalkMul
	sprintFireDelay: number, -- giây, đang chạy nhanh mà bấm bắn thì chờ bấy nhiêu
	moveMul: number, -- nhân tốc độ đi và chạy khi cầm khẩu này
	holsterTime: number, -- giây, cất khẩu này đi khi đổi sang món khác
	spinUpTime: number?, -- giây quay nòng trước viên đầu (M134)
	weight: number, -- kg
	falloff: Falloff,
	noise: number, -- stud, kẻ địch trong bán kính này nghe tiếng súng (D-008, D-022)
	drawTime: number, -- giây, cầm súng lên khi đang cầm món khác (D-022)
	fireModes: { FireMode }, -- phần tử đầu là chế độ mặc định
	burstCount: number?, -- số viên một loạt ngắn (có "burst" trong fireModes)
	modeRpm: { [string]: number }?, -- nhịp bắn riêng của một chế độ (SPAS-12 bơm tay); thiếu thì lấy rpm
	pellets: number?, -- súng săn bắn chùm: số viên mỗi phát (thiếu là 1)
	pelletSpread: number?, -- độ, độ tỏa của chùm viên quanh hướng bắn
	pelletSpreadX: number?, -- độ tỏa ngang và dọc khi khác nhau (Mỏ vịt); thiếu thì lấy pelletSpread
	pelletSpreadY: number?,
	zoom: { number }?, -- độ phóng của kính đang lắp (một hay hai nấc)
	pierce: number?, -- số mục tiêu viên đạn bắn xuyên qua thêm (thiếu là 0)
	statusTraits: { StatusTrait }?,
}

-- Phụ kiện (GĐ4-SÚNG): năm chỗ gắn. Món nào cũng được một mặt, mất một mặt. Phép tính ở Shared/Core/GunStats.
export type AttachmentSlot = "sight" | "muzzle" | "barrel" | "stock" | "magazine"
export type AttachmentDef = {
	id: string, -- "muzzle_suppressor"; duy nhất trong một khẩu, một mã ở hai khẩu có thể khác số
	slot: AttachmentSlot,
	nameKey: string,
	percent: { [string]: number }, -- phần trăm, khóa ở GunStats.PERCENT
	add: { [string]: number }, -- cộng thẳng vào trường cùng tên của GunDef
	magazine: number?, -- thay số viên của băng
	zoom: { number }?,
	look: { [string]: string }?, -- khe = lựa chọn trong Models/GunParts; thiếu là chưa có hình
}

export type MeleeDef = {
	id: string,
	kind: "melee",
	damage: number,
	range: number,
	cooldown: number,
	arc: number, -- độ, bề rộng vùng chém phía trước
	penTier: number?, -- cấp xuyên của nhát chém (thiếu là 1)
	statusTraits: { StatusTrait }?,
}

export type WeaponDef = GunDef | MeleeDef

export type LootEntry = {
	item: string,
	weight: number, -- trọng số khi bốc thăm
	min: number,
	max: number,
}

export type LootTable = {
	id: string,
	rolls: { min: number, max: number }, -- số lần bốc
	entries: { LootEntry },
	guaranteed: { { item: string, count: number } }?, -- luôn có (ví dụ súng trên xác lính)
}

export type EnemyKind = "soldier" | "monster"
export type EnemyRole = "scout" | "rifleman" | "heavy" | "hound" | "boar" | "alpha" | "wolf" | "lynx" | "bear" | "boss"
export type RewardTier = "normal" | "elite" | "boss"

export type EnemyDef = {
	id: string,
	kind: EnemyKind,
	role: EnemyRole?, -- vai chiến thuật GĐ5.1 (CX-024), cách đánh của quái (GĐ5.6)
	level: number?, -- quái: cấp của con đó; vỏ thân và cấp xuyên bằng cấp (D-192)
	nameKey: string,
	health: number,
	walkSpeed: number,
	runSpeed: number,
	weapon: string?, -- lính: id súng trong Data/Weapons
	spreadExtra: number?, -- lính: độ lệch cộng thêm (kém chính xác hơn người chơi)
	fireInterval: number?, -- lính: giây giữa hai phát
	damage: number?, -- quái: sát thương cắn
	attackRange: number,
	attackCooldown: number?,
	visionRange: number,
	visionAngle: number,
	darknessAffects: boolean, -- giữ cho tương thích; D-117 đã bỏ ban đêm
	loot: string, -- id bảng tỉ lệ cho xác
	bodyColor: { number }?, -- màu khối xám tạm {r, g, b} 0-255
	scale: number?,
	-- Lính mặc giáp và dùng đạn có cấp theo cùng luật với người chơi (D-019, D-051 G3).
	armor: string?, -- id món giáp thân
	helmet: string?, -- id món giáp đầu
	ammo: string?, -- lính: id món đạn đang dùng (quyết định cấp xuyên)
	-- Quái (D-019, CX-024): cấp xuyên của đòn cắn; `shellTier` là lớp vỏ thân vĩnh viễn không vỡ (đầu xuyên 100%).
	penTier: number?,
	hide: { tier: number, durability: number }?, -- kiểu cũ (độ bền chung), giữ tương thích
	shellTier: number?, -- GĐ5.1 (CX-024): vỏ tự nhiên chỉ che thân, không vỡ; trúng đầu xuyên 100%
	chargeRange: { min: number, max: number }?, -- lợn rừng: cự ly lao húc thẳng (TẠM)
	chargeSpeedMul: number?, -- kiểu cũ, không dùng từ GĐ5.6 (tốc độ lao ở Config/Monsters)
	chargeCooldown: number?, -- hồi chiêu lao húc (TẠM)
	callPackRange: number?, -- sói đầu đàn: tiếng hú gọi sói trong bán kính này (TẠM)
	rewardTier: RewardTier?, -- tầng rơi đồ & XP tạm (CX-024)
	rewardXp: number?, -- kinh nghiệm riêng của con này; thiếu thì theo tầng (TẠM)
	isBoss: boolean?, -- khung chờ Trùm (thiết kế Trùm chi tiết sau)
	statusTraits: { StatusTrait }?, -- quái: đặc tính gây trạng thái xấu của đòn cắn (D-021)
}

-- Mác khóa (D-012, D-015, D-052, D-082): không bán, không trao đổi, không lục được từ xác người chơi.
--   starter: đồ trong gói khởi đầu. quest: đồ nhiệm vụ do NPC giao để mang vào trận.
export type ItemLock = "starter" | "quest"

export type MountedAttachment = { uid: string, id: string }

-- Một món đồ (một ô). Mỗi món là một bản ghi có mã riêng `uid` để lần được khi mất hay nhân đôi:
-- chuyển chỗ thì giữ uid; gộp chồng thì uid của phần gộp vào mất đi; tách chồng hay sinh đồ mới
-- thì có uid mới. Mọi thay đổi đi qua lớp giao dịch ở server (GĐ0.3).
export type Stack = {
	uid: string,
	id: string,
	count: number,
	mag: number?, -- súng: số viên đang nằm trong băng
	magLock: ItemLock?, -- CX-049: nguồn đạn độc lập với súng
	magAmmo: string?, -- súng: id món đạn đang nằm trong băng
	durability: number?, -- độ bền còn lại (món có ItemDef.durability). Mòn giáp và hao đèn sửa thẳng trường này
	-- ngoài giao dịch (như băng đạn khi bắn); DataService.saveBody lúc hết trận lưu lại.
	maxDurability: number?, -- độ bền tối đa hiện tại; giảm sau mỗi lần sửa (D-019)
	lock: ItemLock?,
	quest: string?, -- lock = "quest": id nhiệm vụ đã giao món này
	ammoPick: string?, -- súng: id món đạn người chơi chọn cho lần thay đạn tới (nút đổi cấp đạn, D-020, D-054)
	fireMode: string?, -- súng: chế độ bắn đang chọn (FireMode)
	rot: boolean?, -- món 2 ô: true là đang xoay dọc trong lưới (D-178)
	attachments: { [string]: MountedAttachment }?, -- khe → vật phẩm rời đang nằm trên chính khẩu này
	-- Đồ sửa giáp: điểm sửa còn lại; nil là còn nguyên `repair.points`. Sửa thừa thì phần thừa ở lại để dùng tiếp
	-- (Tuán chọn 2026-12-19, phiếu GĐ1.2 câu 1).
	points: number?,
}

-- Ô trang bị trên người (D-009, D-014, D-019, D-022, D-087): balo, hai ô súng như nhau, cận chiến,
-- giáp thân, một ô đội đầu (giáp đầu hoặc mũ đặc biệt), túi đeo ngực.
export type EquipSlot = "backpack" | "gun1" | "gun2" | "melee" | "armor" | "head" | "rig"

-- Đồ trên người một người chơi. Server giữ bản gốc; client chỉ nhận bản sao.
export type Inventory = {
	equipment: { [string]: Stack }, -- khóa là EquipSlot
	cells: { [number]: Stack }, -- ô balo 1..n, có thể trống
	safe: { [number]: Stack }, -- ô an toàn 1..n dưới balo (D-012), chết vẫn giữ
	-- Ngăn dùng nhanh (D-084 đến D-087, hợp đồng v5): ngăn chứa đồ thật như ô balo (mọi món, một món một ô,
	-- xếp chồng như balo), không phải phím tắt. Ô 1..quickSlots là ô cố định, sau đó là các ngăn của túi
	-- đeo ngực đang đeo (ItemDef.pouches). Phím 4, 5, 6... theo thứ tự ô. Chết thì mất như ô balo.
	quick: { [number]: Stack },
}

export type Kit = {
	equipment: { [string]: string },
	items: { { item: string, count: number } },
}

-- Máu, đói, khát mang theo người giữa căn cứ và trận (hợp đồng GĐ2.0, D-011, D-037). Hồ sơ không có
-- nghĩa là đầy cả ba.
export type Vitals = {
	health: number,
	hunger: number,
	thirst: number,
}

-- Đồ đặt trên lưới phòng riêng (D-018, hợp đồng GĐ2.0). Dữ liệu ở Data/RoomObjects.
export type RoomObjectKind = "chest" | "bench" | "bed" | "rack"

export type RoomObjectDef = {
	id: string,
	kind: RoomObjectKind,
	nameKey: string,
	size: { x: number, y: number }, -- số ô chiếm trên lưới phòng khi chưa xoay
	cells: number?, -- chỉ rương kho: số ô chứa đồ (D-012)
}

-- Một người đang ở cùng căn cứ, trong phần mời vào phòng của bảng thang máy (bản vẽ GĐ2.6-3b).
-- "friend": bạn bè Roblox, tự thấy phòng mình nên không cần mời; "invited": đã mời; "none": chưa mời.
export type RoomPersonStatus = "friend" | "invited" | "none"
export type RoomPerson = {
	userId: number,
	name: string, -- tên hiển thị của người chơi, không dịch
	status: RoomPersonStatus,
}

-- CX-049 · Giữ recall = 0 để tương thích client cũ.
export type StarterView = {
	claimable: boolean,
	recall: number,
}

-- Giá treo bộ đồ đang mở, gửi về máy người chơi trong ContainerView (D-089). `equipment`: sáu ô của giá
-- (InventoryMove.RACK_SLOTS); `inside`: đồ trong balo và túi đeo ngực trên giá, chỉ để xem.
export type RackView = {
	equipment: { [string]: Stack },
	inside: { Stack },
}

-- Một dòng trong bảng thang máy (D-013, D-089): phòng mà người chơi được vào.
-- "own": phòng của mình. "friend": bạn bè Roblox đang ở cùng căn cứ, vào chỉ để nhìn. "invited": được chủ mời.
export type RoomAccess = "own" | "friend" | "invited"
export type RoomEntry = {
	owner: number, -- userId của chủ phòng
	name: string, -- tên hiển thị của chủ phòng (tên người chơi, không dịch)
	access: RoomAccess,
}

-- Vùng trúng (D-019): giáp đầu che đầu, giáp thân che mọi phần còn lại.
export type HitZone = "head" | "body"

-- Một đòn trúng, sau khi tính giáp. CombatService phát qua `onHit` (luồng giáp dựng, GĐ1.2);
-- StatusService đọc để gây trạng thái xấu (GĐ1.4): chỉ đòn `penetrated` mới có tỉ lệ gây trạng thái (D-021).
export type HitInfo = {
	target: Model,
	source: Model?,
	weapon: string?, -- id vũ khí (súng, dao) hoặc id kẻ địch khi là quái cắn
	ammo: string?, -- id món đạn; nil với cận chiến và quái
	penTier: number, -- cấp xuyên của đòn (đạn, cận chiến, quái)
	zone: HitZone,
	baseDamage: number, -- sau giảm theo cự ly, trước giáp và trúng đầu
	damage: number, -- sát thương thật, sau giáp và trúng đầu
	armored: boolean, -- vùng trúng có giáp còn độ bền
	penetrated: boolean, -- true: xuyên giáp, không có giáp hoặc giáp hết độ bền; false: giáp chặn
	armorWear: number, -- độ bền giáp mất vì đòn này (0 nếu không có giáp)
	killed: boolean,
	statusTraits: { StatusTrait }?, -- bên gây đòn điền từ GunDef, MeleeDef hay EnemyDef để StatusService khỏi tra Data
}

-- Trạng thái của người chơi trong một trận (A7, D-010).
export type RaidStatus = "in_raid" | "extracted" | "dead"

-- Dữ liệu màn tổng kết sau trận.
export type RaidSummary = {
	outcome: "extracted" | "dead",
	kills: number, -- số kẻ địch (lính/quái) đã hạ
	pvpKills: number?, -- GĐ7 (D-056): số người chơi tổ đội khác đã hạ (dòng riêng trên tổng kết)
	value: number, -- tổng giá trị đồ mang về; chết thì 0
	duration: number, -- giây, từ lúc vào trận
	xp: number?, -- chừa khung kinh nghiệm và cấp, chưa tính
}

-- GĐ7 · Kiểu dữ liệu khung PvP (CX-026).
export type Platform = "pc" | "mobile"

export type PvpQueueStatus = {
	map: string,
	level: RaidLevel,
	platform: Platform,
	queuedAt: number, -- giờ server lúc bắt đầu chờ
	maxWait: number, -- giây chờ tối đa trước khi mở trận thiếu người (TẠM)
}

export type PvpLossRecord = {
	id: string,
	matchId: string,
	victimId: number,
	killerId: number,
	items: { Stack },
	at: number, -- os.time UTC
	refunded: boolean,
}

-- Tổ chức trận PvE (hợp đồng GĐ3.0, D-013, D-014, D-020, D-023, D-101, D-102). Chỉ thêm, không tăng version.

-- Mức độ của một map (D-014) và chế độ trận. PvP hiện trong bảng nhưng khóa tới GĐ7.
export type RaidLevel = "easy" | "normal" | "hard"
export type RaidMode = "pve" | "pvp"

-- Lựa chọn trận ở bảng điều khiển bãi xe. `map` là khóa trong Config/RaidMaps.maps.
export type RaidPick = {
	map: string,
	level: RaidLevel,
	mode: RaidMode,
}

-- Luật vào của một mức trên một map (D-014, D-020, D-048, D-067, D-087, D-102). Thiếu trường là không có luật đó.
--   tierMax: cấp cao nhất của mọi giáp, giáp đầu, đạn, đồ sửa giáp mang theo, cả ô an toàn.
--   tierMin: cấp thấp nhất của giáp thân đang mặc; không mặc giáp thân là không đạt (D-102).
--   valueCap: trần giá trị mọi món một người mang vào. valueFloor: sàn giá trị đồ đang mặc và cầm.
--   Trần và sàn tính riêng từng người; món mòn tính giá theo độ bền còn lại (D-102).
export type LevelRules = {
	maxSquad: number, -- số người tối đa một tổ đội (dễ 2; thường, khó 3 làm sau GĐ3)
	tierMax: number?,
	tierMin: number?,
	valueCap: number?,
	valueFloor: number?,
}

-- Một map trong bảng điều khiển (Config/RaidMaps.catalog). Thiếu mức trong `levels` là map không có mức đó.
export type RaidMapInfo = {
	nameKey: string,
	levels: { [string]: LevelRules }, -- khóa là RaidLevel
	devOnly: boolean?, -- true: chỉ hiện ở game Dev (map thử)
}

-- Một tổ đội (D-013). Đi một mình là tổ đội một người, bảng dùng chung một đường. Bản ghi sống qua các lần đổi
-- server (giữ ở MemoryStore, luồng tổ đội). `members` theo thứ tự vào; `away`: đang trong trận, chưa về căn cứ
-- (D-102: phải chờ người đó về mới vào trận mới).
export type Squad = {
	id: string,
	leader: number,
	members: { number },
	ready: { [number]: boolean },
	away: { [number]: boolean },
	pick: RaidPick,
}

-- Lời mời vào tổ đội (D-101: hết hạn sau 30 giây). `expires` theo os.time (giây UTC, so được giữa các server).
-- `fromBase`: số căn cứ của người mời khi người được mời ở căn cứ khác ("Căn cứ" kèm số, game đặt); nil cùng căn cứ.
export type SquadInvite = {
	from: number,
	to: number,
	squad: string,
	expires: number,
	fromBase: number?,
}

-- Một dòng lỗi điều kiện vào trận (GĐ3.4; bảng nói rõ ai thiếu gì).
--   "tier": món `item` cấp `tier` vượt `limit` (tierMax); `safe` = món nằm trong ô an toàn.
--   "armor_min": giáp thân `item` cấp `tier` dưới `limit` (tierMin); `item` nil = không mặc giáp thân.
--   "cap": giá trị `value` vượt trần `limit`. "floor": giá trị `value` dưới sàn `limit`.
export type EntryFailKind = "tier" | "armor_min" | "cap" | "floor"
export type EntryFail = {
	userId: number,
	kind: EntryFailKind,
	limit: number,
	item: string?,
	tier: number?,
	value: number?,
	safe: boolean?,
}

-- Một người trong tổ đội, như máy người chơi thấy (Remote SquadState).
--   where: "here" cùng căn cứ; "other" căn cứ khác; "raid" đang trong trận; "off" không mở game.
export type SquadWhere = "here" | "other" | "raid" | "off"
export type SquadMemberView = {
	userId: number,
	name: string, -- tên hiển thị, không dịch
	ready: boolean,
	where: SquadWhere,
	value: number?, -- giá trị trang bị tính cho luật vào (số của chính người đó, bảng hiện "Bạn: {value}")
}

-- Tổ đội và bảng điều khiển như máy người chơi thấy. `fails` rỗng là đủ điều kiện.
export type SquadView = {
	id: string,
	leader: number,
	maxSquad: number,
	pick: RaidPick,
	members: { SquadMemberView },
	fails: { EntryFail },
	base: number?, -- số căn cứ đang đứng ("Căn cứ" kèm số)
}

-- Lời mời như người được mời thấy. `expiresAt` theo giờ server (workspace:GetServerTimeNow).
export type SquadInviteView = {
	from: number,
	fromName: string,
	expiresAt: number,
	fromBase: number?, -- có: nhận lời thì được chuyển sang căn cứ này
}

-- Một dòng trong danh sách mời (bản vẽ GĐ3.1-2, hai thẻ Bạn bè và Cùng căn cứ).
--   where như SquadWhere, thêm "squad" đã có tổ đội. Chỉ mời được khi where là "here" hoặc "other".
export type InviteTargetWhere = SquadWhere | "squad"
export type InviteTarget = {
	userId: number,
	name: string,
	friend: boolean,
	where: InviteTargetWhere,
	base: number?,
	invited: boolean?, -- đã mời, đang chờ trả lời
}

-- Thông tin trận server căn cứ gửi sang server trận (không đi qua máy người chơi). Mỗi người một bản, khóa theo
-- userId (Shared/Core/RaidTicket, RaidTicketService). Mọi người cùng `raid` vào cùng một server riêng.
export type RaidTicket = {
	raid: string, -- ReservedServerId của trận
	squad: string, -- id tổ đội; đi một mình cũng có
	leader: number,
	members: { number },
	pick: RaidPick,
	homeBase: number?, -- số căn cứ của trưởng lúc vào trận: hết trận cả tổ đội về đó (D-102)
	issued: number, -- os.time lúc server căn cứ ghi
}

-- Trạng thái một người trong trận như đồng đội thấy (D-023, D-101, D-102): thẻ đồng đội, chọn người để xem.
export type MateState = "alive" | "down" | "dead" | "out"

-- Trạng thái xấu chuẩn của tầng game (D-021). "stun", "pain", "heavy_wound" là ba mức chấn thương.
local STATUS_IDS: { StatusId } = { "bleeding", "fracture", "stun", "pain", "heavy_wound" }
table.freeze(STATUS_IDS)

local ATTACHMENT_SLOTS: { AttachmentSlot } = { "sight", "muzzle", "barrel", "stock", "magazine" }
table.freeze(ATTACHMENT_SLOTS)

local GUN_GROUPS: { GunGroup } = { "pistol", "smg", "shotgun", "rifle", "sniper", "mg" }
table.freeze(GUN_GROUPS)

return table.freeze({
	STATUS_IDS = STATUS_IDS,
	GUN_GROUPS = GUN_GROUPS,
	ATTACHMENT_SLOTS = ATTACHMENT_SLOTS,
})
