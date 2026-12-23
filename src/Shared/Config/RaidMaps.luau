--!strict
-- Các map trận và cách chọn map cho một trận (Util/RaidLayout.pick, Util/RaidMap).
--   1. Workspace của place có thuộc tính chuỗi RaidMap (đặt trong Edit, trước Play) trùng một tên dưới đây: dùng map đó.
--      Ví dụ RaidMap = "test" để thử map xám ở place đã có MAP08; RaidMap = "map08_p14" để thử riêng một POI của
--      MAP08 (Config/Map08P14, phiếu DM2).
--   2. Không thì map dựng sẵn đầu tiên trong `order` mà Workspace có thư mục hình học của nó (Map08...).
--   3. Không có map dựng sẵn nào: `fallback` (map thử xám, như chặng A).
-- Thêm map mới: thêm bảng trong Config, thêm vào `maps` và `order`. Không phải sửa Service hay Controller.

local Map08 = require("./Map08")
local Map08P14 = require("./Map08P14")
local RaidLayout = require("../Util/RaidLayout")
local TestMap = require("./TestMap")

return {
	maps = { test = TestMap, map08 = Map08, map08_p14 = Map08P14 } :: { [string]: RaidLayout.Layout },
	order = { "map08" },
	fallback = "test",
	attribute = "RaidMap", -- thuộc tính trên Workspace (ép map) và trên ReplicatedStorage (server báo client)
}
