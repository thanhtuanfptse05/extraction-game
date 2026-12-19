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
	["action.searching"] = {
		en = "Searching",
		vi = "Đang lục",
		context = "Thanh tiến trình dưới tâm ngắm khi đang mở rương hay xác",
	},
	["action.seconds_left"] = {
		en = "{seconds} s",
		vi = "{seconds} s",
		context = "Số giây còn lại trên thanh tiến trình",
	},
	["base.enter_raid"] = {
		en = "Enter raid",
		vi = "Vào trận",
		context = "Key prompt on the raid gate in the base (Roblox ProximityPrompt action text, short)",
	},
	["common.cancel"] = {
		en = "Cancel",
		vi = "Hủy",
		context = "Nút hủy dùng chung (bộ khung UI)",
	},
	["common.take"] = {
		en = "Take",
		vi = "Lấy",
		context = "Nút lấy dùng chung; phím tắt hiện riêng trong ô nhỏ cạnh chữ",
	},
	["container.crate"] = {
		en = "Wooden crate",
		vi = "Thùng gỗ",
		context = "Tên vật chứa",
	},
	["container.monster_body"] = {
		en = "Beast carcass",
		vi = "Xác quái",
		context = "Tên vật chứa",
	},
	["container.soldier_body"] = {
		en = "Soldier's body",
		vi = "Xác lính",
		context = "Tên vật chứa",
	},
	["data.load_failed"] = {
		en = "Couldn't load your save data. Please rejoin in a moment. Your items are safe.",
		vi = "Không tải được dữ liệu của bạn. Hãy vào lại sau ít phút. Đồ của bạn vẫn an toàn.",
		context = "Kick message when the player's save cannot be loaded",
	},
	["data.session_taken"] = {
		en = "Your account was opened on another server, so you were disconnected here.",
		vi = "Tài khoản của bạn vừa được mở ở một server khác, nên bị ngắt ở đây.",
		context = "Kick message when the same account joins another server",
	},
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
	["hud.hungry"] = {
		en = "Hungry · stamina costs double",
		vi = "Đói · thể lực tốn gấp đôi",
		context = "Status tag when the hunger bar is empty",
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
	["hud.starving"] = {
		en = "Hungry and thirsty · losing health",
		vi = "Đói và khát · đang mất máu",
		context = "Status tag when both bars are empty",
	},
	["hud.thirsty"] = {
		en = "Thirsty · stamina costs double",
		vi = "Khát · thể lực tốn gấp đôi",
		context = "Status tag when the thirst bar is empty",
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
	["interact.pick_up"] = {
		en = "Pick up {name}",
		vi = "Nhặt {name}",
		context = "Gợi ý phím dưới tâm ngắm; {name} là tên món đồ dưới đất",
	},
	["interact.search"] = {
		en = "Search {name}",
		vi = "Lục {name}",
		context = "Gợi ý phím dưới tâm ngắm; {name} là tên vật chứa",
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
	["item.item_canned_food.name"] = {
		en = "Canned food",
		vi = "Đồ hộp",
		context = "Food item: restores hunger and some thirst",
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
	["item.item_water_bottle.name"] = {
		en = "Water bottle",
		vi = "Chai nước",
		context = "Food item: restores thirst and some stamina",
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
	["item_kind.ammo"] = {
		en = "Ammo",
		vi = "Đạn",
		context = "Nhóm vật phẩm",
	},
	["item_kind.armor"] = {
		en = "Body armor",
		vi = "Giáp thân",
		context = "Nhóm vật phẩm",
	},
	["item_kind.backpack"] = {
		en = "Backpack",
		vi = "Balo",
		context = "Nhóm vật phẩm",
	},
	["item_kind.cash"] = {
		en = "Cash",
		vi = "Tiền mặt",
		context = "Nhóm vật phẩm",
	},
	["item_kind.food"] = {
		en = "Food",
		vi = "Đồ ăn",
		context = "Item group name",
	},
	["item_kind.gun"] = {
		en = "Gun",
		vi = "Súng",
		context = "Nhóm vật phẩm",
	},
	["item_kind.headgear"] = {
		en = "Special headgear",
		vi = "Mũ đặc biệt",
		context = "Nhóm vật phẩm",
	},
	["item_kind.helmet"] = {
		en = "Helmet",
		vi = "Giáp đầu",
		context = "Nhóm vật phẩm",
	},
	["item_kind.light"] = {
		en = "Light",
		vi = "Đèn",
		context = "Nhóm vật phẩm",
	},
	["item_kind.loot"] = {
		en = "Loot",
		vi = "Đồ bán được",
		context = "Nhóm vật phẩm",
	},
	["item_kind.material"] = {
		en = "Material",
		vi = "Vật liệu",
		context = "Nhóm vật phẩm",
	},
	["item_kind.med"] = {
		en = "Healing",
		vi = "Hồi máu",
		context = "Nhóm vật phẩm",
	},
	["item_kind.melee"] = {
		en = "Melee weapon",
		vi = "Vũ khí cận chiến",
		context = "Nhóm vật phẩm",
	},
	["item_kind.quest"] = {
		en = "Quest item",
		vi = "Đồ nhiệm vụ",
		context = "Nhóm vật phẩm",
	},
	["item_kind.repair"] = {
		en = "Armor repair",
		vi = "Đồ sửa giáp",
		context = "Nhóm vật phẩm",
	},
	["loot.backpack"] = {
		en = "Backpack",
		vi = "Balo",
		context = "Tiêu đề phần ô balo",
	},
	["loot.cells_used"] = {
		en = "{used} / {total} slots",
		vi = "{used} / {total} ô",
		context = "Số ô đã dùng / tổng số ô",
	},
	["loot.close"] = {
		en = "Close",
		vi = "Đóng",
		context = "Nút đóng màn balo",
	},
	["loot.drop"] = {
		en = "Drop",
		vi = "Vứt",
		context = "Nút vứt món đang chọn ra đất",
	},
	["loot.effect_amount"] = {
		en = "+{amount}",
		vi = "+{amount}",
		context = "Item info row value, amount restored",
	},
	["loot.effect_health"] = {
		en = "Health",
		vi = "Máu",
		context = "Item info row label",
	},
	["loot.effect_hunger"] = {
		en = "Hunger",
		vi = "Đói",
		context = "Item info row label: how much the item fills the hunger bar",
	},
	["loot.effect_stamina"] = {
		en = "Stamina",
		vi = "Thể lực",
		context = "Item info row label",
	},
	["loot.effect_thirst"] = {
		en = "Thirst",
		vi = "Khát",
		context = "Item info row label: how much the item fills the thirst bar",
	},
	["loot.equip"] = {
		en = "Equip",
		vi = "Trang bị",
		context = "Nút trang bị món đang chọn",
	},
	["loot.equipment"] = {
		en = "Equipment",
		vi = "Trang bị",
		context = "Tiêu đề cột trái màn balo",
	},
	["loot.hint_empty"] = {
		en = "Select an item to see details",
		vi = "Chọn một món để xem chi tiết",
		context = "Cột giữa khi chưa chọn món",
	},
	["loot.hint_selected"] = {
		en = "Tab closes this screen",
		vi = "Tab để đóng màn này",
		context = "Gợi ý dưới cột giữa",
	},
	["loot.item_count"] = {
		en = "{count} items",
		vi = "{count} món",
		context = "Số món trong vật chứa",
	},
	["loot.kg"] = {
		en = "{value} kg",
		vi = "{value} kg",
		context = "Trọng lượng một món",
	},
	["loot.mag_value"] = {
		en = "{mag} / {magazine}",
		vi = "{mag} / {magazine}",
		context = "Đạn trong băng / sức chứa băng",
	},
	["loot.put"] = {
		en = "Put in",
		vi = "Bỏ vào",
		context = "Nút bỏ món đang chọn vào vật chứa",
	},
	["loot.quick_slot"] = {
		en = "Quick slot",
		vi = "Ô dùng nhanh",
		context = "Tiêu đề hàng nút gán ô dùng nhanh",
	},
	["loot.safe_hint"] = {
		en = "Safe slots: kept when you die",
		vi = "Ô an toàn: không mất khi chết",
		context = "Chú thích cạnh 2 ô an toàn trong bảng trang bị",
	},
	["loot.slot.backpack"] = {
		en = "Backpack",
		vi = "Balo",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.slot.gun1"] = {
		en = "Gun 1",
		vi = "Súng 1",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.slot.gun2"] = {
		en = "Gun 2",
		vi = "Súng 2",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.slot.melee"] = {
		en = "Melee",
		vi = "Cận chiến",
		context = "Ô trang bị trống, chữ mờ",
	},
	["loot.stacks_to"] = {
		en = "{kind} · stacks up to {count}",
		vi = "{kind} · xếp chồng tối đa {count}",
		context = "Mô tả loại đồ xếp chồng được",
	},
	["loot.stat_count"] = {
		en = "Quantity",
		vi = "Số lượng",
		context = "Dòng chỉ số",
	},
	["loot.stat_mag"] = {
		en = "In magazine",
		vi = "Đạn trong băng",
		context = "Dòng chỉ số của súng",
	},
	["loot.stat_value"] = {
		en = "Value",
		vi = "Giá trị",
		context = "Dòng chỉ số; con số không có tên tiền tệ",
	},
	["loot.stat_weight"] = {
		en = "Weight",
		vi = "Trọng lượng",
		context = "Dòng chỉ số",
	},
	["loot.take"] = {
		en = "Take ({key})",
		vi = "Lấy ({key})",
		context = "Nút lấy món đang chọn; {key} là phím tắt",
	},
	["loot.take_all"] = {
		en = "Take all",
		vi = "Lấy hết",
		context = "Nút lấy hết đồ trong vật chứa",
	},
	["loot.unequip"] = {
		en = "Unequip",
		vi = "Tháo",
		context = "Nút tháo trang bị vào balo",
	},
	["loot.use_time"] = {
		en = "{kind} · used in {seconds} s",
		vi = "{kind} · dùng trong {seconds} giây",
		context = "Item info line, e.g. 'Food · used in 2 s'",
	},
	["place.join_from_base"] = {
		en = "Raids start from the base. Please join the game again to go to the base.",
		vi = "Trận bắt đầu từ căn cứ. Hãy vào lại game để tới căn cứ.",
		context = "Kick message when a player joins the raid place directly and cannot be sent to the base",
	},
	["raid.back_to_base"] = {
		en = "Back to base",
		vi = "Về căn cứ",
		context = "Summary screen button when the game has a separate base place",
	},
	["raid.clock"] = {
		en = "{minutes}:{seconds}",
		vi = "{minutes}:{seconds}",
		context = "Minutes and seconds, e.g. 14:32",
	},
	["raid.dead_note"] = {
		en = "You lost all your gear except the knife",
		vi = "Mất toàn bộ đồ, trừ dao",
		context = "Summary screen, under the death title",
	},
	["raid.dead_title"] = {
		en = "YOU DIED",
		vi = "BẠN ĐÃ CHẾT",
		context = "Summary screen title after death",
	},
	["raid.duration"] = {
		en = "Raid lasted {time}",
		vi = "Trận kéo dài {time}",
		context = "Summary screen; time is minutes:seconds",
	},
	["raid.extracted_title"] = {
		en = "EXTRACTED",
		vi = "RÚT THÀNH CÔNG",
		context = "Summary screen title after a successful extraction",
	},
	["raid.extracting"] = {
		en = "Extracting",
		vi = "Đang rút",
		context = "Extraction countdown title, top of screen",
	},
	["raid.kills"] = {
		en = "Enemies killed",
		vi = "Địch đã hạ",
		context = "Summary row label",
	},
	["raid.new_raid"] = {
		en = "New raid",
		vi = "Vào trận mới",
		context = "Summary screen button",
	},
	["raid.value"] = {
		en = "Loot value gained",
		vi = "Giá trị đồ kiếm thêm",
		context = "Summary row label: value of items carried out beyond what the player brought into the raid",
	},
	["raid.xp"] = {
		en = "Experience",
		vi = "Kinh nghiệm",
		context = "Summary row label",
	},
	["raid.xp_reserved"] = {
		en = "(coming later)",
		vi = "(chừa khung)",
		context = "Summary row value: experience is not in the game yet",
	},
}

return table.freeze(Strings)
