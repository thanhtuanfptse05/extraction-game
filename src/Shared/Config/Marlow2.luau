--!strict
-- Cùng luật trận và hệ tọa độ của Hồ Marlow. Chỉ bản 2 dùng bộ điểm từ bản vẽ thứ hai.
local Map08New = require("./Map08New")
local Sites = require("./Marlow2Sites")
local RaidLayout = require("../Util/RaidLayout")

local Marlow2: RaidLayout.Layout = table.clone(Map08New)
Marlow2.id = "marlow2"
Marlow2.playerSpawns = Sites.spawns
Marlow2.extractionPoints = Sites.extracts
Marlow2.extractCamp = Sites.extractCamp
Marlow2.sites = Sites.sites
Marlow2.sitePoolUsed = Sites.sitePoolUsed
Marlow2.topCrates = Sites.topCrates

return Marlow2
