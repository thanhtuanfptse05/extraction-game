--!strict
-- Server tự tính thể lực còn đủ để lăn né không, để client bị sửa không lăn (né đòn) liên tục được.
-- Server không biết lúc nào người chơi chạy nhanh hay đang mang nặng, nên chỉ tính phần chắc chắn: mỗi lần lăn tốn
-- `cost`, còn lại hồi hết tốc độ. Số của server vì vậy không bao giờ thấp hơn số của người chơi thật; `slack` bù phần
-- mạng đến sớm muộn. Logic thuần, test bằng Lune.

local Stamina = require("./Stamina")

export type State = { value: number, at: number }

local RollGuard = {}

function RollGuard.new(now: number, config: Stamina.Config): State
	return { value = config.max, at = now }
end

-- Thể lực sau `dt` giây chỉ hồi (nghiệm đúng của tốc độ hồi tuyến tính trong Stamina.regenRate).
function RollGuard.regen(value: number, dt: number, config: Stamina.Config): number
	local slope = (config.regenFull - config.regenEmpty) / config.max
	local grown = if math.abs(slope) < 1e-9
		then value + config.regenEmpty * dt
		else (value + config.regenEmpty / slope) * math.exp(slope * dt) - config.regenEmpty / slope
	return math.clamp(grown, 0, config.max)
end

local function catchUp(state: State, now: number, config: Stamina.Config)
	state.value = RollGuard.regen(state.value, math.max(0, now - state.at), config)
	state.at = now
end

-- Đồ hồi thể lực.
function RollGuard.add(state: State, now: number, amount: number, config: Stamina.Config)
	catchUp(state, now, config)
	state.value = math.min(config.max, state.value + amount)
end

-- Thử một lần lăn: đủ thì trừ và trả true.
function RollGuard.try(state: State, now: number, cost: number, slack: number, config: Stamina.Config): boolean
	catchUp(state, now, config)
	if state.value + slack < cost then
		return false
	end
	state.value = math.max(0, state.value - cost)
	return true
end

return RollGuard
