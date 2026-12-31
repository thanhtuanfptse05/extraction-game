--!strict
-- Return the existing texture closest above the fitted width. Guns have
-- cropped heights, so a narrow slot can be limited by either dimension.
return function(index: { [string]: { number | string } }, key: string, width: number, height: number): string
	local full = index[key]
	local small = "small_" .. key
	if not full or not index[small] then
		return key
	end
	local target = math.ceil(math.min(width, height * (full[3] :: number) / (full[4] :: number)))
	local tiny = "touch_" .. key
	if index[tiny] and target <= (index[tiny][3] :: number) then
		return tiny
	end
	if target <= 64 then
		return small
	end
	local medium = "tray_" .. key
	if index[medium] and target <= (index[medium][3] :: number) then
		return medium
	end
	return if target <= (index[small][3] :: number) then small else key
end
