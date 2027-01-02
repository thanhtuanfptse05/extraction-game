--!strict
-- Logic thuần cho cơ chế chiến thuật kẻ địch GĐ5.1 (CX-024):
--   * Trạng thái dấu trên đầu (? / !) và thanh máu sau khi trúng đòn (D-025).
--   * Ưu tiên chọn mục tiêu & tương tác Lính–Quái hạn chế (D-008: đang đánh nhau thì đánh xong, vòng sau ưu tiên người chơi).
--   * Chia vai động nhóm Lính (nấp áp chế vs bọc sườn 45°–75° khi >= 2 lính) và tọa độ bọc sườn / tìm vật nấp.
--   * Phản ứng với đồ ném: khói che tầm nhìn (segment–sphere), né vùng lửa, tản chạy tránh lựu đạn nổ.
--   * Nhịp lao húc thẳng của Heo bọc giáp và tầng XP thưởng (mọi số đều TẠM).

local Fsm = require("../Core/Fsm")

export type AlertState = "idle" | "suspicious" | "alerted"
export type SquadRole = "cover" | "flank"

export type TargetCandidate = {
	id: any,
	dist: number,
	isPlayer: boolean,
}

local EnemyTactics = {}

-- Chế độ AI của một con địch: đứng hoặc đi tuần, đi xem tiếng động, giao chiến, đi về chỗ. Đang giao chiến thì
-- chỉ thôi bằng cách đi về chỗ: không bỏ ngang sang đi xem tiếng động hay đứng yên.
EnemyTactics.modes = Fsm.define({
	name = "EnemyMode",
	initial = "idle",
	transitions = {
		idle = { "investigate", "combat", "return" },
		investigate = { "idle", "combat", "return" },
		combat = { "return" },
		["return"] = { "idle", "investigate", "combat" },
	},
})

-- Chuyển chế độ AI sang trạng thái dấu trên đầu: nhìn thấy/giao chiến = ! ("alerted"),
-- nghe tiếng/tìm vị trí cuối = ? ("suspicious"), nhàn/quay về = "idle".
function EnemyTactics.alertOf(mode: string): AlertState
	if mode == "combat" then
		return "alerted"
	elseif mode == "investigate" then
		return "suspicious"
	end
	return "idle"
end

-- Thanh máu địch chỉ hiện trong `duration` giây sau khi trúng đòn (D-025).
function EnemyTactics.showHealthBar(now: number, lastHit: number?, duration: number): boolean
	if lastHit == nil or duration <= 0 then
		return false
	end
	local age = now - lastHit
	return age >= 0 and age <= duration
end

-- Luật Lính–Quái (CX-024): nếu đang giao chiến với một mục tiêu phe địch khác còn sống & còn theo dấu,
-- đánh xong mục tiêu đó trước; chỉ khi chọn mục tiêu mới mới ưu tiên người chơi.
function EnemyTactics.shouldFinishCurrentDuel(
	hasCurrentTarget: boolean,
	currentAlive: boolean,
	currentIsOpposingFaction: boolean,
	stillTracked: boolean
): boolean
	return hasCurrentTarget and currentAlive and currentIsOpposingFaction and stillTracked
end

-- Chọn mục tiêu tốt nhất: luôn ưu tiên người chơi gần nhất; chỉ chọn phe địch khác trong `factionAggroRange`
-- khi không thấy người chơi nào.
function EnemyTactics.pickTarget(candidates: { TargetCandidate }, factionAggroRange: number): TargetCandidate?
	local bestPlayer: TargetCandidate? = nil
	local bestFaction: TargetCandidate? = nil
	for _, cand in candidates do
		if cand.isPlayer then
			if bestPlayer == nil or cand.dist < bestPlayer.dist then
				bestPlayer = cand
			end
		elseif cand.dist <= factionAggroRange then
			if bestFaction == nil or cand.dist < bestFaction.dist then
				bestFaction = cand
			end
		end
	end
	return bestPlayer or bestFaction
end

-- Chia vai động cho nhóm Lính khi có từ 2 lính trở lên giao chiến:
-- 1–2 lính nấp/áp chế, 1 lính (ưu tiên Trinh sát) vòng bọc sườn.
function EnemyTactics.assignSquadRole(enemyRole: string?, squadSize: number, currentFlankers: number): SquadRole
	if squadSize < 2 then
		return "cover"
	end
	local maxFlankers = math.max(1, math.floor(squadSize / 3))
	if currentFlankers >= maxFlankers then
		return "cover"
	end
	if enemyRole == "scout" then
		return "flank"
	end
	if enemyRole == "heavy" then
		return "cover"
	end
	return "flank"
