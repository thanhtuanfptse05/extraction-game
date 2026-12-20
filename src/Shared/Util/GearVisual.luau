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
}

-- Vị trí điểm sau lưng của một khẩu súng trong UpperTorso (stud) và góc nghiêng (độ).
export type BackPoint = { x: number, y: number, z: number, tilt: number }

local GUN_SLOTS = { "gun1", "gun2" }
local BACK_GUN: { [string]: Anchor } = { gun1 = "back_gun_1", gun2 = "back_gun_2" }

local GearVisual = {}

-- Những món cần hiện trên người. `equipment` là ô trang bị -> id vật phẩm; `held` là món đang cầm theo thuộc tính
-- Held của hợp đồng ("gun1", "gun2", "melee", "light", "" hay nil khi tay không).
function GearVisual.plan(equipment: { [string]: string }, held: string?): { Piece }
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
			table.insert(pieces, { slot = slot, item = item, anchor = BACK_GUN[slot] })
		end
	end
	return pieces
end

-- Điểm sau lưng của ô súng `slot`, đẩy ra sau thêm theo độ dày balo đang đeo (0 khi không đeo balo),
-- để súng không cắm vào trong balo.
function GearVisual.backPoint(base: BackPoint, backpackDepth: number): BackPoint
	return { x = base.x, y = base.y, z = base.z + math.max(0, backpackDepth), tilt = base.tilt }
end

-- Balo nhô ra sau lưng bao nhiêu (stud), để đẩy súng sau lưng ra ngoài balo. Tính trong UpperTorso, z dương là ra
-- sau: `centerZ` là tâm khung bao balo, `halfZ` là nửa bề dày khung bao theo trục z, `bareBack` là lưng trần
-- (BodyBackAttachment). Model balo bọc quanh thân (dây đeo vòng ra trước ngực) nên không lấy cả bề dày khung bao.
function GearVisual.packDepth(centerZ: number, halfZ: number, bareBack: number): number
	return math.max(0, centerZ + halfZ - bareBack)
end

-- Hai danh sách có khác nhau không (để chỉ dựng lại khi đồ trên người đổi).
function GearVisual.same(a: { Piece }, b: { Piece }): boolean
	if #a ~= #b then
		return false
	end
	for i, piece in a do
		local other = b[i]
		if piece.slot ~= other.slot or piece.item ~= other.item or piece.anchor ~= other.anchor then
			return false
		end
	end
	return true
end

return GearVisual
