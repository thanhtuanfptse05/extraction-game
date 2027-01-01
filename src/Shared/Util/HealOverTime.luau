--!strict
-- Logic thuần cho Hồi máu dần (Heal-over-Time, D-112 T4, T12, T13; CX-027 A1/A2/A3). Test bằng Lune.
--   * Nhiều món cứu thương cùng hồi: chỉ lấy tốc độ nhanh nhất, không cộng dồn tốc độ (T12).
--   * Máu vừa đầy: kết thúc ngay mọi pool HoT của đồ cứu thương (T12); riêng TS9 (ts9Rate) chạy độc lập trong Buffs.
--   * Bị gục, chết hoặc rời trận / chuyển place: gọi `clear()` xóa sạch phần máu chưa hồi (T13, CX-027).

export type Pool = {
	remaining: number,
	rate: number,
}

export type State = {
	pools: { Pool },
}

local HealOverTime = {}

function HealOverTime.new(): State
	return { pools = {} }
end

function HealOverTime.add(state: State, amount: number, rate: number)
	if amount <= 0 or rate <= 0 then
		return
	end
	table.insert(state.pools, { remaining = amount, rate = rate })
end

function HealOverTime.pending(state: State): number
	local sum = 0
	for _, p in state.pools do
		sum += p.remaining
	end
	return sum
end

function HealOverTime.clear(state: State)
	table.clear(state.pools)
end

-- Một bước thời gian `dt`: trả về lượng máu cộng thêm trong nhịp này.
-- `ts9Rate`: tốc độ hồi/giây từ Ống Tái tạo (TS9) nếu đang chạy (0 khi không có).
function HealOverTime.step(state: State, dt: number, health: number, maxHealth: number, ts9Rate: number?): number
	if dt <= 0 or health <= 0 then
		return 0
	end
	if health >= maxHealth then
		-- T12: máu đầy là tắt ngay mọi pool HoT cứu thương (TS9 vẫn tự giữ đồng hồ bên ConsumableBuffs).
		if #state.pools > 0 then
			table.clear(state.pools)
		end
		return 0
	end

	-- Tìm pool đồ cứu thương có tốc độ cao nhất
	local fastestIdx: number? = nil
	local fastestMedRate = 0
	for i, pool in state.pools do
		if pool.remaining > 0 and pool.rate > fastestMedRate then
			fastestMedRate = pool.rate
			fastestIdx = i
		end
	end

	local tsRate = if ts9Rate and ts9Rate > 0 then ts9Rate else 0
	-- CX-027 A2 & T12: không cộng dồn tốc độ, lấy tốc độ nhanh nhất giữa HoT cứu thương và TS9.
	local effectiveRate = math.max(fastestMedRate, tsRate)
	if effectiveRate <= 0 then
		return 0
	end

	local missing = maxHealth - health
	local gain = math.min(missing, effectiveRate * dt)

	-- Nếu nguồn nhanh nhất là đồ cứu thương, trừ phần đã hồi khỏi pool nhanh nhất đó.
	if fastestIdx and fastestMedRate >= tsRate then
		local pool = state.pools[fastestIdx]
		gain = math.min(gain, pool.remaining)
		pool.remaining -= gain
		if pool.remaining <= 1e-4 then
			table.remove(state.pools, fastestIdx)
		end
	end

	if health + gain >= maxHealth - 1e-4 then
		table.clear(state.pools)
	end
	return gain
end

return HealOverTime
