--!strict
-- Map Hồ Marlow mới với lớp địch và hòm (phiếu DM4, chặng 7): vỏ map, ảnh bản đồ và giờ cố định như bản đi thử
-- Map08Walk, thêm địch, hòm, điểm vào và điểm rút trong Config/Map08NewSites. Điểm vào và điểm rút chọn sau khi địch
-- và hòm đã đặt xong (Tuán duyệt 25/12, câu 47 và 57); hình trạm rút: câu 58 và 59.
-- Dùng khi đặt thuộc tính RaidMap = "map08_new" trên Workspace ở chế độ Edit; chưa có trong bảng điều khiển.

local Map08NewSites = require("./Map08NewSites")
local Map08Walk = require("./Map08Walk")
local RaidLayout = require("../Util/RaidLayout")

local Map08New: RaidLayout.Layout = table.clone(Map08Walk)
Map08New.id = "map08_new"
Map08New.playerSpawns = Map08NewSites.spawns
Map08New.extractionPoints = Map08NewSites.extracts
Map08New.extractCamp = Map08NewSites.extractCamp
Map08New.sites = Map08NewSites.sites
Map08New.sitePoolUsed = Map08NewSites.sitePoolUsed
Map08New.topCrates = Map08NewSites.topCrates
Map08New.lampBrightness = 0 -- không còn ban đêm (Tuán 25/12), không cần đèn trại

return Map08New
