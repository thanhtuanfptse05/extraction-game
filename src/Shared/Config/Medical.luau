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
		bleeding = "med_gauze",
		fracture = "med_splint",
		stun = "med_painkillers",
		pain = "med_painkillers",
		heavy_wound = "med_trauma_kit",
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
			-- Ngân sách TẠM ~2-3 trận đồ rẻ (vật liệu cơ bản trong Data/ItemGroups/Loot).
			upgradeCost = {
				{ id = "item_fabric", count = 12 },
				{ id = "item_bolts", count = 8 },
				{ id = "item_scrap_metal", count = 8 },
			},
		},
		[3] = {
			level = 3,
			nameKey = "medical.bed.lv3",
			healthPerSecond = 12,
			staminaPerSecond = 40,
			-- Ngân sách TẠM ~5-6 trận đồ rẻ.
			upgradeCost = {
				{ id = "item_hide", count = 10 },
				{ id = "item_duct_tape", count = 8 },
				{ id = "item_copper_wire", count = 8 },
				{ id = "item_bolts", count = 10 },
			},
		},
	} :: { [number]: BedTier },
}

return table.freeze(MedicalConfig)
