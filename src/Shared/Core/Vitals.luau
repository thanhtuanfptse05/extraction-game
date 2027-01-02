--!strict
-- Máu, đói, khát mang theo người giữa căn cứ và trận (D-043, phiếu GĐ2.3). Logic thuần, test bằng Lune.
--   * Rút: ba số giữ nguyên như lúc rút. Chết: đầy. Hồ sơ không có (người mới, đã chết, thoát giữa trận): đầy.
--   * Ở căn cứ ba số đứng yên (đói khát không giảm, máu không tự hồi); ăn uống và đồ y tế làm đổi.
-- Hồ sơ chỉ giữ khi có ít nhất một số chưa đầy, để hồ sơ của người đầy không có thêm trường.

local Types = require("../Contracts/Types")

export type Limits = { maxHealth: number, survivalMax: number }

local Vitals = {}

-- Làm tròn 0,1: số ghi vào hồ sơ không đổi liên tục vì phần lẻ.
local function round(value: number): number
	return math.floor(value * 10 + 0.5) / 10
end

local function clamp(value: any, low: number, high: number, fallback: number): number
	if type(value) ~= "number" or value ~= value then
		return fallback
	end
	return math.clamp(value, low, high)
end

function Vitals.full(limits: Limits): Types.Vitals
	return { health = limits.maxHealth, hunger = limits.survivalMax, thirst = limits.survivalMax }
end

-- Số sẽ áp cho nhân vật từ bản trong hồ sơ: nil là đầy; số lạ kẹp vào khoảng hợp lệ. Máu ít nhất 1, vì bản
-- trong hồ sơ luôn là của người còn sống (rút, hay đang ở căn cứ).
function Vitals.resolve(saved: Types.Vitals?, limits: Limits): Types.Vitals
	if saved == nil then
		return Vitals.full(limits)
	end
	return {
		health = clamp(saved.health, 1, limits.maxHealth, limits.maxHealth),
		hunger = clamp(saved.hunger, 0, limits.survivalMax, limits.survivalMax),
		thirst = clamp(saved.thirst, 0, limits.survivalMax, limits.survivalMax),
	}
end

-- Bản để ghi vào hồ sơ từ số đang có trên nhân vật. nil khi cả ba đầy, hoặc khi nhân vật đã chết (chết thì
-- không ghi: lần sau đầy).
function Vitals.snapshot(health: number, hunger: number, thirst: number, limits: Limits): Types.Vitals?
	if health ~= health or health <= 0 then
		return nil
	end
	local snap = {
		health = round(math.clamp(health, 0, limits.maxHealth)),
		hunger = round(clamp(hunger, 0, limits.survivalMax, limits.survivalMax)),
		thirst = round(clamp(thirst, 0, limits.survivalMax, limits.survivalMax)),
	}
	if snap.health >= limits.maxHealth and snap.hunger >= limits.survivalMax and snap.thirst >= limits.survivalMax then
		return nil
	end
	return snap
end

-- Hai bản như nhau (nil là đầy). Dùng để không ghi hồ sơ khi không có gì đổi.
function Vitals.same(a: Types.Vitals?, b: Types.Vitals?): boolean
	if a == nil or b == nil then
		return a == b
	end
	return a.health == b.health and a.hunger == b.hunger and a.thirst == b.thirst
end

return Vitals
