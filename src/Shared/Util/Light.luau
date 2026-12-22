--!strict
-- Logic thuần của đèn pin cầm tay và mũ có đèn (Bản thiết kế hợp nhất mục 9 "Nguồn sáng", mục 11 phần 2;
-- D-014, D-020, D-057, D-083; phiếu docs/demos/GD1.5-phan-con-lai.md). Test bằng Lune.
--   * Đèn là vật phẩm có độ bền; chỉ hao khi đang bật. Hết độ bền thì tắt và không bật lại được.
--   * Bật đèn thì vùng nhìn rõ phía trước xa hơn khi trời tối.
--   * Bật đèn làm lộ vị trí: trời càng tối, kẻ địch thấy người bật đèn từ càng xa.

-- Chùm sáng và tốc độ hao của từng món đèn nằm trong dữ liệu vật phẩm (ItemDef.light của hợp đồng GĐ1.0:
-- range, brightness, angle, drain). Ở đây chỉ có luật dùng chung.
export type Config = {
	drainTestMul: number,
	revealRangeMul: number, -- trời tối hẳn: kẻ địch thấy người bật đèn xa gấp chừng này
}

local Light = {}

-- Còn độ bền thì bật được.
function Light.canTurnOn(durability: number?): boolean
	return durability ~= nil and durability > 0
end

-- Một nhịp khi đèn đang bật; `rate` là độ bền mất mỗi giây của món (ItemDef.light.drain).
-- Trả về độ bền mới và việc đèn vừa hết độ bền trong nhịp này.
function Light.drain(durability: number, dt: number, rate: number, config: Config): (number, boolean)
	if durability <= 0 then
		return 0, false
	end
	local after = math.max(0, durability - rate * config.drainTestMul * dt)
	return after, after <= 0
end

-- Phần độ bền còn lại, 0..1, cho chỉ báo đèn trên HUD.
function Light.fraction(durability: number?, max: number?): number
	if durability == nil or max == nil or max <= 0 then
		return 0
	end
	return math.clamp(durability / max, 0, 1)
end

-- Tầm vùng nhìn rõ phía trước của người chơi: đèn bật thì không ngắn hơn tầm của chùm đèn (stud).
function Light.coneRange(current: number, lightOn: boolean, beamRange: number): number
	if lightOn then
		return math.max(current, beamRange)
	end
	return current
end

-- Tầm kẻ địch thấy một người: người đó bật đèn thì xa hơn, ban ngày không đổi, tối hẳn thì gấp revealRangeMul.
function Light.detectRange(range: number, targetLightOn: boolean, darkness: number, config: Config): number
	if not targetLightOn then
		return range
	end
	local t = math.clamp(darkness, 0, 1)
	return range * (1 + (config.revealRangeMul - 1) * t)
end

return Light
