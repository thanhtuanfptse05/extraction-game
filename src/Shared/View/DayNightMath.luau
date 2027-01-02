--!strict
-- Logic thuần cho ngày đêm: độ tối theo giờ, nội suy. Test bằng Lune.

export type Hours = {
	dawnStart: number,
	dayStart: number,
	duskStart: number,
	nightStart: number,
}

local DayNightMath = {}

-- Độ tối từ 0 (ban ngày) tới 1 (ban đêm) theo giờ trong ngày (0 đến 24).
function DayNightMath.darkness(clock: number, hours: Hours): number
	local h = clock % 24
	if h >= hours.dayStart and h < hours.duskStart then
		return 0
	elseif h >= hours.duskStart and h < hours.nightStart then
		return (h - hours.duskStart) / (hours.nightStart - hours.duskStart)
	elseif h >= hours.dawnStart and h < hours.dayStart then
		return 1 - (h - hours.dawnStart) / (hours.dayStart - hours.dawnStart)
	end
	return 1
end

function DayNightMath.lerp(day: number, night: number, darkness: number): number
	return day + (night - day) * darkness
end

-- Giờ trong ngày sau `elapsed` giây kể từ đầu trận.
function DayNightMath.clockAt(elapsed: number, startClock: number, cycleMinutes: number): number
	return (startClock + elapsed / (cycleMinutes * 60) * 24) % 24
end

return DayNightMath
