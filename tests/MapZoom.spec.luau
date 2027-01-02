--!strict
-- Phóng to, kéo bản đồ toàn màn (Shared/View/MapZoom).

local MapZoom = require("../src/Shared/View/MapZoom")

return function(t)
	local function near(a: number, b: number, what: string?)
		t.ok(math.abs(a - b) < 1e-9, `{what or "số"}: {a} khác {b}`)
	end

	t.test("bốn mức phóng, hết mức thì giữ nguyên", function()
		t.eq(MapZoom.step(1, 1), 2.5)
		t.eq(MapZoom.step(2.5, 1), 5)
		t.eq(MapZoom.step(5, 1), 8)
		t.eq(MapZoom.step(8, 1), 8)
		t.eq(MapZoom.step(8, -1), 5)
		t.eq(MapZoom.step(2.5, -1), 1)
		t.eq(MapZoom.step(1, -1), 1)
	end)

	t.test("thấy cả map thì map khớp khung và kéo không dời", function()
		local whole = MapZoom.whole()
		local x, y = MapZoom.offset(whole)
		near(x, 0)
		near(y, 0)
		local dragged = MapZoom.drag(whole, 0.4, -0.3)
		near(dragged.x, 0.5)
		near(dragged.y, 0.5)
	end)

	t.test("phóng to giữ điểm dưới con trỏ đứng yên", function()
		local view = MapZoom.zoomAt(MapZoom.whole(), 2.5, 0.6, 0.45)
		-- Điểm map ở (0,6; 0,45) vẫn nằm ở (0,6; 0,45) của khung.
		local x, y = MapZoom.offset(view)
		near(x + 0.6 * 2.5, 0.6)
		near(y + 0.45 * 2.5, 0.45)
	end)

	t.test("phóng to sát góc và kéo quá tay: khung không ra ngoài map", function()
		local corner = MapZoom.zoomAt(MapZoom.whole(), 2.5, 0, 1)
		near(corner.x, 0.2)
		near(corner.y, 0.8)
		local far = MapZoom.drag(corner, 9, -9)
		near(far.x, 0.2)
		near(far.y, 0.8)
		local other = MapZoom.drag(corner, -9, 9)
		near(other.x, 0.8)
		near(other.y, 0.2)
	end)

	t.test("kéo sang phải thì thấy phần bên trái của map", function()
		local view = MapZoom.drag({ zoom = 2.5, x = 0.5, y = 0.5 }, 0.25, 0)
		near(view.x, 0.4)
		near(view.y, 0.5)
	end)

	t.test("phóng to thì chỉ vài ô ảnh nét nằm trong khung", function()
		local function count(view: MapZoom.View): number
			local n = 0
			for row = 0, 3 do
				for column = 0, 3 do
					if MapZoom.overlaps(view, (column + 0.5) / 4, (row + 0.5) / 4, 0.25) then
						n += 1
					end
				end
			end
			return n
		end
		t.eq(count({ zoom = 8, x = 0.375, y = 0.375 }), 1)
		t.eq(count({ zoom = 8, x = 0.5, y = 0.5 }), 4)
		t.eq(count({ zoom = MapZoom.DETAIL, x = 0.5, y = 0.375 }), 2)
		t.eq(count(MapZoom.whole()), 16)
	end)

	t.test("bấm nút phóng khi đứng sát mép map: người chơi vẫn trong khung ở mọi mức", function()
		local view = MapZoom.whole()
		for _, level in { 2.5, 5, 8, 5, 2.5 } do
			view = MapZoom.zoomTo(view, level, 0.93, 0.06)
			t.eq(MapZoom.contains(view, 0.93, 0.06, 0.02), true)
		end
		-- Đã tự kéo đi chỗ khác thì giữ giữa khung.
		local kept = MapZoom.zoomTo({ zoom = 2.5, x = 0.4, y = 0.6 }, 5)
		near(kept.x, 0.4)
		near(kept.y, 0.6)
	end)

	t.test("dấu ngoài khung thì ẩn", function()
		local view = { zoom = 2.5, x = 0.5, y = 0.5 }
		t.eq(MapZoom.contains(view, 0.6, 0.5, 0), true)
		t.eq(MapZoom.contains(view, 0.71, 0.5, 0), false)
		t.eq(MapZoom.contains(view, 0.69, 0.5, 0.05), false)
		t.eq(MapZoom.contains(MapZoom.whole(), 1, 0, 0), true)
	end)
end
