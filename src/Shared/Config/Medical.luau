--!strict
-- Cấu hình Khu y tế (GĐ4.5, CX-021): giá NPC Chữa trị (rẻ hơn 30% = 70% giá quầy) và 3 cấp Giường hồi máu.
-- Mọi con số là TẠM, dễ chỉnh khi test kinh tế.

export type BedCost = {
	id: string,
	count: number,
}

export type BedTier = {
	level: number,
	nameKey: string,
	healthPerSecond: number,
	staminaPerSecond: number,
	upgradeCost: { BedCost }?,
}

local MedicalConfig = {
	-- NPC Chữa trị (healer) tại Khu y tế.
	healerNpcId = "healer",
	interactRange = 10,
	interactSlack = 3,
	closeDistance = 14,

	-- Hệ số giảm giá so với mua đồ y tế lẻ ở quầy (rẻ hơn 30% -> nhân 0.70, CX-021).
	discountRatio = 0.7,
	-- Đơn giá TẠM mỗi điểm máu thiếu sau khi đã áp mức rẻ hơn 30% (tối thiểu 1 tiền nếu có thiếu máu).
	hpCostPerPoint = 1.5,
	-- CX-051 · Món dùng làm căn cứ báo giá.
	statusItems = {
		bleeding = "med_ct1",
		fracture = "med_ct2",
		stun = "med_ct3",
		pain = "med_ct3",
		heavy_wound = "med_ct11",
	} :: { [string]: string },
	statusOrder = { "bleeding", "fracture", "heavy_wound", "pain", "stun" },

	-- Giường hồi máu 3 cấp trong phòng riêng (CX-021, nâng bằng vật liệu từ balo và rương kho).
	bedMaxLevel = 3,
	beds = {
		[1] = {
			level = 1,
			nameKey = "medical.bed.lv1",
			healthPerSecond = 3,
			staminaPerSecond = 20,
			upgradeCost = nil,
		},
		[2] = {
			level = 2,
			nameKey = "medical.bed.lv2",
			healthPerSecond = 6,
			staminaPerSecond = 30,
			-- Ngân sách TẠM ~2-3 trận đồ rẻ. Số theo docs/design/GD4/khu-y-te.md (Tuán chọn 01/01/2027):
			-- 12 vải, 8 gỗ, 6 bu lông.
			upgradeCost = {
				{ id = "item_fabric", count = 12 },
				{ id = "item_gd4_m5", count = 8 },
				{ id = "item_bolts", count = 6 },
			},
		},
		[3] = {
			level = 3,
			nameKey = "medical.bed.lv3",
			healthPerSecond = 12,
			staminaPerSecond = 40,
			-- Ngân sách TẠM ~5-6 trận đồ rẻ. Số theo docs/design/GD4/khu-y-te.md (Tuán chọn 01/01/2027):
			-- 10 da thuộc, 8 thép tấm, 8 băng keo, 6 lò xo.
			upgradeCost = {
				{ id = "item_gd4_m9", count = 10 },
				{ id = "item_gd4_m13", count = 8 },
				{ id = "item_duct_tape", count = 8 },
				{ id = "item_gd4_m12", count = 6 },
			},
		},
	} :: { [number]: BedTier },
}

return table.freeze(MedicalConfig)
