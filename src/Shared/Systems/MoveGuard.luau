--!strict
-- Trạm soát di chuyển ở server (D-219, phiếu GĐ0.8 phần D). Logic thuần, test bằng Lune.
-- Server đo quãng đường ngang của một người chơi theo nhịp, so với tốc độ cao nhất luật cho phép lúc đó, và giữ một
-- thanh thể lực riêng: thấy chạy nhanh thì trừ như máy người chơi trừ, còn lại thì hồi. Hai kiểu vượt:
--   * "speed": đi nhanh hơn tốc độ chạy nhanh cho phép (đã nới `slack`);
--   * "stamina": vẫn chạy nhanh khi thanh của server đã cạn quá `staminaSlack`.
-- Vượt `strikes` lần đo liên tiếp thì báo. Một lần vượt lẻ (mạng giật, bị đẩy) không báo. Tệp này không biết tới
-- nhân vật hay Roblox: bên gọi đưa tọa độ, tốc độ cho phép và giá thể lực vào.
local ConfigTypes = require("../Contracts/ConfigTypes")
local Stamina = require("../Core/Stamina")

export type Config = ConfigTypes.MoveGuardConfig

export type Point = { x: number, y: number, z: number }

export type State = {
	at: number, -- lúc đo gần nhất
	last: Point?, -- chỗ đứng ở lần đo gần nhất; nil là chưa đo lần nào (nhân vật mới)
	good: Point?, -- chỗ đứng gần nhất không vượt (chỗ kéo về khi bật `enforce`)
	-- Thanh thể lực của server. Máy người chơi có thể còn nhiều hơn server tính tới `staminaSlack` điểm (mạng đến sớm
	-- muộn, nhịp đo thô), nên cả thanh được dời xuống chừng đó: cạn ở -staminaSlack, chạy lại được từ
	-- resprintAt - staminaSlack.
	stamina: number,
	exhausted: boolean,
	strikes: number, -- số lần đo vượt liên tiếp
}

export type Sample = {
	now: number,
	at: Point,
	walkLimit: number, -- stud mỗi giây, tốc độ đi cao nhất luật cho phép lúc này
	sprintLimit: number, -- stud mỗi giây, tốc độ chạy nhanh cao nhất luật cho phép lúc này
	rollSpeed: number?, -- lần đo trùng một cú lăn server đã nhận: tốc độ của cú lăn
	moved: boolean, -- server vừa tự dời nhân vật: bỏ qua lần đo này
	sprintCost: number, -- điểm thể lực mỗi giây khi chạy nhanh, đã nhân mọi hệ số
	stamina: Stamina.Config,
}

export type Kind = "ok" | "skip" | "speed" | "stamina"

export type Verdict = {
	kind: Kind,
	speed: number, -- stud mỗi giây đo được
	over: number, -- tốc độ đo được chia cho tốc độ cho phép chưa nới (2 là nhanh gấp đôi); 0 khi không vượt
	sprinting: boolean, -- lần đo này được tính là chạy nhanh
	report: boolean, -- đủ số lần vượt liên tiếp: bên gọi ghi log và phát tin
	pull: Point?, -- có khi `report` và `enforce`: chỗ kéo nhân vật về
}

local MoveGuard = {}

function MoveGuard.new(now: number, stamina: Stamina.Config): State
	return { at = now, last = nil, good = nil, stamina = stamina.max, exhausted = false, strikes = 0 }
end

-- Nhân vật mới: thể lực đầy, chưa có chỗ đứng nào để so.
function MoveGuard.reset(state: State, now: number, stamina: Stamina.Config)
	state.at = now
	state.last = nil
	state.good = nil
	state.stamina = stamina.max
	state.exhausted = false
	state.strikes = 0
end

local function recover(state: State, config: Stamina.Config, guard: Config)
	if state.exhausted and state.stamina + guard.staminaSlack >= config.resprintAt then
		state.exhausted = false
	end
