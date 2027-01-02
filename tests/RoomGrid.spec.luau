--!strict
-- Lưới ô phòng riêng (GĐ2.2): đặt, dời, xoay, không chồng lấn, không ra ngoài lưới, phòng mặc định.
local Config = require("../src/Shared/Config/Room")
local Profile = require("../src/Shared/Core/Profile")
local RoomGrid = require("../src/Shared/Systems/RoomGrid")
local RoomObjects = require("../src/Shared/Data/RoomObjects")

local defs = RoomObjects.byId

local function emptyRoom(): Profile.Room
	return { level = 1, objects = {} }
end

local counter = 0
local function uid(): string
	counter += 1
	return `room{counter}`
end

return function(t)
	t.test(
		"phòng mặc định có 1 rương kho, 1 bàn chế tạo, 1 giường, 1 giá treo, không chồng lấn",
		function()
			local room = emptyRoom()
			local added = RoomGrid.seed(room, defs, Config.defaults, uid)
			t.eq(#added, #Config.defaults, "đặt đủ mọi món mặc định")
			local roles: { [string]: number } = {}
			for _, object in room.objects do
				local role = defs[object.kind].kind
				roles[role] = (roles[role] or 0) + 1
			end
			t.eq(roles.chest, 1, "1 rương")
			t.eq(roles.bench, 1, "1 bàn")
			t.eq(roles.bed, 1, "1 giường")
			t.eq(roles.rack, 1, "1 giá treo")
			t.eq(#RoomGrid.validate(room, defs), 0, "phòng mặc định hợp lệ")
		end
	)

	t.test("phòng đã có đồ thì không đặt thêm phòng mặc định", function()
		local room = emptyRoom()
		RoomGrid.seed(room, defs, Config.defaults, uid)
		local again = RoomGrid.seed(room, defs, Config.defaults, uid)
		t.eq(#again, 0, "không đặt lần hai")
		t.eq(#room.objects, #Config.defaults, "số món giữ nguyên")
	end)

	t.test("xoay nấc lẻ đổi chiều rộng và chiều sâu", function()
		local chest = defs.chest_basic
		local w0, d0 = RoomGrid.footprint(chest, 0)
		local w1, d1 = RoomGrid.footprint(chest, 1)
		t.eq(w0, chest.size.x)
		t.eq(d0, chest.size.y)
		t.eq(w1, chest.size.y)
		t.eq(d1, chest.size.x)
	end)

	t.test(
		"đặt món chồng lên món khác hay ra ngoài lưới thì không được, phòng giữ nguyên",
		function()
			local room = emptyRoom()
			local size = RoomGrid.size(1)
			t.ok(RoomGrid.place(room, defs, size, { uid = "a", kind = "chest_basic", x = 1, y = 1, turn = 0 }))
			local ok, reason =
				RoomGrid.place(room, defs, size, { uid = "b", kind = "chest_basic", x = 2, y = 1, turn = 0 })
			t.eq(ok, false)
			t.eq(reason, "overlap")
			ok, reason =
				RoomGrid.place(room, defs, size, { uid = "c", kind = "chest_basic", x = size.width, y = 1, turn = 0 })
			t.eq(ok, false, "rương 2 ô đặt ở cột cuối thì lòi ra ngoài")
			t.eq(reason, "outside")
			ok, reason = RoomGrid.place(room, defs, size, { uid = "d", kind = "chest_basic", x = 0, y = 1, turn = 0 })
			t.eq(reason, "outside")
			ok, reason = RoomGrid.place(room, defs, size, { uid = "e", kind = "nothing_here", x = 4, y = 4, turn = 0 })
			t.eq(reason, "unknown_kind")
			ok, reason = RoomGrid.place(room, defs, size, { uid = "a", kind = "bed_basic", x = 5, y = 5, turn = 0 })
			t.eq(reason, "duplicate", "uid đã có thì không thêm")
			t.eq(#room.objects, 1, "chỉ còn món đầu tiên")
			t.eq(ok, false)
		end
	)

	t.test("dời và xoay: hợp lệ thì đổi, không hợp lệ thì món nằm yên", function()
		local room = emptyRoom()
		local size = RoomGrid.size(1)
		RoomGrid.place(room, defs, size, { uid = "chest", kind = "chest_basic", x = 1, y = 1, turn = 0 })
		RoomGrid.place(room, defs, size, { uid = "bed", kind = "bed_basic", x = 4, y = 1, turn = 0 })
		-- Xoay rương tại chỗ: chiếm (1,1) và (1,2).
		t.ok(RoomGrid.move(room, defs, size, "chest", 1, 1, 1), "xoay tại chỗ được")
		local chest = RoomGrid.find(room, "chest") :: Profile.RoomObject
		t.eq(chest.turn, 1)
		-- Dời giường sang chồng lên rương: không được.
		local ok, reason = RoomGrid.move(room, defs, size, "bed", 1, 2, 0)
		t.eq(ok, false)
		t.eq(reason, "overlap")
		local bed = RoomGrid.find(room, "bed") :: Profile.RoomObject
		t.eq(bed.x, 4, "giường nằm yên")
		t.eq(bed.y, 1, "giường nằm yên")
		-- Dời món sang chỗ chính nó đang chiếm một phần: được (không tính chồng lên chính mình).
		t.ok(RoomGrid.move(room, defs, size, "bed", 4, 2, 0), "dời một ô xuống")
		-- Nấc xoay sai, tọa độ lẻ, món không có.
		t.eq(select(2, RoomGrid.move(room, defs, size, "bed", 4, 2, 4)), "bad_turn")
		t.eq(select(2, RoomGrid.move(room, defs, size, "bed", 4.5, 2, 0)), "outside")
		t.eq(select(2, RoomGrid.move(room, defs, size, "ghost", 1, 1, 0)), "missing")
		t.eq(#RoomGrid.validate(room, defs), 0)
	end)

	t.test("rương chiếm ô nên diện tích phòng giới hạn số rương", function()
		local room = emptyRoom()
		local size = RoomGrid.size(1)
		local count = 0
		while true do
			local x, y, turn = RoomGrid.firstFree(room, defs, size, "chest_basic")
			if x == nil then
				break
			end
			count += 1
			local ok = RoomGrid.place(
				room,
				defs,
				size,
				{ uid = `c{count}`, kind = "chest_basic", x = x :: number, y = y :: number, turn = turn :: number }
			)
			t.ok(ok, "chỗ trống tìm được phải đặt được")
			if count > 1000 then
				error("không dừng")
			end
		end
		local chest = defs.chest_basic
		t.eq(
			count,
			(size.width * size.depth - #Config.doorCells) // (chest.size.x * chest.size.y),
			"lấp kín lưới bằng rương 2 ô, trừ ô trước cửa"
		)
		for _, cell in Config.doorCells do
			t.eq(RoomGrid.occupancy(room, defs)[`{cell.x},{cell.y}`], nil, "ô trước cửa vẫn trống")
		end
		t.eq(#RoomGrid.validate(room, defs), 0, "không chồng lấn")
	end)

	t.test("không đặt hay dời món lên ô trước cửa thang máy (không chặn lối ra cửa)", function()
		local room = emptyRoom()
		local size = RoomGrid.size(1)
		local door = Config.doorCells[1]
		t.ok(RoomGrid.isDoor(door.x, door.y), "ô cửa theo Config")
		t.eq(RoomGrid.isDoor(1, 1), false, "ô góc không phải ô cửa")
		local ok, reason =
			RoomGrid.place(room, defs, size, { uid = "rack", kind = "rack_basic", x = door.x, y = door.y, turn = 0 })
		t.eq(ok, false)
		t.eq(reason, "door")
		t.ok(RoomGrid.place(room, defs, size, { uid = "bed", kind = "bed_basic", x = 6, y = 2, turn = 0 }))
		ok, reason = RoomGrid.move(room, defs, size, "bed", door.x, door.y, 0)
		t.eq(reason, "door", "dời giường lên ô cửa thì không được")
		local bed = RoomGrid.find(room, "bed") :: Profile.RoomObject
		t.eq(bed.x, 6, "giường nằm yên")
		local broken: Profile.Room =
			{ level = 1, objects = { { uid = "x", kind = "rack_basic", x = door.x, y = door.y, turn = 0 } } }
		t.eq(#RoomGrid.validate(broken, defs), 1, "kiểm phòng bắt món chặn cửa")
	end)

	t.test(
		"điểm hiện khi vào phòng: lùi xa cửa tới khi vướng đồ, không bao giờ đứng trong món",
		function()
			local room = emptyRoom()
			local size = RoomGrid.size(1)
			t.eq(RoomGrid.entryRow(room, defs, size, 3, 3), 3, "phòng trống: hàng xa nhất cho phép")
			t.eq(RoomGrid.entryRow(room, defs, size, 3, 99), size.depth, "không ra ngoài phòng")
			t.ok(RoomGrid.place(room, defs, size, { uid = "r", kind = "rack_basic", x = 3, y = 3, turn = 0 }))
			t.eq(RoomGrid.entryRow(room, defs, size, 3, 3), 2, "dừng trước món")
			t.ok(RoomGrid.place(room, defs, size, { uid = "s", kind = "rack_basic", x = 3, y = 2, turn = 0 }))
			t.eq(RoomGrid.entryRow(room, defs, size, 3, 3), 1, "chỉ còn ô cửa")
		end
	)

	t.test("kiểm phòng bắt chồng lấn, ra ngoài lưới, uid trùng trong dữ liệu hỏng", function()
		local room: Profile.Room = {
			level = 1,
			objects = {
				{ uid = "a", kind = "chest_basic", x = 1, y = 1, turn = 0 },
				{ uid = "b", kind = "bed_basic", x = 2, y = 1, turn = 0 },
				{ uid = "a", kind = "rack_basic", x = 9, y = 1, turn = 0 },
			},
		}
		local problems = RoomGrid.validate(room, defs)
		t.ok(#problems >= 3, `cần ít nhất 3 lỗi, có {#problems}: {table.concat(problems, "; ")}`)
	end)

	t.test("tâm của món tính theo ô và góc xoay", function()
		local object: Profile.RoomObject = { uid = "a", kind = "chest_basic", x = 1, y = 1, turn = 0 }
		local cx, cz, yaw = RoomGrid.center(object, defs.chest_basic, 4)
		t.eq(cx, 4, "rương 2 ô: tâm x ở giữa 8 stud")
		t.eq(cz, 2)
		t.eq(yaw, 0)
		object.turn = 1
		cx, cz, yaw = RoomGrid.center(object, defs.chest_basic, 4)
		t.eq(cx, 2)
		t.eq(cz, 4)
		t.eq(yaw, 90)
	end)

	t.test("bậc phòng chưa có số thì dùng bậc thấp hơn gần nhất", function()
		local one = RoomGrid.size(1)
		local five = RoomGrid.size(5)
		t.eq(RoomGrid.size(99).width, five.width)
		t.eq(RoomGrid.size(0).width, one.width)
	end)
end
