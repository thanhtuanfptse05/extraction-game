--!strict
-- Trạng thái xấu ở căn cứ (phiếu docs/demos/GD1.4-trang-thai-xau.md; bản vẽ GD1.6-3b-hud-trang-thai.png ô 5):
-- icon xám có dấu tạm dừng ở góc dưới trái; trạng thái vẫn còn nhưng không có hậu quả. Vào trận thì có màu lại.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Status = require(ReplicatedStorage.Shared.Util.Status)
local Scale = require(script.Parent.Parent.UI.Kit.Scale)
local StatusIcons = require(script.Parent.Parent.UI.StatusIcons)

local StatusBaseController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

function StatusBaseController:Start()
	local player = Players.LocalPlayer :: Player
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	local gui = Instance.new("ScreenGui")
	gui.Name = "StatusBase"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.AutoLocalize = false
	gui.DisplayOrder = 10
	Scale.attach(gui)
	local holder = Instance.new("Frame")
	holder.Name = "Holder"
	holder.BackgroundTransparency = 1
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Size = UDim2.fromOffset(0, 0)
	holder.AnchorPoint = if touch then Vector2.new(0, 0) else Vector2.new(0, 1)
	holder.Position = if touch then UDim2.fromOffset(14, 64) else UDim2.new(0, 14, 1, -14)
	holder.Parent = gui
	local icons = StatusIcons.create(holder, if touch then 34 else 40, if touch then 3 else nil)
	gui.Parent = player:WaitForChild("PlayerGui")

	Net.event("StatusState").OnClientEvent:Connect(function(list: any, stunLeft: any)
		local ids: { string } = {}
		if type(list) == "table" then
			for _, entry in list do
				if type(entry) == "table" and Status.isStatus(entry.id) and not table.find(ids, entry.id) then
					table.insert(ids, entry.id)
				end
			end
		end
		icons.set(ids, if type(stunLeft) == "number" then stunLeft else nil, true)
	end)
end

return StatusBaseController
