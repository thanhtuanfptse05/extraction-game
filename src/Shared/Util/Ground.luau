--!strict
-- Giữ nhân vật đứng dưới đất (Tuán 25/12: không nhảy, không leo lên đồ vật). Logic thuần, test bằng Lune; phần gắn vào
-- nhân vật ở Controllers/GroundController, thông số ở Config/Movement.ground.

local Ground = {}

export type Config = {
	step: number, -- vật cao hơn mặt chân chừng này thì chặn như tường
	limit: number, -- chân cao hơn mặt sàn của map quá chừng này là đang ở trên đồ vật
	maxSlope: number, -- độ dốc lớn nhất còn đi lên được, độ
	teleport: number, -- xa chỗ đứng đúng gần nhất hơn chừng này là do dịch chuyển, không kéo về
}

export type Verdict = "ok" | "back" | "wait"

-- Độ cao của chân so với mặt sàn của map.
function Ground.feet(rootY: number, rootHeight: number, hipHeight: number, floorY: number): number
	return rootY - rootHeight / 2 - hipHeight - floorY
end

-- Khối chặn phủ từ `step` tới đáy khối gốc, nơi thân R15 vốn không va chạm. Trả về chiều cao khối và tâm khối tính từ
-- tâm khối gốc; nil khi không còn chỗ (đang ngồi: khối gốc đã thấp đủ để tự chặn).
function Ground.skirt(rootHeight: number, hipHeight: number, step: number): (number?, number)
	local height = hipHeight - step
	if height < 0.1 then
		return nil, 0
	end
	return height, -(rootHeight + height) / 2
end

-- "ok": chỗ đứng đúng, nhớ lại. "back": đang ở trên đồ vật, kéo về chỗ đứng đúng gần nhất. "wait": chưa có chỗ đứng đúng
-- nào gần đây (vừa vào trận, vừa được dịch chuyển), chờ rơi xuống.
function Ground.judge(feet: number, distance: number?, config: Config): Verdict
	if feet <= config.limit then
		return "ok"
	end
	if distance == nil or distance > config.teleport then
		return "wait"
	end
	return "back"
end

return Ground
