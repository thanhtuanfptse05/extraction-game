--!strict
local strings: { [string]: { en: string, vi: string, context: string? } } = {
	["buildroom.title"] = { en = "Construction", vi = "Xây dựng" },
	["buildroom.catalog"] = { en = "Structures", vi = "Công trình" },
	["buildroom.done"] = { en = "B · Done", vi = "B · Xong" },
	["buildroom.done_touch"] = {
		en = "Done",
		vi = "Xong",
		context = "Nút đóng chế độ Xây dựng trên điện thoại",
	},
	["buildroom.built"] = { en = "Built", vi = "Đã dựng" },
	["buildroom.pick_tile"] = { en = "Choose a floor tile", vi = "Chọn ô trên sàn để đặt" },
	["buildroom.pick_object"] = {
		en = "Select a structure in the room",
		vi = "Chọn công trình trong phòng để chỉnh sửa",
	},
	["buildroom.allowed"] = { en = "Can place here", vi = "Có thể đặt" },
	["buildroom.blocked"] = { en = "Placement blocked", vi = "Vị trí bị chặn" },
	["buildroom.confirm_move"] = { en = "Confirm move", vi = "Xác nhận dời" },
	["buildroom.confirm_build"] = { en = "Confirm build", vi = "Xác nhận dựng" },
	["buildroom.move"] = { en = "Move", vi = "Di chuyển" },
	["buildroom.rotate"] = { en = "R · Rotate", vi = "R · Xoay" },
	["buildroom.rotate_touch"] = {
		en = "Rotate",
		vi = "Xoay",
		context = "Nút xoay món khi xây dựng trên máy cảm ứng, không kèm phím",
	},
	["buildroom.back"] = {
		en = "Back to structures",
		vi = "Về danh mục",
		context = "Nút bỏ chọn món, quay lại danh mục công trình trên điện thoại",
	},
	["buildroom.cancel"] = { en = "Cancel", vi = "Hủy" },
	-- Thẻ phòng và hộp xác nhận nâng phòng (UI/RoomUpgradeCard).
	["buildroom.room"] = { en = "Private room", vi = "Phòng riêng" },
	["buildroom.tier"] = {
		en = "Tier {n} / {max}",
		vi = "Bậc {n} / {max}",
		context = "Bậc hiện tại của phòng riêng trên tổng số bậc, ví dụ Bậc 2 / 5",
	},
	["buildroom.stations"] = {
		en = "Stations Lv {n}",
		vi = "Bàn cấp {n}",
		context = "Chú thích dưới thanh bậc phòng: bậc này mở cấp bàn chế {n}",
	},
	["buildroom.floor"] = { en = "Floor grid", vi = "Lưới sàn" },
	["buildroom.floor_size"] = {
		en = "{w} × {d}",
		vi = "{w} × {d}",
		context = "Cỡ lưới sàn của phòng: số ô ngang nhân số ô dọc",
	},
	["buildroom.floor_change"] = {
		en = "{from} → {to}",
		vi = "{from} → {to}",
		context = "Lưới sàn trước và sau khi nâng phòng, ví dụ 7 × 6 → 8 × 7",
	},
	["buildroom.floor_next"] = {
		en = "{w} × {d} (+{n} tiles)",
		vi = "{w} × {d} (+{n} ô)",
		context = "Cỡ lưới sàn sau khi nâng phòng và số ô có thêm",
	},
	["buildroom.floor_total"] = {
		en = "{w} × {d} · {n} tiles",
		vi = "{w} × {d} · {n} ô",
		context = "Cỡ lưới sàn và tổng số ô khi phòng đã ở bậc tối đa",
	},
	["buildroom.cost"] = { en = "Upgrade cost", vi = "Phí nâng" },
	["buildroom.have"] = {
		en = "You have",
		vi = "Bạn có",
		context = "Nhãn trước số tiền người chơi đang có",
	},
	["buildroom.upgrade_room"] = { en = "Upgrade room", vi = "Nâng phòng" },
	["buildroom.need_more"] = {
		en = "Upgrade room · Need {n} more",
		vi = "Nâng phòng · Thiếu {n}",
		context = "Nút nâng phòng bị mờ vì thiếu tiền; {n} là số tiền còn thiếu",
	},
	["buildroom.max_tier"] = { en = "Maximum room tier", vi = "Phòng đã đạt bậc tối đa" },
	["buildroom.confirm_title"] = { en = "Upgrade room to tier {n}?", vi = "Nâng phòng lên bậc {n}?" },
	["buildroom.confirm_note"] = {
		en = "Everything you placed stays where it is. This cannot be undone.",
		vi = "Mọi món đã đặt giữ nguyên vị trí. Không hoàn tác được.",
	},
}

return strings
