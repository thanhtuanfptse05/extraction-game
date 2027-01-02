--!strict
-- Chạy trên bản Lab đã Save to File sau khi Studio tạo xong các TexturePack.
-- Giữ nguyên các nội dung do Studio ghi, chỉ thêm ID công khai để máy khách theo dõi lỗi tải.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local args = require("@lune/process").args
local Loading = require("../../../src/Shared/View/ModelLoading")
local input = assert(args[1], "lune run tools/models/materials/export <lab.rbxl>")
local game = r.deserializePlace(fs.readFile(input))
local source = game:GetService("ServerStorage"):FindFirstChild("FieldSurfaces")
assert(source, "Chưa có FieldSurfaces")
local rows = source:GetChildren()
local names = {}
local missing = {}
local folder = r.Instance.new("Folder")
folder.Name = "FieldSurfaces"
table.sort(rows, function(a, b)
	return a.Name < b.Name
end)
for _, s in rows do
	assert(s:IsA("SurfaceAppearance") and #s:GetChildren() == 0 and not names[s.Name], s.Name)
	assert(s.Name == Loading.key(s.ColorMapContent.Uri, s.AlphaMode == r.Enum.AlphaMode.Transparency), s.Name)
	assert(s.MetalnessMapContent.Uri and s.RoughnessMapContent.Uri, s.Name)
	local uri = s.TexturePackContent.Uri
	local id = uri and uri:match("^rbxassetid://(%d+)$")
	if not id or id == "0" then
		table.insert(missing, s.Name)
	else
		s:SetAttribute("PackId", id)
		s.Parent = folder
		names[s.Name] = true
	end
end
print("Materials", #rows, "missing", #missing)
assert(#missing == 0, table.concat(missing, ", "))
assert(#rows == 461, "Kiểm lại thống kê các hình vật liệu trước khi đổi số mẫu")
fs.writeFile("src/Server/FieldSurfaces.rbxmx", r.serializeModel({ folder }, true))
