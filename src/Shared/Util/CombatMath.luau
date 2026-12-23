--!strict
-- Phép tính chiến đấu thuần (kế hoạch A4), dùng chung cho người chơi và kẻ địch. Test bằng Lune.

local Types = require("../Contracts/Types")

local CombatMath = {}

export type Posture = "stand" | "walk" | "sprint"

-- Sát thương một đòn: trúng đầu nhân `headshotMul`.
function CombatMath.damage(base: number, headshot: boolean, headshotMul: number): number
	return if headshot then base * headshotMul else base
end

-- Máu sau khi trúng đòn, và có chết không. Máu không xuống dưới 0.
function CombatMath.applyDamage(health: number, amount: number): (number, boolean)
	if health <= 0 then
		return 0, false
	end
	local after = math.max(0, health - math.max(0, amount))
	return after, after <= 0
end

-- Độ lệch hiện tại (độ): theo tư thế, ngắm giảm, cộng độ tản do bắn liên tục.
function CombatMath.spread(gun: Types.GunDef, posture: string, aiming: boolean, bloom: number): number
	local base = if posture == "sprint"
		then gun.spread.sprint
		elseif posture == "walk" then gun.spread.walk
		else gun.spread.stand
	local value = base + bloom
	if aiming then
		value *= gun.aimSpreadMul
	end
	return value
end

-- Tư thế theo tốc độ đang đi.
function CombatMath.posture(speed: number, walkSpeed: number, sprinting: boolean): Posture
	if sprinting then
		return "sprint" :: Posture
	elseif speed > walkSpeed * 0.2 then
		return "walk" :: Posture
	end
	return "stand" :: Posture
end

-- Giây giữa hai phát.
function CombatMath.fireInterval(rpm: number): number
	return 60 / rpm
end

-- Nhịp bắn ở server. `due` là giờ phát tiếp theo đúng nhịp; cho sớm `tolerance` phần của một nhịp vì độ trễ mạng,
-- nhưng phần sớm không cộng dồn: bắn sớm mãi vẫn chỉ được đúng nhịp súng. Trả về (được bắn, `due` mới).
function CombatMath.shotDue(due: number, now: number, interval: number, tolerance: number): (boolean, number)
	if now < due - interval * (1 - tolerance) then
		return false, due
	end
	return true, math.max(due, now) + interval
end

-- Độ tản tăng sau một phát, có trần.
function CombatMath.addBloom(gun: Types.GunDef, bloom: number): number
	return math.min(gun.bloomMax, bloom + gun.bloomPerShot)
end

-- Độ tản hồi theo thời gian.
function CombatMath.recoverBloom(gun: Types.GunDef, bloom: number, dt: number): number
	return math.max(0, bloom - gun.bloomRecover * dt)
end

-- Lệch một hướng trong nón `angle` độ. `u`, `v` là hai số ngẫu nhiên trong [0, 1).
-- Trả về (yaw, pitch) theo radian để cộng vào hướng bắn.
function CombatMath.coneOffset(angle: number, u: number, v: number): (number, number)
	local radius = math.rad(angle) * math.sqrt(u)
	local theta = v * 2 * math.pi
	return radius * math.cos(theta), radius * math.sin(theta)
end

-- Sáu nhóm súng (D-022, phiếu GĐ1.3) -----------------------------------------------------------------

-- Giảm sát thương theo khoảng cách (D-022; D-051 G6): đủ sát thương tới `start` stud, giảm đều tới
-- `minMul` ở `stop` stud, xa hơn giữ `minMul`. Khoảng cách không đổi việc xuyên hay chặn của giáp.
export type Falloff = Types.Falloff

-- Hệ số sát thương ở khoảng cách `distance` (stud). Không có bảng giảm thì không giảm.
function CombatMath.falloff(distance: number, falloff: Falloff?): number
	if falloff == nil or distance <= falloff.start then
		return 1
	end
	if distance >= falloff.stop or falloff.stop <= falloff.start then
		return falloff.minMul
	end
	local t = (distance - falloff.start) / (falloff.stop - falloff.start)
	return 1 + (falloff.minMul - 1) * t
