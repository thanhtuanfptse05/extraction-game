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

-- Độ lệch hiện tại (độ): theo tư thế, cộng độ tản do bắn liên tục. `aim` từ 0 (bắn hông) tới 1 (đã nâng ngắm xong):
-- ngắm xong thì lấy spread.aim và chỉ tính `aimBloomMul` phần độ tản; đang nâng thì ở giữa hai số.
function CombatMath.spread(gun: Types.GunDef, posture: string, aim: number, bloom: number, aimBloomMul: number): number
	local base = if posture == "sprint"
		then gun.spread.sprint
		elseif posture == "walk" then gun.spread.walk
		else gun.spread.stand
	local hip = base + bloom
	local aimed = gun.spread.aim
	if aimed == nil or aim <= 0 then
		return hip
	end
	return hip + (aimed + bloom * aimBloomMul - hip) * math.min(1, aim)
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
-- Súng bắn dày hơn 10 phát mỗi giây: máy 30 khung hình một giây gửi lúc thưa lúc dày, nên cho bù phần tới muộn, tối đa
-- FRAME_SLACK trừ một nhịp; tính trung bình vẫn không quá nhịp súng.
local FRAME_SLACK = 0.1
function CombatMath.shotDue(due: number, now: number, interval: number, tolerance: number): (boolean, number)
	if now < due - interval * (1 - tolerance) then
		return false, due
	end
	return true, math.max(due, now - math.max(0, FRAME_SLACK - interval)) + interval
end

-- Máy người chơi không bù thời gian trước lần bóp cò mới hoặc trong lúc giơ súng.
-- Khi giữ cò, dùng giới hạn bù của máy chủ nhưng không bắn sớm vì độ trễ mạng.
function CombatMath.clientShotDue(due: number, now: number, interval: number, first: boolean): (boolean, number)
	return CombatMath.shotDue(if first then math.max(due, now) else due, now, interval, 1)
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

-- Như coneOffset nhưng nón bầu dục: `angleX` độ ngang, `angleY` độ dọc.
function CombatMath.ovalOffset(angleX: number, angleY: number, u: number, v: number): (number, number)
	local yaw, pitch = CombatMath.coneOffset(1, u, v)
	return yaw * angleX, pitch * angleY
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

-- Phát mỗi phút của khẩu súng ở một chế độ bắn (SPAS-12 bơm tay chậm hơn).
function CombatMath.rpmOf(gun: Types.GunDef, mode: FireMode): number
	local own = if gun.modeRpm then gun.modeRpm[mode] else nil
	return own or gun.rpm
end

-- Độ giật dọc và ngang (độ) của một phát: liên thanh một cỡ, từng phát và từng loạt một cỡ.
function CombatMath.recoil(gun: Types.GunDef, mode: FireMode): (number, number)
	if mode == "auto" then
		return gun.recoilPitch, gun.recoilYaw
	end
	return gun.recoilPitchSemi or gun.recoilPitch, gun.recoilYawSemi or gun.recoilYaw
end

-- Một lần bóp cò tốn mấy viên trong băng: bắn cả hai nòng thì hai viên, còn một viên thì bắn như từng phát.
-- `mag` nil (khu tập bắn, không tính đạn) thì coi như đủ đạn.
function CombatMath.roundsPerShot(mode: FireMode, mag: number?): number
	return if mode == "both" and (mag or 2) >= 2 then 2 else 1
end

-- Khẩu súng cho một phát nổ `rounds` viên cùng lúc (cả hai nòng): gấp bấy nhiêu viên chì, mỗi viên chì nhân `mul`.
function CombatMath.volley(gun: Types.GunDef, rounds: number, mul: number): Types.GunDef
	if rounds <= 1 then
		return gun
	end
	local out = table.clone(gun)
	out.pellets = (gun.pellets or 1) * rounds
	out.damage = gun.damage * mul
	return out
end

-- Bao nhiêu giây một lần thay đạn: nạp từng viên thì theo số viên sẽ nạp, cộng phần mở đầu.
function CombatMath.reloadSeconds(gun: Types.GunDef, load: number, open: number): number
	return if gun.reloadPerShell then open + gun.reloadTime * math.max(1, load) else gun.reloadTime
end

-- Độ tỏa ngang và dọc của chùm chì (độ).
function CombatMath.pelletCone(gun: Types.GunDef): (number, number)
	local base = gun.pelletSpread or 0
	return gun.pelletSpreadX or base, gun.pelletSpreadY or base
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
-- `sourceFaction`, `targetFaction`: phe con của kẻ địch ("soldier" | "monster", GĐ5.1 CX-024): hai phe khác nhau
-- được đánh nhau hạn chế theo D-008; cùng phe hoặc không ghi phe con thì không làm hại nhau.
-- `raidMode`: "pve" | "pvp" (thiếu coi như "pve"). `sameSquad`: hai người chơi cùng tổ đội (CX-026: tắt hẳn bắn nhầm đồng đội).
function CombatMath.canDamage(
	place: string?,
	self: boolean,
	sourceSide: string?,
	targetSide: string?,
	sourceFaction: string?,
	targetFaction: string?,
	raidMode: string?,
	sameSquad: boolean?
): boolean
	if self or place == "base" then
		return false
	end
	if sourceSide == "player" and targetSide == "player" then
		if raidMode ~= "pvp" then
			return false
		end
		return sameSquad ~= true
	end
	if sourceSide == "enemy" and targetSide == "enemy" then
		return sourceFaction ~= nil and targetFaction ~= nil and sourceFaction ~= targetFaction
	end
	return true
end

-- Sát thương còn lại của viên đạn sau khi đã xuyên qua `pierced` mục tiêu (đặc tính xuyên nhiều mục tiêu).
function CombatMath.pierceDamage(base: number, pierced: number, mulPerTarget: number): number
	return base * mulPerTarget ^ math.max(0, pierced)
end

return CombatMath
