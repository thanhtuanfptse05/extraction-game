--!strict
-- Map Hồ Marlow mới với lớp địch và hòm (phiếu DM4, chặng 7): vỏ map, ảnh bản đồ và giờ cố định như bản đi thử
-- Map08Walk, thêm địch, hòm, điểm vào và điểm rút trong Config/Map08NewSites. Điểm vào và điểm rút chọn sau khi địch
-- và hòm đã đặt xong (Tuán duyệt 25/12, câu 47 và 57); hình trạm rút: câu 58 và 59.
-- Layout Hồ Marlow ở bãi xe. Trong Studio, Workspace.RaidMap = "map08_new" cho phép chơi thẳng ở Marlow Lake.

local Map08NewSites = require("./Map08NewSites")
local Map08Walk = require("./Map08Walk")
local RaidLayout = require("../Core/RaidLayout")

local Map08New: RaidLayout.Layout = table.clone(Map08Walk)
Map08New.id = "map08_new"
-- CX-030, TẠM: Bến cá P07, điểm đi được ở Kho cá. Hai nhiệm vụ dùng chung quest_zone.
Map08New.questZone = { x = 2129.75, z = -57.25 }
Map08New.questZoneSize = 28
Map08New.playerSpawns = Map08NewSites.spawns
Map08New.extractionPoints = Map08NewSites.extracts
Map08New.extractCamp = Map08NewSites.extractCamp
Map08New.sites = Map08NewSites.sites
Map08New.sitePoolUsed = Map08NewSites.sitePoolUsed
Map08New.topCrates = Map08NewSites.topCrates
-- Cấp hòm theo mức (Tuán chốt 01/01/2027). Dễ: 1, 2, 3 và điểm trúng ra 4. Thường: 2, 3, 4, điểm trúng ra 5, riêng
-- một điểm mỗi trận ra 6. Khó: 3, 4, 5, điểm trúng ra 6, riêng một điểm mỗi trận ra 7. Chỗ hòm không đổi.
Map08New.crateLevels = {
	easy = { shift = 0, peak = 0 },
	normal = { shift = 1, peak = 1 },
	hard = { shift = 2, peak = 1 },
}
Map08New.lampBrightness = 0 -- không còn ban đêm (Tuán 25/12), không cần đèn trại

return Map08New
