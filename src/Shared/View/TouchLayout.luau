--!strict
-- Chia đáy màn điện thoại giữa cụm nút cảm ứng (hai góc dưới) và cụm giữa đáy (UI/Dock: dải trạng thái, thanh vũ
-- khí). Lỗi P1 22/12 trên màn 780 x 360: thanh vũ khí đè nút thay đạn và nút dùng nhanh, vì cụm giữa đáy căn giữa
-- màn còn cụm nút thì lệch (cần bên trái hẹp hơn cụm bên phải) và không bên nào biết chỗ của bên kia.
--
-- Hợp đồng chung giữa TouchController và Dock (cả hai gọi cùng hàm, cùng số):
--   * `clusterScale(screenHeight, safeWidth, need, config)`: tỉ lệ cụm nút. Theo chiều cao màn như trước, và co thêm
--     (không dưới `config.scaleMin`) khi khoảng trống ở đáy hẹp hơn `need` (bề rộng cụm giữa đáy cần, điểm ảnh).
--   * `freeBottom(safeLeft, safeRight, scale, bandHeight, config)`: khoảng ngang trống ở dải đáy cao `bandHeight`
--     (điểm ảnh, đo từ mép dưới vùng an toàn), trả về `left`, `right` (tọa độ x trên màn) và `width`.
--     Cụm giữa đáy đặt tâm ở `(left + right) / 2` và rộng không quá `width`.
-- Tọa độ x là x trên màn (AbsolutePosition.X), giống nhau ở mọi ScreenGui. Vùng an toàn là vùng của ScreenGui có
-- ScreenInsets CoreUISafeInsets (cụm nút đo từ đó). Logic thuần, test bằng Lune.

local Touch = require("../Config/Touch")

local TouchLayout = {}

export type Spot = Touch.Spot
export type Config = {
	designHeight: number,
	scaleMin: number,
	scaleMax: number,
	spots: { [string]: Spot },
	dockGap: number, -- khe giữa cụm giữa đáy và nút gần nhất (điểm ảnh ở tỉ lệ 1)
}
export type Band = { left: number, right: number, width: number }

-- Tỉ lệ theo chiều cao màn (như TouchMath.scale), có sàn và trần.
function TouchLayout.heightScale(screenHeight: number, config: Config): number
	return math.clamp(screenHeight / config.designHeight, config.scaleMin, config.scaleMax)
end

-- Nút ở góc dưới mà phần thân chạm vào dải đáy cao `bandHeight` (điểm ảnh, ở tỉ lệ `scale`): bề rộng chiếm từ mép
-- trái vùng an toàn (cụm trái) và từ mép phải (cụm phải), ở tỉ lệ 1.
local function reach(scale: number, bandHeight: number, config: Config): (number, number)
	local left, right = 0, 0
	local band = bandHeight / scale
	for _, spot in config.spots do
		local bottom = spot.corner == "bottomLeft" or spot.corner == "bottomRight"
		if bottom and spot.y < band then
			local extent = spot.x + spot.size
			if spot.corner == "bottomLeft" then
				left = math.max(left, extent)
			else
				right = math.max(right, extent)
			end
		end
	end
	return left, right
end

function TouchLayout.freeBottom(
	safeLeft: number,
	safeRight: number,
	scale: number,
	bandHeight: number,
	config: Config
): Band
	local left, right = reach(scale, bandHeight, config)
	local gap = config.dockGap * scale
	local from = safeLeft + (if left > 0 then left * scale + gap else 0)
	local to = safeRight - (if right > 0 then right * scale + gap else 0)
	return { left = from, right = to, width = math.max(0, to - from) }
end

-- Tỉ lệ cụm nút: theo chiều cao màn, rồi co dần (bước 0,01, không dưới scaleMin) tới khi dải đáy cao `bandHeight`
-- còn trống ít nhất `need` điểm ảnh. Không đủ chỗ cả khi đã co hết thì trả scaleMin (cụm giữa đáy tự co phần còn lại).
function TouchLayout.clusterScale(
	screenHeight: number,
	safeWidth: number,
	need: number,
	bandHeight: number,
	config: Config
): number
	local scale = TouchLayout.heightScale(screenHeight, config)
	while scale > config.scaleMin do
		if TouchLayout.freeBottom(0, safeWidth, scale, bandHeight, config).width >= need then
			return scale
		end
		scale = math.max(config.scaleMin, scale - 0.01)
	end
	return config.scaleMin
end

return TouchLayout
