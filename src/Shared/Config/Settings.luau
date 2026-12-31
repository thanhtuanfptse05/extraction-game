--!strict
-- Cấu hình Cài đặt người chơi và thông số cơ chế GĐ6 (CX-025, D-025, D-026, D-027, D-061).
-- Mọi con số cân bằng bên dưới đều là TẠM để chạy khung và tinh chỉnh khi playtest.

local SettingsConfig = {}

SettingsConfig.defaults = table.freeze({
	sensitivity = 1.0, -- hệ số nhân độ nhạy thường (0.2..3.0, TẠM)
	aimSensitivity = 0.7, -- hệ số nhân độ nhạy khi ngắm (0.2..3.0, TẠM)
	volumeSfx = 0.85, -- kênh hiệu ứng súng / chiến đấu (0..1)
	volumeAmbient = 0.75, -- kênh môi trường / tiếng quái (0..1)
	volumeUi = 0.8, -- kênh giao diện (0..1)
	volumeMusic = 0.5, -- kênh nhạc căn cứ (0..1)
	language = "en", -- "en" | "vi"
	showDamageNumbers = true, -- D-025
	showDamageIndicator = true, -- D-025: cung đỏ có mũi tên ở giữa
	showSoundCompass = true, -- CX-025: thanh la bàn sóng âm kiểu Delta Force (chỉ ĐT)
	aimAssist = true, -- D-027: hỗ trợ ngắm nhẹ 2 lớp (chỉ ĐT)
	keybinds = table.freeze({} :: { [string]: string }), -- action -> Enum.KeyCode name
})

SettingsConfig.limits = table.freeze({
	sensitivityMin = 0.2,
	sensitivityMax = 3.0,
})

-- Các hành động cho phép đổi phím trong màn Cài đặt (PC).
SettingsConfig.rebindable = table.freeze({
	"reload",
	"crouch",
	"interact",
	"bag",
	"map",
	"ping",
	"settings",
	"fire_mode",
	"ammo_tier",
})

-- Thông số TẠM cho HUD chiến đấu, Ping, La bàn sóng âm ĐT và Aim Assist 2 lớp (CX-025).
SettingsConfig.hud = table.freeze({
	damageNumberDuration = 0.9, -- giây số sát thương bay lên rồi mờ (TẠM)
	damageIndicatorDuration = 1.8, -- giây cung đỏ mũi tên hiện sau khi bị bắn trúng (TẠM)
	soundCompassDuration = 1.2, -- giây sóng âm đỏ giữ trên thanh la bàn ĐT (TẠM)
	soundCompassMaxRange = 160, -- stud: tầm tối đa hiện sóng âm tiếng súng/nổ (TẠM)
	pingDuration = 12, -- giây dấu đánh dấu tổ đội tự mất (TẠM, D-051 G18)
	pingDoubleTapWindow = 0.35, -- giây bấm đúp nhanh để đánh dấu nguy hiểm (TẠM)
	pingMaxRange = 220, -- stud: tầm xa tối đa đặt ping (TẠM)
	aimAssistConeDeg = 6.0, -- độ: nón giảm độ nhạy slow-down trên ĐT (TẠM)
	aimAssistSlowMul = 0.65, -- hệ số giảm độ nhạy khi tâm quét sát địch trên ĐT (TẠM)
	aimAssistPullMaxDeg = 28, -- độ/giây kéo bám thân tối đa khi bắn/ngắm trên ĐT (TẠM)
})

return table.freeze(SettingsConfig)
