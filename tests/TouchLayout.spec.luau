--!strict
-- Chia đáy màn điện thoại giữa cụm nút cảm ứng và cụm giữa đáy (lỗi P1 22/12, màn 780 x 360).
local Config = require("../src/Shared/Config/Touch")
local Hud = require("../src/Shared/Config/Hud")
local TouchLayout = require("../src/Shared/Util/TouchLayout")

type Rect = { x0: number, y0: number, x1: number, y1: number }

-- Màn thử: cỡ màn và vùng an toàn (CoreUISafeInsets) ước theo máy thật nằm ngang: thanh trên của Roblox, tai thỏ,
-- lỗ camera, thanh vuốt. Máy tính bảng không có tai thỏ.
local SCREENS = {
	{ name = "667 x 375 (iPhone SE)", w = 667, h = 375, safe = { x0 = 0, y0 = 36, x1 = 667, y1 = 375 } },
	{ name = "780 x 360 (Galaxy A16)", w = 780, h = 360, safe = { x0 = 32, y0 = 36, x1 = 748, y1 = 360 } },
	{ name = "844 x 390 (bản vẽ)", w = 844, h = 390, safe = { x0 = 47, y0 = 44, x1 = 797, y1 = 369 } },
	{ name = "932 x 430 (iPhone Pro Max)", w = 932, h = 430, safe = { x0 = 59, y0 = 44, x1 = 873, y1 = 409 } },
	{ name = "1180 x 820 (máy tính bảng)", w = 1180, h = 820, safe = { x0 = 0, y0 = 24, x1 = 1180, y1 = 800 } },
}

-- Khung một nút trên màn (tính độc lập với TouchLayout).
local function rectOf(spot: Config.Spot, safe: Rect, scale: number): Rect
	local size = spot.size * scale
	local x0 = if spot.corner == "bottomLeft" or spot.corner == "topLeft"
		then safe.x0 + spot.x * scale
		else safe.x1 - spot.x * scale - size
	local y0 = if spot.corner == "topLeft" or spot.corner == "topRight"
		then safe.y0 + spot.y * scale
		else safe.y1 - spot.y * scale - size
	return { x0 = x0, y0 = y0, x1 = x0 + size, y1 = y0 + size }
end

local function overlaps(a: Rect, b: Rect): boolean
	return a.x0 < b.x1 and b.x0 < a.x1 and a.y0 < b.y1 and b.y0 < a.y1
end

-- Nút tròn: hai nút chạm nhau khi khoảng cách tâm nhỏ hơn tổng bán kính.
local function circlesTouch(a: Rect, b: Rect): boolean
	local dx = (a.x0 + a.x1) / 2 - (b.x0 + b.x1) / 2
	local dy = (a.y0 + a.y1) / 2 - (b.y0 + b.y1) / 2
	return math.sqrt(dx * dx + dy * dy) < (a.x1 - a.x0) / 2 + (b.x1 - b.x0) / 2
end

local function layout(screen: any): (number, TouchLayout.Band, Rect)
	local safe: Rect = screen.safe
	local need = Hud.dock.phoneWidth
	local scale = TouchLayout.clusterScale(screen.h, safe.x1 - safe.x0, need, Config.dockBand, Config)
	local band = TouchLayout.freeBottom(safe.x0, safe.x1, scale, Config.dockBand, Config)
	-- Cụm giữa đáy làm theo hợp đồng: tâm ở giữa khoảng trống, rộng không quá khoảng trống.
	local width = math.min(need, band.width)
	local centre = (band.left + band.right) / 2
	local dock = { x0 = centre - width / 2, x1 = centre + width / 2, y0 = safe.y1 - Config.dockBand, y1 = safe.y1 }
	return scale, band, dock
end

