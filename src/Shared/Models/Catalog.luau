--!strict
-- Danh mục model (hợp đồng Contracts/Assets). SINH BỞI tools/models/ghi_danh_muc.py, không sửa tay:
-- sửa số trong tools/models/danh_sach_gd1.json, chạy tools/models/chuan_hoa.py rồi ghi_danh_muc.py.
-- Trục Roblox, stud. Điểm gắn tính từ tâm hộp bao của mảnh (gốc của MeshPart).
-- assetId nil: chưa tải lên hoặc chưa ghi sổ; code nhận khối xám đúng cỡ, đúng tên điểm (Models/Spawner).
-- Logic thuần: test Lune đọc được (tests/Data.spec.luau, tests/Models.spec.luau).

local Assets = require("../Contracts/Assets")

local list: { Assets.ModelEntry } = {
	{
		id = "wpn_pistol_sample",
		kind = "held",
		size = { 0.2074, 0.6734, 1.108 },
		tris = 2296,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.2074, 0.6734, 1.108 } },
		},
		points = {
			Grip = { piece = "Main", pos = { -0.0031, -0.093, 0.3261 }, rot = { 0, 0, 0 } },
			Muzzle = { piece = "Main", pos = { -0.0031, 0.2032, -0.554 }, rot = { 0, 0, 0 } },
		},
		assetId = 87072992056565,
		iconId = 112221609707738,
		source = "assets/models/Model Game/Gun/Glock17",
	},
	{
		id = "wpn_smg_sample",
		kind = "held",
		size = { 0.1762, 0.8996, 2.3179 },
		tris = 5754,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.1762, 0.8996, 2.3179 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, -0.1096, 0.4453 }, rot = { 0, 0, 0 } },
			Muzzle = { piece = "Main", pos = { 0, 0.1928, -1.159 }, rot = { 0, 0, 0 } },
			Support = { piece = "Main", pos = { 0, 0.132, -0.3714 }, rot = { 0, 0, 0 } },
		},
		assetId = 132540186694163,
		iconId = 138757751124388,
		source = "assets/models/Model Game/Gun/MP5",
	},
	{
		id = "wpn_shotgun_sample",
		kind = "held",
		size = { 0.2612, 0.6931, 3.5065 },
		tris = 4576,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.2612, 0.6931, 3.5065 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.0541, 1.0405 }, rot = { 0, 0, 0 } },
			Muzzle = { piece = "Main", pos = { 0, 0.2655, -1.7533 }, rot = { 0, 0, 0 } },
			Support = { piece = "Main", pos = { 0, 0.0707, -0.2178 }, rot = { 0, 0, 0 } },
		},
		assetId = 133968163182321,
		iconId = 101738352887835,
		source = "assets/models/Model Game/Gun/Remington870",
	},
	{
		id = "wpn_rifle_sample",
		kind = "held",
		size = { 0.2727, 1.1804, 2.9996 },
		tris = 3144,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.2727, 1.1804, 2.9996 } },
		},
		points = {
			Grip = { piece = "Main", pos = { -0.0317, -0.045, 0.8684 }, rot = { 0, 0, 0 } },
			Muzzle = { piece = "Main", pos = { -0.0317, 0.2654, -1.4998 }, rot = { 0, 0, 0 } },
			Support = { piece = "Main", pos = { -0.0317, 0.1716, -0.1983 }, rot = { 0, 0, 0 } },
		},
		assetId = 120651638594357,
		iconId = 79538731656036,
		source = "assets/models/Model Game/Gun/AK47",
	},
	{
		id = "wpn_sniper_sample",
		kind = "held",
		size = { 0.4445, 1.1063, 4 },
		tris = 5460,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.4445, 1.1063, 4 } },
		},
		points = {
			Grip = { piece = "Main", pos = { -0.0644, -0.2533, 0.8477 }, rot = { 0, 0, 0 } },
			Muzzle = { piece = "Main", pos = { -0.0644, 0.1412, -2 }, rot = { 0, 0, 0 } },
			Support = { piece = "Main", pos = { -0.0644, -0.0803, -0.1528 }, rot = { 0, 0, 0 } },
		},
		assetId = 120435623620741,
		iconId = 106920929409641,
		source = "assets/models/Model Game/Gun/AWM",
	},
	{
		id = "wpn_mg_sample",
		kind = "held",
		size = { 0.5751, 1.1418, 3.5282 },
		tris = 7698,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.5751, 1.1418, 3.5282 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, -0.2974, 0.7157 }, rot = { 0, 0, 0 } },
			Muzzle = { piece = "Main", pos = { 0, 0.1391, -1.7641 }, rot = { 0, 0, 0 } },
			Support = { piece = "Main", pos = { 0, -0.0641, -0.2927 }, rot = { 0, 0, 0 } },
		},
		assetId = 85485068699462,
		iconId = 73053361493436,
		source = "assets/models/Model Game/Gun/M249",
	},
	{
		id = "wpn_knife",
		kind = "held",
		size = { 0.1551, 0.3101, 1.6545 },
		tris = 4316,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.1551, 0.3101, 1.6545 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, -0.006, 0.4557 }, rot = { 0, 0, 0 } },
		},
		assetId = 108252754409363,
		iconId = 85120098321348,
		source = "assets/models/Model Game/Knife/KABARUSMC",
	},
	{
		id = "gear_armor_t1",
		kind = "worn",
		size = { 2.214, 2.706, 1.9574 },
		tris = 6592,
		pieces = {
			{ name = "Vest", bodyPoint = "BodyFrontAttachment", size = { 2.214, 2.706, 1.9574 } },
		},
		points = {
			BodyFrontAttachment = { piece = "Vest", pos = { 0, 0.07, -0.2747 }, rot = { 0, 0, 0 } },
		},
		assetId = 106951480581759,
		iconId = 82814900343261,
		source = "assets/models/Model Game/armor/C1_Lightweight",
	},
	{
		id = "gear_armor_t2",
		kind = "worn",
		size = { 2.453, 2.616, 1.9326 },
		tris = 7924,
		pieces = {
			{ name = "Vest", bodyPoint = "BodyFrontAttachment", size = { 2.453, 2.616, 1.9326 } },
		},
		points = {
			BodyFrontAttachment = { piece = "Vest", pos = { 0, 0.025, -0.2871 }, rot = { 0, 0, 0 } },
		},
		assetId = 74536606451662,
		iconId = 75887540078162,
		source = "assets/models/Model Game/armor/C2_Operator",
	},
	{
		id = "gear_armor_t3",
		kind = "worn",
		size = { 2.453, 3.466, 1.9326 },
		tris = 8540,
		pieces = {
			{ name = "Vest", bodyPoint = "BodyFrontAttachment", size = { 2.453, 2.4235, 1.9326 } },
			{ name = "LowerGuard", bodyPoint = "WaistFrontAttachment", size = { 1.098, 1.2788, 0.301 } },
		},
		points = {
			BodyFrontAttachment = { piece = "Vest", pos = { 0, -0.0712, -0.2871 }, rot = { 0, 0, 0 } },
			WaistFrontAttachment = { piece = "LowerGuard", pos = { 0, 0.3836, 0.2815 }, rot = { 0, 0, 0 } },
		},
		assetId = 78675897843691,
		iconId = 103975454780868,
		source = "assets/models/Model Game/armor/C3_Assault",
	},
	{
		id = "gear_armor_t4",
		kind = "worn",
		size = { 2.453, 3.536, 1.9326 },
		tris = 8164,
		pieces = {
			{ name = "Vest", bodyPoint = "BodyFrontAttachment", size = { 2.453, 2.4235, 1.9326 } },
			{ name = "LowerGuard", bodyPoint = "WaistFrontAttachment", size = { 2.192, 1.3488, 1.3185 } },
		},
		points = {
			BodyFrontAttachment = { piece = "Vest", pos = { 0, -0.0712, -0.2871 }, rot = { 0, 0, 0 } },
			WaistFrontAttachment = { piece = "LowerGuard", pos = { 0, 0.4186, -0.2673 }, rot = { 0, 0, 0 } },
		},
		assetId = 102009284859564,
		iconId = 131443757982732,
		source = "assets/models/Model Game/armor/C4_Guardian",
	},
	{
		id = "gear_armor_t5",
		kind = "worn",
		size = { 4.3953, 3.764, 1.9326 },
		tris = 8808,
		pieces = {
			{ name = "Vest", bodyPoint = "BodyFrontAttachment", size = { 2.5199, 2.4975, 1.9326 } },
			{ name = "LowerGuard", bodyPoint = "WaistFrontAttachment", size = { 2.192, 1.5768, 1.3065 } },
			{ name = "Pauldron_L", bodyPoint = "LeftShoulderAttachment", size = { 1.1877, 1.2155, 1.4025 } },
			{ name = "Pauldron_R", bodyPoint = "RightShoulderAttachment", size = { 1.1877, 1.2155, 1.4025 } },
		},
		points = {
			BodyFrontAttachment = { piece = "Vest", pos = { 0, -0.0342, -0.2871 }, rot = { 0, 0, 0 } },
			LeftShoulderAttachment = { piece = "Pauldron_L", pos = { 0.3038, 0.0498, -0.0642 }, rot = { 0, 0, 0 } },
			RightShoulderAttachment = { piece = "Pauldron_R", pos = { -0.3038, 0.0498, -0.0642 }, rot = { 0, 0, 0 } },
			WaistFrontAttachment = { piece = "LowerGuard", pos = { 0, 0.5326, -0.2733 }, rot = { 0, 0, 0 } },
		},
		assetId = 131436482329402,
		iconId = 121939401590947,
		source = "assets/models/Model Game/armor/C5_Breacher",
	},
	{
		id = "gear_armor_t6",
		kind = "worn",
		size = { 4.3953, 3.8524, 1.9326 },
		tris = 9504,
		pieces = {
			{ name = "Vest", bodyPoint = "BodyFrontAttachment", size = { 2.5199, 2.5799, 1.9326 } },
			{ name = "LowerGuard", bodyPoint = "WaistFrontAttachment", size = { 2.192, 1.5828, 1.3065 } },
			{ name = "Pauldron_L", bodyPoint = "LeftShoulderAttachment", size = { 1.1877, 1.2155, 1.4025 } },
			{ name = "Pauldron_R", bodyPoint = "RightShoulderAttachment", size = { 1.1877, 1.2155, 1.4025 } },
		},
		points = {
			BodyFrontAttachment = { piece = "Vest", pos = { 0, -0.0755, -0.2871 }, rot = { 0, 0, 0 } },
			LeftShoulderAttachment = { piece = "Pauldron_L", pos = { 0.3038, 0.0498, -0.0642 }, rot = { 0, 0, 0 } },
			RightShoulderAttachment = { piece = "Pauldron_R", pos = { -0.3038, 0.0498, -0.0642 }, rot = { 0, 0, 0 } },
			WaistFrontAttachment = { piece = "LowerGuard", pos = { 0, 0.5356, -0.2733 }, rot = { 0, 0, 0 } },
		},
		assetId = 83535318644964,
		iconId = 97105944860004,
		source = "assets/models/Model Game/armor/C6_Sentinel",
	},
	{
		id = "gear_armor_t7",
		kind = "worn",
		size = { 4.3953, 3.813, 1.9326 },
		tris = 9852,
		pieces = {
			{ name = "Vest", bodyPoint = "BodyFrontAttachment", size = { 2.68, 2.5805, 1.9326 } },
			{ name = "LowerGuard", bodyPoint = "WaistFrontAttachment", size = { 2.9811, 1.5428, 1.3264 } },
			{ name = "Pauldron_L", bodyPoint = "LeftShoulderAttachment", size = { 1.1877, 1.278, 1.4545 } },
			{ name = "Pauldron_R", bodyPoint = "RightShoulderAttachment", size = { 1.1877, 1.278, 1.4545 } },
		},
		points = {
			BodyFrontAttachment = { piece = "Vest", pos = { 0, -0.0757, -0.2871 }, rot = { 0, 0, 0 } },
			LeftShoulderAttachment = { piece = "Pauldron_L", pos = { 0.3038, 0.029, -0.0382 }, rot = { 0, 0, 0 } },
			RightShoulderAttachment = { piece = "Pauldron_R", pos = { -0.3038, 0.029, -0.0382 }, rot = { 0, 0, 0 } },
			WaistFrontAttachment = { piece = "LowerGuard", pos = { 0, 0.5156, -0.2832 }, rot = { 0, 0, 0 } },
		},
		assetId = 123183000338875,
		iconId = 88266555652266,
		source = "assets/models/Model Game/armor/C7_Juggernaut",
	},
	{
		id = "gear_helmet_t1",
		kind = "worn",
		size = { 1.6718, 1.8202, 1.8422 },
		tris = 5732,
		pieces = {
			{ name = "Helmet", bodyPoint = "HatAttachment", size = { 1.6718, 1.8202, 1.8422 } },
		},
		points = {
			HatAttachment = { piece = "Helmet", pos = { 0, 0.516, 0.0377 }, rot = { 0, 0, 0 } },
		},
		assetId = 95581910084387,
		iconId = 100641861115758,
		source = "assets/models/Model Game/helmet/C1_Scout",
	},
	{
		id = "gear_helmet_t2",
		kind = "worn",
		size = { 1.807, 1.8202, 1.8823 },
		tris = 7812,
		pieces = {
			{ name = "Helmet", bodyPoint = "HatAttachment", size = { 1.807, 1.8202, 1.8823 } },
		},
		points = {
			HatAttachment = { piece = "Helmet", pos = { 0, 0.516, 0.0578 }, rot = { 0, 0, 0 } },
		},
		assetId = 129234186812783,
		iconId = 134560079204254,
		source = "assets/models/Model Game/helmet/C2_Operator",
	},
	{
		id = "gear_helmet_t3",
		kind = "worn",
		size = { 1.807, 1.8202, 1.8823 },
		tris = 9054,
		pieces = {
			{ name = "Helmet", bodyPoint = "HatAttachment", size = { 1.807, 1.8202, 1.8823 } },
		},
		points = {
			HatAttachment = { piece = "Helmet", pos = { 0, 0.516, 0.0578 }, rot = { 0, 0, 0 } },
		},
		assetId = 92778305468808,
		iconId = 100662839608457,
		source = "assets/models/Model Game/helmet/C3_Assault",
	},
	{
		id = "gear_helmet_t4",
		kind = "worn",
		size = { 1.8083, 1.7981, 1.9268 },
		tris = 9150,
		pieces = {
			{ name = "Helmet", bodyPoint = "HatAttachment", size = { 1.8083, 1.7981, 1.9268 } },
		},
		points = {
			HatAttachment = { piece = "Helmet", pos = { 0.0006, 0.505, 0.08 }, rot = { 0, 0, 0 } },
		},
		assetId = 140454552760859,
		iconId = 130383507299443,
		source = "assets/models/Model Game/helmet/C4_Guardian",
	},
	{
		id = "gear_helmet_t5",
		kind = "worn",
		size = { 1.807, 1.7691, 1.9354 },
		tris = 9914,
		pieces = {
			{ name = "Helmet", bodyPoint = "HatAttachment", size = { 1.807, 1.7691, 1.9354 } },
		},
		points = {
			HatAttachment = { piece = "Helmet", pos = { 0, 0.5243, 0.0843 }, rot = { 0, 0, 0 } },
		},
		assetId = 70449833410452,
		iconId = 79717918876535,
		source = "assets/models/Model Game/helmet/C5_Breacher",
	},
	{
		id = "gear_helmet_t6",
		kind = "worn",
		size = { 1.762, 1.7303, 1.9837 },
		tris = 9690,
		pieces = {
			{ name = "Helmet", bodyPoint = "HatAttachment", size = { 1.762, 1.7303, 1.9837 } },
		},
		points = {
			HatAttachment = { piece = "Helmet", pos = { 0, 0.5306, 0.1085 }, rot = { 0, 0, 0 } },
		},
		assetId = 80923002881910,
		iconId = 140576868403999,
		source = "assets/models/Model Game/helmet/C6_Sentinel",
	},
	{
		id = "gear_helmet_t7",
		kind = "worn",
		size = { 1.805, 1.8502, 1.9489 },
		tris = 8882,
		pieces = {
			{ name = "Helmet", bodyPoint = "HatAttachment", size = { 1.805, 1.8502, 1.9489 } },
		},
		points = {
			HatAttachment = { piece = "Helmet", pos = { 0, 0.5084, 0.0911 }, rot = { 0, 0, 0 } },
		},
		assetId = 127505780371995,
		iconId = 92223943724694,
		source = "assets/models/Model Game/helmet/C7_Juggernaut",
	},
	{
		id = "gear_repair_armor_t1",
		kind = "held",
		size = { 1.7597, 1.5655, 0.3416 },
		tris = 2412,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.7597, 1.5655, 0.3416 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.7671, 0.0263 }, rot = { 0, 0, 0 } },
		},
		assetId = 96819937318243,
		iconId = 103123117338383,
		source = "assets/models/Model Game/armor repair kit/ArmorRepairKitC1",
	},
	{
		id = "gear_repair_armor_t2",
		kind = "held",
		size = { 2.0429, 1.502, 0.7822 },
		tris = 4784,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 2.0429, 1.502, 0.7822 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.7124, 0.0295 }, rot = { 0, 0, 0 } },
		},
		assetId = 139080387648522,
		iconId = 128741403811281,
		source = "assets/models/Model Game/armor repair kit/ArmorRepairKitC2",
	},
	{
		id = "gear_repair_armor_t3",
		kind = "held",
		size = { 2.031, 1.5852, 0.9054 },
		tris = 6316,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 2.031, 1.5852, 0.9054 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.754, 0.1056 }, rot = { 0, 0, 0 } },
		},
		assetId = 76046252857548,
		iconId = 100973701214943,
		source = "assets/models/Model Game/armor repair kit/ArmorRepairKitC3",
	},
	{
		id = "gear_repair_armor_t4",
		kind = "held",
		size = { 1.9935, 1.6164, 0.8638 },
		tris = 8182,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.9935, 1.6164, 0.8638 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.7696, 0.0833 }, rot = { 0, 0, 0 } },
		},
		assetId = 76700977310167,
		iconId = 120528779626093,
		source = "assets/models/Model Game/armor repair kit/ArmorRepairKitC4",
	},
	{
		id = "gear_repair_armor_t5",
		kind = "held",
		size = { 1.9521, 1.6277, 0.7952 },
		tris = 8554,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.9521, 1.6277, 0.7952 } },
		},
		points = {
			Grip = { piece = "Main", pos = { -0.0113, 0.7664, 0.0383 }, rot = { 0, 0, 0 } },
		},
		assetId = 125613254020842,
		iconId = 96264822471748,
		source = "assets/models/Model Game/armor repair kit/ArmorRepairKitC5",
	},
	{
		id = "gear_repair_armor_t6",
		kind = "held",
		size = { 1.9484, 1.6164, 0.9588 },
		tris = 7762,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.9484, 1.6164, 0.9588 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.7696, 0.1065 }, rot = { 0, 0, 0 } },
		},
		assetId = 79474539200214,
		iconId = 98281136416528,
		source = "assets/models/Model Game/armor repair kit/ArmorRepairKitC6",
	},
	{
		id = "gear_repair_armor_t7",
		kind = "held",
		size = { 2.0655, 1.6669, 0.9749 },
		tris = 8082,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 2.0655, 1.6669, 0.9749 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.786, 0.1167 }, rot = { 0, 0, 0 } },
		},
		assetId = 135425665858308,
		iconId = 77688316336034,
		source = "assets/models/Model Game/armor repair kit/ArmorRepairComboC7",
	},
	{
		id = "gear_repair_helmet_t1",
		kind = "held",
		size = { 1.6719, 1.5028, 0.4493 },
		tris = 2608,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.6719, 1.5028, 0.4493 } },
		},
		points = {
			Grip = { piece = "Main", pos = { -0.0497, 0.7358, 0.0323 }, rot = { 0, 0, 0 } },
		},
		assetId = 133326061073092,
		iconId = 110836366438893,
		source = "assets/models/Model Game/armor repair kit/HelmetRepairKitC1",
	},
	{
		id = "gear_repair_helmet_t2",
		kind = "held",
		size = { 1.8072, 1.45, 0.7163 },
		tris = 4762,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.8072, 1.45, 0.7163 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.6864, 0.0288 }, rot = { 0, 0, 0 } },
		},
		assetId = 136057205247819,
		iconId = 92619891429083,
		source = "assets/models/Model Game/armor repair kit/HelmetRepairKitC2",
	},
	{
		id = "gear_repair_helmet_t3",
		kind = "held",
		size = { 1.771, 1.4708, 0.8656 },
		tris = 5896,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.771, 1.4708, 0.8656 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.6968, 0.1035 }, rot = { 0, 0, 0 } },
		},
		assetId = 112729170481985,
		iconId = 105977828267352,
		source = "assets/models/Model Game/armor repair kit/HelmetRepairKitC3",
	},
	{
		id = "gear_repair_helmet_t4",
		kind = "held",
		size = { 1.814, 1.5228, 0.8212 },
		tris = 7222,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.814, 1.5228, 0.8212 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.7228, 0.0753 }, rot = { 0, 0, 0 } },
		},
		assetId = 101475068842444,
		iconId = 88433699164226,
		source = "assets/models/Model Game/armor repair kit/HelmetRepairKitC4",
	},
	{
		id = "gear_repair_helmet_t5",
		kind = "held",
		size = { 1.7821, 1.5341, 0.7256 },
		tris = 8582,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.7821, 1.5341, 0.7256 } },
		},
		points = {
			Grip = { piece = "Main", pos = { -0.0094, 0.7196, 0.0368 }, rot = { 0, 0, 0 } },
		},
		assetId = 131572858698146,
		iconId = 86405426204657,
		source = "assets/models/Model Game/armor repair kit/HelmetRepairKitC5",
	},
	{
		id = "gear_repair_helmet_t6",
		kind = "held",
		size = { 1.8154, 1.5228, 0.8973 },
		tris = 7628,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.8154, 1.5228, 0.8973 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.7228, 0.1079 }, rot = { 0, 0, 0 } },
		},
		assetId = 113600539309994,
		iconId = 107886536989392,
		source = "assets/models/Model Game/armor repair kit/HelmetRepairKitC6",
	},
	{
		id = "gear_repair_helmet_t7",
		kind = "held",
		size = { 1.9768, 1.6149, 0.9281 },
		tris = 8108,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.9768, 1.6149, 0.9281 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.76, 0.1154 }, rot = { 0, 0, 0 } },
		},
		assetId = 108804068062505,
		iconId = 140264380899878,
		source = "assets/models/Model Game/armor repair kit/HelmetRepairComboC7",
	},
	{
		id = "med_gauze",
		kind = "held",
		size = { 0.81, 0.557, 0.6955 },
		tris = 3144,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.81, 0.557, 0.6955 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0.196, 0, 0.139 }, rot = { 0, 0, 0 } },
		},
		assetId = 120004195655807,
		iconId = 117435564124266,
		source = "assets/models/Model Game/medical/Gauze",
	},
	{
		id = "med_splint",
		kind = "held",
		size = { 0.5529, 0.4916, 1.49 },
		tris = 1556,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.5529, 0.4916, 1.49 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0, -0.3 }, rot = { 0, 0, 0 } },
		},
		assetId = 118491116652732,
		iconId = 80442991369633,
		source = "assets/models/Model Game/medical/Splint",
	},
	{
		id = "med_painkillers",
		kind = "held",
		size = { 0.82, 0.701, 0.7101 },
		tris = 4800,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.82, 0.701, 0.7101 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0.222, -0.05, 0.167 }, rot = { 0, 0, 0 } },
		},
		assetId = 72754385318301,
		iconId = 88835154725462,
		source = "assets/models/Model Game/medical/Painkillers",
	},
	{
		id = "med_trauma_kit",
		kind = "held",
		size = { 2.01, 1.1836, 1.1566 },
		tris = 8420,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 2.01, 1.1836, 1.1566 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.567, 0.131 }, rot = { 0, 0, 0 } },
		},
		assetId = 106267909472448,
		iconId = 78773695201647,
		source = "assets/models/Model Game/medical/TraumaKit",
	},
	{
		id = "med_surgical_kit",
		kind = "held",
		size = { 2.18, 1.1926, 1.4933 },
		tris = 7404,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 2.18, 1.1926, 1.4933 } },
		},
		points = {
			Grip = { piece = "Main", pos = { -0.82, -0.48, -0.17 }, rot = { 0, 0, 0 } },
		},
		assetId = 79513794334505,
		iconId = 75127598215875,
		source = "assets/models/Model Game/medical/ComprehensiveKit",
	},
	{
		id = "med_bandage",
		kind = "held",
		size = { 1.15, 0.8268, 0.6218 },
		tris = 2916,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.15, 0.8268, 0.6218 } },
		},
		points = {
			Grip = { piece = "Main", pos = { -0.29, 0, 0 }, rot = { 0, 0, 0 } },
		},
		assetId = 92058696593548,
		iconId = 102117689518689,
		source = "assets/models/Model Game/medical/FirstAidPouch",
	},
	{
		id = "med_first_aid",
		kind = "held",
		size = { 1.45, 1.0456, 0.8461 },
		tris = 1992,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 1.45, 1.0456, 0.8461 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, 0.486, 0.023 }, rot = { 0, 0, 0 } },
		},
		assetId = 73071844887471,
		iconId = 81553998131139,
		source = "assets/models/Model Game/medical/FirstAidBox",
	},
	{
		id = "gear_backpack_small",
		kind = "worn",
		size = { 2.304, 1.9318, 2.0978 },
		tris = 2568,
		pieces = {
			{ name = "Backpack", bodyPoint = "BodyBackAttachment", size = { 2.304, 1.9318, 2.0978 } },
		},
		points = {
			BodyBackAttachment = { piece = "Backpack", pos = { 0, -0.0163, 0.3138 }, rot = { 0, 0, 0 } },
		},
		assetId = 140408825658734,
		iconId = 116550710588012,
		source = "assets/models/Model Game/balo/R15_Worn_Vol02/10_Gecko_10L",
	},
	{
		id = "gear_backpack_sample",
		kind = "worn",
		size = { 2.304, 2.3892, 2.5181 },
		tris = 3586,
		pieces = {
			{ name = "Backpack", bodyPoint = "BodyBackAttachment", size = { 2.304, 2.3892, 2.5181 } },
		},
		points = {
			BodyBackAttachment = { piece = "Backpack", pos = { 0, -0.2046, 0.1036 }, rot = { 0, 0, 0 } },
		},
		assetId = 72072668644170,
		iconId = 105571540568179,
		source = "assets/models/Model Game/balo/R15_Worn_Vol02/14_Spectre_25L",
	},
	{
		id = "gear_backpack_large",
		kind = "worn",
		size = { 2.304, 2.1876, 2.7423 },
		tris = 3488,
		pieces = {
			{ name = "Backpack", bodyPoint = "BodyBackAttachment", size = { 2.304, 2.1876, 2.7423 } },
		},
		points = {
			BodyBackAttachment = { piece = "Backpack", pos = { 0, 0.0262, -0.0084 }, rot = { 0, 0, 0 } },
		},
		assetId = 124136617924998,
		iconId = 91818364984902,
		source = "assets/models/Model Game/balo/R15_Worn_Vol02/19_Wolverine_45L",
	},
	{
		id = "gear_backpack_xl",
		kind = "worn",
		size = { 2.4317, 2.5966, 2.6903 },
		tris = 3474,
		pieces = {
			{ name = "Backpack", bodyPoint = "BodyBackAttachment", size = { 2.4317, 2.5966, 2.6903 } },
		},
		points = {
			BodyBackAttachment = { piece = "Backpack", pos = { 0, 0.0276, 0.0175 }, rot = { 0, 0, 0 } },
		},
		assetId = 86426936336216,
		iconId = 104794024833887,
		source = "assets/models/Model Game/balo/R15_Worn_Vol02/22_Atlas_70L",
	},
	{
		id = "item_energy_drink",
		kind = "held",
		size = { 0.5453, 1.02, 0.5453 },
		tris = 2848,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.5453, 1.02, 0.5453 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, -0.08, 0 }, rot = { 0, 0, 0 } },
		},
		assetId = 118959096328413,
		iconId = 109627939685054,
		source = "assets/models/Model Game/drink/EnergyDrink",
	},
	{
		id = "item_canned_food",
		kind = "held",
		size = { 0.81, 0.7969, 0.81 },
		tris = 3184,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.81, 0.7969, 0.81 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, -0.12, 0 }, rot = { 0, 0, 0 } },
		},
		assetId = 121977743455079,
		iconId = 73543181130613,
		source = "assets/models/Model Game/food/CannedMeat",
	},
	{
		id = "item_water_bottle",
		kind = "held",
		size = { 0.4993, 1.36, 0.4881 },
		tris = 2880,
		pieces = {
			{ name = "Main", bodyPoint = nil, size = { 0.4993, 1.36, 0.4881 } },
		},
		points = {
			Grip = { piece = "Main", pos = { 0, -0.13, 0 }, rot = { 0, 0, 0 } },
		},
		assetId = 120824775493290,
		iconId = 93518841778310,
		source = "assets/models/Model Game/drink/WaterBottle",
	},
}

