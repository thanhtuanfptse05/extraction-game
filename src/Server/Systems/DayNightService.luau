--!strict
-- D-117: bỏ ban đêm, trời luôn sáng trong mọi trận. Mỗi ván mới (bước "MatchStarted" của RaidService) đặt lại giờ.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DayNight = require(ReplicatedStorage.Shared.Config.DayNight)

local Events = require(script.Parent.Parent.Core.Events)
local MapService = require(script.Parent.Parent.Core.MapService)

local DayNightService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local function applyDaylight()
	local fixed = MapService.layout().fixedClock
	Lighting.ClockTime = if fixed
			and fixed >= DayNight.dayStart
			and fixed < DayNight.duskStart
		then fixed
		else DayNight.startClock
end

-- Bắt đầu lại từ giờ ban ngày (A7: mỗi ván mới).
function DayNightService.restart()
	applyDaylight()
end

function DayNightService:Init()
	Events.onStep("MatchStarted", function()
		DayNightService.restart()
	end)
end

function DayNightService:Start()
	applyDaylight()
end

return DayNightService
