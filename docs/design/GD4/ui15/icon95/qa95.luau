local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local base = string.find(require("@lune/process").args[1], "Base")
local dm =
	roblox.deserializePlace(fs.readFile(if base then "build/ExtractionGame-Base.rbxl" else "build/ExtractionGame.rbxl"))
local ws = dm:GetService("Workspace")
ws:SetAttribute("StudioUseRealData", false)
ws:SetAttribute("StudioTestNoSave", true)
local count = 0
for _, o in dm:GetDescendants() do
	if o:IsA("LuaSourceContainer") and o.Source:find('game:GetService("DataStoreService")', 1, true) then
		print(o.Name)
		o.Source = o.Source:gsub(
			'game:GetService%("DataStoreService"%)',
			'{GetDataStore=function() error("403 QA offline") end}'
		)
		count += 1
	end
end
assert(count >= 3)
ws:SetAttribute("QAOffline", count)
local folder = roblox.Instance.new("Folder")
folder.Name = "Proof95"
folder.Parent = dm:GetService("ReplicatedStorage")
for id, bytes in require("@lune/serde").decode("json", fs.readFile("build/samples95.json")) do
	local o = roblox.Instance.new("StringValue")
	o.Name = id
	o.Value = bytes
	o.Parent = folder
end
fs.writeFile("build/" .. require("@lune/process").args[1] .. ".rbxl", roblox.serializePlace(dm))
