--!strict
-- Chỗ đặt khẩu súng trước camera khi ngắm góc nhìn thứ nhất (GĐ3.11, D-106). Logic thuần, test bằng Lune.
-- Hệ trục là của đầu nòng (điểm Muzzle): -Z là hướng bắn, Y lên trên, nên cả khẩu súng nằm ở Z dương.

local AimView = {}

export type Config = {
	gap: number, -- đỉnh súng thấp hơn tâm màn bấy nhiêu stud
	rear: number, -- đuôi súng cách camera bấy nhiêu stud
	rise: number, -- lúc mới đưa lên súng thấp hơn chỗ cuối bấy nhiêu stud
}

-- Vị trí đầu nòng so với camera (x, y, z). `top`: điểm cao nhất của súng, `back`: điểm sau cùng, theo hệ trục đầu
-- nòng. `raised`: 0 mới đưa lên, 1 đã vào tầm ngắm.
function AimView.muzzle(top: number, back: number, raised: number, config: Config): (number, number, number)
	local lift = math.clamp(raised, 0, 1)
	return 0, -(top + config.gap) - config.rise * (1 - lift), -(back + config.rear)
end

return AimView
