--!strict
-- Chọn giữa nhiều thứ lục được ở gần nhau (GĐ1.1, D-026, D-051 G17): vật chứa, xác, rương đồ rơi.
-- Người chơi lăn chuột, lướt hoặc bấm để chọn thứ muốn mở. Logic thuần, test bằng Lune
-- (tests/LootPick.spec.luau). Thứ tự TẠM: thứ gần hướng nhìn nhất trước, cùng hướng thì gần hơn trước.

export type Point = { x: number, y: number, z: number }

export type Candidate = {
	id: string,
	position: Point,
}

local LootPick = {}

-- Góc (độ) giữa hướng nhìn và hướng tới điểm, chỉ tính trên mặt phẳng ngang.
local function angleTo(from: Point, look: Point, to: Point): number
	local dx, dz = to.x - from.x, to.z - from.z
	local length = math.sqrt(dx * dx + dz * dz)
	local lookLength = math.sqrt(look.x * look.x + look.z * look.z)
	if length < 1e-6 or lookLength < 1e-6 then
		return 0
	end
	local dot = (dx * look.x + dz * look.z) / (length * lookLength)
	return math.deg(math.acos(math.clamp(dot, -1, 1)))
end

local function planar(from: Point, to: Point): number
	local dx, dz = to.x - from.x, to.z - from.z
	return math.sqrt(dx * dx + dz * dz)
end

-- Những thứ trong tầm `range`, xếp theo thứ tự chọn. Góc lệch dưới `angleStep` độ coi như cùng hướng.
function LootPick.order(
	candidates: { Candidate },
	from: Point,
	look: Point,
	range: number,
	angleStep: number
): { Candidate }
	local list: { Candidate } = {}
	local angle: { [string]: number } = {}
	local dist: { [string]: number } = {}
	for _, candidate in candidates do
		local d = planar(from, candidate.position)
		if d <= range then
			table.insert(list, candidate)
			angle[candidate.id] = math.floor(angleTo(from, look, candidate.position) / angleStep)
			dist[candidate.id] = d
		end
	end
	table.sort(list, function(a: Candidate, b: Candidate): boolean
		if angle[a.id] ~= angle[b.id] then
			return angle[a.id] < angle[b.id]
		end
		if dist[a.id] ~= dist[b.id] then
			return dist[a.id] < dist[b.id]
		end
		return a.id < b.id
	end)
	return list
end

-- Đổi lựa chọn theo một nấc lăn chuột hay một lần lướt (`delta` = +1 hoặc -1), quay vòng.
function LootPick.step(index: number, count: number, delta: number): number
	if count <= 0 then
		return 0
	end
	return ((index - 1 + delta) % count) + 1
end

-- Giữ lựa chọn khi danh sách đổi (người chơi đi lại): còn thứ đang chọn thì giữ, không thì về thứ đầu.
function LootPick.keep(list: { Candidate }, selectedId: string?): number
	if selectedId then
		for index, candidate in list do
			if candidate.id == selectedId then
				return index
			end
		end
	end
	return if #list > 0 then 1 else 0
end

return LootPick
