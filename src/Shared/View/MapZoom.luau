--!strict
-- Phóng to và kéo bản đồ toàn màn (UI/MapScreen; bản vẽ docs/design/GD3-ban-do, Tuán duyệt 23/12): cả map, gấp
-- 2,5, 5 và 8 lần (Tuán 25/12: zoom to hơn, nhìn kỹ hơn; 5 và 8 là số TẠM). Bản đồ là hình vuông; mọi tọa độ là phần của cạnh map (0 mép trái hay trên, 1 mép phải hay dưới).
-- Logic thuần: dùng chung Studio và Lune, không dùng game/script.

export type View = {
	zoom: number,
	x: number, -- điểm của map nằm giữa khung
	y: number,
}

local MapZoom = {}

MapZoom.LEVELS = table.freeze({ 1, 2.5, 5, 8 })
MapZoom.DETAIL = 5 -- từ mức này thì nạp thêm các ô ảnh nét (RaidLayout.MapPicture.detail) đang nằm trong khung

function MapZoom.whole(): View
	return { zoom = 1, x = 0.5, y = 0.5 }
end

-- Giữ khung nằm trọn trong map: không kéo ra ngoài mép.
function MapZoom.clamp(view: View): View
	local half = 0.5 / view.zoom
	return {
		zoom = view.zoom,
		x = math.clamp(view.x, half, 1 - half),
		y = math.clamp(view.y, half, 1 - half),
	}
end

-- Mức kế tiếp về phía to (direction > 0) hay nhỏ; hết mức thì giữ nguyên.
function MapZoom.step(zoom: number, direction: number): number
	local index = table.find(MapZoom.LEVELS, zoom) or 1
	return MapZoom.LEVELS[math.clamp(index + (if direction > 0 then 1 else -1), 1, #MapZoom.LEVELS)]
end

-- Đổi mức mà điểm dưới con trỏ đứng yên. (atX, atY): chỗ con trỏ trong khung, 0 đến 1.
function MapZoom.zoomAt(view: View, zoom: number, atX: number, atY: number): View
	local pointX = view.x + (atX - 0.5) / view.zoom
	local pointY = view.y + (atY - 0.5) / view.zoom
	return MapZoom.clamp({ zoom = zoom, x = pointX - (atX - 0.5) / zoom, y = pointY - (atY - 0.5) / zoom })
end

-- Đổi mức bằng nút (không có con trỏ). `focus`: chỗ người chơi khi họ chưa tự kéo hay phóng chỗ khác; có thì phóng quanh
-- đó, để dấu người chơi không trôi ra ngoài khung khi đứng gần mép map; không có thì giữ giữa khung.
function MapZoom.zoomTo(view: View, zoom: number, focusX: number?, focusY: number?): View
	return MapZoom.clamp({ zoom = zoom, x = focusX or view.x, y = focusY or view.y })
end

-- Kéo bản đồ theo tay: (dx, dy) là quãng kéo tính bằng phần của cạnh khung.
function MapZoom.drag(view: View, dx: number, dy: number): View
	return MapZoom.clamp({ zoom = view.zoom, x = view.x - dx / view.zoom, y = view.y - dy / view.zoom })
end

-- Góc trên trái của cả map so với khung, tính bằng phần của cạnh khung (cạnh map lúc đó là `zoom`).
function MapZoom.offset(view: View): (number, number)
	return 0.5 - view.x * view.zoom, 0.5 - view.y * view.zoom
end

-- Điểm (x, y) của map có nằm trong khung không; `margin`: phần cạnh khung chừa ở mép.
function MapZoom.contains(view: View, x: number, y: number, margin: number): boolean
	local half = 0.5 - margin
	return math.abs(x - view.x) * view.zoom <= half and math.abs(y - view.y) * view.zoom <= half
end

-- Ô vuông của map (tâm x, y và cạnh, phần của cạnh map) có chạm khung không.
function MapZoom.overlaps(view: View, x: number, y: number, size: number): boolean
	local half = 0.5 / view.zoom + size / 2
	return math.abs(x - view.x) < half and math.abs(y - view.y) < half
end

return MapZoom
