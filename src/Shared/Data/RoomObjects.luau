--!strict
-- Đồ đặt trên lưới phòng riêng (D-012, D-018; hợp đồng GĐ2.0). Phòng mặc định có 1 rương kho, 1 bàn chế
-- tạo, 1 giường; giá treo bộ đồ thêm theo D-089.
-- TẠM: mọi số ở đây (cỡ trên lưới, số ô rương) là thông số test, thiết kế chưa đặt giá trị; Tuán chỉnh
-- khi chơi thử. Loại rương tốt hơn và công thức chế là việc của GĐ4.4.

local Types = require("../Contracts/Types")

local list: { Types.RoomObjectDef } = {
	{
		id = "chest_basic",
		kind = "chest",
		nameKey = "room.object.chest_basic.name",
		size = { x = 2, y = 1 },
		cells = 30, -- TẠM
	},
	{
		id = "bench_basic",
		kind = "bench",
		nameKey = "room.object.bench_basic.name",
		size = { x = 2, y = 1 },
	},
	{
		id = "bed_basic",
		kind = "bed",
		nameKey = "room.object.bed_basic.name",
		size = { x = 1, y = 2 },
	},
	{
		id = "rack_basic",
		kind = "rack",
		nameKey = "room.object.rack_basic.name",
		size = { x = 1, y = 1 },
	},
}

-- Giữ khung bench_upgrade (Bàn Nâng Cấp) theo CX-028 để mở rộng nâng cấp riêng về sau.
for _, id in { "bench_weapon", "bench_med", "bench_gear", "bench_food", "bench_salvage", "bench_upgrade" } do
	table.insert(list, { id = id, kind = "bench", nameKey = "craft." .. id, size = { x = 2, y = 1 } })
end

local byId: { [string]: Types.RoomObjectDef } = {}
for _, def in list do
	byId[def.id] = table.freeze(def)
end

return table.freeze({
	list = table.freeze(list),
	byId = table.freeze(byId),
})
