--!strict
-- Khu người chơi đang đứng ở căn cứ (nhãn góc trên trái): trong các khối khu (tag BaseZone) chứa điểm đứng, khối có
-- thể tích nhỏ nhất thắng (khu nhỏ nằm trong khu lớn). Logic thuần, test bằng Lune; Shared/Systems/BaseSites đưa khối vào.

export type Candidate = {
	zoneId: string,
	nameKey: string,
	inside: boolean, -- điểm đứng nằm trong khối (bên gọi tính theo CFrame và Size của khối)
	volume: number,
}

local BaseZone = {}

-- Điểm `p` (tọa độ trong khối, gốc ở tâm khối) có nằm trong khối cỡ `size` không.
function BaseZone.inside(p: { x: number, y: number, z: number }, size: { x: number, y: number, z: number }): boolean
	return math.abs(p.x) <= size.x / 2 and math.abs(p.y) <= size.y / 2 and math.abs(p.z) <= size.z / 2
end

function BaseZone.pick(candidates: { Candidate }): Candidate?
	local best: Candidate? = nil
	for _, candidate in candidates do
		if candidate.inside then
			local current = best
			if
				current == nil
				or candidate.volume < current.volume
				or (candidate.volume == current.volume and candidate.zoneId < current.zoneId)
			then
				best = candidate
			end
		end
	end
	return best
end

return BaseZone
