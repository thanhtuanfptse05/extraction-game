--!strict
-- Chấm đỏ + số món chưa lấy trong Hòm nhận đồ trên HUD căn cứ (D-018, CX-028 A5).
-- Hiện báo ngắn (Toast) khi có món mới vừa được gửi vào Hòm nhận đồ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local Toast = require(script.Parent.Parent.UI.Toast)

local MailboxBadgeController = { Places = { "base" } }

function MailboxBadgeController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "MailboxBadgeHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 24
	gui.Parent = playerGui

	local badge = Instance.new("Frame")
	badge.Name = "MailboxBadge"
	badge.AnchorPoint = Vector2.new(1, 0)
	badge.Position = UDim2.new(1, -14, 0, 52)
	badge.Size = UDim2.fromOffset(146, 26)
	badge.BackgroundColor3 = Color3.fromRGB(36, 42, 52)
	badge.BorderSizePixel = 0
	badge.Visible = false
	badge.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = badge

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0, 0.5)
	dot.Position = UDim2.new(0, 8, 0.5, 0)
	dot.Size = UDim2.fromOffset(9, 9)
	dot.BackgroundColor3 = Color3.fromRGB(228, 52, 52)
	dot.BorderSizePixel = 0
	dot.Parent = badge
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = dot

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(22, 0)
	lbl.Size = UDim2.new(1, -28, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.BuilderSansBold
	lbl.TextSize = 11
	lbl.TextColor3 = Color3.fromRGB(245, 245, 240)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = ""
	lbl.Parent = badge

	local currentCount = 0
	local function render()
		badge.Visible = currentCount > 0
		if currentCount > 0 then
			lbl.Text = Text.get("mailbox.badge", { count = Text.number(currentCount) })
		end
	end

	Net.event("MailboxCount").OnClientEvent:Connect(function(count: any, justAdded: any)
		if type(count) ~= "number" then
			return
		end
		currentCount = math.max(0, math.floor(count))
		render()
		if type(justAdded) == "number" and justAdded > 0 then
			Toast.show("mailbox.new_items", { count = Text.number(math.floor(justAdded)) })
		end
	end)

	Text.onLanguageChanged(render)
end

return MailboxBadgeController
