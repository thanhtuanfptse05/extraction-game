--!strict
-- Tán cây có nằm trên đoạn từ camera tới người chơi không. Logic thuần, test bằng Lune; thông số ở Config/LeafFade.

local LeafFade = {}

export type Shape = { from: number, top: number, radius: number, tip: number }
export type Point = { x: number, y: number, z: number } -- tính từ gốc cây, y là độ cao

local STEPS = 6

-- Điểm nằm trong khối tán (hình nón cụt), nới thêm `margin`.
function LeafFade.inside(point: Point, shape: Shape, margin: number): boolean
	if point.y < shape.from - margin or point.y > shape.top + margin then
		return false
	end
	local t = math.clamp((point.y - shape.from) / (shape.top - shape.from), 0, 1)
	local radius = shape.radius + (shape.tip - shape.radius) * t + margin
	return point.x * point.x + point.z * point.z < radius * radius
end

-- Có điểm nào trên đoạn từ `camera` tới `head` nằm trong tán.
function LeafFade.blocks(camera: Point, head: Point, shape: Shape, margin: number): boolean
	for i = 0, STEPS do
		local t = i / STEPS
		local point = {
			x = camera.x + (head.x - camera.x) * t,
			y = camera.y + (head.y - camera.y) * t,
			z = camera.z + (head.z - camera.z) * t,
		}
		if LeafFade.inside(point, shape, margin) then
			return true
		end
	end
	return false
end

return LeafFade
