--!strict
-- Ghi góc khớp của động tác đứng ra tệp cho quay.py dựng ảnh động: cùng bảng và cùng phép tính với game.
--   lune run tools/models/npc/dong_tac <tệp ra> <số khung> <khung mỗi giây>
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local NpcIdle = require("../../../src/Shared/Util/NpcIdle")
local Npcs = require("../../../src/Shared/Config/Npcs")

local path, frames, rate = process.args[1], tonumber(process.args[2]) :: number, tonumber(process.args[3]) :: number
local out: { [string]: { NpcIdle.Pose } } = {}
for id, list in Npcs.idle do
	out[id] = {}
	for frame = 0, frames - 1 do
		-- Nửa sau: có người đứng gần.
		local near = math.clamp((frame - frames * 0.35) / rate / Npcs.nearTime, 0, 1)
		table.insert(out[id], NpcIdle.pose({ Npcs.common, list }, Npcs.still[id], frame / rate, near))
	end
end
fs.writeFile(path, serde.encode("json", out))
