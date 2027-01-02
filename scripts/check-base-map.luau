--!strict
-- Kiểm sảnh căn cứ dựng tay trong một file place theo hợp đồng Contracts/BaseMarkers (docs/base-map.md).
-- Lưu place căn cứ ra file (Studio: File > Save to File As... .rbxl), rồi chạy:
--   lune run scripts/check-base-map <file.rbxl>
-- In khối thiếu và khối sai; thoát mã 1 nếu có lỗi. Place không có folder Workspace.BaseMap nghĩa là sảnh khối xám
-- (dựng lúc chạy, server tự kiểm khi Play), script báo vậy và dừng.

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local BaseMapCheck = require("../src/Shared/Systems/BaseMapCheck")
local BaseMarkers = require("../src/Shared/Contracts/BaseMarkers")
local Strings = require("../src/Shared/Localization/Strings")

local file = process.args[1]
if file == nil or not fs.isFile(file) then
	print("Dùng: lune run scripts/check-base-map <file.rbxl>")
	process.exit(2)
end

local game = roblox.deserializePlace(fs.readFile(file :: string))
local workspace = game:GetService("Workspace")
if workspace:FindFirstChild(BaseMarkers.Folder) == nil then
	print(
		`{file}: không có Workspace.{BaseMarkers.Folder}; lúc chạy server dựng sảnh khối xám và tự kiểm (xem Output khi Play).`
	)
	process.exit(0)
end

local tagSet: { [string]: boolean } = {}
for _, tag in BaseMarkers.Tags :: { [string]: string } do
	tagSet[tag] = true
end

local markers: { BaseMapCheck.Marker } = {}
for _, instance in workspace:GetDescendants() do
	local tags = {}
	for _, tag in instance:GetTags() do
		if tagSet[tag] then
			table.insert(tags, tag)
		end
	end
	if #tags > 0 then
		table.insert(markers, {
			path = instance:GetFullName(),
			className = instance.ClassName,
			isPart = instance:IsA("BasePart"),
			tags = tags,
			attributes = instance:GetAttributes(),
		})
	end
end

local problems = BaseMapCheck.run(markers, function(key: string): boolean
	return (Strings :: any)[key] ~= nil
end)
for _, problem in problems do
	print(`{if problem.level == "error" then "LỖI" else "cảnh báo"}: {problem.text}`)
end
local errors = BaseMapCheck.errors(problems)
print(`{file}: {#markers} khối có tag, {errors} lỗi, {#problems - errors} cảnh báo`)
if errors > 0 then
	process.exit(1)
end
