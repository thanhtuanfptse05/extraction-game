--!strict
local strings: { [string]: { en: string, vi: string, context: string? } } = {
	["buildroom.title"] = { en = "Construction", vi = "Xây dựng" },
	["buildroom.catalog"] = { en = "Structures", vi = "Công trình" },
	["buildroom.done"] = { en = "B · Done", vi = "B · Xong" },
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
	["buildroom.cancel"] = { en = "Cancel", vi = "Hủy" },
	["buildroom.build_materials"] = {
		en = "Scrap metal, bolts, duct tape and wood",
		vi = "Sắt vụn, bu lông, băng keo và gỗ",
	},
}

return strings
