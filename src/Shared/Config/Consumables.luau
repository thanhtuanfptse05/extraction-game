--!strict
-- Thông số cơ chế Đồ cứu thương độ bền, Hồi máu dần (HoT) & Ống tiêm tăng sức (D-112, CX-027).
-- Mọi con số cân bằng bên dưới đều là TẠM để chạy khung và chỉnh sau khi chơi thử.

export type MedSpec = {
	durability: number, -- thanh độ bền tối đa (T1, TẠM)
	duration: number, -- giây dùng cố định (T2, TẠM)
	healMax: number, -- mức hồi tối đa một lần dùng (0 = không hồi máu, TẠM)
	healRate: number, -- máu mỗi giây khi hồi dần (T4, T12, TẠM)
	cures: { string }, -- các vết thương chữa được ("fracture", "heavy_wound", "pain", "bleeding")
	stamina: number, -- thể lực hồi thêm (0 = không hồi, TẠM)
	alwaysStamina: boolean?, -- true với CT5, CT9: luôn hồi thể lực kể cả khi >= 50% (T6)
	energyBuff: boolean?, -- true với CT5, CT9: chạy và lăn tốn ít thể lực hơn 30% trong 30s
}

export type StimGroup = "carry" | "endurance" | "pain_guard" | "clotting" | "combat" | "regen"

export type StimSpec = {
	id: string,
	group: StimGroup,
	tier: number, -- bậc dùng để chọn ống mạnh nhất cùng nhóm (D-112)
	duration: number, -- giây tác dụng (TẠM)
	useDuration: number, -- giây bấm ống (1.5s TẠM)
	capacityMul: number?, -- TS1 (1.20), TS2 (1.35)
	staminaRegenMul: number?, -- TS3 (1.25), TS4 (1.40)
	staminaMaxMul: number?, -- TS4 (1.20)
	painGuard: boolean?, -- TS5: xóa Đau + miễn nhiễm Đau + gãy xương vẫn chạy nhanh được (CX-027)
	clotting: boolean?, -- TS6: cầm ngay chảy máu + miễn nhiễm chảy máu
	spreadMul: number?, -- TS7, TS8 (0.85)
	reloadMul: number?, -- TS8 (0.85)
	regenPerSec: number?, -- TS9 (2 HP/s, chạy cả khi máu đầy)
}

local Consumables = {}

-- Điểm độ bền tiêu tốn khi dùng đồ cứu thương (T6, TẠM).
Consumables.costs = table.freeze({
	fracture = 35,
	heavy_wound = 40,
	pain = 20,
	bleeding = 25,
	stamina = 15,
	hpPerDurability = 1,
})

-- Trạng thái Mệt sau khi hết sạch mọi ống tăng sức (D-112, TẠM).
Consumables.fatigue = table.freeze({
	regenMul = 0.75, -- thể lực hồi chậm hơn 25%
	duration = 60, -- giây
})

-- Buff tăng lực của CT5, CT9, NU6, NU7 (CX-027, TẠM): chỉ làm mới 30s, không cộng dồn, không gây Mệt.
Consumables.energyTonic = table.freeze({
	costMul = 0.70, -- giảm 30% thể lực khi chạy & lăn
	duration = 30, -- giây
})

Consumables.tickInterval = 0.25

local ALL_WOUNDS = table.freeze({ "fracture", "heavy_wound", "pain", "bleeding" })
local BLEED_TRAUMA = table.freeze({ "heavy_wound", "pain", "bleeding" })
local FRAC_TRAUMA = table.freeze({ "fracture", "heavy_wound", "pain" })
local TRAUMA = table.freeze({ "heavy_wound", "pain" })
local BLEED = table.freeze({ "bleeding" })
local FRAC = table.freeze({ "fracture" })
local NONE = table.freeze({} :: { string })

