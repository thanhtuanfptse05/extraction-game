--!strict
-- Cổng vào trận ở căn cứ (xe ở bãi xe): mọi ProximityPrompt có tag Config/Places.gate.tag. Dùng ở server (kiểm đứng
-- gần xe, đứng ở bãi xe) và máy người chơi. Đọc engine, không có luật game.

local CollectionService = game:GetService("CollectionService")

local BaseSites = require(script.Parent.BaseSites)
local Config = require(script.Parent.Parent.Config.Places)
local SquadConfig = require(script.Parent.Parent.Config.Squad)

local RaidGate = {}

-- Vị trí của nhắc (phần cha là Part, Attachment hay Model).
function RaidGate.position(prompt: ProximityPrompt): Vector3?
	local parent = prompt.Parent
	if parent and parent:IsA("BasePart") then
		return parent.Position
	elseif parent and parent:IsA("Attachment") then
		return parent.WorldPosition
	elseif parent and parent:IsA("Model") then
		return parent:GetPivot().Position
	end
	return nil
end

-- Khoảng cách (stud) từ `position` tới cổng gần nhất còn bật, và khoảng bấm của cổng đó (chưa cộng sai số).
-- math.huge, 0 khi không có cổng nào.
function RaidGate.nearest(position: Vector3): (number, number)
	local best, reach = math.huge, 0
	for _, instance in CollectionService:GetTagged(Config.gate.tag) do
		if not instance:IsA("ProximityPrompt") or not instance.Enabled then
			continue
		end
		local at = RaidGate.position(instance)
		if at then
			local distance = (position - at).Magnitude
			if distance < best then
				best, reach = distance, instance.MaxActivationDistance
			end
		end
	end
	return best, reach
end

-- Server: đứng đủ gần một cổng để bấm (cộng sai số trễ mạng Config.gate.serverSlack).
function RaidGate.near(position: Vector3): boolean
	local distance, reach = RaidGate.nearest(position)
	return distance <= reach + Config.gate.serverSlack
end

-- Đứng ở bãi xe (phải ở đây mới sẵn sàng được, D-102): trong khối khu bãi xe; sảnh không có khu đó thì tính là đứng
-- gần một cổng.
function RaidGate.atCarPark(position: Vector3): boolean
	local zone = BaseSites.zoneAt(position)
	if zone == SquadConfig.carParkZone then
		return true
	end
	return RaidGate.near(position)
end

return RaidGate
