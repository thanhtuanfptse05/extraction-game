--!strict
-- Đặt 11 NPC và dời bốn quầy chợ trong một tệp place căn cứ 16B có sẵn (npc_places.luau). Chỉ đọc và ghi tệp trên máy.
--   lune run tools/base16/npc <vào.rbxl> <ra.rbxl>
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local NpcPlaces = require("./npc_places")

local input, output = process.args[1], process.args[2]
if input == nil or output == nil or input == output then
	print("Dùng: lune run tools/base16/npc <vào.rbxl> <ra.rbxl>")
	process.exit(2)
end
local game = roblox.deserializePlace(fs.readFile(input :: string))
local root = game:GetService("Workspace"):FindFirstChild("BaseMap")
assert(root, "Place này không có Workspace.BaseMap")
local moved = NpcPlaces.apply(roblox :: any, root)
fs.writeFile(output :: string, roblox.serializePlace(game))
print(`Đã dời {moved} quầy, đặt 11 NPC.`)
