--!strict
-- Hợp đồng model (GĐ1.0): cách code tìm model của một món và gắn nó lên tay hay lên người.
-- Món trỏ tới model bằng `ItemDef.model` (mã model, đúng luật Contracts/Ids; nil = khối xám theo nhóm món).
-- Danh mục model (`src/Shared/Models`, luồng "GĐ1 đưa model vào game" giữ) cho mỗi mã một `ModelEntry`.
-- Code dựng model qua module Models của luồng đó: model thật chưa có (chưa tải, chờ Roblox duyệt, tải lỗi) thì
-- nhận khối xám đúng cỡ, đúng tên điểm gắn. Model thật tới thì thay mà không sửa code.
-- Model nằm trong ReplicatedStorage.Models, tên Model trùng mã model.
-- Số đo dùng mảng số thuần { x, y, z } (stud, góc theo độ), không dùng Vector3, để test Lune đọc được.

export type Vec3 = { number }

-- Cầm tay (súng, dao, đồ dùng) hay mặc trên người (giáp, đồ đội đầu, balo).
export type ModelKind = "held" | "worn"

-- Một mảnh của model. Đồ cầm tay có một mảnh; giáp có 1 đến 4 mảnh (thân, bụng, hai vai), mỗi mảnh gắn vào
-- một điểm thân R15 (`bodyPoint`, khóa của BODY_POINTS) nên chạy theo đúng phần thân đó.
export type ModelPiece = {
	name: string,
	bodyPoint: string?,
	size: Vec3, -- hộp bao của mảnh, stud
}

-- Một điểm gắn (Attachment) trong một mảnh: vị trí stud và góc độ trong không gian của mảnh.
export type ModelPoint = {
	piece: string,
	pos: Vec3,
	rot: Vec3,
}

export type ModelEntry = {
	id: string, -- mã model = tên Model trong ReplicatedStorage.Models
	kind: ModelKind,
	size: Vec3, -- hộp bao cả model sau chuẩn hóa, stud
	tris: number,
	pieces: { ModelPiece },
	points: { [string]: ModelPoint }, -- khóa là tên điểm (HELD_POINTS hoặc BODY_POINTS)
	assetId: number?, -- nil: chưa tải hoặc chưa được duyệt, dùng khối xám
	iconId: number?, -- ảnh icon cho ô đồ; nil thì ô đồ hiện tên ngắn
	source: string?, -- thư mục nguồn trong assets/models (để lần lại)
}

-- Điểm trên model đồ cầm tay.
--   Grip: chỗ tay phải cầm, khớp RightGripAttachment trong RightHand. Trục: -Z là hướng nòng hay mũi dao,
--         +Y là phía trên súng. Súng đeo sau lưng cũng khớp bằng Grip vào điểm sau lưng (BACK_WEAPON_POINTS).
--   Support: chỗ tay trái đỡ (súng hai tay; súng lục, dao không có).
--   Muzzle: đầu nòng; -Z là hướng bắn (đạn, vệt đạn, lửa đầu nòng, gốc tiếng súng).
local HELD_POINTS = table.freeze({
	grip = "Grip",
	support = "Support",
	muzzle = "Muzzle",
})

-- Điểm trên model đồ mặc trùng tên điểm thân R15, để Humanoid:AddAccessory hay hàn tay đều tự khớp.
-- Giá trị là phần thân chứa điểm cùng tên trên nhân vật.
--   BodyFrontAttachment: giáp thân. WaistFrontAttachment: mảnh che bụng (giáp cấp cao).
--   Left/RightShoulderAttachment: giáp vai, khớp vào cánh tay trên nên chạy theo tay.
--   HatAttachment: đồ đội đầu. BodyBackAttachment: balo.
local BODY_POINTS: { [string]: string } = {
	BodyFrontAttachment = "UpperTorso",
	WaistFrontAttachment = "LowerTorso",
	LeftShoulderAttachment = "LeftUpperArm",
	RightShoulderAttachment = "RightUpperArm",
	HatAttachment = "Head",
	BodyBackAttachment = "UpperTorso",
}
table.freeze(BODY_POINTS)

-- Điểm sau lưng cho hai khẩu súng (ô súng 1, ô súng 2) khi không cầm (D-026). R15 không có sẵn: code hiện
-- đồ trên người (GĐ1.5) tạo hai Attachment này trong UpperTorso; vị trí, góc là thông số TẠM trong Config của
-- luồng đó (đẩy ra sau theo độ dày balo).
local BACK_WEAPON_POINTS = table.freeze({
	gun1 = "BackWeapon1Attachment",
	gun2 = "BackWeapon2Attachment",
})

-- Nhóm món nào dùng loại model nào.
local KIND_BY_ITEM: { [string]: ModelKind } = {
	gun = "held",
	melee = "held",
	light = "held",
	med = "held",
	food = "held",
	repair = "held",
	armor = "worn",
	helmet = "worn",
	headgear = "worn",
	backpack = "worn",
}
table.freeze(KIND_BY_ITEM)

return table.freeze({
	HELD_POINTS = HELD_POINTS,
	BODY_POINTS = BODY_POINTS,
	BACK_WEAPON_POINTS = BACK_WEAPON_POINTS,
	KIND_BY_ITEM = KIND_BY_ITEM,
	FOLDER = "Models", -- ReplicatedStorage.Models
})
