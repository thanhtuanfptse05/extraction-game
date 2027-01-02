--!strict
-- Logic thuần cho đồ hiện trên nhân vật (Bản thiết kế hợp nhất mục 5 và mục 13 "Đồ trên người";
-- D-019, D-026, D-068; phiếu docs/demos/GD1.5-phan-con-lai.md). Test bằng Lune.
--   * Hiện giáp thân, vật đội đầu (giáp đầu hoặc mũ đặc biệt), balo và súng không cầm trên tay (đeo sau lưng).
--   * Vũ khí cận chiến không hiện khi không cầm. Túi đeo ngực (ô "rig", hợp đồng v5) không hiện (D-087).
--     Món đang cầm do phần cầm tay vẽ, không nằm ở đây.
--   * Model (thật hay khối xám đúng cỡ) lấy từ module Models/Spawner của luồng model; balo to nhỏ theo model.
-- Chỗ gắn ở đây là tên logic; tên Attachment thật lấy từ hợp đồng model (Contracts/Assets, GĐ1.0): body là
-- BodyFrontAttachment, head là HatAttachment, back là BodyBackAttachment, back_gun_1 và back_gun_2 là hai điểm sau
-- lưng của ô súng 1 và ô súng 2 (BACK_WEAPON_POINTS), do GearVisualService tạo trong UpperTorso.

export type Anchor = "body" | "head" | "back" | "back_gun_1" | "back_gun_2"

export type Piece = {
	slot: string, -- ô trang bị (EquipSlot)
	item: string, -- id vật phẩm
	anchor: Anchor,
	look: string?, -- súng: khóa phụ kiện đang lắp, đổi phụ kiện thì dựng lại
}

type Vec3 = { number }

-- Khung thân súng trong hệ tọa độ của điểm Grip (x sang phải, y lên trên súng, z về phía báng; stud).
export type GunBox = { left: number, right: number, top: number, front: number, back: number }
-- Chỗ đặt điểm Grip trong UpperTorso: gốc và ba trục của súng.
export type Pose = { pos: Vec3, right: Vec3, up: Vec3, back: Vec3 }
-- Cách đeo súng (Config/GearVisual.backGun).
export type BackGun = {
	longPart: number,
	press: number,
	stack: number,
	tilt: number,
	grip: number,
	height: number,
	floor: number,
	tuck: number,
	crouch: number,
	sit: number,
}
-- Nới balo cho ôm ngoài giáp: `back` dời túi ra sau (stud), `strap` là tỉ lệ nới quai (ngang, cao, trước sau).
export type PackFit = { back: number, strap: Vec3 }

local GUN_SLOTS = { "gun1", "gun2" }
local BACK_GUN: { [string]: Anchor } = { gun1 = "back_gun_1", gun2 = "back_gun_2" }

local GearVisual = {}

-- Những món cần hiện trên người. `equipment` là ô trang bị -> id vật phẩm; `held` là món đang cầm theo thuộc tính
-- Held của hợp đồng ("gun1", "gun2", "melee", "light", "" hay nil khi tay không).
-- `looks` là khóa phụ kiện của từng ô súng (nil khi không cần).
function GearVisual.plan(equipment: { [string]: string }, held: string?, looks: { [string]: string }?): { Piece }
	local pieces: { Piece } = {}
	local fixed: { { slot: string, anchor: Anchor } } = {
		{ slot = "armor", anchor = "body" },
		{ slot = "head", anchor = "head" },
		{ slot = "backpack", anchor = "back" },
	}
	for _, entry in fixed do
		local item = equipment[entry.slot]
		if item then
			table.insert(pieces, { slot = entry.slot, item = item, anchor = entry.anchor })
		end
	end
	-- Súng không cầm đeo sau lưng, mỗi ô súng một chỗ cố định (hợp đồng model).
	for _, slot in GUN_SLOTS do
		local item = equipment[slot]
		if item and slot ~= held then
			table.insert(pieces, {
				slot = slot,
				item = item,
				anchor = BACK_GUN[slot],
				look = if looks then looks[slot] else nil,
			})
		end
	end
	return pieces
end

