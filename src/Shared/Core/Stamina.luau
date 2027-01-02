--!strict
-- Logic thuần cho thể lực và mức trọng lượng (bản giao phần 1). Test bằng Lune.

local ConfigTypes = require("../Contracts/ConfigTypes")
export type Tier = ConfigTypes.WeightTier

export type Config = ConfigTypes.StaminaConfig

export type State = {
	value: number,
	exhausted: boolean, -- vừa cạn: chỉ đi bộ cho tới khi hồi đủ resprintAt
}

local Stamina = {}

-- Thông số thể lực sau khi nhân hệ số của thuốc tăng lực: trần thể lực nhân `maxMul`, hai tốc độ hồi nhân
-- `regenMul`. Client dùng để đoán trước thanh thể lực, server dùng để soát cú lăn; hai bên phải ra cùng một số.
function Stamina.buffed(config: Config, maxMul: number, regenMul: number): Config
	if maxMul == 1 and regenMul == 1 then
		return config
	end
	local out = table.clone(config)
	out.max = config.max * maxMul
	out.regenFull = config.regenFull * regenMul
	out.regenEmpty = config.regenEmpty * regenMul
	return out
end

function Stamina.new(config: Config): State
	return { value = config.max, exhausted = false }
end

-- Mức trọng lượng theo phần trăm sức mang. Trả về chỉ số và mức.
function Stamina.tierFor(weight: number, capacity: number, tiers: { Tier }): (number, Tier)
	local fraction = if capacity > 0 then weight / capacity else math.huge
	for index, tier in tiers do
		if fraction < tier.below then
			return index, tier
		end
	end
	return #tiers, tiers[#tiers]
end

function Stamina.canSprint(state: State): boolean
	return not state.exhausted and state.value > 0
end

-- Tốc độ hồi mỗi giây: càng ít thể lực càng hồi chậm, đổi dần từ regenEmpty (cạn) tới regenFull (đầy).
function Stamina.regenRate(value: number, config: Config): number
	local fraction = math.clamp(value / config.max, 0, 1)
	return config.regenEmpty + (config.regenFull - config.regenEmpty) * fraction
end

-- Một bước thời gian. Chạy nhanh thì tốn (nhân hệ số trọng lượng); còn lại thì hồi, kể cả lúc đi bộ.
function Stamina.step(state: State, dt: number, sprinting: boolean, sprintCost: number, costMul: number, config: Config)
	if sprinting and Stamina.canSprint(state) then
		state.value -= sprintCost * costMul * dt
		if state.value <= 0 then
			state.value = 0
			state.exhausted = true
		end
		return
	end
	state.value = math.min(config.max, state.value + Stamina.regenRate(state.value, config) * dt)
	if state.exhausted and state.value >= config.resprintAt then
		state.exhausted = false
	end
end

-- Thời gian chờ giữa hai lần lăn (D-032, phiếu GĐ1.5): còn bao nhiêu giây nữa mới lăn lại được.
-- Tính từ lúc bắt đầu lần lăn trước: hết `duration` giây lăn rồi chờ thêm `cooldown` giây. 0 là lăn được.
function Stamina.rollReadyIn(now: number, lastRoll: number, duration: number, cooldown: number): number
	return math.max(0, lastRoll + duration + cooldown - now)
end

-- Phần đã hồi của thời gian chờ, 0..1 (1 là lăn được), cho chỉ báo trên HUD.
function Stamina.rollReadyFraction(now: number, lastRoll: number, duration: number, cooldown: number): number
	local total = duration + cooldown
	if total <= 0 then
		return 1
	end
	return 1 - Stamina.rollReadyIn(now, lastRoll, duration, cooldown) / total
end

-- Thử trừ thể lực cho một lần lăn. Không đủ, hoặc đang cạn, thì không lăn.
-- Hệ số thể lực tốn ở place `role` ("base", "raid"); ở căn cứ chạy nhanh và lăn không tốn (Config/Movement).
function Stamina.placeCostMul(role: string, byPlace: { [string]: number }): number
	return byPlace[role] or 1
end

function Stamina.tryRoll(state: State, rollCost: number, costMul: number): boolean
	local cost = rollCost * costMul
	if state.exhausted or state.value < cost then
		return false
	end
	state.value -= cost
	return true
end

return Stamina
