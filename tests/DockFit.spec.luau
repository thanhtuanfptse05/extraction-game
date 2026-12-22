--!strict
-- Cụm giữa đáy (UI/Dock) trên điện thoại nằm trong khoảng trống cụm nút cảm ứng để lại, không chồng nút nào ở đáy
-- (lỗi P1 22/12, màn 780 x 360). Cùng năm cỡ màn với tests/TouchLayout.spec.
local Config = require("../src/Shared/Config/Touch")
local DockFit = require("../src/Shared/Util/DockFit")
local Hud = require("../src/Shared/Config/Hud")
local Style = require("../src/Client/UI/Kit/Style")
local TouchLayout = require("../src/Shared/Util/TouchLayout")

type Rect = { x0: number, y0: number, x1: number, y1: number }

local SCREENS = {
	{ name = "667 x 375 (iPhone SE)", w = 667, h = 375, safe = { x0 = 0, y0 = 36, x1 = 667, y1 = 375 } },
	{ name = "780 x 360 (Galaxy A16)", w = 780, h = 360, safe = { x0 = 32, y0 = 36, x1 = 748, y1 = 360 } },
	{ name = "844 x 390 (bản vẽ)", w = 844, h = 390, safe = { x0 = 47, y0 = 44, x1 = 797, y1 = 369 } },
	{ name = "932 x 430 (iPhone Pro Max)", w = 932, h = 430, safe = { x0 = 59, y0 = 44, x1 = 873, y1 = 409 } },
	{ name = "1180 x 820 (máy tính bảng)", w = 1180, h = 820, safe = { x0 = 0, y0 = 24, x1 = 1180, y1 = 800 } },
}

-- Co thêm nhỏ nhất còn đọc được (chữ 11 thành khoảng 8). Dưới mức này phải sửa bố cục, không co tiếp.
local MIN_FIT = 0.7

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

-- Hộp cụm giữa đáy trên màn như UI/Dock dựng: tâm theo DockFit, đáy cách đáy vùng an toàn phoneBottom, co theo fit.
local function dockRect(screen, height: number): (Rect, DockFit.Place)
	local safe = screen.safe
	local clusterScale =
		TouchLayout.clusterScale(screen.h, safe.x1 - safe.x0, Hud.dock.phoneWidth, Config.dockBand, Config)
	local band = TouchLayout.freeBottom(safe.x0, safe.x1, clusterScale, Config.dockBand, Config)
	local kit = Style.scaleFor(screen.h, true)
	-- Dock dùng DeviceSafeInsets: hai bên giống vùng an toàn của cụm nút, đáy là đáy vùng an toàn.
	local place = DockFit.place(band, safe.x0, safe.x1 - safe.x0, Hud.dock.phoneWidth, kit)
	local center = safe.x0 + place.x * (safe.x1 - safe.x0)
	local w = Hud.dock.phoneWidth * kit * place.fit
	local bottom = safe.y1 - Hud.dock.phoneBottom * kit
	return { x0 = center - w / 2, y0 = bottom - height * kit * place.fit, x1 = center + w / 2, y1 = bottom }, place
end

return function(t)
	t.test("không có khoảng trống (máy tính, cụm nút tắt): giữa màn, không co", function()
		local place = DockFit.place(nil, 0, 1280, Hud.dock.phoneWidth, 1)
		t.eq(place.x, 0.5)
		t.eq(place.fit, 1)
	end)

	t.test("tâm ở giữa khoảng trống, đổi sang tỉ lệ của gui; hẹp hơn thì co", function()
		local place = DockFit.place({ left = 100, right = 300, width = 200 }, 50, 400, 250, 1)
		t.eq(place.x, (200 - 50) / 400)
		t.eq(place.fit, 200 / 250)
		local wide = DockFit.place({ left = 100, right = 500, width = 400 }, 0, 600, 250, 1.2)
		t.eq(wide.fit, 1)
	end)

	-- Chiều cao cụm điện thoại: thường 103 (dải trạng thái 26 + 4 + khe 6 + thanh vũ khí 48, thêm hàng icon trạng
	-- thái xấu 26 + 4 khi có); dải cao tới Config.dockBand thì vẫn kiểm.
	for _, screen in SCREENS do
		for _, height in { 84, 114, Config.dockBand } do
			t.test(
				`{screen.name}, cụm cao {height}: không chồng nút nào ở đáy, nằm trong vùng an toàn`,
				function()
					local safe = screen.safe
					local rect, place = dockRect(screen, height)
					local clusterScale = TouchLayout.clusterScale(
						screen.h,
						safe.x1 - safe.x0,
						Hud.dock.phoneWidth,
						Config.dockBand,
						Config
					)
					for name, spot in Config.spots do
						local button = rectOf(spot, safe, clusterScale)
						t.eq(overlaps(rect, button), false, `chồng nút {name}`)
					end
					t.ok(rect.x0 >= safe.x0 and rect.x1 <= safe.x1, "ra ngoài vùng an toàn")
					t.ok(place.fit >= MIN_FIT, `co quá nhỏ: {place.fit}`)
				end
			)
		end
	end

	t.test("máy tính bảng đủ chỗ: giữ cỡ", function()
		local _, place = dockRect(SCREENS[5], Config.dockBand)
		t.eq(place.fit, 1)
	end)
end
