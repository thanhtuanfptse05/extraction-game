--!strict
-- Chọn các khu ngẫu nhiên cho một trận từ danh sách vị trí đặt sẵn (bản giao phần 2, D-006).
-- Logic thuần: nhận hàm sinh số ngẫu nhiên để test được bằng Lune.

export type RandInt = (min: number, max: number) -> number

export type Counts = {
	spawns: number, -- số điểm vào trận đặt sẵn
	monsterSpots: number,
	monsterSpotsUsed: number,
	smallCamps: number,
	smallCampsUsed: number,
}

export type Plan = {
	spawn: number,
	monsterSpots: { number },
	smallCamps: { number },
}

local RaidPlan = {}

-- Chọn k chỉ số khác nhau trong 1..n, trả về đã sắp xếp.
function RaidPlan.pickDistinct(n: number, k: number, randInt: RandInt): { number }
	local pool = table.create(n)
	for i = 1, n do
		pool[i] = i
	end
	local picked = {}
	for _ = 1, math.min(k, n) do
		local index = randInt(1, #pool)
		table.insert(picked, table.remove(pool, index) :: number)
	end
	table.sort(picked)
	return picked
end

function RaidPlan.make(counts: Counts, randInt: RandInt): Plan
	return {
		spawn = randInt(1, counts.spawns),
		monsterSpots = RaidPlan.pickDistinct(counts.monsterSpots, counts.monsterSpotsUsed, randInt),
		smallCamps = RaidPlan.pickDistinct(counts.smallCamps, counts.smallCampsUsed, randInt),
	}
end

return RaidPlan
