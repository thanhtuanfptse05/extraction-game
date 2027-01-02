--!strict
-- Chọn biển tên nào hiện khi nhiều biển chồng lên nhau trên màn hình (chạy thử GĐ2 22/12: từ bãi xe nhìn vào, tên
-- các khu ở căn cứ đè lên nhau). Biển gần camera được giữ; biển xa hơn mà chồng lên biển đã giữ thì ẩn.
-- Logic thuần, test bằng Lune; BaseLabelController đưa vào vị trí trên màn hình của từng biển.

export type Sign = {
	id: string,
	x: number, -- tâm biển trên màn hình (điểm ảnh)
	y: number,
	width: number, -- cỡ chữ trên màn hình (điểm ảnh)
	height: number,
	depth: number, -- khoảng cách tới camera (stud); âm hoặc ngoài màn hình thì không xét
	onScreen: boolean,
}

-- Khung chữ nhật trên màn hình: góc trên trái và cỡ (điểm ảnh).
export type Rect = { x: number, y: number, w: number, h: number }

local LabelDeclutter = {}

-- `rect` không đè lên khung nào trong `others` (chạm mép thì không tính là đè).
function LabelDeclutter.free(rect: Rect, others: { Rect }): boolean
	for _, other in others do
		if
			rect.x < other.x + other.w
			and other.x < rect.x + rect.w
			and rect.y < other.y + other.h
			and other.y < rect.y + rect.h
		then
			return false
		end
	end
	return true
end

local function overlaps(a: Sign, b: Sign, gap: number): boolean
	return math.abs(a.x - b.x) * 2 < a.width + b.width + gap * 2
		and math.abs(a.y - b.y) * 2 < a.height + b.height + gap * 2
end

-- Trả về tập id các biển được hiện. `gap`: khoảng trống tối thiểu (điểm ảnh) giữa hai biển.
function LabelDeclutter.visible(signs: { Sign }, gap: number): { [string]: boolean }
	local order = {}
	for _, sign in signs do
		if sign.onScreen and sign.depth > 0 then
			table.insert(order, sign)
		end
	end
	table.sort(order, function(a: Sign, b: Sign): boolean
		if a.depth ~= b.depth then
			return a.depth < b.depth
		end
		return a.id < b.id
	end)
	local kept: { Sign } = {}
	local shown: { [string]: boolean } = {}
	for _, sign in order do
		local free = true
		for _, other in kept do
			if overlaps(sign, other, gap) then
				free = false
				break
			end
		end
		if free then
			table.insert(kept, sign)
			shown[sign.id] = true
		end
	end
	return shown
end

return LabelDeclutter