end

local function regen(state: State, dt: number, config: Stamina.Config, guard: Config)
	state.stamina = math.min(config.max, state.stamina + Stamina.regenRate(math.max(0, state.stamina), config) * dt)
	recover(state, config, guard)
end

-- Đồ hồi thể lực.
function MoveGuard.addStamina(state: State, amount: number, config: Stamina.Config, guard: Config)
	state.stamina = math.min(config.max, state.stamina + amount)
	recover(state, config, guard)
end

-- Một cú lăn server đã nhận: trừ giá của cú lăn, không xuống quá phần cho thiếu.
function MoveGuard.spend(state: State, cost: number, guard: Config)
	state.stamina = math.max(-guard.staminaSlack, state.stamina - cost)
end

-- Thanh của server còn cho chạy nhanh không, đã tính phần cho thiếu.
function MoveGuard.canSprint(state: State, guard: Config): boolean
	return not state.exhausted and state.stamina > -guard.staminaSlack
end

local function verdict(kind: Kind, speed: number, over: number, sprinting: boolean): Verdict
	return { kind = kind, speed = speed, over = over, sprinting = sprinting, report = false, pull = nil }
end

-- Một lần đo. Đổi `state` tại chỗ.
function MoveGuard.measure(state: State, sample: Sample, guard: Config): Verdict
	local dt = sample.now - state.at
	local last = state.last
	state.at = sample.now
	state.last = sample.at
	if sample.stamina.max < state.stamina then
		state.stamina = sample.stamina.max -- thuốc tăng thể lực tối đa vừa hết
	end
	if last == nil or sample.moved or dt <= 0 then
		-- Chưa có gì để so, hoặc server vừa dời: nhận chỗ mới làm mốc. Thời gian trôi vẫn được hồi thể lực.
		regen(state, math.max(0, dt), sample.stamina, guard)
		state.good = sample.at
		return verdict("skip", 0, 0, false)
	end

	local dx, dz = sample.at.x - last.x, sample.at.z - last.z
	local speed = math.sqrt(dx * dx + dz * dz) / dt
	local rollSpeed = sample.rollSpeed
	local top = if rollSpeed then math.max(sample.sprintLimit, rollSpeed) else sample.sprintLimit
	local out: Verdict
	if speed > top * (1 + guard.slack) then
		out = verdict("speed", speed, if top > 0 then speed / top else math.huge, false)
	elseif rollSpeed ~= nil or speed <= sample.walkLimit * (1 + guard.slack) then
		-- Đi bộ, đứng yên hoặc đang lăn (máy người chơi cũng không tính chạy nhanh lúc lăn): hồi.
		regen(state, dt, sample.stamina, guard)
		out = verdict("ok", speed, 0, false)
	elseif MoveGuard.canSprint(state, guard) then
		state.stamina = math.max(-guard.staminaSlack, state.stamina - sample.sprintCost * dt)
		if state.stamina <= -guard.staminaSlack then
			state.exhausted = true
		end
		out = verdict("ok", speed, 0, true)
	else
		out = verdict("stamina", speed, if sample.walkLimit > 0 then speed / sample.walkLimit else math.huge, true)
	end

	if out.kind == "ok" then
		state.strikes = 0
		state.good = sample.at
		return out
	end
	state.strikes += 1
	if state.strikes >= guard.strikes then
		state.strikes = 0
		out.report = true
		if guard.enforce then
			out.pull = state.good
		end
	end
	return out
end

-- Lần đo từ `from` tới `to` có trùng cú lăn bắt đầu lúc `rollStart`, dài `duration` giây không (nới `margin` hai đầu).
function MoveGuard.overlapsRoll(from: number, to: number, rollStart: number?, duration: number, margin: number): boolean
	if rollStart == nil then
		return false
	end
	return to >= rollStart - margin and from <= rollStart + duration + margin
end

return MoveGuard
