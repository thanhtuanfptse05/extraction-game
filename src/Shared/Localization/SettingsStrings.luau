--!strict
-- Chuỗi đa ngôn ngữ en/vi cho GĐ6 (Cài đặt, Ping tổ đội, La bàn sóng âm ĐT, Hỗ trợ ngắm).

export type Entry = {
	en: string,
	vi: string,
	context: string?,
}

local SettingsStrings: { [string]: Entry } = {
	["settings.action_reload"] = { en = "Reload", vi = "Nạp đạn", context = "Key binding" },
	["settings.action_crouch"] = { en = "Crouch", vi = "Ngồi", context = "Key binding" },
	["settings.action_interact"] = { en = "Interact", vi = "Tương tác", context = "Key binding" },
	["settings.action_bag"] = { en = "Backpack", vi = "Balo", context = "Key binding" },
	["settings.action_map"] = { en = "Map", vi = "Bản đồ", context = "Key binding" },
	["settings.action_ping"] = { en = "Ping", vi = "Đánh dấu", context = "Key binding" },
	["settings.action_settings"] = { en = "Settings", vi = "Cài đặt", context = "Key binding" },
	["settings.action_fire_mode"] = { en = "Fire mode", vi = "Chế độ bắn", context = "Key binding" },
	["settings.action_ammo_tier"] = { en = "Ammo tier", vi = "Cấp đạn", context = "Key binding" },
	["ping.button"] = {
		en = "Ping",
		vi = "Đánh dấu",
		context = "HUD button to place a squad ping marker",
	},
	["ping.button_pc"] = {
		en = "[{key}] Ping",
		vi = "[{key}] Đánh dấu",
		context = "HUD ping button with PC shortcut hint",
	},
	["ping.danger"] = {
		en = "Danger · {name}",
		vi = "Nguy hiểm · {name}",
		context = "Overhead label on a red danger squad ping",
	},
	["ping.location"] = {
		en = "Ping · {name}",
		vi = "Vị trí · {name}",
		context = "Overhead label on a yellow location squad ping",
	},
	["settings.aim_assist"] = {
		en = "Mobile Aim Assist",
		vi = "Hỗ trợ ngắm nhẹ (ĐT)",
		context = "Toggle for 2-layer touch aim assist",
	},
	["settings.aim_sens"] = {
		en = "ADS Sensitivity: {val}",
		vi = "Độ nhạy khi ngắm: {val}",
		context = "Aim sensitivity row in Settings",
	},
	["settings.button"] = {
		en = "Settings",
		vi = "Cài đặt",
		context = "HUD button to open Settings panel",
	},
	["settings.button_pc"] = {
		en = "[{key}] Settings",
		vi = "[{key}] Cài đặt",
		context = "HUD settings button with PC shortcut hint",
	},
	["settings.close"] = {
		en = "Close",
		vi = "Đóng",
		context = "Close button on Settings panel",
	},
	["settings.damage_indicator"] = {
		en = "Hit Direction Arrow",
		vi = "Mũi tên chỉ hướng bị bắn",
		context = "Toggle for red damage direction arc with center arrow",
	},
	["settings.damage_numbers"] = {
		en = "Damage Numbers",
		vi = "Số sát thương",
		context = "Toggle for floating damage numbers on hit",
	},
	["settings.keybind_listen"] = {
		en = "Press any key…",
		vi = "Bấm phím mới…",
		context = "Prompt while rebinding a key in Settings",
	},
	["settings.keybind_row"] = {
		en = "{action}: [{key}]",
		vi = "{action}: [{key}]",
		context = "Row showing a rebindable PC action key",
	},
	["settings.auto"] = { en = "Roblox", vi = "Roblox", context = "Use Roblox language" },
	["settings.language"] = {
		en = "Language: {lang}",
		vi = "Ngôn ngữ: {lang}",
		context = "Language switch button in Settings",
	},
	["settings.off"] = {
		en = "OFF",
		vi = "TẮT",
		context = "Toggle state off",
	},
	["settings.on"] = {
		en = "ON",
		vi = "BẬT",
		context = "Toggle state on",
	},
	["settings.reset"] = {
		en = "Reset Defaults",
		vi = "Về mặc định",
		context = "Button to restore default settings",
	},
	["settings.saved"] = {
		en = "Settings saved",
		vi = "Đã lưu cài đặt",
		context = "Toast notice after saving player settings",
	},
	["settings.sens"] = {
		en = "Look Sensitivity: {val}",
		vi = "Độ nhạy quay: {val}",
		context = "Camera sensitivity row in Settings",
	},
	["settings.sound_compass"] = {
		en = "Sound Compass (Mobile)",
		vi = "La bàn sóng âm (ĐT)",
		context = "Toggle for Delta Force style mobile gunshot compass bar",
	},
	["settings.title"] = {
		en = "Settings",
		vi = "Cài đặt",
		context = "Header title of Settings screen",
	},
	["settings.vol_ambient"] = {
		en = "Ambient & Beasts: {val}%",
		vi = "Môi trường & Quái: {val}%",
		context = "Ambient audio channel volume row",
	},
	["settings.vol_music"] = {
		en = "Base Music: {val}%",
		vi = "Nhạc căn cứ: {val}%",
		context = "Music audio channel volume row",
	},
	["settings.vol_sfx"] = {
		en = "Combat & Gun SFX: {val}%",
		vi = "Âm thanh Súng & Chiến đấu: {val}%",
		context = "SFX audio channel volume row",
	},
	["settings.vol_ui"] = {
		en = "UI Sounds: {val}%",
		vi = "Âm thanh Giao diện: {val}%",
		context = "UI audio channel volume row",
	},
}

return table.freeze(SettingsStrings)
