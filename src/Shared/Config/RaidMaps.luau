--!strict
-- Các map trận và cách chọn map cho một trận (Util/RaidLayout.pick, Util/RaidMap).
--   1. Server riêng nhận layout từ vé trận. Nếu thiếu vé, Workspace của place có thuộc tính chuỗi RaidMap (đặt trong Edit, trước Play) trùng một tên dưới đây: dùng map đó.
--      Ví dụ RaidMap = "test" để thử map xám ở place đã có MAP08.
--   2. Không thì map dựng sẵn đầu tiên trong `order` mà Workspace có thư mục hình học của nó (Map08...).
--   3. Không có map dựng sẵn nào: `fallback` (map thử xám, như chặng A).
-- Thêm map mới: thêm bảng trong Config, thêm vào `maps` và `order`. Không phải sửa Service hay Controller.

local Map08 = require("./Map08")
local Map08New = require("./Map08New")
local Map08Walk = require("./Map08Walk")
local Marlow2 = require("./Marlow2")
local RaidLayout = require("../Util/RaidLayout")
local TestMap = require("./TestMap")
local Types = require("../Contracts/Types")

-- Hai phiên bản dùng cùng điều kiện vào trận.
local marlowLevels: { [string]: Types.LevelRules } = {
	easy = { maxSquad = 2, tierMax = 3, valueCap = 3000 },
	-- CX-029 (D-013, D-102): mở sẵn mức Thường và Khó hỗ trợ tổ đội tối đa 3 người (sàn/trần là TẠM).
	normal = { maxSquad = 3, tierMin = 2, tierMax = 5, valueFloor = 800, valueCap = 12000 },
	hard = { maxSquad = 3, tierMin = 3, tierMax = 7, valueFloor = 2500, valueCap = 35000 },
}

return {
	maps = { test = TestMap, map08 = Map08, map08_walk = Map08Walk, map08_new = Map08New, marlow2 = Marlow2 } :: { [string]: RaidLayout.Layout },
	-- Bảng điều khiển ở bãi xe (hợp đồng GĐ3.0, D-014, D-102): tên map, các mức có, luật vào của từng mức. Khóa như
	-- `maps`. Thiếu mức là map không có mức đó (ô mờ, viền nét đứt, bản vẽ GĐ3.1-1a). Mọi số là TẠM.
	-- Map dễ chỉ có trần (D-014). Trần và sàn tính riêng từng người, món mòn tính giá theo độ bền còn lại (D-102).
	catalog = {
		map08_new = {
			nameKey = "squad.map_first",
			levels = marlowLevels,
		},
		marlow2 = {
			nameKey = "squad.map_marlow2",
			devOnly = true,
			levels = marlowLevels,
		},
		-- Map thử xám xếp mức khó, chỉ hiện ở game Dev, để thử sàn giá trị, giới hạn dưới của giáp và tổ đội 3 người.
		test = {
			nameKey = "squad.map_test",
			devOnly = true,
			levels = {
				hard = { maxSquad = 3, tierMin = 2, tierMax = 7, valueCap = 20000, valueFloor = 500 },
			},
		},
	} :: { [string]: Types.RaidMapInfo },
	-- Thứ tự map trong bảng điều khiển (Util/RaidPick.visible). Map chỉ có ở game Dev tự ẩn ở game chính.
	panel = { "map08_new", "marlow2", "test" },
	-- Lựa chọn khi chưa ai chọn gì (người mới, tổ đội mới).
	defaultPick = { map = "map08_new", level = "easy", mode = "pve" } :: Types.RaidPick,
	order = { "map08" },
	fallback = "test",
	attribute = "RaidMap", -- thuộc tính trên Workspace (ép map) và trên ReplicatedStorage (server báo client)
	-- Thuộc tính số trên ReplicatedStorage: điểm vào của trận đang chơi (server ghi mỗi trận). Client dùng để biết
	-- điểm rút nào mở khi map ghép điểm rút theo điểm vào (RaidLayout.openExtracts).
	spawnAttribute = "RaidSpawn",
}
