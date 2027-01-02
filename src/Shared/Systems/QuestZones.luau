--!strict
local QuestZones = {}
function QuestZones.inside(x: number, z: number, zone: { x: number, z: number }, radius: number): boolean
	local dx, dz = x - zone.x, z - zone.z
	return dx * dx + dz * dz <= radius * radius
end

-- Một nhịp thăm dò (visit_zone, CX-030 A1): đứng trong vùng đủ `need` giây thì xong; bước ra ngoài thì đếm lại từ 0.
function QuestZones.stepVisit(held: number, isInside: boolean, dt: number, need: number): (number, boolean)
	if not isInside or dt <= 0 then
		return 0, false
	end
	local nextHeld = held + dt
	if nextHeld >= need - 1e-6 then
		return need, true
	end
	return nextHeld, false
end

return table.freeze(QuestZones)
