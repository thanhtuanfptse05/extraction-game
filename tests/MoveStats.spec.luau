--!strict
-- Chỉ số di chuyển tính bằng công thức chung phải ra đúng từng số như chuỗi phép nhân cũ trong MovementController
-- (phiếu GĐ0.7 đợt 3: không đổi hành vi).
local Crouch = require("../src/Shared/Core/Crouch")
local MoveStats = require("../src/Shared/Core/MoveStats")

-- Chép nguyên phép tính cũ của MovementController (trước đợt 3) để so.
local function oldWalkSpeed(i: MoveStats.WalkInput): number
	local mul = i.weightMul * i.statusMul * i.gunMul
	if i.spinning then
		mul *= i.spinMul
	end
	if not i.sprinting then
		mul *= Crouch.walkMul(i.crouching, i.crouchMul, i.aiming, i.aimMul)
	end
	if i.job == "use" and not i.sprinting then
		mul *= i.useMul
	elseif i.job == "open" then
		mul = 0
	end
	if i.blocked then
		mul = 0
	end
	return i.base * mul
end

local function oldCostMul(i: MoveStats.CostInput): number
	local placeMul = i.placeMul * i.packMul
	if placeMul == 0 then
		return 0
	end
	if not i.hasCharacter then
		return placeMul
	end
	if i.survivalMul == nil then
		return i.painMul * i.tonicMul * placeMul
	end
	return i.survivalMul * i.painMul * i.tonicMul * placeMul
end

local BOOLS = { false, true }

return function(t)
	t.test("tốc độ đi: mọi tổ hợp trạng thái ra đúng số cũ, lệch 0", function()
		local checked = 0
		for _, sprinting in BOOLS do
			for _, weightMul in { 1, 0.85, 0.7, 0.55 } do
				for _, statusMul in { 1, 0.7, 0.45 } do
					for _, gunMul in { 1, 0.92, 0.8 } do
						for _, spinning in BOOLS do
							for _, crouching in BOOLS do
								for _, aiming in BOOLS do
									for _, job in { "none", "use", "open", "repair" } do
										for _, blocked in BOOLS do
											local input: MoveStats.WalkInput = {
												base = if sprinting then 24 else 16,
												sprinting = sprinting,
												weightMul = weightMul,
												statusMul = statusMul,
												gunMul = gunMul,
												spinning = spinning,
												spinMul = 0.6,
												crouching = crouching,
												crouchMul = 0.5,
												aiming = aiming,
												aimMul = 0.65,
												job = if job == "none" then nil else job,
												useMul = 0.4,
												blocked = blocked,
											}
											local new, old = MoveStats.walkSpeed(input), oldWalkSpeed(input)
											if new ~= old then
												t.eq(new, old)
											end
											checked += 1
										end
									end
								end
							end
						end
					end
				end
			end
		end
		t.eq(checked, 4608)
	end)

	t.test("tốc độ đi: vài trường hợp đọc được bằng mắt", function()
		local base: MoveStats.WalkInput = {
			base = 16,
			sprinting = false,
			weightMul = 1,
			statusMul = 1,
			gunMul = 1,
			spinning = false,
			spinMul = 0.6,
			crouching = false,
			crouchMul = 0.5,
			aiming = false,
			aimMul = 0.65,
			job = nil,
			useMul = 0.4,
			blocked = false,
		}
		t.eq(MoveStats.walkSpeed(base), 16)
		local crouchAim = table.clone(base)
		crouchAim.crouching = true
		crouchAim.aiming = true
		t.eq(MoveStats.walkSpeed(crouchAim), 8) -- lấy số chậm hơn, không nhân dồn 0,5 x 0,65
		local opening = table.clone(base)
		opening.job = "open"
		t.eq(MoveStats.walkSpeed(opening), 0)
		local sprintUse = table.clone(base)
		sprintUse.base = 24
		sprintUse.sprinting = true
		sprintUse.job = "use"
		sprintUse.crouching = true
		t.eq(MoveStats.walkSpeed(sprintUse), 24) -- chạy nhanh bỏ qua hệ số cúi và hệ số dùng đồ
		local downed = table.clone(base)
		downed.blocked = true
		t.eq(MoveStats.walkSpeed(downed), 0)
	end)

	t.test("hệ số tốn thể lực: mọi tổ hợp ra đúng số cũ, lệch 0", function()
		local checked = 0
		for _, placeMul in { 0, 1 } do
			for _, packMul in { 1, 0.8, 1.25 } do
				for _, painMul in { 1, 1.3, 1.6 } do
					for _, tonicMul in { 1, 0.75 } do
						for _, survival in { -1, 1, 2 } do
							for _, hasCharacter in BOOLS do
								local input: MoveStats.CostInput = {
									placeMul = placeMul,
									packMul = packMul,
									painMul = painMul,
									tonicMul = tonicMul,
									survivalMul = if survival < 0 then nil else survival,
									hasCharacter = hasCharacter,
								}
								local new, old = MoveStats.staminaCostMul(input), oldCostMul(input)
								if new ~= old then
									t.eq(new, old)
								end
								checked += 1
							end
						end
					end
				end
			end
		end
		t.eq(checked, 216)
	end)

	t.test("ở căn cứ chạy nhanh và lăn không tốn thể lực", function()
		t.eq(
			MoveStats.staminaCostMul({
				placeMul = 0,
				packMul = 1.25,
				painMul = 1.6,
				tonicMul = 1,
				survivalMul = 2,
				hasCharacter = true,
			}),
			0
		)
	end)
end
