--!strict
-- Server tự dời một nhân vật người chơi (hiện ra, vào trận, rút, thang máy, giường, ghế, bị quái hất) thì đi qua đây,
-- để ai cần biết "lần đổi chỗ này do server làm" hỏi được ở một nơi (phiếu GĐ0.8 phần D; trạm soát di chuyển
-- MoveGuardService dùng để bỏ qua lần đo đó). Không phải service: không có Init/Start.

local Relocate = {}

-- Lúc việc dời gần nhất của từng nhân vật kết thúc. Khóa yếu: nhân vật bị hủy thì dòng tự mất.
local movedUntil: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any

-- Ghi rằng server đang dời `character`, kéo dài `seconds` giây (0 khi dời một lần là xong). Dùng khi việc dời không
-- phải PivotTo: ngồi vào ghế, lệnh đẩy gửi sang máy người chơi.
function Relocate.mark(character: Model, seconds: number?)
	local untilTime = os.clock() + math.max(0, seconds or 0)
	local known = movedUntil[character]
	if known == nil or known < untilTime then
		movedUntil[character] = untilTime
	end
end

-- Đặt nhân vật tới `cframe`.
function Relocate.pivot(character: Model, cframe: CFrame)
	Relocate.mark(character)
	character:PivotTo(cframe)
end

-- Lúc việc dời gần nhất kết thúc (theo os.clock); nil là chưa từng dời.
function Relocate.movedUntil(character: Model): number?
	return movedUntil[character]
end

return Relocate
