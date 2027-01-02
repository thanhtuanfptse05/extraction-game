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

-- Điểm địch đặt theo tọa độ (Shared/Core/RaidLayout.Site; ở đây chỉ đọc vị trí, cấp và có phải pool không).
export type SiteRef = { x: number, z: number, level: string, pool: boolean?, poolKey: string? }
export type SquadGroup = { squads: { number }, posts: { { Point } } }

export type Plan = {
	spawn: number,
	monsterSpots: { number },
	smallCamps: { number },
	near: { Near }, -- rỗng khi mọi chỗ địch đều đủ xa (hoặc không có Layout)
	sites: { number }?, -- map có điểm địch theo tọa độ: chỉ số các điểm có mặt trận này (pickSites)
	spots: { [number]: { Point } }?, -- chỉ số điểm địch -> chỗ đứng của các toán đã bốc (pickSquads)
	topCrates: { [any]: boolean }?, -- các hòm (bảng Crate) trúng hòm xịn nhất trận này (pickTopCrates)
	peakCrates: { [any]: boolean }?, -- các hòm trúng được thêm một cấp nữa theo mức độ (CrateTiers.pickPeak)
	level: string?, -- mức độ của trận ("easy", "normal", "hard"); nil: không nâng cấp hòm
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
-- trong các điểm pool của cấp đó (điểm có `poolKey` thì gom theo khóa đó thay cho cấp) (thiếu số thì bốc hết), tránh điểm vào `from` như pickAway.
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
			local key = site.poolKey or site.level
			if byLevel[key] == nil then
				byLevel[key] = {}
				table.insert(levels, key)
			end
			table.insert(byLevel[key], index)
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

-- Chỗ đứng của các toán trong một điểm địch: mỗi toán một chỗ khác nhau trong nhóm của nó, toán n người đứng vào n
-- điểm đầu của chỗ. Nhiều toán hơn chỗ thì toán thừa không có mặt.
function RaidPlan.pickSquads(groups: { SquadGroup }, randInt: RandInt): { Point }
	local points: { Point } = {}
	for _, group in groups do
		local free = table.clone(group.posts)
		for _, size in group.squads do
			if #free == 0 then
				break
			end
			local post = table.remove(free, randInt(1, #free)) :: { Point }
			for i = 1, math.min(size, #post) do
				table.insert(points, post[i])
			end
		end
	end
	return points
end

-- Bốc `count` chỉ số khác nhau theo trọng số nguyên dương (trọng số 2 dễ trúng gấp đôi ở mỗi lượt bốc), đã sắp xếp.
function RaidPlan.pickWeighted(weights: { number }, count: number, randInt: RandInt): { number }
	local free = {}
	local total = 0
	for i, weight in weights do
		free[i] = i
		total += weight
	end
	local picked: { number } = {}
	while #picked < count and #free > 0 do
		local roll = randInt(1, total)
		for at, index in free do
			roll -= weights[index]
			if roll <= 0 then
				table.insert(picked, index)
				total -= weights[index]
				table.remove(free, at)
				break
			end
		end
	end
	table.sort(picked)
	return picked
end

-- Các hòm trúng hòm xịn nhất, bốc trong các hòm có `top` của những điểm địch có mặt trận này.
function RaidPlan.pickTopCrates<T>(
	sites: { { crates: { T & { top: number? } }? } },
	present: { number },
	count: number,
	randInt: RandInt
): { [T]: boolean }
	local candidates: { any } = {}
	local weights: { number } = {}
	for _, index in present do
		local crates: { any } = sites[index].crates or {}
		for _, crate in crates do
			if crate.top then
				table.insert(candidates, crate)
				table.insert(weights, crate.top)
			end
		end
	end
	local picked: { [any]: boolean } = {}
	for _, i in RaidPlan.pickWeighted(weights, count, randInt) do
		picked[candidates[i]] = true
	end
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
