--!strict
-- Thông số phòng riêng (phiếu GĐ2.2; D-012, D-018, D-089). Loại đồ đặt trong phòng (cỡ trên lưới, số ô rương)
-- nằm ở Data/RoomObjects (hợp đồng GĐ2.0). Mọi con số dưới đây là TẠM (GĐ2): thiết kế chưa đặt giá trị,
-- chỉnh khi chơi thử.
--
-- Lưới phòng: ô (x, y) với x = 1..width theo trục ngang, y = 1..depth theo chiều sâu (trục z của Roblox).
-- Đồ đặt trên lưới neo ở ô góc nhỏ nhất (x, y); xoay 90 độ mỗi nấc (turn 0..3), nấc lẻ thì đổi hai cạnh.

export type Placement = { kind: string, x: number, y: number, turn: number }

-- Cỡ lưới theo bậc phòng (D-018: nâng cấp cho rộng hơn, làm ở GĐ4). TẠM (GĐ2): bậc 1 rộng 8, sâu 6 ô.
local levels: { [number]: { width: number, depth: number } } = {
	[1] = { width = 8, depth = 6 },
}

-- Phòng mặc định khi người chơi chưa có gì trong phòng: 1 rương kho, 1 bàn chế tạo, 1 giường (D-018) và
-- 1 giá treo đặt sẵn để thử (phiếu GĐ2). Vị trí TẠM: dãy sát tường trong cùng (y lớn); cửa thang máy và hòm
-- nhận đồ ở phía y = 0, ngoài lưới.
local defaults: { Placement } = {
	{ kind = "chest_basic", x = 1, y = 6, turn = 0 },
	{ kind = "bench_basic", x = 4, y = 6, turn = 0 },
	{ kind = "rack_basic", x = 8, y = 6, turn = 0 },
	{ kind = "bed_basic", x = 8, y = 3, turn = 0 },
}

for _, size in levels do
	table.freeze(size)
end
for _, placement in defaults do
	table.freeze(placement)
end

return table.freeze({
	levels = table.freeze(levels),
	defaults = table.freeze(defaults),
	cellSize = 4, -- TẠM (GĐ2): stud mỗi ô lưới
	bedHealthPerSecond = 1, -- TẠM (GĐ2): máu hồi mỗi giây khi nằm giường (D-018: hồi từ từ)
})