return function(t)
	for _, screen in SCREENS do
		t.test(`{screen.name}: cụm giữa đáy không chạm nút nào, đủ rộng`, function()
			local scale, band, dock = layout(screen)
			t.ok(band.width >= Hud.dock.phoneWidth, `khoảng trống {band.width} hẹp hơn {Hud.dock.phoneWidth}`)
			for name, spot in Config.spots do
				local rect = rectOf(spot, screen.safe, scale)
				t.ok(not overlaps(rect, dock), `nút {name} chạm cụm giữa đáy`)
			end
		end)

		t.test(`{screen.name}: nút nằm trong vùng an toàn, không chồng nhau, không nhỏ quá`, function()
			local scale = layout(screen)
			t.ok(scale >= Config.scaleMin and scale <= Config.scaleMax, "tỉ lệ trong khoảng cho phép")
			local rects: { [string]: Rect } = {}
			for name, spot in Config.spots do
				local rect = rectOf(spot, screen.safe, scale)
				t.ok(
					rect.x0 >= screen.safe.x0
						and rect.x1 <= screen.safe.x1
						and rect.y0 >= screen.safe.y0
						and rect.y1 <= screen.safe.y1,
					`nút {name} ra ngoài vùng an toàn`
				)
				t.ok(spot.size * scale >= 39, `nút {name} nhỏ hơn 39 điểm ảnh`)
				rects[name] = rect
			end
			for a, ra in rects do
				for b, rb in rects do
					-- Nút khóa chạy nằm trên cần (bản vẽ 9b), còn lại không chồng nhau.
					local pair = (a == "stick" and b == "sprintLock") or (a == "sprintLock" and b == "stick")
					if a < b and not pair then
						t.ok(not circlesTouch(ra, rb), `nút {a} chồng nút {b}`)
					end
				end
			end
		end)
	end

	for _, screen in SCREENS do
		t.test(
			`{screen.name}: vùng chạm (hộp vuông) của mọi nút cách nhau ít nhất 4 điểm ảnh`,
			function()
				local scale = layout(screen)
				local rects: { [string]: Rect } = {}
				for name, spot in Config.spots do
					rects[name] = rectOf(spot, screen.safe, scale)
				end
				for a, ra in rects do
					for b, rb in rects do
						if a < b then
							local grown = { x0 = ra.x0 - 4, y0 = ra.y0 - 4, x1 = ra.x1 + 4, y1 = ra.y1 + 4 }
							t.ok(
								not overlaps(grown, rb),
								`hộp nút {a} cách hộp nút {b} chưa tới 4 điểm ảnh`
							)
						end
					end
				end
			end
		)
	end

	for _, screen in SCREENS do
		t.test(
			`{screen.name}: vành pin của nút đèn cách bản đồ nhỏ ít nhất 4 điểm ảnh`,
			function()
				local scale = layout(screen)
				local spot = Config.spots.light
				local button = rectOf(spot, screen.safe, scale)
				local pad = (Config.ring.light - spot.size) / 2 * scale
				local ring = {
					x0 = button.x0 - pad - 4,
					y0 = button.y0 - pad - 4,
					x1 = button.x1 + pad + 4,
					y1 = button.y1 + pad + 4,
				}
				-- Bản đồ nhỏ (Config/Hud.phoneMinimap) ở tỉ lệ bộ khung 1 trên điện thoại và máy tính bảng thấp hơn 900.
				local map = Hud.phoneMinimap
				local minimap = {
					x0 = screen.safe.x1 - map.right - map.size,
					y0 = screen.safe.y0 + map.top,
					x1 = screen.safe.x1 - map.right,
					y1 = screen.safe.y0 + map.top + map.size,
				}
				t.ok(not overlaps(ring, minimap), "vành đèn chạm bản đồ nhỏ")
			end
		)
	end

	t.test("màn thấp thì cụm nút co theo chiều cao, máy tính bảng thì to ra có trần", function()
		t.ok(TouchLayout.heightScale(360, Config) < 1, "360 thấp hơn bản vẽ")
		t.eq(TouchLayout.heightScale(390, Config), 1)
		t.eq(TouchLayout.heightScale(2000, Config), Config.scaleMax)
	end)

	t.test("đáy quá hẹp thì cụm nút co thêm tới sàn, rồi dừng", function()
		local roomy = TouchLayout.clusterScale(390, 750, 316, Config.dockBand, Config)
		local tight = TouchLayout.clusterScale(390, 620, 316, Config.dockBand, Config)
		t.ok(tight < roomy, "chỗ hẹp thì co")
		t.eq(TouchLayout.clusterScale(390, 300, 316, Config.dockBand, Config), Config.scaleMin)
	end)

	t.test("khoảng trống tính từ nút cao nhất nằm trong dải đáy", function()
		-- Bảng nút riêng của test: nút thấp hẹp, nút cao rộng hơn. (Bảng thật từ GĐ3.10 có nút ngồi ở ngay đáy, thẳng
		-- cột với nút dùng nhanh, nên dải thấp hay cao đều rộng như nhau.)
		local config = table.clone(Config) :: any
		config.spots = {
			low = { size = 56, corner = "bottomRight", x = 103, y = 9 },
			high = { size = 56, corner = "bottomRight", x = 164, y = 71 },
		}
		local low = TouchLayout.freeBottom(0, 800, 1, 60, config)
		local high = TouchLayout.freeBottom(0, 800, 1, 140, config)
		t.eq(low.width, 800 - (103 + 56 + Config.dockGap))
		t.eq(high.width, 800 - (164 + 56 + Config.dockGap))
	end)
end
