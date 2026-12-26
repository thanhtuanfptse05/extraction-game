--!strict
-- Giữ nhân vật đứng dưới đất (Tuán 25/12: không nhảy, không leo lên đồ vật). Logic thuần, test bằng Lune; phần gắn vào
-- nhân vật ở Controllers/GroundController, thông số ở Config/Movement.ground.

local Ground = {}

export type Config = {
	step: number, -- vật cao hơn mặt chân chừng này thì chặn như tường
	limit: number, -- chân cao hơn mặt sàn của map quá chừng này là đang ở trên đồ vật
	maxSlope: number, -- độ dốc lớn nhất còn đi lên được, độ
	patience: number, -- bị kéo về liên tục chừng này giây mà không thoát thì lùi về dấu chân cũ hơn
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

-- Dấu chân: các chỗ đã đứng hẳn trên sàn (chân không cao quá `step`), cách nhau ít nhất TRAIL_GAP. Chỗ đứng đúng gần nhất
-- có thể nằm ngay mép vật, kéo về đó thì lại bị vật đẩy lên, kẹt mãi (bếp lửa ở trạm rút, 25/12); khi đó lùi dần theo dấu.
export type Spot = { x: number, y: number, z: number }
export type Trail = { spots: { Spot }, stuck: number }

local TRAIL_GAP = 1
local TRAIL_KEEP = 12

function Ground.trail(): Trail
	return { spots = {}, stuck = 0 }
end

-- Đang đứng hẳn trên sàn ở `spot`. Gọi mỗi khung hình; chỉ ghi khi đã đi đủ xa dấu trước.
function Ground.stood(trail: Trail, spot: Spot)
	local last = trail.spots[#trail.spots]
	if last then
		local dx, dz = spot.x - last.x, spot.z - last.z
		if dx * dx + dz * dz < TRAIL_GAP * TRAIL_GAP then
			return
		end
	end
	trail.stuck = 0
	table.insert(trail.spots, spot)
	if #trail.spots > TRAIL_KEEP then
		table.remove(trail.spots, 1)
	end
end

-- Vừa bị kéo về trong khung hình dài `dt` giây. Trả về dấu chân phải lùi tới khi đã kẹt quá `patience`; nil: chưa cần.
function Ground.pulled(trail: Trail, dt: number, patience: number): Spot?
	trail.stuck += dt
	if trail.stuck <= patience then
		return nil
	end
	trail.stuck = 0
	return table.remove(trail.spots)
end

-- Bỏ các điểm của đường đi nằm trên đồ vật (cao hơn sàn quá `limit`): bộ tìm đường coi mặt giường, đống gỗ là đi được.
-- `heights` là độ cao mặt đứng đo bằng tia, không phải độ cao bộ tìm đường báo.
-- `ends`: điểm cuối còn giữ được hay không (đích nằm trên đồ vật thì phải dừng ở điểm thấp cuối cùng).
function Ground.lowPath(heights: { number }, floorY: number, limit: number): ({ number }, boolean)
	local kept: { number } = {}
	for index, y in heights do
		if y - floorY <= limit then
			table.insert(kept, index)
		end
	end
	return kept, #heights == 0 or kept[#kept] == #heights
end

return Ground
