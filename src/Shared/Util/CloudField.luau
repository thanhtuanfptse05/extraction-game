--!strict
-- Chỗ đặt mây trên trời theo thời gian. Logic thuần, test bằng Lune; phần tạo khối ở Controllers/CloudController.
-- Mây nằm cố định so với map (không bám theo camera) nên người chơi chạy thì thấy mây lùi lại như vật ở xa thật.
-- Cùng một giờ thì máy nào cũng tính ra cùng một bầu trời.

local CloudField = {}

export type Config = {
	folder: string,
	rows: number,
	span: number,
	heightMin: number,
	heightMax: number,
	scaleMin: number,
	scaleMax: number,
	speed: number,
	fade: number,
	pull: number,
	color: { number }, -- đỏ, lục, lam 0 đến 255
}

export type Cloud = {
	kind: number, -- mẫu mây thứ mấy, từ 1
	x: number, -- chỗ lúc giờ 0, tính từ góc tây bắc của vùng trời
	z: number,
	y: number, -- cao độ đáy mây so với sàn map
	yaw: number, -- độ
	scale: number,
}

-- Số giả ngẫu nhiên trong [0, 1) chỉ phụ thuộc hai số vào.
local function noise(index: number, salt: number): number
	local v = math.sin(index * 12.9898 + salt * 78.233) * 43758.5453
	return v - math.floor(v)
end

-- Mỗi ô của lưới rows x rows một cụm, lệch ngẫu nhiên trong ô nên trời không chỗ nào trống hẳn hay dồn cục.
function CloudField.build(config: Config, kinds: number): { Cloud }
	local clouds: { Cloud } = {}
	if kinds < 1 then
		return clouds
	end
	local cell = config.span / config.rows
	for index = 0, config.rows * config.rows - 1 do
		local column, row = index % config.rows, index // config.rows
		table.insert(clouds, {
			kind = 1 + math.floor(noise(index, 1) * kinds),
			x = (column + 0.15 + 0.7 * noise(index, 2)) * cell,
			z = (row + 0.15 + 0.7 * noise(index, 3)) * cell,
			y = config.heightMin + (config.heightMax - config.heightMin) * noise(index, 4),
			yaw = -35 + 70 * noise(index, 5) + (if noise(index, 6) < 0.5 then 180 else 0),
			scale = config.scaleMin + (config.scaleMax - config.scaleMin) * noise(index, 7),
		})
	end
	return clouds
end

-- Chỗ của mây ở giây `now`, tính từ tâm vùng trời, và độ trong suốt (1 là mất hẳn, ngay lúc vòng từ mép đông về mép tây).
function CloudField.at(config: Config, cloud: Cloud, now: number): (number, number, number)
	local x = (cloud.x + config.speed * now) % config.span
	local edge = math.min(x, config.span - x)
	local transparency = 1 - math.clamp(edge / config.fade, 0, 1)
	return x - config.span / 2, cloud.z - config.span / 2, transparency
end

-- Kéo một điểm ở xa về gần mắt nhìn theo đúng hướng nhìn: khối thu nhỏ cùng tỷ lệ thì hình trên màn không đổi, kể cả khi
-- mắt di chuyển. Mây thấp nhất vẫn cao hơn mọi vật trong map nên không hiện nhầm trước nhà hay cây.
function CloudField.pull(eye: number, at: number, ratio: number): number
	return eye + (at - eye) * ratio
end

return CloudField