end

-- Tọa độ bọc sườn 45°–75° quanh mục tiêu (mặt phẳng ngang XZ).
-- `sideSign`: -1 (trái) hoặc +1 (phải); `angleDeg`: góc vòng (45..75); `standOff`: cự ly giữ khoảng cách.
function EnemyTactics.flankPoint(
	enemyX: number,
	enemyZ: number,
	targetX: number,
	targetZ: number,
	sideSign: number,
	angleDeg: number,
	standOff: number
): (number, number)
	local dx = enemyX - targetX
	local dz = enemyZ - targetZ
	local len = math.sqrt(dx * dx + dz * dz)
	local baseAngle = if len > 0.01 then math.atan2(dz, dx) else 0
	local sign = if sideSign < 0 then -1 else 1
	local clampedDeg = math.clamp(angleDeg, 45, 75)
	local rot = baseAngle + sign * math.rad(clampedDeg)
	return targetX + math.cos(rot) * standOff, targetZ + math.sin(rot) * standOff
end

-- Điểm ứng viên tìm vật nấp cách lính `radius` stud theo góc `angleOffsetDeg` so với hướng tới mục tiêu.
function EnemyTactics.coverProbePoint(
	enemyX: number,
	enemyZ: number,
	targetX: number,
	targetZ: number,
	angleOffsetDeg: number,
	radius: number
): (number, number)
	local dx = targetX - enemyX
	local dz = targetZ - enemyZ
	local len = math.sqrt(dx * dx + dz * dz)
	local baseAngle = if len > 0.01 then math.atan2(dz, dx) else 0
	local ang = baseAngle + math.rad(angleOffsetDeg)
	return enemyX + math.cos(ang) * radius, enemyZ + math.sin(ang) * radius
end

-- Đoạn thẳng A->B có cắt hình cầu (C, r) không — dùng kiểm màn khói che tầm nhìn (N5, CX-024).
function EnemyTactics.segmentIntersectsSphere(
	ax: number,
	ay: number,
	az: number,
	bx: number,
	by: number,
	bz: number,
	cx: number,
	cy: number,
	cz: number,
	radius: number
): boolean
	if radius <= 0 then
		return false
	end
	local abx, aby, abz = bx - ax, by - ay, bz - az
	local lenSq = abx * abx + aby * aby + abz * abz
	local t = 0
	if lenSq > 1e-6 then
		t = math.clamp(((cx - ax) * abx + (cy - ay) * aby + (cz - az) * abz) / lenSq, 0, 1)
	end
	local px, py, pz = ax + abx * t, ay + aby * t, az + abz * t
	local dx, dy, dz = px - cx, py - cy, pz - cz
	return dx * dx + dy * dy + dz * dz <= radius * radius
end

-- Điểm tản chạy thoát khỏi vùng nguy hiểm (vùng lửa hoặc lựu đạn nổ rơi gần chân).
function EnemyTactics.escapePoint(
	enemyX: number,
	enemyZ: number,
	hazardX: number,
	hazardZ: number,
	safeDistance: number
): (number, number)
	local dx = enemyX - hazardX
	local dz = enemyZ - hazardZ
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 0.01 then
		return hazardX + safeDistance, hazardZ
	end
	return hazardX + (dx / len) * safeDistance, hazardZ + (dz / len) * safeDistance
end

-- Kiểm điều kiện lao húc thẳng của Heo bọc giáp (cự ly min..max và hết hồi chiêu).
function EnemyTactics.canCharge(
	dist: number,
	minRange: number,
	maxRange: number,
	now: number,
	lastCharge: number,
	cooldown: number
): boolean
	return dist >= minRange and dist <= maxRange and (now - lastCharge) >= cooldown
end

-- Điểm XP thưởng theo tầng địch (mọi con số truyền từ Config đều TẠM).
function EnemyTactics.rewardXp(tier: string?, tableXp: { normal: number, elite: number, boss: number }): number
	if tier == "boss" then
		return tableXp.boss
	elseif tier == "elite" then
		return tableXp.elite
	end
	return tableXp.normal
end

return EnemyTactics
