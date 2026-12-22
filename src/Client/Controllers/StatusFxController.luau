--!strict
-- Hiệu ứng màn hình khi choáng (phiếu docs/demos/GD1.4-trang-thai-xau.md; bản vẽ GD1.6-3b-hud-trang-thai.png ô 2):
-- màn hình mờ nhẹ, mép tối tím, camera rung nhỏ và chậm, không chớp. Hết giờ thì mọi thứ trở lại trong nửa giây.
-- Độ lệch khi bắn do server đặt thuộc tính StatusSpreadMul (luồng giáp đọc). Số tạm ở Config/StatusFx.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fx = require(ReplicatedStorage.Shared.Config.StatusFx)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local CameraController = require(script.Parent.CameraController)

local StatusFxController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local TINT = Color3.fromRGB(70, 30, 110)

-- Mép tối tím: bốn dải ở bốn cạnh, mờ dần vào giữa.
local function vignette(parent: ScreenGui): { Frame }
	local edges: { Frame } = {}
	local specs = {
		{
			name = "Top",
			anchor = Vector2.new(0, 0),
			pos = UDim2.fromScale(0, 0),
			size = UDim2.fromScale(1, 0.22),
			rot = 90,
		},
		{
			name = "Bottom",
			anchor = Vector2.new(0, 1),
			pos = UDim2.fromScale(0, 1),
			size = UDim2.fromScale(1, 0.22),
			rot = -90,
		},
		{
			name = "Left",
			anchor = Vector2.new(0, 0),
			pos = UDim2.fromScale(0, 0),
			size = UDim2.fromScale(0.18, 1),
			rot = 0,
		},
		{
			name = "Right",
			anchor = Vector2.new(1, 0),
			pos = UDim2.fromScale(1, 0),
			size = UDim2.fromScale(0.18, 1),
			rot = 180,
		},
	}
	for _, spec in specs do
		local edge = Instance.new("Frame")
		edge.Name = spec.name
		edge.AnchorPoint = spec.anchor
		edge.Position = spec.pos
		edge.Size = spec.size
		edge.BackgroundColor3 = TINT
		edge.BorderSizePixel = 0
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = spec.rot
		gradient.Transparency = NumberSequence.new(0, 1)
		gradient.Parent = edge
		edge.Parent = parent
		table.insert(edges, edge)
	end
	return edges
end

function StatusFxController:Start()
	local player = Players.LocalPlayer :: Player
	local gui = Instance.new("ScreenGui")
	gui.Name = "StatusFx"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.AutoLocalize = false
	gui.DisplayOrder = 1 -- dưới mọi HUD
	gui.Parent = player:WaitForChild("PlayerGui")
	local edges = vignette(gui)

	local blur = Instance.new("BlurEffect")
	blur.Name = "StatusStunBlur"
	blur.Size = 0
	blur.Enabled = false

	local stunUntil = 0
	local strength = 0 -- 0 tắt, 1 đủ mạnh; đổi dần, không nhảy

	Net.event("StatusState").OnClientEvent:Connect(function(_list: any, stunLeft: any)
		if type(stunLeft) == "number" and stunLeft > 0 then
			stunUntil = os.clock() + stunLeft
		else
			stunUntil = 0
		end
	end)
	player.CharacterAdded:Connect(function()
		stunUntil = 0
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		local camera = workspace.CurrentCamera
		if camera and blur.Parent ~= camera then
			blur.Parent = camera
		end
		local target = if os.clock() < stunUntil then 1 else 0
		local rate = dt / math.max(Fx.stunFadeOut, 0.05)
		if strength < target then
			strength = math.min(target, strength + rate)
		elseif strength > target then
			strength = math.max(target, strength - rate)
		end
		blur.Enabled = strength > 0
		blur.Size = Fx.stunBlur * strength
		for _, edge in edges do
			edge.BackgroundTransparency = 1 - (1 - Fx.stunTint) * strength
		end
		gui.Enabled = strength > 0
		CameraController.setShake(Fx.stunShake * strength, Fx.stunShakeSpeed)
	end)
end

return StatusFxController
