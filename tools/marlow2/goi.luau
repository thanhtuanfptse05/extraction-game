-- Tách bản dựng Rojo và các mẫu của bản lưu chỉ đọc. Không chép script từ place nguồn.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local g = roblox.deserializePlace(fs.readFile(assert(process.args[1], "Thiếu bản lưu rbxl")))
local root = "build/marlow2/"
if not fs.isDir(root) then
	fs.writeDir(root)
end
local function pack(name, objs)
	local data = roblox.serializeModel(objs)
	fs.writeFile(root .. name .. ".rbxm", data)
	print(name, #data)
end
if process.args[2] == "rojo" then
	local r = g:GetService("ReplicatedStorage")
	local s = g:GetService("ServerScriptService")
	pack("shared", { r.Shared, r.PlaceRole })
	pack("server", { s.Server, s.ServerPackages })
	pack("client", { g:GetService("StarterPlayer").StarterPlayerScripts.Client })
	pack("light", g:GetService("Lighting"):GetChildren())
else
	local r = g:GetService("ReplicatedStorage")
	local map = g:GetService("Workspace").Map08
	local kit = g:GetService("ServerStorage").KitMap
	assert(#map.Nen:GetChildren() == 165, "Sai bộ ô nền")
	for _, item in { kit, map.Nen, r.MapCamp, r.MapSky, r.CrateModels } do
		for _, v in item:GetDescendants() do
			assert(not v:IsA("LuaSourceContainer"), "Có script trong " .. v:GetFullName())
		end
	end
	pack("kit", { kit })
	pack("land", { map.Nen })
	pack("props", { r.MapCamp, r.MapSky, r.CrateModels })
	pack("style", { g:GetService("Lighting").Sky, g:GetService("MaterialService").DatSet })
	print("Old", g:GetService("Workspace").StreamingMinRadius, g:GetService("Workspace").StreamingTargetRadius)
end
