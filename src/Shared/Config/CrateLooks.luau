--!strict
-- Model hòm loot: 21 mẫu, mỗi cấp ba mẫu (Tuán duyệt 26/12/2026). TỆP SINH TỪ tools/models/hom (dung.py rồi xuat.py),
-- đổi hình thì sửa ở đó và sinh lại, không sửa tay.
--   * `size`, `center`: khối bao lúc đóng (stud) tính từ tâm đáy; mặt trước hòm quay về +Z.
--   * `lids`: phần mở được. Bản lề ở `pivot` quay quanh `axis` một góc `angle` (độ); `slide`: đoạn trượt.
--   * `tag`: chỗ gắn thẻ loại, trên phần `part`, xoay `turn` (độ, thứ tự X rồi Y rồi Z của thế giới), cỡ `scale`.

export type Lid = { pivot: { number }, axis: { number }?, angle: number, slide: { number }? }
export type Look = {
	tier: number,
	size: { number },
	center: { number },
	lids: { [string]: Lid },
	tag: { part: string, at: { number }, turn: { number }, scale: number },
}

local looks: { [string]: Look } = {
	hom_C1 = { -- Giỏ mây
		tier = 1,
		size = { 3.815, 3.084, 2.558 },
		center = { 0.002, 1.542, -0.004 },
		lids = {
			Nap = { pivot = { 0, 1.54, -1.1 }, axis = { 1, 0, 0 }, angle = -100 },
			Quai = { pivot = { 0, 1.44, 0 }, axis = { 1, 0, 0 }, angle = 78 },
		},
		tag = { part = "Than", at = { 0, 0.64, 1.2 }, turn = { 90, 0, 0 }, scale = 0.44 },
	},
	hom_D1 = { -- Thùng các tông
		tier = 1,
		size = { 3, 2.05, 2.37 },
		center = { 0, 1.025, 0.005 },
		lids = {
			NapBen1 = { pivot = { -1.5, 1.9, 0 }, axis = { 0, 0, -1 }, angle = -122 },
			Nap1 = { pivot = { 0, 1.94, 1.15 }, axis = { 1, 0, 0 }, angle = 125 },
			NapBen2 = { pivot = { 1.5, 1.9, 0 }, axis = { 0, 0, -1 }, angle = 122 },
			Nap2 = { pivot = { 0, 1.94, -1.15 }, axis = { 1, 0, 0 }, angle = -125 },
		},
		tag = { part = "Than", at = { 0, 0.68, 1.2 }, turn = { 90, 0, 0 }, scale = 0.42 },
	},
	hom_E1 = { -- Hộp xốp
		tier = 1,
		size = { 3.1, 2.09, 2.48 },
		center = { 0, 1.045, 0 },
		lids = {
			Nap = { pivot = { 0, 1.56, -1.1 }, axis = { 1, 0, 0 }, angle = -106 },
		},
		tag = { part = "Than", at = { -0.68, 0.76, 1.13 }, turn = { 90, 0, 0 }, scale = 0.42 },
	},
	hom_A2 = { -- Thùng gỗ
		tier = 2,
		size = { 3.78, 2.43, 3.07 },
		center = { 0, 1.215, 0.065 },
		lids = {
			Nap = { pivot = { 0, 2.04, -1.35 }, axis = { 1, 0, 0 }, angle = -112 },
		},
		tag = { part = "Than", at = { 0.72, 1, 1.52 }, turn = { 90, 0, 0 }, scale = 0.46 },
	},
	hom_D3 = { -- Hộp đồ nghề
		tier = 2,
		size = { 3.8, 2.601, 2.21 },
		center = { 0, 1.301, 0.105 },
		lids = {
			Nap1 = { pivot = { 0, 1.24, 0.95 }, axis = { 1, 0, 0 }, angle = 112 },
			Nap2 = { pivot = { 0, 1.24, -0.95 }, axis = { 1, 0, 0 }, angle = -112 },
		},
		tag = { part = "Than", at = { 0, 0.6, 1.06 }, turn = { 90, 0, 0 }, scale = 0.4 },
	},
	hom_E2 = { -- Thùng nhựa
		tier = 2,
		size = { 4.32, 2.08, 2.6 },
		center = { 0, 1.04, 0 },
		lids = {
			Nap = { pivot = { 0, 1.64, -1.2 }, axis = { 1, 0, 0 }, angle = -106 },
			Kep1 = { pivot = { -1.91, 1.16, 0 }, axis = { 0, 0, -1 }, angle = -75 },
			Kep2 = { pivot = { 1.91, 1.16, 0 }, axis = { 0, 0, -1 }, angle = 75 },
		},
		tag = { part = "Than", at = { 0, 0.8, 1.2 }, turn = { 90, 0, 0 }, scale = 0.46 },
	},
	hom_A3 = { -- Hộp sắt
		tier = 3,
		size = { 4.171, 2.589, 2.57 },
		center = { 0, 1.294, 0.095 },
		lids = {
			Nap = { pivot = { 0, 1.44, -1.1 }, axis = { 1, 0, 0 }, angle = -110 },
		},
		tag = { part = "Than", at = { 0, 0.72, 1.2 }, turn = { 90, 0, 0 }, scale = 0.44 },
	},
	hom_B2 = { -- Thùng đạn gỗ
		tier = 3,
		size = { 5.47, 1.63, 2.32 },
		center = { 0, 0.815, 0.04 },
		lids = {
			Nap = { pivot = { 0, 1.24, -1 }, axis = { 1, 0, 0 }, angle = -112 },
		},
		tag = { part = "Than", at = { 0, 0.62, 1.08 }, turn = { 90, 0, 0 }, scale = 0.42 },
	},
	hom_B3 = { -- Rương binh sĩ
		tier = 3,
		size = { 4.771, 2.02, 2.61 },
		center = { 0, 1.01, 0.115 },
		lids = {
			Nap = { pivot = { 0, 1.44, -1.1 }, axis = { 1, 0, 0 }, angle = -108 },
		},
		tag = { part = "Than", at = { -0.64, 0.66, 1.17 }, turn = { 90, 0, 0 }, scale = 0.36 },
	},
	hom_A4 = { -- Hòm quân dụng
		tier = 4,
		size = { 5.071, 2.24, 2.84 },
		center = { 0, 1.12, 0.1 },
		lids = {
			Nap = { pivot = { 0, 1.48, -1.2 }, axis = { 1, 0, 0 }, angle = -108 },
		},
		tag = { part = "Than", at = { 0, 0.72, 1.34 }, turn = { 90, 0, 0 }, scale = 0.46 },
	},
	hom_D4 = { -- Tủ có bánh xe
		tier = 4,
		size = { 3.358, 3.82, 2.26 },
		center = { 0.099, 1.91, 0.1 },
		lids = {
			Ngan1 = { pivot = { 0, 2.48, 0.95 }, angle = 0, slide = { 0, 0, 1.24 } },
			Ngan2 = { pivot = { 0, 2, 0.95 }, angle = 0, slide = { 0, 0, 0.8 } },
			Ngan3 = { pivot = { 0, 1.28, 0.95 }, angle = 0, slide = { 0, 0, 0.36 } },
		},
		tag = { part = "Ngan3", at = { 0, 1.2, 1.31 }, turn = { 90, 0, 0 }, scale = 0.4 },
	},
	hom_E3 = { -- Hộp chống sốc
		tier = 4,
		size = { 4.14, 1.95, 3.212 },
		center = { 0, 0.975, 0.236 },
		lids = {
			Nap = { pivot = { 0, 1.24, -1.25 }, axis = { 1, 0, 0 }, angle = -104 },
		},
		tag = { part = "Than", at = { -1.06, 0.5, 1.44 }, turn = { 90, 0, 0 }, scale = 0.34 },
	},
	hom_A5 = { -- Vali bọc thép
		tier = 5,
		size = { 4.16, 3.805, 1.79 },
		center = { 0, 1.932, 0.475 },
		lids = {
			Nap = { pivot = { 0, 0.32, 0.65 }, axis = { 1, 0, 0 }, angle = 84 },
		},
		tag = { part = "Nap", at = { 0, 1.24, 1.3 }, turn = { 90, 0, 0 }, scale = 0.48 },
	},
	hom_B5 = { -- Hòm súng dài
		tier = 5,
		size = { 5.68, 1.46, 2.424 },
		center = { 0, 0.73, 0.172 },
		lids = {
			Nap = { pivot = { 0, 0.84, -0.95 }, axis = { 1, 0, 0 }, angle = -104 },
		},
		tag = { part = "Than", at = { -0.84, 0.44, 1.06 }, turn = { 90, 0, 0 }, scale = 0.32 },
	},
	hom_E4 = { -- Thùng lạnh
		tier = 5,
		size = { 4.23, 2.56, 2.84 },
		center = { 0, 1.28, 0.11 },
		lids = {
			Nap = { pivot = { 0, 1.96, -1.25 }, axis = { 1, 0, 0 }, angle = -105 },
		},
		tag = { part = "Than", at = { 0.72, 1.36, 1.32 }, turn = { 90, 0, 0 }, scale = 0.32 },
	},
	hom_A6 = { -- Két sắt
		tier = 6,
		size = { 3.04, 3.84, 3.268 },
		center = { 0, 1.92, 0.274 },
		lids = {
			Cua = { pivot = { -1.25, 0.24, 1.3 }, axis = { 0, 1, 0 }, angle = -112 },
		},
		tag = { part = "Cua", at = { 0, 0.84, 1.66 }, turn = { 90, 0, 0 }, scale = 0.28 },
	},
	hom_B6 = { -- Container bọc giáp
		tier = 6,
		size = { 4.44, 3, 3.27 },
		center = { 0, 1.5, 0.165 },
		lids = {
			Cua1 = { pivot = { -1.8, 0, 1.29 }, axis = { 0, 1, 0 }, angle = -108 },
			Cua2 = { pivot = { 1.8, 0, 1.29 }, axis = { 0, 1, 0 }, angle = 108 },
		},
		tag = { part = "Cua1", at = { -0.9, 2.12, 1.62 }, turn = { 90, 0, 0 }, scale = 0.4 },
	},
	hom_E6 = { -- Tủ máy chủ
		tier = 6,
		size = { 2.94, 4.09, 2.92 },
		center = { 0, 2.045, 0.18 },
		lids = {
			Cua = { pivot = { -1.19, 0.2, 1.16 }, axis = { 0, 1, 0 }, angle = -112 },
		},
		tag = { part = "Cua", at = { -0.04, 1.24, 1.44 }, turn = { 90, 0, 0 }, scale = 0.44 },
	},
	hom_B7 = { -- Khối tuyệt mật
		tier = 7,
		size = { 4.48, 3.3, 4.6 },
		center = { 0, 1.65, 0 },
		lids = {
			Canh1 = { pivot = { 0.84, 0.84, 1.455 }, axis = { 0.866, 0, -0.5 }, angle = 62 },
			Canh2 = { pivot = { 1.68, 0.84, 0 }, axis = { 0, 0, -1 }, angle = 62 },
			Canh3 = { pivot = { 0.84, 0.84, -1.455 }, axis = { -0.866, 0, -0.5 }, angle = 62 },
			Canh4 = { pivot = { -0.84, 0.84, -1.455 }, axis = { -0.866, 0, 0.5 }, angle = 62 },
			Canh5 = { pivot = { -1.68, 0.84, 0 }, axis = { 0, 0, 1 }, angle = 62 },
			Canh6 = { pivot = { -0.84, 0.84, 1.455 }, axis = { 0.866, 0, 0.5 }, angle = 62 },
		},
		tag = { part = "Canh1", at = { 1.01, 1.68, 1.75 }, turn = { 90, 30, 0 }, scale = 0.44 },
	},
	hom_D6 = { -- Khối cửa hầm
		tier = 7,
		size = { 3.7, 3.7, 3.62 },
		center = { 0, 1.85, 0.46 },
		lids = {
			Cua = { pivot = { -1.52, 1.85, 1.51 }, axis = { 0, 1, 0 }, angle = -108 },
		},
		tag = { part = "Than", at = { 1.77, 1.9, 0 }, turn = { 90, 90, 0 }, scale = 0.62 },
	},
	hom_D7 = { -- Lõi lò phản ứng
		tier = 7,
		size = { 4.12, 4.291, 4.12 },
		center = { 0, 2.145, 0 },
		lids = {
			Tru1 = { pivot = { 1.216, 0.72, 1.216 }, axis = { 0.707, 0, -0.707 }, angle = 48 },
			Tru2 = { pivot = { 1.216, 0.72, -1.216 }, axis = { -0.707, 0, -0.707 }, angle = 48 },
			Tru3 = { pivot = { -1.216, 0.72, -1.216 }, axis = { -0.707, 0, 0.707 }, angle = 48 },
			Tru4 = { pivot = { -1.216, 0.72, 1.216 }, axis = { 0.707, 0, 0.707 }, angle = 48 },
			Nap = { pivot = { 0, 3, 0 }, angle = 0, slide = { 0, 0.84, 0 } },
		},
		tag = { part = "Than", at = { 0, 0.4, 2.1 }, turn = { 90, 0, 0 }, scale = 0.34 },
	},
}

return looks
