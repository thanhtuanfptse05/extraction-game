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
	["enemy.enemy_monster_basic.name"] = {
		en = "Wild beast",
		vi = "Quái hoang",
		context = "Tên loại địch",
	},
	["enemy.enemy_soldier_basic.name"] = {
		en = "Soldier",
		vi = "Lính",
		context = "Tên loại địch",
	},
	["hud.ammo_reserve"] = {
		en = "/ {count}",
		vi = "/ {count}",
		context = "Sau số đạn trong băng: số đạn còn trong balo",
	},
	["hud.no_weapon"] = {
		en = "Empty hands",
		vi = "Tay không",
		context = "Ô vũ khí khi ô đang chọn không có vũ khí",
	},
	["hud.reloading"] = {
		en = "Reloading",
		vi = "Đang thay đạn",
		context = "Ô vũ khí góc dưới phải, thay cho tên súng khi đang thay đạn",
	},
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
	["item.ammo_rifle_sample.name"] = {
		en = "Sample rifle ammo",
		vi = "Đạn súng mẫu",
		context = "Tên loại đạn",
	},
	["item.gear_backpack_sample.name"] = {
		en = "Sample backpack",
		vi = "Balo mẫu",
		context = "Tên balo",
	},
	["item.item_bone.name"] = {
		en = "Bone",
		vi = "Xương",
		context = "Lấy từ xác quái",
	},
	["item.item_energy_drink.name"] = {
		en = "Energy drink",
		vi = "Nước tăng lực",
		context = "Đồ hồi thể lực",
	},
	["item.item_hide.name"] = {
		en = "Hide",
		vi = "Da thú",
		context = "Lấy từ xác quái",
	},
	["item.item_meat.name"] = {
		en = "Raw meat",
		vi = "Thịt sống",
		context = "Lấy từ xác quái",
	},
	["item.item_old_watch.name"] = {
		en = "Old watch",
		vi = "Đồng hồ cũ",
		context = "Đồ loot bán được",
	},
	["item.item_parts.name"] = {
		en = "Parts",
		vi = "Linh kiện",
		context = "Đồ loot bán được",
	},
	["item.item_teeth.name"] = {
		en = "Teeth",
		vi = "Răng thú",
		context = "Lấy từ xác quái",
	},
	["item.med_bandage.name"] = {
		en = "Field bandage",
		vi = "Băng cá nhân",
		context = "Đồ hồi máu",
	},
	["item.wpn_knife.name"] = {
		en = "Knife",
		vi = "Dao",
		context = "Tên vũ khí cận chiến",
	},
	["item.wpn_rifle_sample.name"] = {
		en = "Sample rifle",
		vi = "Súng mẫu",
		context = "Tên súng trên ô đồ và màn lục đồ",
	},
}

return table.freeze(Strings)
