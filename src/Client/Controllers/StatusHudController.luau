--!strict
-- Gắn bảng trạng thái (UI/StatusHud) vào màn hình và cập nhật từ MovementController.

local Players = game:GetService("Players")

local MovementController = require(script.Parent.MovementController)
local StatusHud = require(script.Parent.Parent.UI.StatusHud)

local StatusHudController = {}

function StatusHudController:Start()
	local player = Players.LocalPlayer :: Player
	local hud = StatusHud.create(player:WaitForChild("PlayerGui"))
	MovementController.onStatus(function(status)
		hud.update(status)
	end)
end

return StatusHudController
