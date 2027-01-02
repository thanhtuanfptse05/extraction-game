--!strict
local RoomGrid = require("../src/Shared/Systems/RoomGrid")
local RoomObjects = require("../src/Shared/Data/RoomObjects")
return function(t)
	t.test("RoomObjects giữ khung Bàn Nâng Cấp (bench_upgrade) đặt được lên lưới phòng", function()
		local def = RoomObjects.byId.bench_upgrade
		t.eq(def ~= nil, true)
		t.eq(def.kind, "bench")
		local room = { level = 2, objects = {} }
		local ok = RoomGrid.place(room, RoomObjects.byId, RoomGrid.size(2), {
			uid = "u_up",
			kind = "bench_upgrade",
			x = 5,
			y = 5,
			turn = 0,
		})
		t.eq(ok, true)
	end)
end
