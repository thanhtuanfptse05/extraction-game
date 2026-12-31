--!strict
-- Hiện số phiên bản nhỏ ở góc dưới phải, để người chơi báo lỗi kèm số này. Trên máy cảm ứng góc đó là nút bắn
-- (chạy thử demo 22/12: khung nút chạm chữ), nên chữ lên góc trên phải, ngay dưới bản đồ nhỏ (Config/Hud.phoneMinimap).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameVersion = require(ReplicatedStorage.Shared.GameVersion)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local Scale = require(script.Parent.Parent.UI.Kit.Scale)

local VersionLabelController = {}

function VersionLabelController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "VersionLabel"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 64 -- Below MerchantShop so the version cannot cover prices or gun stats.
	-- Chữ đã được dịch qua Text.get; tắt dịch tự động của Roblox để không dịch hai lần.
	gui.AutoLocalize = false

	local label = Instance.new("TextLabel")
	label.Name = "Version"
	label.Size = UDim2.fromOffset(0, 16)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.BuilderSansBold
	label.TextSize = 12
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextTransparency = 0.45
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.Parent = gui

	-- Cùng tỉ lệ và vùng an toàn với bản đồ nhỏ trên máy cảm ứng; máy tính giữ như cũ.
	local kitScale = Scale.attach(gui)
	local function place()
		if InputMode.touchOnly() then
			gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
			kitScale.Parent = gui
			label.AnchorPoint = Vector2.new(1, 0)
			local map = Hud.phoneMinimap
			label.Position = UDim2.new(1, -map.right, 0, map.top + map.size + 4)
		else
			gui.ScreenInsets = Enum.ScreenInsets.None
			kitScale.Parent = nil
			label.AnchorPoint = Vector2.new(1, 1)
			label.Position = UDim2.new(1, -8, 1, -6)
		end
	end
	place()
	InputMode.onChanged(place)

	local function render()
		label.Text = Text.get("hud.version", { version = GameVersion })
	end
	render()
	Text.onLanguageChanged(render)

	gui.Parent = playerGui
end

return VersionLabelController
