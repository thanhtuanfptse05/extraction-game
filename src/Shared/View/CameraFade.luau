--!strict
-- Khoảng cách từ camera đến tâm nhìn trước khi nội suy vào mắt để ngắm.
local Camera = require("../Config/Movement").camera

local CameraFade = {}

function CameraFade.amount(wallDistance: number, atEye: boolean): number
	if atEye or wallDistance <= Camera.hideBelow then
		return 1
	elseif wallDistance >= Camera.fadeBelow then
		return 0
	end
	local t = (Camera.fadeBelow - wallDistance) / (Camera.fadeBelow - Camera.hideBelow)
	return t * t * (3 - 2 * t)
end

return CameraFade
