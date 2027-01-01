--!strict
-- Rút và hết trận phía máy người chơi (kế hoạch A7, D-010).
--   * Đồng hồ rút giữa phía trên khi đứng trong vòng rút (server quyết định lúc rút xong).
--   * Hết trận (rút hoặc chết): màn tổng kết, nhả chuột, đóng balo; bấm nút gửi yêu cầu vào trận mới,
--     hoặc về căn cứ khi game có hai place (GĐ0.5 đợt 2, Place.travel()).
--   * Tổ đội (GĐ3.6): đồng đội còn trong trận thì trước tổng kết là bảng chọn xem đồng đội hay về căn cứ
--     (WatchController); tổng kết hiện khi thôi xem.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local LootController = require(script.Parent.LootController)
local RaidHud = require(script.Parent.Parent.UI.RaidHud)
local SummaryScreen = require(script.Parent.Parent.UI.SummaryScreen)
local UIState = require(script.Parent.Parent.UI.UIState)
local WatchController = require(script.Parent.WatchController)

local RaidController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local extractEndsAt: number? = nil

-- Server gửi bảng tổng kết; kiểm kiểu trước khi dùng.
local function readSummary(value: any): Types.RaidSummary?
	if type(value) ~= "table" then
		return nil
	end
	if value.outcome ~= "extracted" and value.outcome ~= "dead" then
		return nil
	end
	if type(value.kills) ~= "number" or type(value.value) ~= "number" or type(value.duration) ~= "number" then
		return nil
	end
	return {
		outcome = value.outcome,
		kills = value.kills,
		pvpKills = if type(value.pvpKills) == "number" then value.pvpKills else nil,
		value = value.value,
		duration = value.duration,
		xp = if type(value.xp) == "number" then value.xp else nil,
	}
end

function RaidController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	local hud = RaidHud.create(playerGui)
	local travel = Place.travel()
	local summary = SummaryScreen.create(playerGui, function()
		Net.event(if travel then "ReturnToBase" else "NewRaid"):FireServer()
	end, if travel then "raid.back_to_base" else "raid.new_raid")

	Net.event("ExtractState").OnClientEvent:Connect(function(endsAt: any)
		extractEndsAt = if type(endsAt) == "number" then endsAt else nil
		if extractEndsAt == nil then
			hud.setExtract(nil)
		end
	end)

	Net.event("RaidEnded").OnClientEvent:Connect(function(value: any)
		local data = readSummary(value)
		if data == nil then
			return
		end
		extractEndsAt = nil
		hud.setExtract(nil)
		LootController.setBlocked(true)
		local function show()
			UIState.set("summary", true)
			summary.show(data)
		end
		if not WatchController.offer(data.outcome, show) then
			show()
		end
	end)

	Net.event("RaidStarted").OnClientEvent:Connect(function()
		WatchController.reset()
		extractEndsAt = nil
		hud.setExtract(nil)
		summary.show(nil)
		UIState.set("summary", false)
		LootController.setBlocked(false)
	end)

	RunService.RenderStepped:Connect(function()
		local endsAt = extractEndsAt
		if endsAt then
			hud.setExtract(endsAt - workspace:GetServerTimeNow())
		end
	end)
end

return RaidController