end

-- Chế độ bắn (D-022): một phát mỗi lần bấm, liên thanh khi giữ, hoặc loạt vài viên mỗi lần bấm.
export type FireMode = Types.FireMode

-- Chế độ kế tiếp khi bấm nút đổi chế độ bắn. Khẩu chỉ có một chế độ thì giữ nguyên.
-- `current` không nằm trong danh sách (hoặc nil) thì về chế độ đầu tiên.
function CombatMath.nextFireMode(modes: { FireMode }, current: FireMode?): FireMode?
	if #modes == 0 then
		return nil
	end
	local index = if current then table.find(modes, current) else nil
	if index == nil then
		return modes[1]
	end
	return modes[index % #modes + 1]
end

-- Số viên bắn ra cho một lần bấm cò. Liên thanh: bắn tới khi nhả cò (math.huge).
function CombatMath.shotsPerPull(mode: FireMode, burstCount: number?): number
	if mode == "auto" then
		return math.huge
	elseif mode == "burst" then
		return math.max(1, burstCount or 3)
	end
	return 1
end

-- Thời gian cầm súng lên (D-022): đổi từ món khác sang súng thì chờ `drawTime` giây mới bắn được.
-- Trả về lúc cầm xong theo đồng hồ `now`.
function CombatMath.drawEnds(now: number, drawTime: number?): number
	return now + math.max(0, drawTime or 0)
end

-- Đã cầm súng lên xong chưa.
function CombatMath.drawn(now: number, drawEnds: number?): boolean
	return drawEnds == nil or now >= drawEnds
end

-- Một món đạn có thể chọn cho khẩu đang cầm.
export type AmmoOption = {
	id: string,
	tier: number,
}

-- Xếp các món đạn theo cấp tăng dần (cùng cấp thì theo id) để nút đổi cấp đạn đi một vòng cố định.
function CombatMath.sortAmmo(options: { AmmoOption }): { AmmoOption }
	local sorted = table.clone(options)
	table.sort(sorted, function(a, b)
		if a.tier ~= b.tier then
			return a.tier < b.tier
		end
		return a.id < b.id
	end)
	return sorted
end

-- Món đạn kế tiếp khi bấm nút đổi cấp đạn (D-020, D-054): cấp cao hơn kế tiếp, hết thì quay về cấp thấp nhất.
-- `current` không còn trong danh sách (hoặc nil) thì chọn cấp thấp nhất. Danh sách trống thì nil.
function CombatMath.nextAmmo(options: { AmmoOption }, current: string?): string?
	local sorted = CombatMath.sortAmmo(options)
	if #sorted == 0 then
		return nil
	end
	for index, option in sorted do
		if option.id == current then
			return sorted[index % #sorted + 1].id
		end
	end
	return sorted[1].id
end

-- Các món đạn chọn được cho một khẩu (D-020): mỗi món đạn cùng loại đạn đang có trong `stacks` (đồ mang theo:
-- ô balo và ngăn dùng nhanh, `Inventory.carried`), cộng món đang nằm trong băng (dù túi đã hết món đó).
-- Mỗi món một lần.
function CombatMath.ammoOptions(
	stacks: { [number]: Types.Stack },
	defs: { [string]: Types.ItemDef },
	ammoType: string,
	magAmmo: string?,
	mag: number?
): { AmmoOption }
	local seen: { [string]: boolean } = {}
	local options: { AmmoOption } = {}
	local function add(id: string)
		local def = defs[id]
		if seen[id] or def == nil or def.kind ~= "ammo" or def.ammoType ~= ammoType then
			return
		end
		seen[id] = true
		table.insert(options, { id = id, tier = def.rank or 1 })
	end
	for _, stack in stacks do
		add(stack.id)
	end
	if magAmmo and (mag or 0) > 0 then
		add(magAmmo)
	end
	return CombatMath.sortAmmo(options)
end

-- Món đạn có đúng cấp `tier` (kéo nút thay đạn trên điện thoại chọn thẳng một cấp). Không có thì nil.
function CombatMath.pickTier(options: { AmmoOption }, tier: number): string?
	for _, option in CombatMath.sortAmmo(options) do
		if option.tier == tier then
			return option.id
		end
	end
	return nil
end

-- Kế hoạch một lần thay đạn (D-020, D-054: thay đạn nạp đúng cấp đang chọn).
--   `mag`, `magAmmo`: số viên và món đạn đang nằm trong băng. `pick`: món đạn người chơi đã chọn (nil = chưa chọn).
--   `fallback`: món đạn cùng loại còn trong balo (Inventory.pickAmmo). `countOf(id)`: số viên của món đó trong balo.
-- Trả về nil khi không cần hay không thể thay; hoặc { ammo = món sẽ nạp, unload = số viên cũ trả về balo,
-- load = số viên lấy từ balo }. Băng còn đạn cấp khác cấp đang chọn thì trả hết đạn cũ rồi nạp đầy cấp mới.
export type ReloadPlan = {
	ammo: string,
	unload: number,
	load: number,
}

-- Món đạn mà lần thay tới sẽ nạp (cùng tham số như reloadPlan): món đã chọn nếu balo còn, không thì món đang
-- trong băng nếu balo còn, không thì `fallback`. nil khi balo hết đạn cùng loại. Ô vũ khí ghi số viên còn lại
-- theo món này (bản vẽ GĐ1.6-4a khung 5).
function CombatMath.nextLoad(
	mag: number,
	magAmmo: string?,
	pick: string?,
	fallback: string?,
	countOf: (string) -> number
): string?
	local loaded = if mag > 0 then magAmmo else nil
	if pick and countOf(pick) > 0 then
		return pick
	elseif loaded and countOf(loaded) > 0 then
		return loaded
	elseif fallback and countOf(fallback) > 0 then
		-- Chưa chọn cấp, hoặc cấp đã chọn và cấp trong băng đều hết: nạp món đạn cùng loại còn trong balo.
		return fallback
	end
	return nil
end

function CombatMath.reloadPlan(
	magazine: number,
	mag: number,
	magAmmo: string?,
	pick: string?,
	fallback: string?,
	countOf: (string) -> number
): ReloadPlan?
	local loaded = if mag > 0 then magAmmo else nil
	local target = CombatMath.nextLoad(mag, magAmmo, pick, fallback, countOf)
	if target == nil then
		return nil
	end
	local swap = loaded ~= nil and loaded ~= target
	local unload = if swap then mag else 0
	local space = magazine - (mag - unload)
	local load = math.min(space, countOf(target))
	if load <= 0 then
		return nil
	end
	return { ammo = target, unload = unload, load = load }
end

-- Một đòn có được làm mất máu không. `place`: vai của place ("base" | "raid"); `self`: nguồn đòn là chính mục tiêu;
-- `sourceSide`, `targetSide`: phe ("player" | "enemy" | "dummy"), nil khi không rõ.
--   * Ở căn cứ không ai làm hại ai (D-089), kể cả người chơi bắn nhau trong khu tập bắn.
--   * Không tự làm hại mình; kẻ địch không làm hại nhau (chặng A, chừa khung).
function CombatMath.canDamage(place: string?, self: boolean, sourceSide: string?, targetSide: string?): boolean
	if self or place == "base" then
		return false
	end
	-- PvE (GĐ3.5, D-023, D-051): người chơi không gây sát thương cho nhau; mọi người trong một server trận PvE là một
	-- tổ đội. PvP (GĐ7) sẽ thêm chế độ trận vào đây.
	if sourceSide == "player" and targetSide == "player" then
		return false
	end
	return not (sourceSide == "enemy" and targetSide == "enemy")
end

-- Sát thương còn lại của viên đạn sau khi đã xuyên qua `pierced` mục tiêu (đặc tính xuyên nhiều mục tiêu).
function CombatMath.pierceDamage(base: number, pierced: number, mulPerTarget: number): number
	return base * mulPerTarget ^ math.max(0, pierced)
end

return CombatMath
