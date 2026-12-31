--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local SettingsConfig = require(ReplicatedStorage.Shared.Config.Settings)
local CombatHudMath = require(ReplicatedStorage.Shared.Util.CombatHudMath)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local TweenService = game:GetService("TweenService")
local Net = require(ReplicatedStorage.Shared.Util.Net)

local SettingsController = require(script.Parent.SettingsController)

local CombatFeedbackController = { Places = { "raid" } }

type DirArc = {
	sourcePos: Vector3,
	expiresAt: number,
	holder: Frame,
	segments: { Frame },
	arrow: TextLabel,
}

function CombatFeedbackController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "CombatFeedbackHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 25
	gui.Parent = playerGui

	-- 1. Vùng chứa cung đỏ có mũi tên chỉ hướng bị bắn trúng
	local dirLayer = Instance.new("Frame")
	dirLayer.Name = "DamageDirectionLayer"
	dirLayer.Size = UDim2.fromScale(1, 1)
	dirLayer.BackgroundTransparency = 1
	dirLayer.Parent = gui

	local arcs: { DirArc } = {}

	-- Số sát thương bay lên (D-025)
	Net.event("DamageNumber").OnClientEvent
		:Connect(function(pos: Vector3, amount: number, headshot: boolean, penetrated: boolean)
			if not SettingsController.get().showDamageNumbers then
				return
			end
			local anchor = Instance.new("Part")
			anchor.Name = "DmgNumAnchor"
			anchor.Anchored = true
			anchor.CanCollide = false
			anchor.CanQuery = false
			anchor.CanTouch = false
			anchor.CastShadow = false
			anchor.Transparency = 1
			anchor.Size = Vector3.new(0.1, 0.1, 0.1)
			anchor.Position = pos + Vector3.new((math.random() - 0.5) * 1.2, 0.5, (math.random() - 0.5) * 1.2)
			anchor.Parent = workspace

			local bb = Instance.new("BillboardGui")
			bb.Adornee = anchor
			bb.AlwaysOnTop = true
			bb.Size = UDim2.fromOffset(70, 28)
			bb.Parent = anchor

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = if headshot then 20 else 16
			lbl.TextColor3 = if headshot
				then Color3.fromRGB(255, 200, 56)
				elseif penetrated then Color3.fromRGB(255, 255, 255)
				else Color3.fromRGB(165, 178, 196)
			lbl.TextStrokeTransparency = 0.25
			lbl.TextStrokeColor3 = Color3.fromRGB(22, 26, 34)
			lbl.Text = Text.number(amount)
			lbl.Parent = bb

			local dur = SettingsConfig.hud.damageNumberDuration
			TweenService:Create(anchor, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = anchor.Position + Vector3.new(0, 2.2, 0),
			}):Play()
			TweenService:Create(lbl, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				TextTransparency = 1,
				TextStrokeTransparency = 1,
			}):Play()
			task.delay(dur + 0.05, function()
				anchor:Destroy()
			end)
		end)

	-- Cung đỏ có mũi tên ở giữa chỉ hướng bị bắn trúng (D-025, CX-025)
	Net.event("DamageDirection").OnClientEvent:Connect(function(sourcePos: Vector3)
		if not SettingsController.get().showDamageIndicator then
			return
		end
		local holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.5)
		holder.Size = UDim2.fromOffset(220, 220)
		holder.BackgroundTransparency = 1
		holder.Parent = dirLayer

		-- Cung đỏ phía đỉnh (khi holder xoay góc `bearingDeg`, cung & mũi tên chỉ đúng hướng kẻ bắn)
		local segments: { Frame } = {}
		for n = -4, 4 do
			local angle = math.rad(n * 4)
			local arc = Instance.new("Frame")
			arc.AnchorPoint = Vector2.new(0.5, 0.5)
			arc.Position = UDim2.new(0.5, 92 * math.sin(angle), 0.5, -92 * math.cos(angle))
			arc.Rotation = n * 4
			arc.Size = UDim2.fromOffset(7, 7)
			arc.BackgroundColor3 = Color3.fromRGB(228, 52, 52)
			arc.BorderSizePixel = 0
			arc.Parent = holder
			table.insert(segments, arc)
		end

		local arrow = Instance.new("TextLabel")
		arrow.AnchorPoint = Vector2.new(0.5, 0)
		arrow.Position = UDim2.fromScale(0.5, 0)
		arrow.Size = UDim2.fromOffset(22, 16)
		arrow.BackgroundTransparency = 1
		arrow.Font = Enum.Font.GothamBold
		arrow.TextSize = 15
		arrow.TextColor3 = Color3.fromRGB(255, 84, 84)
		arrow.Text = "▲"
		arrow.Parent = holder

		table.insert(arcs, {
			sourcePos = sourcePos,
			expiresAt = os.clock() + SettingsConfig.hud.damageIndicatorDuration,
			holder = holder,
			segments = segments,
			arrow = arrow,
		})
	end)

	RunService:BindToRenderStep("CombatFeedback", Enum.RenderPriority.Camera.Value + 2, function()
		local now = os.clock()
		local cam = workspace.CurrentCamera
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local forward = if cam then cam.CFrame.LookVector else Vector3.new(0, 0, -1)
		local myPos = if root and root:IsA("BasePart")
			then root.Position
			elseif cam then cam.CFrame.Position
			else Vector3.zero

		-- Cập nhật cung đỏ mũi tên bị bắn
		local dirDur = SettingsConfig.hud.damageIndicatorDuration
		for i = #arcs, 1, -1 do
			local a = arcs[i]
			local left = a.expiresAt - now
			if left <= 0 or not SettingsController.get().showDamageIndicator or not root then
				a.holder:Destroy()
				table.remove(arcs, i)
			else
				local toSrc = a.sourcePos - myPos
				a.holder.Rotation = CombatHudMath.relativeBearingDeg(forward.X, forward.Z, toSrc.X, toSrc.Z)
				local alpha = math.clamp(1 - (left / dirDur), 0, 1)
				for _, segment in a.segments do
					segment.BackgroundTransparency = alpha
				end
				a.arrow.TextTransparency = alpha
			end
		end
	end)
end
return CombatFeedbackController
