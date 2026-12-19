--!strict
-- Kiểm hai file place đã build (phiếu GĐ0.5): đúng vai, đủ code.
-- Chạy sau khi build (CI job "Build place"):
--   rojo build default.project.json --output build/ExtractionGame.rbxl
--   rojo build base.project.json --output build/ExtractionGame-Base.rbxl
--   lune run scripts/check-places

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local PLACES = {
	{ file = "build/ExtractionGame.rbxl", role = "raid" },
	{ file = "build/ExtractionGame-Base.rbxl", role = "base" },
}

local problems: { string } = {}

local function need(ok: boolean, message: string)
	if not ok then
		table.insert(problems, message)
	end
end

for _, place in PLACES do
	if not fs.isFile(place.file) then
		need(false, `{place.file}: chưa build`)
		continue
	end
	local game = roblox.deserializePlace(fs.readFile(place.file))
	local replicated = game:GetService("ReplicatedStorage")
	local value = replicated:FindFirstChild("PlaceRole")
	need(value ~= nil and value.ClassName == "StringValue", `{place.file}: thiếu ReplicatedStorage.PlaceRole`)
	if value then
		need(value.Value == place.role, `{place.file}: PlaceRole là "{value.Value}", cần "{place.role}"`)
	end
	local shared = replicated:FindFirstChild("Shared")
	need(shared ~= nil, `{place.file}: thiếu ReplicatedStorage.Shared`)
	local server = game:GetService("ServerScriptService"):FindFirstChild("Server")
	need(server ~= nil and server:FindFirstChild("Main") ~= nil, `{place.file}: thiếu Server.Main`)
	need(server ~= nil and server:FindFirstChild("Services") ~= nil, `{place.file}: thiếu Server.Services`)
	local scripts = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
	local client = scripts and scripts:FindFirstChild("Client")
	need(client ~= nil and client:FindFirstChild("Controllers") ~= nil, `{place.file}: thiếu Client.Controllers`)
	if #problems == 0 then
		local count = #(server :: any).Services:GetChildren()
		print(`{place.file}: PlaceRole = {place.role}, {count} module trong Services`)
	end
end

if #problems > 0 then
	print("Place build chưa đúng:\n  " .. table.concat(problems, "\n  "))
	process.exit(1)
end
print("Hai place đúng vai, đủ code.")
