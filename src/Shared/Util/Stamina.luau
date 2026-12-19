--!strict
-- Logic thuần cho thể lực và mức trọng lượng (bản giao phần 1). Test bằng Lune.

export type Tier = {
	key: string, -- khóa chuỗi tên mức
	below: number, -- mức áp dụng khi tỉ lệ trọng lượng / sức mang nhỏ hơn số này
	speed: number, -- nhân với tốc độ
	cost: number, -- nhân với thể lực tốn khi chạy nhanh và lăn
}

export type Config = {
	max: number,
	regenFull: number, -- mỗi giây khi gần đầy
	regenEmpty: number, -- mỗi giây khi cạn; ở giữa thì nội suy theo phần trăm còn lại
	resprintAt: number,
}

export type State = {
	value: number,
	exhausted: boolean, -- vừa cạn: chỉ đi bộ cho tới khi hồi đủ resprintAt
}

local Stamina = {}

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

-- Thử trừ thể lực cho một lần lăn. Không đủ, hoặc đang cạn, thì không lăn.
function Stamina.tryRoll(state: State, rollCost: number, costMul: number): boolean
	local cost = rollCost * costMul
	if state.exhausted or state.value < cost then
		return false
	end
	state.value -= cost
	return true
end

return Stamina
