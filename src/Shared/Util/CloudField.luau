--!strict
-- Chỗ đặt mây trên trời theo thời gian. Logic thuần, test bằng Lune; phần tạo khối ở Controllers/CloudController.
-- Mây nằm cố định so với map (không bám theo camera) nên người chơi chạy thì thấy mây lùi lại như vật thật. Vùng trời là
-- một ô lặp lại khắp nơi: quanh mắt nhìn lúc nào cũng đủ mây, đi tới rìa map cũng không hết.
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
	x: number, -- chỗ lúc giờ 0 trong ô trời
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

-- Tọa độ thế giới của mây ở giây `now`: bản lặp gần mắt nhìn nhất. Kèm độ trong suốt: mờ dần khi ra xa, mất hẳn trước
-- khi đổi sang bản lặp khác nên không thấy mây nhảy chỗ.
function CloudField.at(config: Config, cloud: Cloud, now: number, eyeX: number, eyeZ: number): (number, number, number)
	local half = config.span / 2
	local dx = (cloud.x + config.speed * now - eyeX + half) % config.span - half
	local dz = (cloud.z - eyeZ + half) % config.span - half
	local transparency = 1 - math.clamp((half - math.sqrt(dx * dx + dz * dz)) / config.fade, 0, 1)
	return eyeX + dx, eyeZ + dz, transparency
end

-- Kéo một điểm ở xa về gần mắt nhìn theo đúng hướng nhìn: khối thu nhỏ cùng tỷ lệ thì hình trên màn không đổi, kể cả khi
-- mắt di chuyển. Chỉ dùng khi máy đồ họa thấp không vẽ được mây ở xa; `ratio` = 1 là để mây đúng chỗ thật.
function CloudField.pull(eye: number, at: number, ratio: number): number
	return eye + (at - eye) * ratio
end

return CloudField
