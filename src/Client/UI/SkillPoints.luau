--!strict
-- Số điểm kỹ năng chưa cộng: ProgressionController (chỉ căn cứ) đặt, nút trên HUD điện thoại đọc (D-193).
local SkillPoints = {}
local points = 0
local listeners: { (number) -> () } = {}

function SkillPoints.set(value: number)
	if value == points then
		return
	end
	points = value
	for _, callback in listeners do
		callback(points)
	end
end

function SkillPoints.onChanged(callback: (number) -> ())
	table.insert(listeners, callback)
	callback(points)
end

return SkillPoints
