--!strict
-- Chế độ Xây dựng: khung chọn món không che ô sàn.
local RoomView = require("../src/Shared/Util/RoomView")

-- Cùng số với UI/BuildRoomScreen: cột danh mục, khung chọn món cao nhất (nâng giường), phòng bậc 5.
local function input(w: number, h: number, room: { number }): RoomView.Input
	local column = math.min(1, (h - 62 - 8) / (414 + 51 + 224 + 17), w / 1170)
	local from = (24 + 345 * column) / w
	local panel = math.min(1, h / 630, w / 1170)
	local distance = room[1] * 4 * math.max(1, 1.1 / ((1 - from) * w / h))
	return {
		screenWidth = w,
		screenHeight = h,
		fov = 41,
		from = from,
		to = 1,
		width = room[1] * 4,
		depth = room[2] * 4,
		offset = { 0.8 * distance, 1.38 * distance, 1.12 * distance },
		panelLeft = w - 24 - 300 * panel,
		panelTop = h - 26 - 234 * panel,
	}
end

return function(t)
	t.test(
		"không ô sàn nào nằm dưới khung chọn món, phòng vẫn nằm bên phải cột danh mục",
		function()
			for _, size in { { 1100, 600 }, { 1280, 720 }, { 1366, 768 }, { 1920, 1080 } } do
				for _, room in { { 6, 5 }, { 8, 7 }, { 10, 9 } } do
					local view = input(size[1], size[2], room)
					local move = RoomView.move(view)
					for x = -room[1] * 2, room[1] * 2, 4 do
						for z = -room[2] * 2, room[2] * 2, 4 do
							local px, py = RoomView.project(view, move, x, z)
							t.ok(
								not (px > view.panelLeft and py > view.panelTop),
								`{size[1]}x{size[2]} phòng {room[1]}: điểm {x}, {z} bị che`
							)
							t.ok(px >= view.from * view.screenWidth, `điểm {x}, {z} chui dưới cột danh mục`)
						end
					end
				end
			end
		end
	)

	t.test("khung không chạm sàn thì phòng giữ nguyên chỗ", function()
		local view = input(1920, 1080, { 6, 5 })
		view.panelLeft = 1900
		t.eq(RoomView.move(view), 0)
	end)

	t.test("giữa phòng nằm giữa phần màn còn lại", function()
		local view = input(1280, 720, { 6, 5 })
		local x, y = RoomView.project(view, 0, 0, 0)
		t.ok(math.abs(x - (view.from + 1) / 2 * 1280) < 0.01)
		t.ok(math.abs(y - 360) < 0.01)
	end)
end