-- Khung thân súng từ hộp bao từng bộ phận ({ thấp, cao } theo hệ Grip). Chỉ lấy bộ phận dài từ `longPart` trở lên
-- (thân máy, nòng, báng, ốp tay) để tính bề dày và mặt trên: tay kéo, thước ngắm, băng đạn nhô ra không đẩy súng
-- hở khỏi lưng. Chiều dài lấy của cả khẩu. Súng ngắn không có bộ phận nào dài thì lấy tất cả.
function GearVisual.gunBox(parts: { { low: Vec3, high: Vec3 } }, longPart: number): GunBox
	local function union(onlyLong: boolean): GunBox?
		local box: GunBox? = nil
		for _, part in parts do
			if not onlyLong or part.high[3] - part.low[3] >= longPart then
				local now: GunBox = box
					or {
						left = math.huge,
						right = -math.huge,
						top = -math.huge,
						front = math.huge,
						back = -math.huge,
					}
				now.left = math.min(now.left, part.low[1])
				now.right = math.max(now.right, part.high[1])
				now.top = math.max(now.top, part.high[2])
				now.front = math.min(now.front, part.low[3])
				now.back = math.max(now.back, part.high[3])
				box = now
			end
		end
		return box
	end
	local all = union(false)
	if all == nil then
		return { left = 0, right = 0, top = 0, front = 0, back = 0 }
	end
	local body = union(true) or all
	return { left = body.left, right = body.right, top = body.top, front = all.front, back = all.back }
end

local function cross(a: Vec3, b: Vec3): Vec3
	return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] }
end

-- Đặt điểm `gun` của súng (hệ Grip) trùng điểm `body` của thân.
local function pin(right: Vec3, back: Vec3, gun: Vec3, body: Vec3): Pose
	local up = cross(back, right)
	local pos = {}
	for axis = 1, 3 do
		pos[axis] = body[axis] - right[axis] * gun[1] - up[axis] * gun[2] - back[axis] * gun[3]
	end
	return { pos = pos, right = right, up = up, back = back }
end

-- Độ cao của giữa súng: theo Config, nâng lên khi súng dài quá để nòng không chạm đất.
local function middle(rule: BackGun, box: GunBox, lean: number): number
	return math.max(rule.height, rule.floor + (box.back - box.front) * lean / 2)
end

-- Không đeo balo: súng nằm áp vào mặt lưng `surface` (z trong UpperTorso), nòng chúc xuống, chéo về phía `side`
-- (1: báng ở vai phải, -1: vai trái). Khẩu thứ hai truyền `surface` đã cộng `stacked` của khẩu thứ nhất.
function GearVisual.across(rule: BackGun, box: GunBox, side: number, surface: number): Pose
	local angle = math.rad(rule.tilt)
	local back = { math.sin(angle) * side, math.cos(angle), 0 }
	local right = { 0, 0, side }
	local face = if side > 0 then box.left else box.right
	return pin(
		right,
		back,
		{ face, rule.grip, (box.front + box.back) / 2 },
		{ 0, middle(rule, box, math.cos(angle)), surface - rule.press }
	)
end

-- Khẩu thứ hai cách lưng thêm bao nhiêu: lún nửa bề dày vào khẩu thứ nhất, vẫn thấy chồng lên mà không xa lưng.
function GearVisual.stacked(rule: BackGun, box: GunBox): number
	return (box.right - box.left) * rule.stack
end

-- Đeo balo: súng dựng đứng kẹp bên hông túi, nòng chúc xuống, lưng súng áp vào mặt lưng `surface`, băng đạn quay ra
-- sau. `edge` là mép túi phía đó, tính từ giữa lưng.
function GearVisual.beside(rule: BackGun, box: GunBox, side: number, edge: number, surface: number): Pose
	local face = if side < 0 then box.right else box.left
	return pin(
		{ 1, 0, 0 },
		{ 0, 1, 0 },
		{ face, box.top, (box.front + box.back) / 2 },
		{ side * (edge - rule.tuck), middle(rule, box, 1), surface - rule.press }
	)
end

-- Ngồi thì thân hạ xuống `drop` stud: nâng súng lên bao nhiêu để nòng không cắm đất hay xuyên ghế. Súng ngắn, hay
-- khẩu còn cao hơn mức đó, thì giữ nguyên.
function GearVisual.lift(rule: BackGun, pose: Pose, box: GunBox, drop: number): number
	-- Súng nghiêng thì mép trên của nòng thấp hơn trục Grip.
	local muzzle = pose.pos[2] + pose.back[2] * box.front + math.min(0, pose.up[2] * box.top)
	return math.max(0, rule.floor + drop - muzzle)
end

-- Hai danh sách có khác nhau không (để chỉ dựng lại khi đồ trên người đổi).
function GearVisual.same(a: { Piece }, b: { Piece }): boolean
	if #a ~= #b then
		return false
	end
	for i, piece in a do
		local other = b[i]
		if
			piece.slot ~= other.slot
			or piece.item ~= other.item
			or piece.anchor ~= other.anchor
			or piece.look ~= other.look
		then
			return false
		end
	end
	return true
end

return GearVisual
