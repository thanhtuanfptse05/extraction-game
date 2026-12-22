--!strict
-- Logic thuần tính chỗ đứng và chỗ đặt phòng từ mốc của map căn cứ (docs/base-map.md, mục "Phòng riêng").
-- Không đọc tọa độ của sảnh: mọi vị trí tính từ vị trí và hướng nhìn của mốc (thang máy, điểm ra sảnh, mốc dãy phòng),
-- nên dựng lại sảnh chỉ cần đặt lại mốc. Dùng bảng số thường để test được bằng Lune; RoomService đổi sang Vector3.

local RoomPlace = {}

export type Vec = { x: number, y: number, z: number }

-- Chỗ đứng: vị trí chân cộng nâng, và hướng nhìn ngang (độ dài 1, y = 0).
export type Stand = { at: Vec, look: Vec }

local function vec(x: number, y: number, z: number): Vec
	return { x = x, y = y, z = z }
end

-- Tâm sàn của ô phòng số `slot` (đếm từ 1): xếp thành dãy theo trục x từ gốc dãy phòng.
function RoomPlace.slotOrigin(row: Vec, spacing: number, slot: number): Vec
	return vec(row.x + (slot - 1) * spacing, row.y, row.z)
end

-- Hướng nhìn ngang (bỏ trục y). Mốc quay thẳng lên hay xuống thì lấy +z.
function RoomPlace.flatLook(look: Vec): Vec
	local length = math.sqrt(look.x * look.x + look.z * look.z)
	if length < 0.01 then
		return vec(0, 0, 1)
	end
	return vec(look.x / length, 0, look.z / length)
end

-- Chỗ đứng tại mốc: nâng lên `lift` stud, quay mặt theo hướng nhìn của mốc.
function RoomPlace.standAt(position: Vec, look: Vec, lift: number): Stand
	return { at = vec(position.x, position.y + lift, position.z), look = RoomPlace.flatLook(look) }
end

-- Chỗ đứng trước mặt một khối (mặt trước = hướng nhìn của khối): cách mép trước `gap` stud, đáy khối cộng `lift`,
-- quay lưng lại khối. `depth` là cỡ khối theo hướng nhìn (Size.Z), `height` là Size.Y.
function RoomPlace.inFrontOf(position: Vec, look: Vec, depth: number, height: number, gap: number, lift: number): Stand
	local direction = RoomPlace.flatLook(look)
	local out = depth / 2 + gap
	return {
		at = vec(position.x + direction.x * out, position.y - height / 2 + lift, position.z + direction.z * out),
		look = direction,
	}
end

return table.freeze(RoomPlace)
