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

return CombatMath
