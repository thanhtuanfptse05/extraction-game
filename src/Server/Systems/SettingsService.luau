--!strict
-- Dịch vụ lưu và đồng bộ Cài đặt người chơi (GĐ6.4, CX-025) vào Profile.data.settings.
-- Chạy ở cả căn cứ và trận để cài đặt giữ nguyên khi chuyển place.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Settings = require(ReplicatedStorage.Shared.Systems.Settings)

local DataService = require(script.Parent.Parent.Core.DataService)

local SettingsService = {}

local function send(player: Player)
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local clean = Settings.sanitize(data.settings)
	DataService.update(player, "settings", function(profile)
		profile.settings = clean
	end)
	Net.event("SettingsState"):FireClient(player, clean)
end

function SettingsService:Init()
	Net.event("SettingsSave")
	Net.event("SettingsState")
end

function SettingsService:Start()
	Net.on("SettingsSave", function(player: Player, raw: any)
		local data = DataService.get(player)
		if data == nil or type(raw) ~= "table" then
			return
		end
		local clean = Settings.sanitize(raw)
		DataService.update(player, "settings", function(profile)
			profile.settings = clean
		end)
		Net.event("SettingsState"):FireClient(player, clean)
		Net.event("Notice"):FireClient(player, { key = "settings.saved" })
	end)

	local function onPlayer(player: Player)
		if DataService.waitFor(player) == nil then
			return
		end
		send(player)
	end
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerAdded:Connect(onPlayer)
end

return SettingsService
