--!strict
-- Thông số phòng riêng (phiếu GĐ2.2; D-012, D-018, D-089; bản vẽ GĐ2.6 bản 3, Tuán duyệt 22/12). Loại đồ đặt trong
-- phòng (cỡ trên lưới, số ô rương) nằm ở Data/RoomObjects (hợp đồng GĐ2.0). Mọi con số dưới đây là TẠM (GĐ2):
-- thiết kế chưa đặt giá trị, chỉnh khi chơi thử.
--
-- Lưới phòng: ô (x, y) với x = 1..width từ trái sang phải, y = 1..depth từ cửa vào trong (y = 1 là hàng sát tường có
-- cửa thang máy, trục z của Roblox). Đồ đặt trên lưới neo ở ô góc nhỏ nhất (x, y); xoay 90 độ mỗi nấc (turn 0..3),
-- nấc lẻ thì đổi hai cạnh.

export type Placement = { kind: string, x: number, y: number, turn: number }
export type Cell = { x: number, y: number }

-- Cỡ lưới theo bậc phòng (D-018, CX-028: 5 bậc cơ bản, mọi số là TẠM).
local levels: { [number]: { width: number, depth: number } } = {
	[1] = { width = 6, depth = 5 },
	[2] = { width = 7, depth = 6 },
	[3] = { width = 8, depth = 7 },
	[4] = { width = 9, depth = 8 },
	[5] = { width = 10, depth = 9 },
}

-- Phí nâng cấp phòng (CX-028: chỉ tốn Tiền, khóa là bậc đích 2..5, mọi số là TẠM).
local upgradeCosts: { [number]: number } = {
	[2] = 5000,
	[3] = 15000,
	[4] = 35000,
	[5] = 75000,
}

-- Ô trước cửa thang máy: không đặt món nào lên, để không chặn lối ra cửa (bản vẽ 3a, chú thích 2). Cửa và hòm nhận
-- đồ gắn ở tường phía y = 0, ngoài lưới, không dời được.
local doorCells: { Cell } = {
	{ x = 3, y = 1 },
}

-- Phòng mặc định khi người chơi chưa có gì trong phòng: 1 rương kho, 1 bàn chế tạo, 1 giường (D-018) và 1 giá treo
-- (phiếu GĐ2). Vị trí theo bản vẽ 3a: rương và bàn sát tường trong cùng, giường dọc tường phải, giá bên trái.
local defaults: { Placement } = {
	{ kind = "chest_basic", x = 1, y = 5, turn = 0 },
	{ kind = "bench_basic", x = 4, y = 5, turn = 0 },
	{ kind = "bed_basic", x = 6, y = 3, turn = 0 },
	{ kind = "rack_basic", x = 1, y = 2, turn = 0 },
}

for _, size in levels do
	table.freeze(size)
end
for _, cell in doorCells do
	table.freeze(cell)
end
for _, placement in defaults do
	table.freeze(placement)
end

-- Chỗ đặt các phòng trong server căn cứ: mỗi người một khối xám riêng, xếp thành dãy theo trục x, cao hẳn trên căn cứ
-- nên không đi bộ tới được (chỉ vào bằng thang máy). Ô số n (RoomSession.join) có tâm sàn ở
-- (gốc.X + (n - 1) * spacing, gốc.Y, gốc.Z). Gốc là vị trí mốc dãy phòng (tag BaseMarkers.Tags.RoomRow) nếu map căn
-- cứ có đặt; không có mốc thì là (originX, originY, originZ) dưới đây (docs/base-map.md).
local placement = {
	originX = 0,
	originY = 400,
	originZ = 0,
	spacing = 60, -- lớn hơn cỡ phòng lớn nhất cộng tường
}

-- Tag CollectionService do RoomService đặt trên khối của phòng. Tag trên khối của sảnh (thang máy, NPC khởi đầu, điểm
-- ra sảnh, mốc dãy phòng) ở Contracts/BaseMarkers.
local tags = {
	door = "RoomDoor", -- cửa thang máy trong phòng
	chest = "StashChest", -- rương kho (kèm tag "Container" của ContainerService)
	mailbox = "StashMailbox", -- hòm nhận đồ (kèm "Container")
	rack = "GearRack", -- giá treo bộ đồ (kèm "Container")
	bed = "RoomBed",
}

-- Chiều cao khối xám của từng loại đồ đặt trong phòng (stud), theo `kind` của Data/RoomObjects.
local heights: { [string]: number } = {
	chest = 3,
	bench = 3.5,
	bed = 1.5,
	rack = 6.5,
}

-- Hình nhỏ của màn phòng riêng, thang máy, gói khởi đầu (bản vẽ GĐ2.6, ký hiệu b-* trong docs/design/GD2/nguon/gd2.js
-- và g-lock của GĐ1): ảnh assets/export/icons/ui_room_*.png 128 x 128, tải lên bằng tools/models/tai_len.py.
-- Tải lên 23/12 (Approved, quyền Use cho game Dev; mã ghi trong assets/export/tai_len.json). Để nil thì chỗ của hình
-- vẫn giữ nhưng để trống.
local icons = {
	chest = "rbxassetid://140446450931062" :: string?,
	bench = "rbxassetid://83564404503704" :: string?,
	bed = "rbxassetid://130506997154913" :: string?,
	rack = "rbxassetid://136362526361196" :: string?,
	lift = "rbxassetid://116478636682419" :: string?,
	mail = "rbxassetid://93690620114810" :: string?,
	eye = "rbxassetid://70994676716676" :: string?,
	user = "rbxassetid://131156064369705" :: string?,
	lock = "rbxassetid://130723357965674" :: string?,
}

return table.freeze({
	icons = table.freeze(icons),
	levels = table.freeze(levels),
	upgradeCosts = table.freeze(upgradeCosts),
	maxLevel = 5, -- TẠM (CX-028)
	doorCells = table.freeze(doorCells),
	defaults = table.freeze(defaults),
	cellSize = 4, -- TẠM: stud mỗi ô lưới
	bedHealthPerSecond = 2, -- TẠM: máu hồi mỗi giây khi nằm giường (bản vẽ 3b: "+2 máu mỗi giây")
	-- TẠM (D-100, Tuán 23/12: nằm giường hồi chậm máu, thể lực): thể lực hồi thêm mỗi giây khi nằm, cộng vào mức tự hồi
	-- khi đứng yên của Config/Movement. Đói, khát không hồi; trạng thái xấu không chữa.
	bedStaminaPerSecond = 2,
	placement = table.freeze(placement),
	tags = table.freeze(tags),
	heights = table.freeze(heights),
	wallHeight = 10, -- TẠM: stud
	-- Khoảng bấm được (stud) của thang máy, cửa phòng, giường, NPC khởi đầu; server kiểm thêm 2 stud cho lệch mạng.
	interactRange = 8,
	-- TẠM: khoảng hiện nhắc của cửa thang máy trong phòng (stud), ngắn hơn để đứng ở hòm nhận đồ, giá treo gần đó
	-- thì F không mở nhầm cửa (chạy thử 22/12).
	doorPromptRange = 5,
	-- Nằm giường mà nhân vật lệch khỏi chỗ nằm quá chừng này (stud) là đã đứng dậy đi.
	bedLeaveDistance = 2,
	-- Giây giữa hai lần xét ai đang đứng trong phòng nào (RoomService).
	checkInterval = 0.25,
})
