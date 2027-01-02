--!strict
-- Vùng nguy hiểm đang có trong trận: khói, lửa, lựu đạn sắp nổ (CX-024). Đây là trạng thái của thế giới trận:
-- ThrowableService ghi vào khi một món đồ ném có hiệu lực, AI địch (EnemyService) đọc để mất tầm nhìn qua khói,
-- né lửa và tản tránh chỗ sắp nổ. Người ghi không cần biết ai đọc.

export type Kind = "smoke" | "fire" | "frag"
export type Hazard = {
	id: number,
	kind: Kind,
	pos: Vector3,
	radius: number,
	expiresAt: number,
}

local hazards: { [number]: Hazard } = {}
local nextId = 0

local HazardService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

-- Thêm một vùng, tự hết sau `duration` giây. Trả về mã để gỡ sớm.
function HazardService.register(kind: Kind, pos: Vector3, radius: number, duration: number): number
	nextId += 1
	local id = nextId
	hazards[id] = {
		id = id,
		kind = kind,
		pos = pos,
		radius = radius,
		expiresAt = os.clock() + math.max(0.1, duration),
	}
	return id
end

function HazardService.clear(id: number)
	hazards[id] = nil
end

-- Bỏ các vùng đã hết giờ.
function HazardService.prune(now: number)
	for id, hazard in hazards do
		if now >= hazard.expiresAt then
			hazards[id] = nil
		end
	end
end

-- Bảng các vùng đang có. Luôn là cùng một bảng (`reset` chỉ xóa nội dung), người đọc giữ lại được.
function HazardService.all(): { [number]: Hazard }
	return hazards
end

-- Trận mới: xóa hết.
function HazardService.reset()
	table.clear(hazards)
end

return HazardService
