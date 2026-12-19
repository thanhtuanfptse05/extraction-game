--!strict
-- Kiểu dữ liệu dùng chung. Claude giữ file này; Codex chỉ đọc.
-- v1 (đợt 2 chặng A): vật phẩm, vũ khí, kẻ địch, bảng tỉ lệ rương, bộ đồ mẫu, túi đồ.
-- Đợt 3 (A7, chỉ thêm, không tăng version): trạng thái một trận và dữ liệu tổng kết.
-- v2 (A8 đói và khát): nhóm "stamina" gộp vào nhóm "food"; ItemUse thêm hunger, thirst.
-- v3 (GĐ0.2): mỗi món là một bản ghi có mã riêng (uid); bậc, độ bền, mác khóa, loại đạn;
--     thêm nhóm đồ và ô trang bị (giáp, đội đầu), ô an toàn.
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
	| "melee"
	| "backpack"
	| "armor"
	| "helmet"
	| "headgear"
	| "light"
	| "repair"
	| "material"
	| "cash"
	| "quest"

-- Tác dụng khi dùng (hồi máu, thể lực, đói, khát), rải đều trong `duration` giây.
export type ItemUse = {
	health: number?,
	stamina: number?,
	hunger: number?,
	thirst: number?,
	duration: number,
}

export type ItemDef = {
	id: string, -- đúng quy ước Contracts/Ids
	kind: ItemKind,
	nameKey: string, -- khóa chuỗi, ví dụ "item.ammo_rifle_sample.name"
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
	cells: number?, -- kind backpack: số ô thêm
	capacity: number?, -- kind backpack: kg sức mang thêm
}

-- Độ lệch đạn theo tư thế, đơn vị độ (bản giao phần 3).
export type Spread = {
	stand: number,
	walk: number,
	sprint: number,
}

export type GunDef = {
	id: string,
	kind: "gun",
	damage: number,
	rpm: number,
	magazine: number,
	reloadTime: number,
	bulletSpeed: number, -- stud/giây
	range: number, -- stud, đạn bay quá thì mất
	ammoType: string, -- loại đạn của nhóm súng (D-020); mọi món đạn cùng loại đều nạp được
	spread: Spread,
	aimSpreadMul: number, -- ngắm: nhân độ lệch
	bloomPerShot: number, -- độ, tản thêm mỗi phát
	bloomMax: number,
	bloomRecover: number, -- độ/giây
	recoilPitch: number, -- độ, giật camera lên mỗi phát
	recoilYaw: number, -- độ, giật ngang ngẫu nhiên tối đa
}

export type MeleeDef = {
	id: string,
	kind: "melee",
	damage: number,
	range: number,
	cooldown: number,
	arc: number, -- độ, bề rộng vùng chém phía trước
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

export type EnemyDef = {
	id: string,
	kind: EnemyKind,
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
	darknessAffects: boolean, -- ban đêm nhìn ngắn đi (lính có, quái không)
	loot: string, -- id bảng tỉ lệ cho xác
	bodyColor: { number }?, -- màu khối xám tạm {r, g, b} 0-255
	scale: number?,
}

-- Mác khóa (D-012, D-015, D-052, D-082): không bán, không trao đổi, không lục được từ xác người chơi.
--   starter: đồ trong gói khởi đầu. quest: đồ nhiệm vụ do NPC giao để mang vào trận.
export type ItemLock = "starter" | "quest"

-- Một món đồ (một ô). Mỗi món là một bản ghi có mã riêng `uid` để lần được khi mất hay nhân đôi:
-- chuyển chỗ thì giữ uid; gộp chồng thì uid của phần gộp vào mất đi; tách chồng hay sinh đồ mới
-- thì có uid mới. Mọi thay đổi đi qua lớp giao dịch ở server (GĐ0.3).
export type Stack = {
	uid: string,
	id: string,
	count: number,
	mag: number?, -- súng: số viên đang nằm trong băng
	magAmmo: string?, -- súng: id món đạn đang nằm trong băng
	durability: number?, -- độ bền còn lại (món có ItemDef.durability)
	maxDurability: number?, -- độ bền tối đa hiện tại; giảm sau mỗi lần sửa (D-019)
	lock: ItemLock?,
	quest: string?, -- lock = "quest": id nhiệm vụ đã giao món này
}

-- Ô trang bị trên người (D-009, D-014, D-019, D-022): balo, hai ô súng như nhau, cận chiến,
-- giáp thân, một ô đội đầu (giáp đầu hoặc mũ đặc biệt).
export type EquipSlot = "backpack" | "gun1" | "gun2" | "melee" | "armor" | "head"

-- Đồ trên người một người chơi. Server giữ bản gốc; client chỉ nhận bản sao.
export type Inventory = {
	equipment: { [string]: Stack }, -- khóa là EquipSlot
	cells: { [number]: Stack }, -- ô balo 1..n, có thể trống
	safe: { [number]: Stack }, -- ô an toàn 1..n dưới balo (D-012), chết vẫn giữ
	quick: { [number]: string }, -- ô dùng nhanh 1..4 (phím 4 đến 7) -> id item
}

export type Kit = {
	equipment: { [string]: string },
	items: { { item: string, count: number } },
}

-- Trạng thái của người chơi trong một trận (A7, D-010).
export type RaidStatus = "in_raid" | "extracted" | "dead"

-- Dữ liệu màn tổng kết sau trận.
export type RaidSummary = {
	outcome: "extracted" | "dead",
	kills: number, -- số kẻ địch đã hạ
	value: number, -- tổng giá trị đồ mang về; chết thì 0
	duration: number, -- giây, từ lúc vào trận
	xp: number?, -- chừa khung kinh nghiệm và cấp, chưa tính
}

return {}
