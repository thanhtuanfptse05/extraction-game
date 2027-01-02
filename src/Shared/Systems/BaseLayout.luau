--!strict
-- Rải người chơi quanh một điểm hiện của căn cứ. Chọn điểm hiện (người mới, bãi xe, phòng riêng) là
-- Shared/Core/Profile.takeSpawnPoint. Không đụng engine, test bằng tests/BaseLayout.spec.luau.
-- Phần kiểm bố cục của sảnh khối xám cũ (GĐ2.1) đã gỡ ngày 03/01/2027 cùng sảnh đó.

export type Point = { x: number, z: number }

local BaseLayout = {}

-- Độ lệch rải người chơi quanh điểm hiện: điểm thứ `index` trên vòng xoắn, bán kính tối đa `spread`.
function BaseLayout.spreadOffset(index: number, spread: number): Point
	if index <= 0 or spread <= 0 then
		return { x = 0, z = 0 }
	end
	local golden = math.pi * (3 - math.sqrt(5))
	local r = spread * math.sqrt(((index - 1) % 12 + 1) / 12)
	local a = index * golden
	return { x = r * math.cos(a), z = r * math.sin(a) }
end

return BaseLayout
