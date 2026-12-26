--!strict
-- Kính và đầu nòng dùng chung cho mọi khẩu.
-- SINH BỞI tools/models/sung/ghi_sung.py, không sửa tay.
return {
	id = "chung",
	meshes = {
		cham_do_hop = { size = { 0.326, 0.46, 0.58 }, center = { 0.021, 0.154, 0 } },
		cham_do_hop_kinh = {
			size = { 0.212, 0.251, 0.45 },
			center = { 0, 0.2055, 0.015 },
			owner = "cham_do_hop",
			glass = true,
		},
		cham_do_nho = { size = { 0.272, 0.438, 0.55 }, center = { 0.006, 0.143, 0 } },
		cham_do_nho_kinh = {
			size = { 0.196, 0.244, 0.016 },
			center = { 0, 0.216, -0.203 },
			owner = "cham_do_nho",
			glass = true,
		},
		cham_do_ong = { size = { 0.37268, 0.57, 0.7 }, center = { 0.03566, 0.209, -0.025 } },
		cham_do_ong_kinh = {
			size = { 0.22699, 0.22699, 0.634 },
			center = { 0, 0.259, -0.026 },
			owner = "cham_do_ong",
			glass = true,
		},
		chup_lua = { size = { 0.28012, 0.28012, 0.75 }, center = { 0, 0, -0.225 } },
		giam_thanh_lien = { size = { 0.34327, 0.34327, 1.55 }, center = { 0, 0, -0.675 } },
		giam_thanh_luc = { size = { 0.30404, 0.30404, 1.3 }, center = { 0, 0, -0.55 } },
		giam_thanh_truong = { size = { 0.38251, 0.38251, 1.7 }, center = { 0, 0, -0.75 } },
		hai_nac = { size = { 0.46044, 0.74, 1.465 }, center = { 0.01578, 0.296, -0.0325 } },
		hai_nac_kinh = {
			size = { 0.34773, 0.34773, 1.292 },
			center = { 0, 0.349, 0.034 },
			owner = "hai_nac",
			glass = true,
		},
		ham_giat = { size = { 0.32069, 0.32069, 0.95 }, center = { 0, 0, -0.325 } },
		holo = { size = { 0.418, 0.65906, 0.99424 }, center = { 0.002, 0.25353, -0.01788 } },
		holo_kinh = { size = { 0.302, 0.23523, 0.315 }, center = { 0, 0.42415, 0.1625 }, owner = "holo", glass = true },
		lang_kinh = { size = { 0.52, 0.822, 1.745 }, center = { 0.01, 0.335, 0.3175 } },
		lang_kinh_kinh = {
			size = { 0.33614, 0.33614, 1.431 },
			center = { 0, 0.363, 0.4205 },
			owner = "lang_kinh",
			glass = true,
		},
		lang_tru = { size = { 0.51924, 0.694, 1.237 }, center = { 0.01138, 0.271, -0.0115 } },
		lang_tru_kinh = {
			size = { 0.38637, 0.38637, 1.125 },
			center = { 0, 0.329, 0.0155 },
			owner = "lang_tru",
			glass = true,
		},
		ong_dai = { size = { 0.45, 0.715, 2.112 }, center = { 0.02, 0.2815, -0.036 } },
		ong_dai_kinh = {
			size = { 0.32069, 0.32069, 1.957 },
			center = { 0, 0.394, -0.0165 },
			owner = "ong_dai",
			glass = true,
		},
		ong_ngan = { size = { 0.39045, 0.729, 1.51 }, center = { 0.03778, 0.2885, -0.065 } },
		ong_ngan_kinh = {
			size = { 0.23762, 0.23762, 1.448 },
			center = { 0, 0.379, -0.048 },
			owner = "ong_ngan",
			glass = true,
		},
		phan_xa = { size = { 0.314, 0.627, 0.742 }, center = { 0, 0.2375, 0.086 } },
		phan_xa_kinh = { size = { 0.246, 0.246, 0.016 }, center = { 0, 0.39, -0.175 }, owner = "phan_xa", glass = true },
	},
}
