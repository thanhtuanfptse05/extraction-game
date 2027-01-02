--!strict
-- Chỉ số cộng dồn của nhân vật ngoài phần di chuyển (docs/kien-truc.md nguyên lý 4, phiếu GĐ0.8 phần B). Logic thuần.
-- Mỗi chỉ số tính lại từ số gốc mỗi lần bằng đúng một công thức, Modifiers.compute; tệp này chỉ gom các hệ số đang có
-- hiệu lực (trạng thái xấu, thuốc, tư thế, place, balo). Tốc độ đi và hệ số tốn thể lực ở Shared/Core/MoveStats.
-- Client dùng để đoán trước, server dùng để soát: hai bên gọi cùng một hàm nên không lệch nhau.
-- Test: tests/CharStats.spec.luau so từng số với chuỗi phép nhân mà từng nơi tự viết trước đây.

local ConfigTypes = require("../Contracts/ConfigTypes")
local Modifiers = require("./Modifiers")

export type StaminaConfig = ConfigTypes.StaminaConfig

export type SpreadInput = {
	base: number, -- độ lệch của khẩu súng theo tư thế và độ nở (CombatMath.spread), hoặc độ lệch gốc của lính
	statusMul: number, -- choáng (thuộc tính StatusSpreadMul)
	buffMul: number, -- ống tăng sức (thuộc tính BuffSpreadMul)
	crouching: boolean,
	crouchMul: number, -- ngồi bắn chuẩn hơn (D-106)
}

export type RollCostInput = {
	base: number, -- Config/Movement.rollCost
	placeMul: number, -- căn cứ không tốn thể lực
	tonicMul: number, -- buff tăng lực (thuộc tính BuffStaminaCostMul)
	packMul: number, -- balo gọn hay tải nặng
}

local CharStats = {}

local function times(base: number, mul: number): number
	return Modifiers.compute(base, { add = 0, percent = 0, mul = mul })
end

-- Giá trị của một thuộc tính hệ số trên nhân vật: thiếu, sai kiểu hoặc không dương thì là 1.
function CharStats.mul(value: any): number
	return if type(value) == "number" and value > 0 then value else 1
end

-- Độ lệch của phát bắn (độ).
function CharStats.spread(input: SpreadInput): number
	local mul = input.statusMul * input.buffMul
	if input.crouching then
		mul *= input.crouchMul
	end
	return times(input.base, mul)
end

-- Thời gian thay đạn (giây) sau hệ số của thuốc.
function CharStats.reloadSeconds(base: number, buffMul: number): number
	return times(base, buffMul)
end

-- Ngược lại: thời gian thay đạn gốc từ thời gian đã có thuốc (phần hình đếm số viên nạp từng viên).
function CharStats.reloadBase(seconds: number, buffMul: number): number
	return seconds / buffMul
end

-- Sức mang (kg) sau hệ số của thuốc.
function CharStats.capacity(base: number, buffMul: number): number
	return times(base, buffMul)
end

-- Thông số thể lực sau hệ số của thuốc: trần nhân `maxMul`, hai tốc độ hồi nhân `regenMul`. Cả hai bằng 1 thì trả
-- về đúng bảng gốc.
function CharStats.stamina(config: StaminaConfig, maxMul: number, regenMul: number): StaminaConfig
	if maxMul == 1 and regenMul == 1 then
		return config
	end
	local out = table.clone(config)
	out.max = times(config.max, maxMul)
	out.regenFull = times(config.regenFull, regenMul)
	out.regenEmpty = times(config.regenEmpty, regenMul)
	return out
end

-- Thể lực server trừ cho một cú lăn (Shared/Core/RollGuard). Server chỉ tính phần chắc chắn nên không có hệ số đau,
-- đói, khát: số của server không bao giờ cao hơn số của máy người chơi thật.
function CharStats.rollCost(input: RollCostInput): number
	return times(input.base, input.placeMul * input.tonicMul * input.packMul)
end

return CharStats
