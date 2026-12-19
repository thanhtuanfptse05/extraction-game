--!strict
-- Kiểu dữ liệu dùng chung. Claude giữ file này; Codex chỉ đọc.
-- v1 (đợt 2 chặng A): vật phẩm, vũ khí, kẻ địch, bảng tỉ lệ rương, bộ đồ mẫu, túi đồ.
-- Đợt 3 (A7, chỉ thêm, không tăng version): trạng thái một trận và dữ liệu tổng kết.
-- v2 (A8 đói và khát): nhóm "stamina" gộp vào nhóm "food"; ItemUse thêm hunger, thirst.
-- Kiểu cho asset (bảng màu, luật model, file meta) thêm sau khi Tuán duyệt art bible.

-- Kích thước theo stud, trục Roblox: x ngang, y cao, z sâu.
export type Size3 = { x: number, y: number, z: number }

-- Nhóm vật phẩm (D-009): đạn, hồi máu, đồ ăn, đồ loot, vũ khí, balo.
-- Đồ ăn (A8, Tuán duyệt 16/12): mỗi món hồi đói và khát, khát và thể lực, hoặc chỉ thể lực.
export type ItemKind = "ammo" | "med" | "food" | "loot" | "gun" | "melee" | "backpack"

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
	value: number, -- giá trị mỗi đơn vị (con số không tên tiền tệ, câu hỏi 7)
	stack: number, -- số tối đa trong một ô
	use: ItemUse?, -- có thì dùng được từ ô dùng nhanh
	weapon: string?, -- kind gun/melee: id trong Data/Weapons
	cells: number?, -- kind backpack: số ô thêm
	capacity: number?, -- kind backpack: kg sức mang thêm
	rarity: string?, -- chừa sẵn: bậc độ hiếm (Tuán 16/12). Các bậc chưa chốt, chưa dùng ở đâu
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
	ammo: string, -- id item đạn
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

-- Một ô đồ. `mag` chỉ có ở súng: số đạn đang nằm trong băng.
export type Stack = {
	id: string,
	count: number,
	mag: number?,
}

export type EquipSlot = "backpack" | "gun1" | "gun2" | "melee"

-- Túi đồ của một người chơi trong trận. Server giữ bản gốc; client chỉ nhận bản sao.
export type Inventory = {
	equipment: { [string]: Stack }, -- khóa là EquipSlot
	cells: { [number]: Stack }, -- ô 1..n, có thể trống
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
