--!strict
-- Bảng chuỗi duy nhất của game. Mỗi khóa có tiếng Anh (en, ngôn ngữ gốc) và tiếng Việt (vi).
-- Ngôn ngữ khác do Roblox dịch tự động từ file CSV (xem docs/localization.md).
--
-- Quy ước:
--   * Khóa: khu_vuc.ten_ngan, chữ thường, snake_case (ví dụ "hud.ammo", "loot.take_all").
--   * Tham số có tên trong ngoặc nhọn: "{count}". en và vi phải có cùng bộ tham số.
--   * Không ghép câu bằng cách nối chuỗi trong code.
--   * Giữ theo thứ tự bảng chữ cái của khóa.

export type Entry = {
	en: string,
	vi: string,
	-- Gợi ý cho người dịch: chữ hiện ở đâu, dài tối đa bao nhiêu.
	context: string?,
}

local Strings: { [string]: Entry } = {
	["hud.version"] = {
		en = "Version {version}",
		vi = "Phiên bản {version}",
		context = "Góc dưới phải màn hình, chữ nhỏ",
	},
	["hud.weight_line"] = {
		en = "Weight · {tier}",
		vi = "Trọng lượng · {tier}",
		context = "Bảng trạng thái góc dưới trái; {tier} là tên mức trọng lượng",
	},
	["hud.weight_tier.heavy"] = {
		en = "Heavy",
		vi = "Nặng",
		context = "Mức trọng lượng thứ ba (80% đến 100% sức mang)",
	},
	["hud.weight_tier.light"] = {
		en = "Light",
		vi = "Nhẹ",
		context = "Mức trọng lượng thấp nhất (dưới 50% sức mang)",
	},
	["hud.weight_tier.medium"] = {
		en = "Medium",
		vi = "Trung bình",
		context = "Mức trọng lượng thứ hai (50% đến 80% sức mang)",
	},
	["hud.weight_tier.overloaded"] = {
		en = "Overloaded",
		vi = "Quá tải",
		context = "Mang vượt sức mang tối đa",
	},
	["hud.weight_value"] = {
		en = "{current} / {capacity} kg",
		vi = "{current} / {capacity} kg",
		context = "Trọng lượng đang mang / sức mang tối đa",
	},
}

return table.freeze(Strings)
