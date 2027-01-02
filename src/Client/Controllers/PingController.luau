--!strict
-- Đánh dấu vị trí tổ đội phía client (Ping, GĐ6.2, D-026, CX-025):
--   * Nút riêng trên HUD (trên PC hiện thêm ghi chú phím [Z] hỗ trợ).
--   * Bấm 1 lần = đánh dấu vị trí (vàng), bấm đúp nhanh (<= 0.35s) hoặc chĩa vào địch = nguy hiểm (đỏ).
--   * Mỗi đồng đội tối đa 1 dấu cùng lúc, tự mất sau 12s (TẠM).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local SettingsConfig = require(ReplicatedStorage.Shared.Config.Settings)
local CombatHudMath = require(ReplicatedStorage.Shared.Systems.CombatHudMath)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local AudioController = require(script.Parent.AudioController)
local KeyboardController = require(script.Parent.KeyboardController)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local UIState = require(script.Parent.Parent.UI.UIState)

local PingController = { Places = { "raid" } }

type PingView = {
	ownerId: number,
	ownerName: string,
	position: Vector3,
	kind: string,
	expiresAt: number,
}

type ActiveMarker = {
	anchor: Part,
	expiresAt: number,
}

function PingController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "PingHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 26
	gui.Parent = playerGui

	-- Nút đánh dấu riêng trên HUD (có ghi chú phím bấm trên PC theo CX-025)
	local pingBtn = Instance.new("TextButton")
	pingBtn.Name = "PingBtn"
	pingBtn.AnchorPoint = Vector2.new(1, 0)
	pingBtn.Position = UDim2.new(1, -260, 0, 12)
	pingBtn.Size = UDim2.fromOffset(102, 30)
	pingBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 52)
	pingBtn.BorderSizePixel = 0
	pingBtn.Font = Enum.Font.BuilderSansBold
	pingBtn.TextSize = 12
	pingBtn.TextColor3 = Color3.fromRGB(244, 185, 42)
	pingBtn.Text = ""
	pingBtn.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = pingBtn

	local function refreshButton()
		pingBtn.Visible = not InputMode.touchOnly() and not UIState.anyOpen()
		local key = KeyboardController.keyFor("ping")
		pingBtn.Text = if InputMode.touchOnly()
			then Text.get("ping.button")
			else Text.get("ping.button_pc", { key = key })
	end

	local lastTapAt = -math.huge
	local markers: { [number]: ActiveMarker } = {}

	local function sendPing()
		if UIState.anyOpen() then
			return
		end
		local cam = workspace.CurrentCamera
		if cam == nil then
			return
		end
		local now = os.clock()
		local isDouble = (now - lastTapAt) <= SettingsConfig.hud.pingDoubleTapWindow
		lastTapAt = now

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local exclude: { Instance } = {}
		if player.Character then
			table.insert(exclude, player.Character)
		end
		params.FilterDescendantsInstances = exclude

		local maxRange = SettingsConfig.hud.pingMaxRange
		local origin = cam.CFrame.Position
		local dir = cam.CFrame.LookVector * maxRange
		local hit = workspace:Raycast(origin, dir, params)
		local targetPos = if hit then hit.Position else origin + cam.CFrame.LookVector * 60
		local hitEnemy = false
		if hit and hit.Instance then
			local enemies = workspace:FindFirstChild("Enemies")
			if enemies and hit.Instance:IsDescendantOf(enemies) then
				hitEnemy = true
			end
		end
		local kind = CombatHudMath.pingKind(isDouble, hitEnemy)
		Net.event("PingCreate"):FireServer(targetPos, kind)
	end

	pingBtn.Activated:Connect(sendPing)
	InputActions.bind("ping", function(state: string): boolean
		if state ~= "begin" then
			return false
		end
		sendPing()
		return true
	end)

	Net.event("PingUpdate").OnClientEvent:Connect(function(ping: PingView?)
		if ping == nil then
			return
		end
		local old = markers[ping.ownerId]
		if old then
			old.anchor:Destroy()
			markers[ping.ownerId] = nil
		end
		local anchor = Instance.new("Part")
		anchor.Name = `SquadPing_{ping.ownerId}`
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CanTouch = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.Position = ping.position + Vector3.new(0, 1.5, 0)
		anchor.Parent = workspace

		local bb = Instance.new("BillboardGui")
		bb.AutoLocalize = false -- chữ đã dịch qua Text.get
		bb.Adornee = anchor
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(140, 32)
		bb.Parent = anchor

		local isDanger = ping.kind == "danger"
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundColor3 = if isDanger then Color3.fromRGB(201, 55, 55) else Color3.fromRGB(244, 185, 42)
		lbl.BorderSizePixel = 0
		lbl.Font = Enum.Font.BuilderSansBold
		lbl.TextSize = 11
		lbl.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 11
		limit.Parent = lbl
		lbl.TextColor3 = if isDanger then Color3.fromRGB(245, 245, 240) else Color3.fromRGB(22, 26, 34)
		lbl.Text = Text.get(if isDanger then "ping.danger" else "ping.location", { name = ping.ownerName })
		lbl.Parent = bb
		local lc = Instance.new("UICorner")
		lc.CornerRadius = UDim.new(0, 5)
		lc.Parent = lbl

		markers[ping.ownerId] = { anchor = anchor, expiresAt = ping.expiresAt }
		AudioController.play(if isDanger then "ping_danger" else "ping_location")
	end)

	RunService.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		for ownerId, m in markers do
			if now >= m.expiresAt or m.anchor.Parent == nil then
				m.anchor:Destroy()
				markers[ownerId] = nil
			end
		end
	end)

	require(script.Parent.SettingsController).onChanged(refreshButton)
	UIState.onChanged(refreshButton)
	InputMode.onChanged(refreshButton)
	Text.onLanguageChanged(refreshButton)
	refreshButton()
end

return PingController
