--!strict
-- Thông số Tai nghe gắn sẵn trong Mũ bảo hộ (D-114, CX-029).
-- Mọi con số hệ số tầm nghe bên dưới đều là TẠM để tinh chỉnh khi chơi thử.

export type SoundKind = "gunshot" | "monster" | "footstep"

local HeadsetConfig = {}

-- Hệ số nhân tầm nghe theo cấp mũ 1..7 (không đội mũ = 1.0, TẠM).
HeadsetConfig.byTier = table.freeze({
	[1] = 1.05,
	[2] = 1.12,
	[3] = 1.20,
	[4] = 1.28,
	[5] = 1.36,
	[6] = 1.43,
	[7] = 1.50,
})

-- CX-029 A1: tai nghe tăng tầm nghe cho cả 3 loại âm thanh.
HeadsetConfig.appliesTo = table.freeze({
	gunshot = true,
	monster = true,
	footstep = true,
} :: { [string]: boolean })

-- CX-029 A2: mũ mòn về 0 độ bền vẫn giữ nguyên tác dụng tai nghe (chỉ mất lớp chống đạn).
HeadsetConfig.worksAtZeroDurability = true

return table.freeze(HeadsetConfig)
