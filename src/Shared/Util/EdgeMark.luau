--!strict
-- Dấu bám mép màn hình cho một điểm trong thế giới (dấu đồng đội gục, bản vẽ GĐ3.1-4: trên màn thì ở đúng chỗ, ngoài
-- tầm nhìn thì bám mép màn kèm mũi tên chỉ hướng). Logic thuần, test bằng Lune (tests/EdgeMark.spec.luau).
-- Đầu vào là kết quả của Camera:WorldToViewportPoint: (x, y) trên màn và `depth` (Z, âm là điểm nằm sau camera).

export type Mark = {
	x: number,
	y: number,
	edge: boolean, -- true: điểm ngoài màn, dấu bám mép
	angle: number, -- radian, hướng từ tâm màn tới điểm (0 = sang phải, pi/2 = xuống dưới); chỉ dùng khi edge
}

local EdgeMark = {}

-- `width`, `height`: cỡ màn; `margin`: khoảng chừa từ mép màn tới tâm dấu; `bottomMargin`: khoảng chừa riêng ở
-- mép dưới (cụm HUD đáy màn), mặc định bằng `margin`.
function EdgeMark.place(
	x: number,
	y: number,
	depth: number,
	width: number,
	height: number,
	margin: number,
	bottomMargin: number?
): Mark
	local left, top, right, bottom = margin, margin, width - margin, height - math.max(margin, bottomMargin or margin)
	if depth > 0 and x >= left and x <= right and y >= top and y <= bottom then
		return { x = x, y = y, edge = false, angle = 0 }
	end
	local cx, cy = width / 2, height / 2
	local dx, dy = x - cx, y - cy
	if depth <= 0 then
		-- Điểm sau lưng camera: phép chiếu lật điểm qua tâm, nên đảo lại để mũi tên chỉ đúng phía.
		dx, dy = -dx, -dy
	end
	if math.abs(dx) < 1e-6 and math.abs(dy) < 1e-6 then
		dy = 1 -- ngay sau lưng: chỉ xuống dưới
	end
	-- Khoảng từ tâm tới khung chừa mép theo phía của tia (mép dưới có thể chừa nhiều hơn).
	local reachX = math.max(if dx >= 0 then right - cx else cx - left, 1e-6)
	local reachY = math.max(if dy >= 0 then bottom - cy else cy - top, 1e-6)
	-- Kéo dài tia từ tâm tới khi chạm khung chừa mép.
	local scale = math.min(
		if math.abs(dx) > 1e-6 then reachX / math.abs(dx) else math.huge,
		if math.abs(dy) > 1e-6 then reachY / math.abs(dy) else math.huge
	)
	return { x = cx + dx * scale, y = cy + dy * scale, edge = true, angle = math.atan2(dy, dx) }
end

return EdgeMark
