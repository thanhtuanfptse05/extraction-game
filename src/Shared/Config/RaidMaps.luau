--!strict
-- Các map trận và cách chọn map cho một trận (Util/RaidLayout.pick, Util/RaidMap).
--   1. Workspace của place có thuộc tính chuỗi RaidMap (đặt trong Edit, trước Play) trùng một tên dưới đây: dùng map đó.
--      Ví dụ RaidMap = "test" để thử map xám ở place đã có MAP08.
--   2. Không thì map dựng sẵn đầu tiên trong `order` mà Workspace có thư mục hình học của nó (Map08...).
--   3. Không có map dựng sẵn nào: `fallback` (map thử xám, như chặng A).
-- Thêm map mới: thêm bảng trong Config, thêm vào `maps` và `order`. Không phải sửa Service hay Controller.

local Map08 = require("./Map08")
local RaidLayout = require("../Util/RaidLayout")
local TestMap = require("./TestMap")

return {
	maps = { test = TestMap, map08 = Map08 } :: { [string]: RaidLayout.Layout },
	order = { "map08" },
	fallback = "test",
	attribute = "RaidMap", -- thuộc tính trên Workspace (ép map) và trên ReplicatedStorage (server báo client)
	-- Thuộc tính số trên ReplicatedStorage: điểm vào của trận đang chơi (server ghi mỗi trận). Client dùng để biết
	-- điểm rút nào mở khi map ghép điểm rút theo điểm vào (RaidLayout.openExtracts).
	spawnAttribute = "RaidSpawn",
}
