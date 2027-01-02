--!strict
-- Dịch vụ Đánh dấu vị trí cho tổ đội (Ping, GĐ6.2, D-026, D-051 G18, CX-025).
-- Mỗi người tối đa 1 dấu cùng lúc (đặt mới thay dấu cũ), tự mất sau 12s (TẠM), chỉ đồng đội cùng tổ đội thấy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local SettingsConfig = require(ReplicatedStorage.Shared.Config.Settings)
local CombatHudMath = require(ReplicatedStorage.Shared.Systems.CombatHudMath)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local CombatService = require(script.Parent.Parent.Core.CombatService)

local PingService = { Places = { "raid" } }

local function sameSquad(a: Player, b: Player): boolean
	if a == b then
		return true
	end
	local sa = a:GetAttribute(Attributes.Squad)
	local sb = b:GetAttribute(Attributes.Squad)
	return CombatHudMath.sameSquad(sa, sb)
end

function PingService:Init()
	Net.event("PingCreate")
	Net.event("PingUpdate")
end

function PingService:Start()
	Net.on("PingCreate", function(player: Player, position: any, kind: any)
		if typeof(position) ~= "Vector3" or (kind ~= "location" and kind ~= "danger") then
			return
		end
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if char == nil or root == nil or not root:IsA("BasePart") or not CombatService.isTargetable(char) then
			return
		end
		if not ((position - root.Position).Magnitude <= SettingsConfig.hud.pingMaxRange) then
			return
		end
		local payload = {
			ownerId = player.UserId,
			ownerName = player.DisplayName,
			position = position,
			kind = kind,
			expiresAt = workspace:GetServerTimeNow() + SettingsConfig.hud.pingDuration,
		}
		for _, other in Players:GetPlayers() do
			if sameSquad(player, other) then
				Net.event("PingUpdate"):FireClient(other, payload)
			end
		end
	end)
end

return PingService
