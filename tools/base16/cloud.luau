--!strict
-- Đổi Base 16B dùng mesh cục bộ thành bản dùng mesh đã có trên Roblox. Chỉ đọc và ghi tệp trên máy, không gửi gì đi.
--   lune run tools/base16/cloud <vào.rbxl> <ra.rbxl>            thiếu mã của mesh nào thì dừng, không ghi tệp
--   lune run tools/base16/cloud <vào.rbxl> <ra.rbxl> --thieu    liệt kê mesh thiếu mã, giữ chúng ở dạng cục bộ (chỉ để thử trên máy)
-- Bảng mã: tools/base16/cloud-ids.json, mỗi khóa có id và size (MeshSize trên Roblox, đã thu nhỏ lúc tải lên).
-- Mesh tải lên bằng GLB bị trình nhập của Roblox xoay 180 độ quanh Y, nên CFrame được xoay lại một lần.
-- Vị trí, Size, màu và khối va chạm riêng giữ nguyên.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

type Entry = { id: string, size: { number } }

local LOCAL = "^rbxasset://CuaHam16B/(.+)%.mesh$"
local input, output, flag = process.args[1], process.args[2], process.args[3]
if input == nil or output == nil or input == output or (flag ~= nil and flag ~= "--thieu") then
	print("Dùng: lune run tools/base16/cloud <vào.rbxl> <ra.rbxl> [--thieu]")
	process.exit(2)
end

local ids: { [string]: Entry } = serde.decode("json", fs.readFile("tools/base16/cloud-ids.json"))
local owner: { [string]: string } = {}
for key, entry in ids do
	assert(entry.id:match("^%d+$") and #entry.size == 3, `{key}: dòng sai trong cloud-ids.json`)
	assert(owner[entry.id] == nil, `{key} và {owner[entry.id]} trùng mã {entry.id}`)
	owner[entry.id] = key
end

local game = roblox.deserializePlace(fs.readFile(input :: string))
local root = game:GetService("Workspace"):FindFirstChild("BaseMap")
assert(root and root:GetAttribute("Revision") == "16B", "Cần place Base có BaseMap 16B")
assert(root:GetAttribute("MeshSource") == nil, "Place này đã đổi mesh rồi")

local turn = roblox.CFrame.Angles(0, math.pi, 0)
local missing: { [string]: number } = {}
local used: { [string]: boolean } = {}
local swapped, kept = 0, 0
for _, part in game:GetDescendants() do
	if not part:IsA("MeshPart") then
		continue
	end
	local key = string.match(part.MeshId, LOCAL)
	assert(key, `{part:GetFullName()}: MeshId lạ {part.MeshId}`)
	local entry = ids[key]
	if entry == nil then
		missing[key] = (missing[key] or 0) + 1
		kept += 1
		continue
	end
	-- Mesh tự va chạm hoặc có con gắn theo hướng cũ thì không xoay được an toàn, trừ đầu dây điện (xử lý bên dưới).
	assert(not part.CanCollide and not part.CanQuery and not part.CanTouch, `{part:GetFullName()}: mesh có va chạm`)
	local size = part.Size
	part.MeshId = "rbxassetid://" .. entry.id
	part.InitialSize = roblox.Vector3.new(table.unpack(entry.size))
	part.Size = size
	part.CFrame *= turn
	for _, child in part:GetChildren() do
		assert(child:IsA("Attachment"), `{child:GetFullName()}: con của mesh chưa được xử lý`)
		-- Giữ nguyên chỗ và hướng của đầu dây trong thế giới.
		child.CFrame = turn:Inverse() * child.CFrame
	end
	used[key] = true
	swapped += 1
end

local names = {}
for key, count in missing do
	table.insert(names, `{key} x{count}`)
end
table.sort(names)
if #names > 0 then
	print(`Thiếu mã: {#names} mesh, {kept} chỗ đặt`)
	print(table.concat(names, "\n"))
	if flag ~= "--thieu" then
		error("Chưa ghi tệp: còn mesh chưa có mã trên Roblox", 0)
	end
end
local kinds = 0
for _ in used do
	kinds += 1
end
assert(swapped > 0, "Không có mesh nào được đổi")
root:SetAttribute("MeshSource", if #names == 0 then "Roblox" else "Partial")
fs.writeFile(output :: string, roblox.serializePlace(game))
print(`Đã đổi {kinds} mesh, {swapped} chỗ đặt. Còn cục bộ {#names} mesh, {kept} chỗ đặt.`)
