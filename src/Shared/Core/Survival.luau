--!strict
-- Logic thuần của đói và khát (phiếu A8). Test bằng Lune.
--   * Hai thanh giảm đều theo thời gian.
--   * Một thanh cạn: thể lực tốn gấp đôi. Cả hai cạn: mất máu dần.
--   * Đồ ăn hồi đói, khát; không vượt tối đa.

export type State = { hunger: number, thirst: number }

export type Config = {
	max: number,
	hungerEmptyAfter: number,
	thirstEmptyAfter: number,
	emptyStaminaMul: number,
	starveDamagePerSecond: number,
	drainTestMul: number,
}

-- "ok": không thanh nào cạn; "hungry"/"thirsty": một thanh cạn; "starving": cả hai cạn.
export type Status = "ok" | "hungry" | "thirsty" | "starving"

local Survival = {}

function Survival.new(config: Config): State
	return { hunger = config.max, thirst = config.max }
end

-- Một nhịp thời gian. Trả về số máu phải trừ trong nhịp này (0 khi chưa cạn cả hai).
function Survival.step(state: State, dt: number, config: Config): number
	local mul = config.drainTestMul
	state.hunger = math.max(0, state.hunger - config.max / config.hungerEmptyAfter * dt * mul)
	state.thirst = math.max(0, state.thirst - config.max / config.thirstEmptyAfter * dt * mul)
	if state.hunger <= 0 and state.thirst <= 0 then
		return config.starveDamagePerSecond * dt
	end
	return 0
end

function Survival.restore(state: State, hunger: number, thirst: number, config: Config)
	state.hunger = math.clamp(state.hunger + hunger, 0, config.max)
	state.thirst = math.clamp(state.thirst + thirst, 0, config.max)
end

function Survival.status(hunger: number, thirst: number): Status
	local hungry, thirsty = hunger <= 0, thirst <= 0
	if hungry and thirsty then
		return "starving"
	elseif hungry then
		return "hungry"
	elseif thirsty then
		return "thirsty"
	end
	return "ok"
end

-- Hệ số thể lực: có ít nhất một thanh cạn thì tốn gấp `emptyStaminaMul`.
function Survival.staminaMul(hunger: number, thirst: number, config: Config): number
	if hunger <= 0 or thirst <= 0 then
		return config.emptyStaminaMul
	end
	return 1
end

return Survival
