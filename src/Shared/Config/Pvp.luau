--!strict
-- Cấu hình khung cơ chế PvP GĐ7 (D-023, D-024, D-025, D-026, D-029, D-056, D-060, D-064, D-073, CX-026).
-- Mọi con số cân bằng bên dưới đều là TẠM để chạy khung và tinh chỉnh sau khi chơi thử.

local PvpConfig = {}

-- GĐ7.1 · Hàng chờ ghép trận (TẠM)
PvpConfig.queueWaitSeconds = 45 -- giây chờ tối đa trước khi mở trận thiếu người (kể cả 1 tổ đội, D-023, TẠM)
PvpConfig.queuePollInterval = 1.0 -- giây giữa hai nhịp quét hàng chờ (TẠM)
PvpConfig.defaultMaxSquads = 4 -- số tổ đội tối đa một trận PvP nếu map chưa đặt riêng (TẠM)
PvpConfig.maxSquadsByMap = table.freeze({
	map08 = 4, -- Hồ Marlow (TẠM)
	map08_new = 4,
	marlow2 = 4, -- (TẠM)
	map08_walk = 4, -- (TẠM)
	test = 2, -- TẠM chỉ có 2 điểm rút riêng -- map thử xám (TẠM)
})

-- GĐ7.2 · Đồng hồ trận & tiếng bước chân chạy (TẠM)
PvpConfig.defaultMatchDuration = 1200 -- 20 phút (TẠM)
PvpConfig.matchDurationByMap = table.freeze({
	map08 = 1200, -- 20 phút (TẠM)
	map08_new = 1200,
	marlow2 = 1200, -- 20 phút (TẠM)
	map08_walk = 1200, -- 20 phút (TẠM)
	test = 900, -- 15 phút (TẠM)
})
PvpConfig.footstepSprintRange = 42 -- stud: tầm nghe tiếng bước chân khi người chơi khác chạy (đi bộ êm, D-026, TẠM)
PvpConfig.footstepInterval = 0.34 -- giây giữa hai tiếng bước chân khi chạy (TẠM)
PvpConfig.footstepAssetId = "" -- chờ nạp âm thanh bước chân thật (TẠM)

-- GĐ7.3 · Xác người chơi & kinh nghiệm hạ người chơi (TẠM)
PvpConfig.corpseTag = "PlayerCorpse"
PvpConfig.xpPerPlayerKill = 120 -- XP thưởng tạm mỗi lần hạ người chơi tổ đội khác (D-056, TẠM)
PvpConfig.killAttributionWindow = 120 -- giây giữ dấu đối thủ gây sát thương cuối (đủ phủ 90s gục, TẠM)

-- GĐ7.4 · Nhật ký mất đồ & hoàn đồ chống gian lận (CX-026, D-029, D-064)
PvpConfig.antiCheatRefundWindowDays = 7 -- cửa sổ 7 ngày gần nhất (TẠM)
PvpConfig.antiCheatMaxLogEntries = 200 -- số bản ghi giữ tối đa trong bộ nhớ một server (TẠM)
PvpConfig.antiCheatStoreName = "PvpAntiCheat_v1"

function PvpConfig.maxSquadsFor(mapId: string): number
	return PvpConfig.maxSquadsByMap[mapId] or PvpConfig.defaultMaxSquads
end

function PvpConfig.matchDurationFor(mapId: string): number
	return PvpConfig.matchDurationByMap[mapId] or PvpConfig.defaultMatchDuration
end

return table.freeze(PvpConfig)
