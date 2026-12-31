--!strict
-- Khung bảng âm thanh 4 kênh GĐ6.3 (D-026, D-061, CX-025).
-- Mã rbxassetid để "" (TẠM) chờ nạp tệp âm thanh thật; AudioController đọc bảng này và nối vào 4 SoundGroup.

export type Channel = "sfx" | "ambient" | "ui" | "music"

export type SoundSpec = {
	channel: Channel,
	assetId: string, -- "" = chưa nạp âm thanh thật (TẠM)
	volume: number,
	minDist: number?,
	maxDist: number?,
	looped: boolean?,
}

local AudioConfig = {}

AudioConfig.channels = table.freeze({ "sfx", "ambient", "ui", "music" } :: { Channel })

AudioConfig.sounds = table.freeze({
	gun_shot_generic = { channel = "sfx", assetId = "", volume = 0.85, minDist = 12, maxDist = 160 },
	hit_body = { channel = "sfx", assetId = "", volume = 0.7, minDist = 8, maxDist = 40 },
	hit_armor = { channel = "sfx", assetId = "", volume = 0.75, minDist = 8, maxDist = 50 },
	ping_location = { channel = "ui", assetId = "", volume = 0.7 },
	ping_danger = { channel = "ui", assetId = "", volume = 0.85 },
	ui_click = { channel = "ui", assetId = "", volume = 0.5 },
	monster_growl = { channel = "ambient", assetId = "", volume = 0.8, minDist = 10, maxDist = 90 },
	base_music = { channel = "music", assetId = "", volume = 0.45, looped = true },
} :: { [string]: SoundSpec })

return table.freeze(AudioConfig)
