--!strict
-- Hiệu ứng client cho 8 món đồ ném (GĐ4.0, D-127, HU1..HU4).
-- Hiệu ứng choáng dùng mờ trắng êm dịu (không nhấp nháy theo HU3).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Net = require(ReplicatedStorage.Shared.Util.Net)

local ThrowableController = { Places = { "raid" } }

local function spawnSphere(
	pos: Vector3,
	color: Color3,
	startSize: number,
	endSize: number,
	duration: number,
	trans: number
)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = color
	p.Transparency = trans
	p.Size = Vector3.new(startSize, startSize, startSize)
	p.Position = pos
	p.Parent = workspace

	TweenService:Create(p, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(endSize, endSize, endSize),
		Transparency = 1,
	}):Play()
	task.delay(duration + 0.05, function()
		p:Destroy()
	end)
end

local function spawnSmoke(pos: Vector3, radius: number, duration: number)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromRGB(190, 196, 204)
	p.Transparency = 0.12
	p.Size = Vector3.new(2, 2, 2)
	p.Position = pos + Vector3.new(0, radius * 0.35, 0)
	p.Parent = workspace

	local diam = radius * 2
	TweenService:Create(p, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(diam, diam * 0.75, diam),
	}):Play()

	local fadeTime = if duration == 8 then duration / 2 else 1.5
	task.delay(math.max(1, duration - fadeTime), function()
		if p.Parent then
			TweenService:Create(p, TweenInfo.new(fadeTime, Enum.EasingStyle.Linear), { Transparency = 1 }):Play()
		end
	end)
	task.delay(duration + 0.1, function()
		p:Destroy()
	end)
end

local function spawnFirePool(pos: Vector3, radius: number, duration: number)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(255, 110, 28)
	p.Transparency = 0.3
	p.Size = Vector3.new(0.4, radius * 2, radius * 2)
	p.CFrame = CFrame.new(pos + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	p.Parent = workspace

	task.delay(math.max(0.5, duration - 1), function()
		if p.Parent then
			TweenService:Create(p, TweenInfo.new(1, Enum.EasingStyle.Linear), { Transparency = 1 }):Play()
		end
	end)
	task.delay(duration + 0.1, function()
		p:Destroy()
	end)
end

local function showStunOverlay(duration: number)
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.Name = "StunOverlay"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = true
	gui.DisplayOrder = 45
	gui.Parent = playerGui

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(245, 245, 240)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Parent = gui

	TweenService
		:Create(frame, TweenInfo.new(math.max(0.4, duration), Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		})
		:Play()
	task.delay(duration + 0.1, function()
		gui:Destroy()
	end)
end

function ThrowableController:Start()
	Net.event("ThrowEffect").OnClientEvent
		:Connect(function(kind: string, pos: Vector3, radius: number, duration: number, stun: number?)
			if kind == "frag" then
				spawnSphere(pos, Color3.fromRGB(255, 150, 40), 2, radius * 1.4, 0.45, 0.15)
			elseif kind == "smoke" then
				spawnSmoke(pos, radius, duration)
			elseif kind == "fire" then
				spawnFirePool(pos, radius, duration)
			elseif kind == "stun_flash" then
				spawnSphere(pos, Color3.fromRGB(255, 255, 240), 1, radius * 0.8, 0.3, 0.25)
			elseif kind == "stun" and stun then
				showStunOverlay(stun)
			end
		end)
end

return ThrowableController
