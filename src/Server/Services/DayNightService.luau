--!strict
-- Chạy giờ trong ngày cho trận (bản giao phần 2, D-006). Máy người chơi đọc Lighting.ClockTime
-- để chỉnh vùng nhìn (VisionController). Thông số: Shared/Config/DayNight (tạm).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DayNight = require(ReplicatedStorage.Shared.Config.DayNight)
local DayNightMath = require(ReplicatedStorage.Shared.Util.DayNightMath)

local MapService = require(script.Parent.MapService)

local DayNightService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local STEP = 0.25 -- giây giữa hai lần đổi giờ: đủ mượt, không gửi mạng mỗi khung hình

local startedAt = os.clock()

-- Bắt đầu lại từ giờ đầu trận (A7 gọi khi vào trận mới).
function DayNightService.restart()
	startedAt = os.clock()
end

function DayNightService:Start()
	local fixed = MapService.layout().fixedClock
	if fixed then
		Lighting.ClockTime = fixed
		return
	end
	-- Map to có thể kéo dài một vòng ngày đêm (bảng map, dayCycleMinutes); không có thì theo Config/DayNight.
	local cycleMinutes = MapService.layout().dayCycleMinutes or DayNight.cycleMinutes
	Lighting.ClockTime = DayNight.startClock
	task.spawn(function()
		while true do
			Lighting.ClockTime = DayNightMath.clockAt(os.clock() - startedAt, DayNight.startClock, cycleMinutes)
			task.wait(STEP)
		end
	end)
end

return DayNightService
