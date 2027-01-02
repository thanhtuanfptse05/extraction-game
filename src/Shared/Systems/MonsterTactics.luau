--!strict
-- Logic thuần cho cách đánh của năm con quái (GĐ5.6, docs/design/GD5/quai.md): vòng vây và lượt cắn của bầy sói, đường
-- lao và chỗ chạm của đòn, gấu gầm dọa, chia loại quái cho từng chỗ. Số ở Config/Monsters. Không đụng engine, test bằng
-- Lune. Mọi khoảng cách tính trên mặt phẳng x, z.

export type Mood = "calm" | "warn" | "attack"

export type PackConfig = { small: number, slotsSmall: number, slots: number, slotsFrenzy: number }
export type BearConfig = { warn: number, near: number, patience: number, leave: number }

export type Biter = { id: any, ready: boolean, last: number }
export type Group = { { enemy: string, count: number } }
export type Spot = { key: string, name: string, size: number }

local MonsterTactics = {}

-- Số con được lao vào cùng lúc. `count`: số con của bầy đang đánh mục tiêu này.
function MonsterTactics.slots(count: number, frenzied: boolean, config: PackConfig): number
	if frenzied then
		return config.slotsFrenzy
	end
	return if count <= config.small then config.slotsSmall else config.slots
end

-- Con tới lượt lao vào: trong các con đang sẵn sàng, con đã lâu chưa cắn nhất.
function MonsterTactics.nextBiter(pack: { Biter }): any?
	local best: Biter? = nil
	for _, one in pack do
		if one.ready and (best == nil or one.last < best.last) then
			best = one
		end
	end
	return if best then best.id else nil
end

-- Góc (radian) của một điểm quanh mục tiêu.
function MonsterTactics.angleOf(targetX: number, targetZ: number, x: number, z: number): number
	return math.atan2(z - targetZ, x - targetX)
end

-- Hiệu hai góc, trong khoảng -pi tới pi.
function MonsterTactics.angleGap(from: number, to: number): number
	local gap = (to - from) % (2 * math.pi)
	return if gap > math.pi then gap - 2 * math.pi else gap
end

-- Chiều đi vòng (1 hoặc -1): con gần nhất phía trước gần hơn hẳn con gần nhất phía sau thì đổi chiều. Nhờ vậy bầy tự
-- giãn đều quanh mục tiêu mà vẫn đi vòng. `ratio` dưới 1 để không đổi qua đổi lại khi hai bên xấp xỉ nhau.
function MonsterTactics.ringTurn(angle: number, turn: number, others: { number }, ratio: number): number
	local full = 2 * math.pi
	local ahead, behind = math.huge, math.huge
	for _, other in others do
		local gap = ((other - angle) * turn) % full
		ahead = math.min(ahead, gap)
		behind = math.min(behind, full - gap)
	end
	return if ahead < behind * ratio then -turn else turn
end

-- Điểm kế tiếp trên vòng vây. Nhắm ra ngoài vòng một chút vì quái đi tắt theo dây cung về điểm đó; nhắm đúng vòng thì
-- bầy co vào còn 12 stud thay vì 14 (đo trong Studio và bằng mô phỏng ngày 01/01).
function MonsterTactics.ringPoint(
	targetX: number,
	targetZ: number,
	angle: number,
	turn: number,
	stepDeg: number,
	radius: number
): (number, number)
	local a = angle + math.rad(stepDeg) * turn
	local out = radius / math.cos(math.rad(stepDeg) * 0.8)
	return targetX + math.cos(a) * out, targetZ + math.sin(a) * out
end

-- Đường lao từ (x, z) ngang qua mục tiêu: hướng (đơn vị) và quãng chạy. `side`: lệch sang bên bao nhiêu stud.
function MonsterTactics.dash(
	x: number,
	z: number,
	targetX: number,
	targetZ: number,
	side: number,
	past: number
): (number, number, number)
	local dx, dz = targetX - x, targetZ - z
	local length = math.sqrt(dx * dx + dz * dz)
	if length < 0.01 then
		return 1, 0, past
	end
	local ux, uz = dx / length, dz / length
	local px, pz = targetX - uz * side - x, targetZ + ux * side - z
	local reach = math.sqrt(px * px + pz * pz)
	return px / reach, pz / reach, reach + past
