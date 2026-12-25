--!strict
-- Bản đi thử vỏ map Hồ Marlow (phiếu DM4, điểm dừng 1): cùng hình học, điểm vào và điểm rút với Map08 nhưng không có
-- địch, không có hòm và luôn là 14 giờ, để đi xem map mới khi lớp game chưa đặt lại theo mặt bằng mới.
-- Chỉ dùng khi đặt thuộc tính RaidMap = "map08_walk" trên Workspace ở chế độ Edit; không có trong bảng điều khiển.

local Map08 = require("./Map08")
local RaidLayout = require("../Util/RaidLayout")

local shapes: { RaidLayout.MinimapShape } = {}
for _, shape in Map08.minimap or ({} :: { RaidLayout.MinimapShape }) do
	if shape.kind ~= "building" then -- nhà đã xếp lại, chỉ giữ hồ và tên khu
		table.insert(shapes, shape)
	end
end

local Map08Walk: RaidLayout.Layout = table.clone(Map08)
Map08Walk.id = "map08_walk"
Map08Walk.sites = {}
Map08Walk.sitePoolUsed = nil
Map08Walk.fixedClock = 14
Map08Walk.picture = nil -- ảnh chụp map cũ
Map08Walk.minimap = shapes

return Map08Walk
