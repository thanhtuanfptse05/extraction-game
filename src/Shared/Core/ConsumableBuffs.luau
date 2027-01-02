--!strict
-- Logic thuần cho 9 Ống tiêm tăng sức (TS1–TS9), Buff tăng lực (-30% thể lực 30s) & Trạng thái Mệt (D-112, CX-027).
-- Test bằng Lune.

local Config = require("../Config/Consumables")

export type ActiveStim = {
	spec: Config.StimSpec,
	endsAt: number,
}

export type State = {
	stims: { [string]: ActiveStim }, -- khóa là id ống (mỗi nhóm có thể giữ nhiều bậc nếu còn giờ, chỉ lấy bậc cao nhất)
	hadActiveStim: boolean, -- đánh dấu từng có ít nhất 1 ống TS chạy để kích hoạt Mệt khi hết sạch
	fatigueEndsAt: number, -- 0 = không mệt
	energyTonicEndsAt: number, -- 0 = không có buff -30% thể lực của CT5/CT9/NU6/NU7
}

export type Effects = {
	capacityMul: number,
	staminaMaxMul: number,
	staminaRegenMul: number,
	staminaCostMul: number,
	spreadMul: number,
	reloadMul: number,
	regenPerSec: number,
	painGuard: boolean,
	clotting: boolean,
	fatigued: boolean,
}

local ConsumableBuffs = {}

function ConsumableBuffs.new(): State
	return {
		stims = {},
		hadActiveStim = false,
		fatigueEndsAt = 0,
		energyTonicEndsAt = 0,
	}
end

-- Kích hoạt 1 ống tăng sức TS1–TS9:
--   * Cùng ống: làm mới đồng hồ từ đầu.
--   * Xóa ngay trạng thái Mệt nếu đang Mệt (CX-027 A5).
function ConsumableBuffs.applyStim(state: State, spec: Config.StimSpec, now: number)
	state.stims[spec.id] = {
		spec = spec,
		endsAt = now + spec.duration,
	}
	state.hadActiveStim = true
	state.fatigueEndsAt = 0
end

-- Kích hoạt buff tăng lực của CT5/CT9/NU6/NU7: chỉ làm mới 30s, không cộng dồn, không gây Mệt (CX-027 A5).
function ConsumableBuffs.applyEnergyTonic(state: State, now: number, duration: number?)
	local dur = duration or Config.energyTonic.duration
	state.energyTonicEndsAt = math.max(state.energyTonicEndsAt, now + dur)
end

-- Xóa sạch mọi buff khi chết hoặc rời trận (KHÔNG gọi khi gục theo CX-027 A3).
function ConsumableBuffs.clearAll(state: State)
	table.clear(state.stims)
	state.hadActiveStim = false
	state.fatigueEndsAt = 0
	state.energyTonicEndsAt = 0
end

-- Cập nhật hết hạn: khi vừa chuyển từ có ống TS sang không còn ống nào chạy -> bật Mệt 60s (D-112).
function ConsumableBuffs.step(state: State, now: number)
	local activeCount = 0
	for id, entry in state.stims do
		if now >= entry.endsAt then
			state.stims[id] = nil
		else
			activeCount += 1
		end
	end
	if state.hadActiveStim and activeCount == 0 then
		state.hadActiveStim = false
		state.fatigueEndsAt = now + Config.fatigue.duration
	end
	if state.fatigueEndsAt > 0 and now >= state.fatigueEndsAt then
		state.fatigueEndsAt = 0
	end
	if state.energyTonicEndsAt > 0 and now >= state.energyTonicEndsAt then
		state.energyTonicEndsAt = 0
	end
end

-- Tổng hợp toàn bộ hệ số hiện tại: khác nhóm cộng dồn, cùng nhóm lấy ống bậc cao nhất còn giờ (D-112).
function ConsumableBuffs.compute(state: State, now: number): Effects
	ConsumableBuffs.step(state, now)

	local bestByGroup: { [string]: Config.StimSpec } = {}
	for _, entry in state.stims do
		local g = entry.spec.group
		local prev = bestByGroup[g]
		if prev == nil or entry.spec.tier > prev.tier then
			bestByGroup[g] = entry.spec
		end
	end

	local fatigued = state.fatigueEndsAt > now
	local out: Effects = {
		capacityMul = 1,
		staminaMaxMul = 1,
		staminaRegenMul = if fatigued then Config.fatigue.regenMul else 1,
		staminaCostMul = if state.energyTonicEndsAt > now then Config.energyTonic.costMul else 1,
		spreadMul = 1,
		reloadMul = 1,
		regenPerSec = 0,
		painGuard = false,
		clotting = false,
		fatigued = fatigued,
	}

	for _, spec in bestByGroup do
		if spec.capacityMul then
			out.capacityMul *= spec.capacityMul
		end
		if spec.staminaMaxMul then
			out.staminaMaxMul *= spec.staminaMaxMul
		end
		if spec.staminaRegenMul then
			out.staminaRegenMul *= spec.staminaRegenMul
		end
		if spec.spreadMul then
			out.spreadMul *= spec.spreadMul
		end
		if spec.reloadMul then
			out.reloadMul *= spec.reloadMul
		end
		if spec.regenPerSec then
			out.regenPerSec = math.max(out.regenPerSec, spec.regenPerSec)
		end
		if spec.painGuard then
			out.painGuard = true
		end
		if spec.clotting then
			out.clotting = true
		end
	end
	return out
end

return ConsumableBuffs
