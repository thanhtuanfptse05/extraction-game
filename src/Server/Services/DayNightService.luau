--!strict
-- Chạy giờ trong ngày cho trận (bản giao phần 2, D-006). Máy người chơi đọc Lighting.ClockTime
-- để chỉnh vùng nhìn (VisionController). Thông số: Shared/Config/DayNight (tạm).

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DayNight = require(ReplicatedStorage.Shared.Config.DayNight)
local DayNightMath = require(ReplicatedStorage.Shared.Util.DayNightMath)

local MapService = require(script.Parent.MapService)

local DayNightService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local startedAt = os.clock()

-- Bắt đầu lại từ giờ đầu trận (A7 gọi khi vào trận mới).
function DayNightService.restart()
	startedAt = os.clock()
end

function DayNightService:Start()
	-- Map to có thể kéo dài một vòng ngày đêm (bảng map, dayCycleMinutes); không có thì theo Config/DayNight.
	local cycleMinutes = MapService.layout().dayCycleMinutes or DayNight.cycleMinutes
	Lighting.ClockTime = DayNight.startClock
	RunService.Heartbeat:Connect(function()
		Lighting.ClockTime = DayNightMath.clockAt(os.clock() - startedAt, DayNight.startClock, cycleMinutes)
	end)
end

return DayNightService
