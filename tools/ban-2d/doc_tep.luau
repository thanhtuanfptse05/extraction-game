--!strict
-- Đọc một tệp place đã tải về. Từ gốc repo:
--   lune run tools/ban-2d/doc_tep <vào.rbxl> <BaseMap | Map08> <ra.json>
-- Tệp place lấy từ Studio: File > Download a Copy. Không đưa tệp place hay tệp đọc ra vào repo.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local doc = require("./doc")

local vao, ten, ra = process.args[1], process.args[2], process.args[3]
assert(vao and ten and ra, "Cần: <vào.rbxl> <tên thư mục map trong Workspace> <ra.json>")
local game_ = roblox.deserializePlace(fs.readFile(vao))
local goc = game_:GetService("Workspace"):FindFirstChild(ten)
assert(goc, "Workspace không có " .. ten)
local ds = doc(goc)
fs.writeFile(ra, serde.encode("json", { goc = ten, khoi = ds }))
print(ten, #ds, "khối")
