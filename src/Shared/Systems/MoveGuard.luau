--!strict
-- Trạm soát di chuyển ở server (D-219, phiếu GĐ0.8 phần D). Logic thuần, test bằng Lune.
-- Server đo quãng đường ngang của một người chơi theo nhịp, so với tốc độ cao nhất luật cho phép lúc đó, và giữ một
-- thanh thể lực riêng: thấy chạy nhanh thì trừ như máy người chơi trừ, còn lại thì hồi. Hai kiểu vượt:
--   * "speed": đi nhanh hơn tốc độ chạy nhanh cho phép (đã nới `slack`);
--   * "stamina": vẫn chạy nhanh khi thanh của server đã cạn và chưa hồi tới mức chạy lại.
-- Thanh của server là CẬN TRÊN của thanh thật trên máy người chơi, không phải bản chép: phần chạy nhanh của một lần đo
-- lấy mức thấp nhất giải thích được quãng đường, phần còn lại hồi theo nghiệm đúng của tốc độ hồi. Tốc độ hồi tăng
-- theo thể lực, nên thanh của server đã không thấp hơn thì sẽ không bao giờ thấp hơn. Vì vậy người chơi đúng luật
-- không bị ghi nhầm dù chạy bao lâu (bản đầu chép y thanh của người chơi rồi dời xuống một quãng: sai số mỗi vòng cạn
-- rồi hồi cộng dồn, chạy thử 02/01/2027 bị ghi nhầm sau khoảng 35 giây giữ chạy nhanh).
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
	stamina: number, -- cận trên của thể lực trên máy người chơi, từ 0 tới tối đa
	exhausted: boolean, -- thanh của server đã cạn: máy người chơi chắc chắn cũng đã cạn và phải hồi tới resprintAt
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

local function recover(state: State, config: Stamina.Config)
	if state.exhausted and state.stamina >= config.resprintAt then
		state.exhausted = false
	end
end

-- Thể lực sau khi chỉ hồi `dt` giây, CHƯA chặn ở mức tối đa. Tốc độ hồi (Stamina.regenRate) tăng đều theo thể lực,
-- nên đây là nghiệm đúng của phép hồi liên tục; máy người chơi cộng từng khung hình nên không bao giờ hồi nhanh hơn.
local function grown(value: number, dt: number, config: Stamina.Config): number
	local empty = Stamina.regenRate(0, config)
	local slope = (Stamina.regenRate(config.max, config) - empty) / config.max
	if math.abs(slope) < 1e-9 then
		return value + empty * dt
	end
	return (value + empty / slope) * math.exp(slope * dt) - empty / slope
end

-- Một quãng `dt` giây có `share` phần chạy nhanh. Cận trên của mọi cách xen kẽ chạy và nghỉ trong quãng đó: hồi hết
-- phần nghỉ trước (chưa chặn trần), trừ phần chạy sau, rồi mới chặn ở mức tối đa.
local function advance(state: State, dt: number, share: number, cost: number, config: Stamina.Config)
	if dt <= 0 then
		return
	end
	local value = grown(state.stamina, dt * (1 - share), config) - cost * dt * share
	state.stamina = math.clamp(value, 0, config.max)
end

local function regen(state: State, dt: number, config: Stamina.Config)
	advance(state, dt, 0, 0, config)
	recover(state, config)
end

-- Đồ hồi thể lực.
function MoveGuard.addStamina(state: State, amount: number, config: Stamina.Config)
	state.stamina = math.min(config.max, state.stamina + amount)
	recover(state, config)
end

-- Một cú lăn server đã nhận: trừ giá của cú lăn. Lăn không làm cạn (máy người chơi cũng vậy).
function MoveGuard.spend(state: State, cost: number)
	state.stamina = math.max(0, state.stamina - cost)
end

-- Thanh của server còn cho chạy nhanh không. Đã cạn thì phải hồi tới resprintAt, được thiếu `staminaSlack` điểm
-- (nhịp đo thô, mạng đến sớm muộn).
function MoveGuard.canSprint(state: State, config: Stamina.Config, guard: Config): boolean
	if state.exhausted then
		return state.stamina + guard.staminaSlack >= config.resprintAt
	end
	return true
end

-- Phần thời gian ít nhất của một lần đo mà nhân vật phải chạy nhanh mới đi được với tốc độ `speed`, coi như phần còn
-- lại đi bộ ở tốc độ đi cao nhất đã nới. 0 là không cần chạy nhanh, 1 là chạy nhanh suốt.
function MoveGuard.sprintShare(speed: number, walkLimit: number, sprintLimit: number, guard: Config): number
	local walkCap = walkLimit * (1 + guard.slack)
	local span = sprintLimit - walkCap
	if speed <= walkCap then
		return 0
	end
	return if span > 0 then math.clamp((speed - walkCap) / span, 0, 1) else 1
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
		regen(state, math.max(0, dt), sample.stamina)
		state.good = sample.at
		return verdict("skip", 0, 0, false)
	end

	local dx, dz = sample.at.x - last.x, sample.at.z - last.z
	local speed = math.sqrt(dx * dx + dz * dz) / dt
	local rollSpeed = sample.rollSpeed
	local top = if rollSpeed then math.max(sample.sprintLimit, rollSpeed) else sample.sprintLimit
	local share = MoveGuard.sprintShare(speed, sample.walkLimit, sample.sprintLimit, guard)
	local out: Verdict
	if speed > top * (1 + guard.slack) then
		out = verdict("speed", speed, if top > 0 then speed / top else math.huge, false)
	elseif rollSpeed ~= nil or share <= 0 then
		-- Đi bộ, đứng yên hoặc đang lăn (máy người chơi cũng không tính chạy nhanh lúc lăn): hồi.
		regen(state, dt, sample.stamina)
		out = verdict("ok", speed, 0, false)
	elseif MoveGuard.canSprint(state, sample.stamina, guard) then
		-- Chạy nhanh ít nhất `share` của lần đo; phần còn lại hồi.
		state.exhausted = false
		advance(state, dt, share, sample.sprintCost, sample.stamina)
		if state.stamina <= 0 then
			state.exhausted = true
		end
		out = verdict("ok", speed, 0, true)
	else
		-- Chạy nhanh khi thanh của server chưa cho. Phần không chạy nhanh của lần đo vẫn được hồi, để một lần đo nhiễu
		-- không làm người chơi đúng luật mất phần hồi của mình.
		advance(state, dt, share, 0, sample.stamina)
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
