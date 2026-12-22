--!strict
-- Logic thuần của điều khiển cảm ứng (GĐ2.9): cần di chuyển và khóa chạy, co giãn, vành tiến độ, hỗ trợ ngắm,
-- chọn ô bằng ngón kéo. Không dùng game hay script, test bằng Lune (tests/TouchMath.spec.luau).
-- Tọa độ màn hình: x sang phải, y xuống dưới (như Roblox).

local TouchMath = {}

export type Point = { x: number, y: number }

export type StickConfig = {
	deadZone: number,
	lockEnter: number,
	lockWidth: number,
	lockKeep: number,
}

-- Kết quả đọc cần: `move` là hướng đi (x sang phải, y tiến lên; độ dài 0 đến 1), `knob` là chỗ vẽ núm so với tâm
-- (điểm ảnh, không ra ngoài bán kính), `sprint` là đang khóa chạy.
export type Stick = { move: Point, knob: Point, sprint: boolean }

-- Tỉ lệ co giãn theo chiều cao màn.
function TouchMath.scale(viewportHeight: number, designHeight: number, low: number, high: number): number
	return math.clamp(viewportHeight / designHeight, low, high)
end

-- Đọc cần từ khoảng lệch của ngón so với tâm cần (`dx`, `dy` điểm ảnh) và bán kính cần. `wasSprinting`: lần đọc
-- trước đang khóa chạy (khóa chỉ mở khi kéo cần về thấp).
function TouchMath.stick(dx: number, dy: number, radius: number, wasSprinting: boolean, config: StickConfig): Stick
	local distance = math.sqrt(dx * dx + dy * dy)
	local knob = { x = dx, y = dy }
	if distance > radius and distance > 0 then
		knob = { x = dx / distance * radius, y = dy / distance * radius }
	end
	local amount = math.min(distance / radius, 1)
	local move = { x = 0, y = 0 }
	if amount > config.deadZone and distance > 0 then
		-- Bỏ phần vùng chết rồi giãn lại cho đủ 0 đến 1.
		local scaled = (amount - config.deadZone) / (1 - config.deadZone)
		move = { x = dx / distance * scaled, y = -dy / distance * scaled }
	end
	local sprint = false
	if wasSprinting then
		sprint = move.y >= config.lockKeep
	else
		sprint = -dy >= radius * (1 + config.lockEnter) and math.abs(dx) <= radius * config.lockWidth
	end
	if sprint then
		knob = { x = knob.x, y = -radius } -- núm nằm ở mép trên, sát chốt
	end
	return { move = move, knob = knob, sprint = sprint }
end

-- Góc xoay UIGradient (độ) của hai nửa vành tiến độ, đi theo chiều kim đồng hồ từ đỉnh. Mỗi nửa là một khung cắt
-- (ClipsDescendants) chứa cả vành; gradient trong suốt nửa sau. `fraction` 0 đến 1.
function TouchMath.ringRotations(fraction: number): (number, number)
	local f = math.clamp(fraction, 0, 1)
	local right = math.clamp(f * 360, 0, 180)
	local left = math.clamp(f * 360, 180, 360)
	return right, left
end

-- Hỗ trợ ngắm: trong các mục tiêu (khoảng lệch so với tâm ngắm, điểm ảnh), chọn cái gần tâm nhất trong `radius`
-- và trả về khoảng xoay (điểm ảnh) cho khung hình dài `dt` giây. Không có mục tiêu thì 0, 0.
function TouchMath.aimPull(targets: { Point }, radius: number, rate: number, dt: number): (number, number)
	local best: Point? = nil
	local bestDistance = radius
	for _, target in targets do
		local distance = math.sqrt(target.x * target.x + target.y * target.y)
		if distance <= bestDistance then
			best = target
			bestDistance = distance
		end
	end
	if best == nil then
		return 0, 0
	end
	local share = math.min(rate * dt, 1)
	return best.x * share, best.y * share
end

-- Ô gần ngón nhất trong `radius` (các ô cho bằng tâm). Trả về số thứ tự hoặc nil.
function TouchMath.pick(centers: { Point }, finger: Point, radius: number): number?
	local best: number? = nil
	local bestDistance = radius
	for index, center in centers do
		local dx, dy = center.x - finger.x, center.y - finger.y
		local distance = math.sqrt(dx * dx + dy * dy)
		if distance <= bestDistance then
			best = index
			bestDistance = distance
		end
	end
	return best
end

-- Tâm các ô của quạt chọn cấp đạn, so với tâm nút: `count` ô rải đều trên cung từ `fromDeg` tới `toDeg`
-- (0 độ sang phải, 90 độ lên trên).
function TouchMath.fan(count: number, radius: number, fromDeg: number, toDeg: number): { Point }
	local points: { Point } = {}
	for index = 1, count do
		local t = if count == 1 then 0.5 else (index - 1) / (count - 1)
		local angle = math.rad(fromDeg + (toDeg - fromDeg) * t)
		table.insert(points, { x = math.cos(angle) * radius, y = -math.sin(angle) * radius })
	end
	return points
end

-- Tâm các ô của bảng lưới (từ góc trên trái của bảng): `count` ô, `columns` cột, hàng đầu ở trên.
-- Ô 1..columns nằm hàng DƯỚI cùng (sát ngón cái, bản vẽ: "món hay dùng nằm hàng dưới"), các hàng sau xếp lên trên.
function TouchMath.grid(
	count: number,
	columns: number,
	cell: number,
	gap: number,
	padding: number
): ({ Point }, number, number)
	local rows = math.max(1, math.ceil(count / columns))
	local points: { Point } = {}
	for index = 1, count do
		local column = (index - 1) % columns
		local rowFromBottom = math.floor((index - 1) / columns)
		local row = rows - 1 - rowFromBottom
		table.insert(points, {
			x = padding + column * (cell + gap) + cell / 2,
			y = padding + row * (cell + gap) + cell / 2,
		})
	end
	local width = padding * 2 + columns * cell + (columns - 1) * gap
	local height = padding * 2 + rows * cell + (rows - 1) * gap
	return points, width, height
end

return table.freeze(TouchMath)
