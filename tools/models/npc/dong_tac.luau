--!strict
-- Ghi góc khớp của động tác đứng ra tệp cho quay.py dựng ảnh động: cùng bảng và cùng phép tính với game.
--   lune run tools/models/npc/dong_tac <tệp ra> <số khung> <khung mỗi giây>
--   lune run tools/models/npc/dong_tac <tệp ra> <số khung> di       (n12 trở đi: bước đi, đúng một sải chân)
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local NpcCrowdParts = require("../../../src/Shared/Models/NpcCrowdParts")
local NpcIdle = require("../../../src/Shared/Util/NpcIdle")
local NpcCrowd = require("../../../src/Shared/Config/NpcCrowd")
local NpcWalk = require("../../../src/Shared/Util/NpcWalk")
local Npcs = require("../../../src/Shared/Config/Npcs")

local path, frames = process.args[1], tonumber(process.args[2]) :: number
local out: { [string]: { NpcIdle.Pose } } = {}
if process.args[3] == "di" then
	for id, gait in NpcCrowd.gait do
		out[id] = {}
		local leg = NpcCrowdParts[id].joints.ChanT.at[2]
		local stride = 4 * leg * math.sin(math.rad(gait.swing))
		for frame = 0, frames - 1 do
			local pose, drop = NpcWalk.pose(gait, leg, 1, frame / frames * stride, stride, 0, NpcCrowd.still[id])
			table.insert(out[id], pose);
			(out[id][frame + 1] :: any).ha = drop
		end
	end
	fs.writeFile(path, serde.encode("json", out))
	process.exit(0)
end
local rate = tonumber(process.args[3]) :: number
for id, list in Npcs.idle do
	out[id] = {}
	for frame = 0, frames - 1 do
		-- Nửa sau: có người đứng gần.
		local near = math.clamp((frame - frames * 0.35) / rate / Npcs.nearTime, 0, 1)
		table.insert(out[id], NpcIdle.pose({ Npcs.common, list }, Npcs.still[id], frame / rate, near))
	end
end
fs.writeFile(path, serde.encode("json", out))
