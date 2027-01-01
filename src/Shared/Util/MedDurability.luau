--!strict
-- Logic thuần cho thanh độ bền và thứ tự chữa trị của Đồ cứu thương (D-112 T1–T6, T14–T15; CX-027). Test bằng Lune.

local Config = require("../Config/Consumables")
local Status = require("./Status")

export type UsePlan = {
	cured: { string }, -- các vết thương được chữa ngay lập tức
	healAmount: number, -- lượng máu sẽ hồi dần (HoT)
	healRate: number, -- máu/giây
	staminaAmount: number, -- thể lực hồi ngay
	energyBuff: boolean, -- kích hoạt buff -30% thể lực chạy/lăn 30s (CT5, CT9)
	spent: number, -- độ bền tiêu tốn (0 nếu không có gì để chữa theo T14)
	remaining: number, -- độ bền còn lại sau khi dùng
	destroyed: boolean, -- true khi hết độ bền (<= 0) và món biến mất
}

export type Candidate = {
	id: string,
	value: number,
	durability: number,
	spec: Config.MedSpec,
}

local T3_ORDER = { "fracture", "heavy_wound", "pain", "bleeding" }
local T5_LOW_ORDER = { "bleeding", "fracture", "heavy_wound", "pain" }
local T5_FALLBACK_ORDER = { "bleeding", "pain", "heavy_wound", "fracture" }

local MedDurability = {}

local function costOfWound(id: string): number
	local c = Config.costs
	if id == "fracture" then
		return c.fracture
	elseif id == "heavy_wound" then
		return c.heavy_wound
	elseif id == "pain" then
		return c.pain
	elseif id == "bleeding" then
		return c.bleeding
	end
	return 0
end

local function canCure(spec: Config.MedSpec, id: string): boolean
	return table.find(spec.cures, id) ~= nil
end

-- Tính toàn bộ kế hoạch 1 lần dùng đồ cứu thương (T3, T4, T5, T6, T14).
function MedDurability.planUse(
	spec: Config.MedSpec,
	durability: number,
	health: number,
	maxHealth: number,
	pendingHeal: number,
	stamina: number,
	maxStamina: number,
	statusState: Status.State?
): UsePlan
	local dur = math.max(0, math.floor(durability))
	local present: { [string]: boolean } = {}
	local totalWoundCost = 0
	if statusState then
		for _, id in T3_ORDER do
			if Status.has(statusState, id) and canCure(spec, id) then
				present[id] = true
				totalWoundCost += costOfWound(id)
			end
		end
	end

	local missingHp = math.max(0, math.floor(maxHealth - (health + math.max(0, pendingHeal)) + 0.5))
	local wantsHeal = spec.healMax > 0 and spec.healRate > 0 and missingHp > 0
	local wantsStamina = spec.stamina > 0 and (spec.alwaysStamina == true or stamina < maxStamina * 0.5)

	local cured: { string } = {}
	local left = dur
	local healAmount = 0
	local staminaAmount = 0
	local energyBuff = false

	-- T3 (đủ độ bền cho mọi vết đang có) vs T5 (thiếu độ bền -> cầm máu trước).
	local order: { string } = if left >= totalWoundCost then T3_ORDER else T5_LOW_ORDER
	for _, id in order do
		if present[id] then
			local cost = costOfWound(id)
			if left >= cost then
				left -= cost
				table.insert(cured, id)
			end
		end
	end

	-- Hồi máu (T4, T5, T6): 1 độ bền = 1 máu, giới hạn bởi spec.healMax và phần máu còn thiếu.
	if wantsHeal and left > 0 then
		local maxByDur = math.floor(left / Config.costs.hpPerDurability)
		healAmount = math.min(spec.healMax, missingHp, maxByDur)
		left -= healAmount * Config.costs.hpPerDurability
	end

	-- Hồi thể lực (T6): tốn 15 độ bền.
	if wantsStamina and left >= Config.costs.stamina then
		left -= Config.costs.stamina
		staminaAmount = spec.stamina
		if spec.energyBuff then
			energyBuff = true
		end
	elseif spec.energyBuff and spec.alwaysStamina and left > 0 and #cured == 0 and healAmount == 0 then
		-- CT5/CT9 còn dưới 15 độ bền: vẫn dùng nốt cho lần cuối để kích hoạt buff rồi hết món.
		staminaAmount = spec.stamina
		energyBuff = true
		left = 0
	end

	-- T5 ngoại lệ: món KHÔNG hồi máu mà không đủ độ bền cho vết nào nhưng người chơi có vết chữa được ->
	-- vẫn chữa 1 vết theo ưu tiên ngược (chảy máu -> đau -> vết thương nặng -> gãy xương) và món hết luôn!
	if #cured == 0 and spec.healMax == 0 and totalWoundCost > 0 and dur > 0 then
		for _, id in T5_FALLBACK_ORDER do
			if present[id] then
				table.insert(cured, id)
				left = 0
				break
			end
		end
	end

	local spent = dur - left
	-- T14: không có gì để chữa/hồi -> không trừ độ bền.
	local destroyed = spent > 0 and left <= 0
	return {
		cured = cured,
		healAmount = healAmount,
		healRate = if healAmount > 0 then spec.healRate else 0,
		staminaAmount = staminaAmount,
		energyBuff = energyBuff,
		spent = spent,
		remaining = left,
		destroyed = destroyed,
	}
end

-- T15: Nút dùng nhanh trên điện thoại chọn món rẻ nhất mà vẫn chữa đủ nhu cầu hiện tại.
-- Nếu không món nào chữa đủ 100%, chọn món rẻ nhất có ích (`spent > 0`, ưu tiên món chữa được nhiều vết hơn).
function MedDurability.pickCheapestQuick(
	candidates: { Candidate },
	health: number,
	maxHealth: number,
	pendingHeal: number,
	stamina: number,
	maxStamina: number,
	statusState: Status.State?
): Candidate?
	local activeWounds = 0
	if statusState then
		for _, id in T3_ORDER do
			if Status.has(statusState, id) then
				activeWounds += 1
			end
		end
	end
	local missingHp = math.max(0, math.floor(maxHealth - (health + math.max(0, pendingHeal)) + 0.5))

	local bestFull: Candidate? = nil
	local bestPartial: Candidate? = nil
	local bestPartialScore = -1

	for _, cand in candidates do
		local plan = MedDurability.planUse(
			cand.spec,
			cand.durability,
			health,
			maxHealth,
			pendingHeal,
			stamina,
			maxStamina,
			statusState
		)
		if plan.spent <= 0 then
			continue
		end
		local coversWounds = #plan.cured >= activeWounds
		local coversHp = missingHp <= 0 or plan.healAmount >= math.min(missingHp, cand.spec.healMax)
		if coversWounds and (missingHp <= 0 or (cand.spec.healMax > 0 and coversHp)) then
			if bestFull == nil or cand.value < bestFull.value then
				bestFull = cand
			end
		else
			local score = #plan.cured * 100 + plan.healAmount
			if
				score > bestPartialScore
				or (score == bestPartialScore and bestPartial and cand.value < bestPartial.value)
			then
				bestPartial = cand
				bestPartialScore = score
			end
		end
	end
	return bestFull or bestPartial
end

return MedDurability