-- Bảng thông số D-112 cho 15 đồ cứu thương (CT1–CT15), 4 đồ nhanh (CN1–CN4).
Consumables.meds = table.freeze({
	-- 15 đồ cứu thương CT1–CT15 (mã khớp danh mục GĐ4, TẠM)
	med_gauze = { durability = 50, duration = 3, healMax = 0, healRate = 0, cures = BLEED, stamina = 0 },
	med_splint = { durability = 70, duration = 5, healMax = 0, healRate = 0, cures = FRAC, stamina = 0 },
	med_painkillers = { durability = 60, duration = 2.5, healMax = 0, healRate = 0, cures = TRAUMA, stamina = 0 },
	med_bandage = { durability = 50, duration = 4, healMax = 50, healRate = 10, cures = NONE, stamina = 0 },
	med_ct5 = {
		durability = 30,
		duration = 2,
		healMax = 0,
		healRate = 0,
		cures = NONE,
		stamina = 50,
		alwaysStamina = true,
		energyBuff = true,
	},
	med_ct6 = {
		durability = 100,
		duration = 5,
		healMax = 75,
		healRate = 12,
		cures = BLEED,
		stamina = 0,
	},
	med_first_aid = {
		durability = 130,
		duration = 4,
		healMax = 0,
		healRate = 0,
		cures = BLEED_TRAUMA,
		stamina = 0,
	},
	med_ct8 = {
		durability = 150,
		duration = 5,
		healMax = 0,
		healRate = 0,
		cures = FRAC_TRAUMA,
		stamina = 0,
	},
	med_ct9 = {
		durability = 55,
		duration = 2.5,
		healMax = 40,
		healRate = 12,
		cures = NONE,
		stamina = 50,
		alwaysStamina = true,
		energyBuff = true,
	},
	med_ct10 = {
		durability = 200,
		duration = 6,
		healMax = 100,
		healRate = 18,
		cures = BLEED_TRAUMA,
		stamina = 0,
	},
	med_trauma_kit = {
		durability = 240,
		duration = 5,
		healMax = 0,
		healRate = 0,
		cures = ALL_WOUNDS,
		stamina = 0,
	},
	med_ct12 = {
		durability = 150,
		duration = 3,
		healMax = 80,
		healRate = 20,
		cures = TRAUMA,
		stamina = 70,
	},
	med_ct13 = {
		durability = 260,
		duration = 7,
		healMax = 100,
		healRate = 25,
		cures = ALL_WOUNDS,
		stamina = 0,
	},
	med_ct14 = {
		durability = 260,
		duration = 6,
		healMax = 100,
		healRate = 25,
		cures = BLEED_TRAUMA,
		stamina = 100,
	},
	med_surgical_kit = {
		durability = 340,
		duration = 7,
		healMax = 100,
		healRate = 30,
		cures = ALL_WOUNDS,
		stamina = 100,
	},
	-- 4 đồ cứu thương nhanh CN1–CN4 (TẠM)
	med_cn1 = { durability = 50, duration = 1, healMax = 25, healRate = 25, cures = BLEED, stamina = 0 },
	med_cn2 = { durability = 60, duration = 1, healMax = 60, healRate = 30, cures = NONE, stamina = 0 },
	med_cn3 = {
		durability = 90,
		duration = 1,
		healMax = 60,
		healRate = 40,
		cures = BLEED_TRAUMA,
		stamina = 0,
	},
	med_cn4 = {
		durability = 120,
		duration = 1.2,
		healMax = 80,
		healRate = 50,
		cures = ALL_WOUNDS,
		stamina = 0,
	},
} :: { [string]: MedSpec })

-- 9 ống tiêm tăng sức TS1–TS9 (6 nhóm, không dùng ở căn cứ, D-112, CX-027, TẠM).
Consumables.stims = table.freeze({
	med_ts1 = {
		id = "med_ts1",
		group = "carry",
		tier = 3,
		duration = 300,
		useDuration = 1.5,
		capacityMul = 1.20,
	},
	med_ts2 = {
		id = "med_ts2",
		group = "carry",
		tier = 4,
		duration = 300,
		useDuration = 1.5,
		capacityMul = 1.35,
	},
	med_ts3 = {
		id = "med_ts3",
		group = "endurance",
		tier = 3,
		duration = 180,
		useDuration = 1.5,
		staminaRegenMul = 1.25,
	},
	med_ts4 = {
		id = "med_ts4",
		group = "endurance",
		tier = 4,
		duration = 180,
		useDuration = 1.5,
		staminaRegenMul = 1.40,
		staminaMaxMul = 1.20,
	},
	med_ts5 = {
		id = "med_ts5",
		group = "pain_guard",
		tier = 3,
		duration = 120,
		useDuration = 1.5,
		painGuard = true,
	},
	med_ts6 = {
		id = "med_ts6",
		group = "clotting",
		tier = 3,
		duration = 300,
		useDuration = 1.5,
		clotting = true,
	},
	med_ts7 = {
		id = "med_ts7",
		group = "combat",
		tier = 3,
		duration = 180,
		useDuration = 1.5,
		spreadMul = 0.85,
	},
	med_ts8 = {
		id = "med_ts8",
		group = "combat",
		tier = 4,
		duration = 180,
		useDuration = 1.5,
		spreadMul = 0.85,
		reloadMul = 0.85,
	},
	med_ts9 = {
		id = "med_ts9",
		group = "regen",
		tier = 5,
		duration = 120,
		useDuration = 1.5,
		regenPerSec = 2,
	},
} :: { [string]: StimSpec })

-- Đồ uống có kèm buff giảm 30% thể lực chạy/lăn trong 30s (NU6, NU7, bản mẫu cũ item_energy_drink).
Consumables.energyDrinks = table.freeze({

	item_nu7 = true,
	item_energy_drink = true,
})

return table.freeze(Consumables)
