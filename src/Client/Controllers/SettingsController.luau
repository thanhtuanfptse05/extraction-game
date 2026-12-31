--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Shared.Util.Settings)
local SettingsController = {}

local current: Settings.PlayerSettings = Settings.defaults()
function SettingsController.get(): Settings.PlayerSettings
	return current
end

return SettingsController