-- Tâm hộp bao của từng mảnh trong khung của model (đồ mặc: thân R15 đứng, chân ở y = 0), để dựng các
-- mảnh đúng chỗ của nhau khi chưa gắn lên người, và để dựng khối xám.
local centers: { [string]: { [string]: Assets.Vec3 } } = {
	wpn_pistol_sample = { Main = { 0.0031, 0.093, -0.3261 } },
	wpn_smg_sample = { Main = { 0, 0.1096, -0.4453 } },
	wpn_shotgun_sample = { Main = { 0, -0.0541, -1.0405 } },
	wpn_rifle_sample = { Main = { 0.0317, 0.045, -0.8684 } },
	wpn_sniper_sample = { Main = { 0.0644, 0.2533, -0.8477 } },
	wpn_mg_sample = { Main = { 0, 0.2974, -0.7157 } },
	wpn_knife = { Main = { 0, 0.006, -0.4557 } },
	gear_armor_t1 = { Vest = { 0, 3.09, -0.1753 } },
	gear_armor_t2 = { Vest = { 0, 3.135, -0.1629 } },
	gear_armor_t3 = { Vest = { 0, 3.2312, -0.1629 }, LowerGuard = { 0, 1.6164, -0.7815 } },
	gear_armor_t4 = { Vest = { 0, 3.2312, -0.1629 }, LowerGuard = { 0, 1.5814, -0.2327 } },
	gear_armor_t5 = {
		Vest = { 0, 3.1942, -0.1629 },
		LowerGuard = { 0, 1.4674, -0.2267 },
		Pauldron_L = { -1.6038, 3.7002, -0.0158 },
		Pauldron_R = { 1.6038, 3.7002, -0.0158 },
	},
	gear_armor_t6 = {
		Vest = { 0, 3.2355, -0.1629 },
		LowerGuard = { 0, 1.4644, -0.2267 },
		Pauldron_L = { -1.6038, 3.7002, -0.0158 },
		Pauldron_R = { 1.6038, 3.7002, -0.0158 },
	},
	gear_armor_t7 = {
		Vest = { 0, 3.2357, -0.1629 },
		LowerGuard = { 0, 1.4844, -0.2168 },
		Pauldron_L = { -1.6038, 3.721, -0.0418 },
		Pauldron_R = { 1.6038, 3.721, -0.0418 },
	},
	gear_helmet_t1 = { Helmet = { 0, 4.584, -0.0377 } },
	gear_helmet_t2 = { Helmet = { 0, 4.584, -0.0578 } },
	gear_helmet_t3 = { Helmet = { 0, 4.584, -0.0578 } },
	gear_helmet_t4 = { Helmet = { -0.0006, 4.595, -0.08 } },
	gear_helmet_t5 = { Helmet = { 0, 4.5757, -0.0843 } },
	gear_helmet_t6 = { Helmet = { 0, 4.5694, -0.1085 } },
	gear_helmet_t7 = { Helmet = { 0, 4.5916, -0.0911 } },
	gear_repair_armor_t1 = { Main = { 0, 0, 0 } },
	gear_repair_armor_t2 = { Main = { 0, 0, 0 } },
	gear_repair_armor_t3 = { Main = { 0, 0, 0 } },
	gear_repair_armor_t4 = { Main = { 0, 0, 0 } },
	gear_repair_armor_t5 = { Main = { 0, 0, 0 } },
	gear_repair_armor_t6 = { Main = { 0, 0, 0 } },
	gear_repair_armor_t7 = { Main = { 0, 0, 0 } },
	gear_repair_helmet_t1 = { Main = { 0, 0, 0 } },
	gear_repair_helmet_t2 = { Main = { 0, 0, 0 } },
	gear_repair_helmet_t3 = { Main = { 0, 0, 0 } },
	gear_repair_helmet_t4 = { Main = { 0, 0, 0 } },
	gear_repair_helmet_t5 = { Main = { 0, 0, 0 } },
	gear_repair_helmet_t6 = { Main = { 0, 0, 0 } },
	gear_repair_helmet_t7 = { Main = { 0, 0, 0 } },
	med_gauze = { Main = { 0, 0, 0 } },
	med_splint = { Main = { 0, 0, 0 } },
	med_painkillers = { Main = { 0, 0, 0 } },
	med_trauma_kit = { Main = { 0, 0, 0 } },
	med_surgical_kit = { Main = { 0, 0, 0 } },
	med_bandage = { Main = { 0, 0, 0 } },
	med_first_aid = { Main = { 0, 0, 0 } },
	gear_backpack_small = { Backpack = { 0, 3.2163, 0.1862 } },
	gear_backpack_sample = { Backpack = { 0, 3.4046, 0.3964 } },
	gear_backpack_large = { Backpack = { 0, 3.1738, 0.5084 } },
	gear_backpack_xl = { Backpack = { 0, 3.1724, 0.4825 } },
	item_energy_drink = { Main = { 0, 0, 0 } },
	item_canned_food = { Main = { 0, 0, 0 } },
	item_water_bottle = { Main = { 0, 0, 0 } },
}

-- Ảnh texture tải riêng (cách dự phòng khi Roblox không lấy texture nhúng trong FBX): mã model -> mã ảnh.
local textures: { [string]: number } = {}

local byId: { [string]: Assets.ModelEntry } = {}
for _, entry in list do
	byId[entry.id] = entry
end

return {
	list = list,
	byId = byId,
	centers = centers,
	textures = textures,
}
