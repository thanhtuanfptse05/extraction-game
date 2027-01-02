--!strict
-- Chỉ số di chuyển cộng dồn của nhân vật (docs/kien-truc.md nguyên lý 4, phiếu GĐ0.7 đợt 3). Logic thuần.
-- Mỗi chỉ số tính lại từ số gốc mỗi lần, bằng đúng một công thức: Modifiers.compute. Tệp này chỉ gom các hệ số
-- đang có hiệu lực thành ba phần (cộng thẳng, phần trăm, nhân riêng). Test: tests/MoveStats.spec.luau so từng số
-- với chuỗi phép nhân mà MovementController từng tự viết.
local Attributes = require("../Contracts/Attributes")
local Crouch = require("./Crouch")
local Modifiers = require("./Modifiers")
local Survival = require("./Survival")

export type WalkInput = {
	base: number, -- tốc độ gốc của kiểu đi hiện tại (đi thường hoặc chạy nhanh)
	sprinting: boolean,
	weightMul: number, -- bậc cân nặng đang mang
	statusMul: number, -- trạng thái xấu (thuộc tính StatusSpeedMul; thiếu là 1)
	gunMul: number, -- khẩu đang cầm
	spinning: boolean, -- đang xoay người theo hướng ngắm
	spinMul: number,
	crouching: boolean,
	crouchMul: number,
	aiming: boolean,
	aimMul: number,
	job: string?, -- việc đang làm: "use" đi chậm, "open" đứng yên
	useMul: number,
	blocked: boolean, -- đang lục đồ, gục, nằm giường, ngồi ghế: đứng yên
}

export type CostInput = {
	placeMul: number, -- hệ số của place (căn cứ không tốn thể lực)
	packMul: number, -- balo gọn hay tải nặng
	painMul: number, -- trạng thái đau
	tonicMul: number, -- thuốc tăng lực
	survivalMul: number?, -- đói hoặc khát cạn; nil khi nhân vật chưa có hai thanh này
	hasCharacter: boolean,
}

local MoveStats = {}

-- Tích các hệ số nhân riêng của tốc độ đi. Cúi và ngắm lấy số chậm hơn, không nhân dồn (Crouch.walkMul).
function MoveStats.walkMul(input: WalkInput): number
	local mul = input.weightMul * input.statusMul * input.gunMul
	if input.spinning then
		mul *= input.spinMul
	end
	if not input.sprinting then
		mul *= Crouch.walkMul(input.crouching, input.crouchMul, input.aiming, input.aimMul)
	end
	if input.job == "use" and not input.sprinting then
		mul *= input.useMul
	elseif input.job == "open" then
		mul = 0
	end
	if input.blocked then
		mul = 0
	end
	return mul
end

-- Tốc độ đi đặt lên Humanoid.
function MoveStats.walkSpeed(input: WalkInput): number
	return Modifiers.compute(input.base, { add = 0, percent = 0, mul = MoveStats.walkMul(input) })
end

local function positive(value: any): number
	return if type(value) == "number" and value > 0 then value else 1
end

-- Gom các hệ số tốn thể lực của một nhân vật từ thuộc tính của nó. Máy người chơi (MovementController) và trạm soát
-- của server (MoveGuardService) cùng gọi, nên hai bên luôn đọc cùng một bộ thuộc tính. `read` trả giá trị một thuộc
-- tính của nhân vật; nil là chưa có nhân vật.
function MoveStats.costInput(
	read: ((string) -> any)?,
	placeMul: number,
	packMul: number,
	survival: Survival.Config
): CostInput
	if read == nil then
		return {
			placeMul = placeMul,
			packMul = packMul,
			painMul = 1,
			tonicMul = 1,
			survivalMul = nil,
			hasCharacter = false,
		}
	end
	-- Đói hoặc khát cạn (A8): thể lực tốn gấp đôi. Server ghi hai thanh vào thuộc tính nhân vật.
	local hunger, thirst = read("Hunger"), read("Thirst")
	return {
		placeMul = placeMul,
		packMul = packMul,
		painMul = positive(read(Attributes.StatusStaminaMul)),
		tonicMul = positive(read(Attributes.BuffStaminaCostMul)),
		survivalMul = if type(hunger) == "number" and type(thirst) == "number"
			then Survival.staminaMul(hunger, thirst, survival)
			else nil,
		hasCharacter = true,
	}
end

-- Hệ số nhân vào mọi lần tốn thể lực (lăn, chạy nhanh).
function MoveStats.staminaCostMul(input: CostInput): number
	local place = input.placeMul * input.packMul
	if place == 0 then
		return 0
	end
	if not input.hasCharacter then
		return Modifiers.compute(1, { add = 0, percent = 0, mul = place })
	end
	local mul = input.painMul * input.tonicMul * place
	local survival = input.survivalMul
	if survival ~= nil then
		mul = survival * input.painMul * input.tonicMul * place
	end
	return Modifiers.compute(1, { add = 0, percent = 0, mul = mul })
end

return MoveStats
