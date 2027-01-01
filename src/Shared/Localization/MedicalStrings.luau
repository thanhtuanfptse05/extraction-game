--!strict
-- Chuỗi đa ngôn ngữ en/vi cho Khu y tế GĐ4.5 (CX-021): NPC Chữa trị và Giường hồi máu 3 cấp.
local strings: { [string]: { en: string, vi: string, context: string? } } = {
	["medical.prompt.clinic"] = { en = "Treat", vi = "Chữa trị" },
	["medical.clinic.title"] = { en = "Medical Clinic", vi = "Khu Y Tế" },
	["medical.clinic.discount"] = { en = "30% Off Shop Meds", vi = "Rẻ hơn quầy 30%" },
	["medical.clinic.health_now"] = {
		en = "Health: {cur} / {max} HP",
		vi = "Máu: {cur} / {max} HP",
	},
	["medical.clinic.no_hunger"] = {
		en = "Hunger & Thirst are restored with food & water only.",
		vi = "Đói và Khát chỉ hồi bằng đồ ăn và nước uống.",
	},
	["medical.clinic.select_title"] = { en = "Select Treatments", vi = "Chọn mục chữa trị" },
	["medical.clinic.select_all"] = { en = "Select All", vi = "Chọn tất cả" },
	["medical.clinic.clear"] = { en = "Clear", vi = "Bỏ chọn" },
	["medical.clinic.summary"] = { en = "Treatment Summary", vi = "Tổng kết chữa trị" },
	["medical.clinic.total"] = { en = "Total Cost", vi = "Tổng chi phí" },
	["medical.clinic.confirm"] = { en = "Confirm ({cost})", vi = "Xác nhận ({cost})" },
	["medical.clinic.healthy"] = {
		en = "You are in full health with no active injuries.",
		vi = "Bạn đang khỏe mạnh, không có chấn thương nào.",
	},
	["medical.clinic.funds"] = {
		en = "Not enough cash for selected treatments.",
		vi = "Không đủ tiền cho các mục đã chọn.",
	},
	["medical.clinic.done"] = { en = "Treatment complete!", vi = "Đã chữa trị xong!" },

	["medical.line.health"] = { en = "Restore Health (+{hp} HP)", vi = "Hồi đầy máu (+{hp} HP)" },
	["medical.line.bleeding"] = { en = "Stop Bleeding", vi = "Cầm máu" },
	["medical.line.fracture"] = { en = "Mend Fracture", vi = "Chữa gãy xương" },
	["medical.line.heavy_wound"] = { en = "Treat Heavy Wound", vi = "Chữa vết thương nặng" },
	["medical.line.pain"] = { en = "Relieve Pain", vi = "Giảm đau" },
	["medical.line.stun"] = { en = "Clear Concussion", vi = "Hết choáng" },

	["medical.bed.compare"] = {
		en = "Free bed Lv.{level} · {rate} HP/s · ~{sec}s",
		vi = "Giường cấp {level} miễn phí · {rate} máu/giây · ~{sec}s",
	},
	["medical.bed.lv1"] = { en = "Basic Bed (Lv.1)", vi = "Giường cơ bản (Cấp 1)" },
	["medical.bed.lv2"] = { en = "Cozy Bed (Lv.2)", vi = "Giường êm ái (Cấp 2)" },
	["medical.bed.lv3"] = { en = "Field Cot (Lv.3)", vi = "Giường quân y (Cấp 3)" },
	["medical.bed.resting"] = {
		en = "Resting · {name} · +{rate} HP/s · ~{sec}s to full",
		vi = "Đang nằm · {name} · +{rate} máu/giây · ~{sec}s đầy",
	},
	["medical.bed.resting_full"] = {
		en = "Resting · {name} · Full Health",
		vi = "Đang nằm · {name} · Đã đầy máu",
	},
	["medical.bed.stand_up"] = { en = "Stand Up [F]", vi = "Đứng dậy [F]" },
	["medical.bed.stand_up_touch"] = {
		en = "Stand Up",
		vi = "Đứng dậy",
		context = "Nút dậy khỏi giường trên máy cảm ứng, không kèm phím",
	},
	["medical.bed.upgrade"] = { en = "Upgrade Bed → Lv.{level}", vi = "Nâng giường → Cấp {level}" },
	["medical.bed.upgraded"] = {
		en = "Bed upgraded to level {level}!",
		vi = "Đã nâng giường lên cấp {level}!",
	},
	["medical.bed.max"] = { en = "Bed at max level", vi = "Giường đã đạt cấp tối đa" },
	["medical.bed.need_mat"] = {
		en = "Not enough materials to upgrade bed.",
		vi = "Chưa đủ vật liệu để nâng giường.",
	},
}

return strings
