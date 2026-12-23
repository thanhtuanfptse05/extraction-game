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

export type Point = { x: number, z: number }

-- Vị trí đặt sẵn để giữ chỗ địch cách xa điểm vào đã bốc (GĐ2, chạy thử 22/12: quái ở chỗ 5 sinh cách điểm vào 6
-- chừng 45 stud, cắn chết người đứng yên sau 11 giây).
export type Layout = {
	spawns: { Point },
	monsterSpots: { Point },
	smallCamps: { Point },
	minDistance: number, -- stud trên mặt phẳng x, z, từ điểm vào tới tâm chỗ địch
}

-- Chỗ địch phải dùng dù gần điểm vào hơn minDistance (khi các chỗ xa không đủ số cần dùng).
export type Near = { kind: "monster" | "camp" | "site", index: number, distance: number }

-- Điểm địch đặt theo tọa độ (Util/RaidLayout.Site; ở đây chỉ đọc vị trí, cấp và có phải pool không).
export type SiteRef = { x: number, z: number, level: string, pool: boolean? }

export type Plan = {
	spawn: number,
	monsterSpots: { number },
	smallCamps: { number },
	near: { Near }, -- rỗng khi mọi chỗ địch đều đủ xa (hoặc không có Layout)
	sites: { number }?, -- map có điểm địch theo tọa độ: chỉ số các điểm có mặt trận này (pickSites)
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

local function distance(a: Point, b: Point): number
	local dx, dz = a.x - b.x, a.z - b.z
	return math.sqrt(dx * dx + dz * dz)
end

-- Chọn `used` chỗ trong `spots`: bốc ngẫu nhiên trong các chỗ cách `from` ít nhất `minDistance`; thiếu thì lấy thêm
-- các chỗ gần, chỗ xa nhất trước, và ghi vào `near`.
function RaidPlan.pickAway(
	spots: { Point },
	used: number,
	from: Point,
	minDistance: number,
	kind: "monster" | "camp" | "site",
	randInt: RandInt,
	near: { Near }
): { number }
	local far, close = {}, {}
	for index, spot in spots do
		if distance(spot, from) >= minDistance then
			table.insert(far, index)
		else
			table.insert(close, index)
		end
	end
	local picked = {}
	for _, i in RaidPlan.pickDistinct(#far, used, randInt) do
		table.insert(picked, far[i])
	end
	table.sort(close, function(a: number, b: number): boolean
		return distance(spots[a], from) > distance(spots[b], from)
	end)
	local need = math.min(used, #spots) - #picked
	for i = 1, need do
		local index = close[i]
		table.insert(picked, index)
		table.insert(near, { kind = kind, index = index, distance = distance(spots[index], from) })
	end
	table.sort(picked)
	return picked
end

-- Các điểm địch có mặt trong trận (chỉ số, đã sắp xếp): mọi điểm cố định, cộng với mỗi cấp `used[cấp]` điểm bốc
-- trong các điểm pool của cấp đó (thiếu số thì bốc hết), tránh điểm vào `from` như pickAway.
function RaidPlan.pickSites(
	sites: { SiteRef },
	used: { [string]: number },
	from: Point,
	minDistance: number,
	randInt: RandInt,
	near: { Near }
): { number }
	local picked: { number } = {}
	local byLevel: { [string]: { number } } = {}
	local levels: { string } = {}
	for index, site in sites do
		if site.pool then
			if byLevel[site.level] == nil then
				byLevel[site.level] = {}
				table.insert(levels, site.level)
			end
			table.insert(byLevel[site.level], index)
		else
			table.insert(picked, index)
		end
	end
	table.sort(levels) -- thứ tự bốc không phụ thuộc thứ tự bảng
	for _, level in levels do
		local indexes = byLevel[level]
		local points: { Point } = {}
		for i, index in indexes do
			points[i] = sites[index]
		end
		local closeOnes: { Near } = {}
		local count = used[level] or #indexes
		for _, i in RaidPlan.pickAway(points, count, from, minDistance, "site", randInt, closeOnes) do
			table.insert(picked, indexes[i])
		end
		for _, entry in closeOnes do
			table.insert(near, { kind = "site", index = indexes[entry.index], distance = entry.distance })
		end
	end
	table.sort(picked)
	return picked
end

-- Kế hoạch một trận. Có `layout` thì chỗ quái và trại nhỏ tránh điểm vào đã bốc (xem pickAway).
function RaidPlan.make(counts: Counts, randInt: RandInt, layout: Layout?): Plan
	local spawn = randInt(1, counts.spawns)
	if layout == nil then
		return {
			spawn = spawn,
			monsterSpots = RaidPlan.pickDistinct(counts.monsterSpots, counts.monsterSpotsUsed, randInt),
			smallCamps = RaidPlan.pickDistinct(counts.smallCamps, counts.smallCampsUsed, randInt),
			near = {},
		}
	end
	local from = layout.spawns[spawn]
	local near: { Near } = {}
	return {
		spawn = spawn,
		monsterSpots = RaidPlan.pickAway(
			layout.monsterSpots,
			counts.monsterSpotsUsed,
			from,
			layout.minDistance,
			"monster",
			randInt,
			near
		),
		smallCamps = RaidPlan.pickAway(
			layout.smallCamps,
			counts.smallCampsUsed,
			from,
			layout.minDistance,
			"camp",
			randInt,
			near
		),
		near = near,
	}
end

return RaidPlan