end

-- Trong nhịp vừa rồi quái đi từ A tới B: có chạm người ở (px, pz) không.
function MonsterTactics.sweeps(
	ax: number,
	az: number,
	bx: number,
	bz: number,
	px: number,
	pz: number,
	reach: number
): boolean
	local abx, abz = bx - ax, bz - az
	local lengthSq = abx * abx + abz * abz
	local t = if lengthSq > 1e-6 then math.clamp(((px - ax) * abx + (pz - az) * abz) / lengthSq, 0, 1) else 0
	local dx, dz = ax + abx * t - px, az + abz * t - pz
	return dx * dx + dz * dz <= reach * reach
end

-- Đang lao mà gần như đứng ì: quãng `moved` đi được trong `seconds` giây không tới một phần năm quãng ở tốc độ `speed`.
function MonsterTactics.jammed(moved: number, speed: number, seconds: number): boolean
	return moved < speed * seconds * 0.2
end

-- Người ở (px, pz) có trong vùng quét trước mặt không: cách tối đa `reach`, trong góc `arc` độ.
function MonsterTactics.inArc(
	x: number,
	z: number,
	lookX: number,
	lookZ: number,
	px: number,
	pz: number,
	reach: number,
	arc: number
): boolean
	local dx, dz = px - x, pz - z
	local distance = math.sqrt(dx * dx + dz * dz)
	if distance > reach then
		return false
	end
	local look = math.sqrt(lookX * lookX + lookZ * lookZ)
	if distance < 0.01 or look < 1e-6 then
		return true
	end
	return (dx * lookX + dz * lookZ) / (distance * look) >= math.cos(math.rad(math.min(arc, 360) / 2))
end

-- Sói cuối cùng của bầy bỏ chạy về ổ. Sói đi một mình từ đầu thì không.
function MonsterTactics.flees(role: string?, total: number, left: number): boolean
	return role == "wolf" and total >= 2 and left <= 1
end

-- Gấu: "calm" mặc kệ, "warn" đứng gầm dọa (từ lúc `since`), "attack" lao vào. `provoked`: vừa bị bắn.
function MonsterTactics.bearMood(
	mood: Mood,
	since: number,
	distance: number,
	now: number,
	provoked: boolean,
	config: BearConfig
): (Mood, number)
	local function become(next: Mood): (Mood, number)
		return next, if next == mood then since else now
	end
	if provoked then
		return become("attack")
	end
	if distance > config.leave then
		return become("calm")
	end
	if mood == "attack" or distance <= config.near then
		return become("attack")
	end
	if distance > config.warn then
		return become("calm")
	end
	if mood == "warn" and now - since >= config.patience then
		return become("attack")
	end
	return become("warn")
end

-- Chia loại quái cho các chỗ có mặt trận này. `decks`: bộ bài theo loại chỗ. Trả về tên chỗ -> danh sách mã quái, không dài
-- hơn số chỗ đứng (`size`). Loại chỗ không có bộ bài riêng thì dùng `fallback`.
function MonsterTactics.deal(
	spots: { Spot },
	decks: { [string]: { Group } },
	fallback: string,
	randInt: (min: number, max: number) -> number
): { [string]: { string } }
	local piles: { [string]: { Group } } = {}
	local drawn: { [string]: number } = {}
	local result: { [string]: { string } } = {}
	-- Thứ tự chia không phụ thuộc thứ tự bảng.
	local ordered = table.clone(spots)
	table.sort(ordered, function(a: Spot, b: Spot): boolean
		return a.name < b.name
	end)
	for _, spot in ordered do
		local key = if decks[spot.key] then spot.key else fallback
		local pile = piles[key]
		if pile == nil then
			pile = table.clone(decks[key])
			for i = #pile, 2, -1 do
				local j = randInt(1, i)
				pile[i], pile[j] = pile[j], pile[i]
			end
			piles[key] = pile
		end
		local index = drawn[key] or 0
		drawn[key] = index + 1
		local list: { string } = {}
		for _, entry in pile[index % #pile + 1] do
			for _ = 1, entry.count do
				if #list < spot.size then
					table.insert(list, entry.enemy)
				end
			end
		end
		result[spot.name] = list
	end
	return result
end

return MonsterTactics
