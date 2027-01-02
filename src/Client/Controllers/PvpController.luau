--!strict
-- Phía máy người chơi cho khung cơ chế PvP GĐ7 (D-023, D-025, D-026, D-027, D-056, D-060, CX-026):
--   * Báo thiết bị (pc / mobile) lên server để tách hàng chờ PvP.
--   * Ở căn cứ: thanh trạng thái hàng chờ PvP gọn gàng (cho đi lại mua bán tự do + nút Hủy chờ).
--   * Ở trận PvP:
--       - Đồng hồ đếm ngược chung ở mép trên (chuyển đỏ khi còn < 2 phút).
--       - Ẩn hoàn toàn tên & thanh máu mặc định của người chơi tổ đội khác (D-025).
--       - Báo trạng thái chạy nhanh (`PvpSprint`) và phát tiếng bước chân 3D khi người chơi khác đang chạy
--         (đi bộ êm, KHÔNG vẽ dấu chỉ hướng lên màn hình theo D-026).
--       - Hiển thị dòng riêng số người chơi tổ đội khác đã hạ khi kết thúc trận (D-056).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local PvpConfig = require(ReplicatedStorage.Shared.Config.Pvp)
local Raid = require(ReplicatedStorage.Shared.Core.Raid)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local InputMode = require(script.Parent.Parent.UI.InputMode)

local PvpController = {}

local function fmtClock(sec: number): string
	local m, s = Raid.clock(sec)
	return string.format("%02d:%02d", m, s)
end

-- Ẩn hoàn toàn tên & thanh máu mặc định của Roblox trên nhân vật người chơi khác trong trận PvP (D-025).
-- Đồng đội vẫn hiện tên & máu qua MateTag của MateController.
local function hideDefaultTag(character: Model)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
end

function PvpController:Start()
	local player = Players.LocalPlayer :: Player
	local playerGui = player:WaitForChild("PlayerGui")
	local isBase = Place.role() == "base"

	-- Báo thiết bị để tách hàng chờ PC và điện thoại (D-027, D-029).
	local function reportPlatform()
		if isBase then
			Net.event("SetPlatform"):FireServer(if InputMode.touchOnly() then "mobile" else "pc")
		end
	end
	InputMode.onChanged(reportPlatform)
	reportPlatform()

	local gui = Instance.new("ScreenGui")
	gui.Name = "PvpHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false
	gui.DisplayOrder = 28
	gui.Parent = playerGui

	if isBase then
		-- Thanh trạng thái hàng chờ PvP gọn gàng (D-060, CX-026)
		local banner = Instance.new("Frame")
		banner.Name = "PvpQueueBanner"
		banner.AnchorPoint = Vector2.new(0.5, 0)
		banner.Position = UDim2.new(0.5, 0, 0, 14)
		banner.Size = UDim2.fromOffset(320, 34)
		banner.BackgroundColor3 = Color3.fromRGB(28, 34, 44)
		banner.BorderSizePixel = 0
		banner.Visible = false
		banner.Parent = gui
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0, 6)
		bc.Parent = banner

		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -92, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.BuilderSansBold
		lbl.TextSize = 12
		lbl.TextColor3 = Color3.fromRGB(244, 185, 42)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = ""
		lbl.Parent = banner

		local cancelBtn = Instance.new("TextButton")
		cancelBtn.AnchorPoint = Vector2.new(1, 0.5)
		cancelBtn.Position = UDim2.new(1, -6, 0.5, 0)
		cancelBtn.Size = UDim2.fromOffset(74, 24)
		cancelBtn.BackgroundColor3 = Color3.fromRGB(201, 55, 55)
		cancelBtn.BorderSizePixel = 0
		cancelBtn.Font = Enum.Font.BuilderSansBold
		cancelBtn.TextSize = 11
		cancelBtn.TextColor3 = Color3.fromRGB(245, 245, 240)
		cancelBtn.Text = Text.get("pvp.queue_cancel")
		cancelBtn.Parent = banner
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0, 5)
		cc.Parent = cancelBtn

		local currentQueue: Types.PvpQueueStatus? = nil
		cancelBtn.Activated:Connect(function()
			Net.event("PvpQueueLeave"):FireServer()
		end)
		Net.event("PvpQueueState").OnClientEvent:Connect(function(state: any)
			currentQueue = if type(state) == "table" then state else nil
			banner.Visible = currentQueue ~= nil
		end)
		Text.onLanguageChanged(function()
			cancelBtn.Text = Text.get("pvp.queue_cancel")
		end)

		RunService.RenderStepped:Connect(function()
			local q = currentQueue
			if q == nil then
				return
			end
			local waited = math.max(0, workspace:GetServerTimeNow() - q.queuedAt)
			lbl.Text = Text.get("pvp.queue_banner", {
				platform = string.upper(q.platform),
				time = fmtClock(waited),
			})
		end)
		return
	end

	-- === PLACE TRẬN: Đồng hồ PvP, ẩn tên tổ đội khác, bước chân chạy 3D & dòng hạ người chơi ===
	local clockBox = Instance.new("Frame")
	clockBox.Name = "PvpClock"
	clockBox.AnchorPoint = Vector2.new(0.5, 0)
	clockBox.Position = UDim2.new(0.5, 0, 0, 12)
	clockBox.Size = UDim2.fromOffset(124, 28)
	clockBox.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
	clockBox.BackgroundTransparency = 0.25
	clockBox.BorderSizePixel = 0
	clockBox.Visible = false
	clockBox.Parent = gui
	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(0, 6)
	cCorner.Parent = clockBox

	local clockLabel = Instance.new("TextLabel")
	clockLabel.Size = UDim2.fromScale(1, 1)
	clockLabel.BackgroundTransparency = 1
	clockLabel.Font = Enum.Font.BuilderSansBold
	clockLabel.TextSize = 13
	clockLabel.TextColor3 = Color3.fromRGB(245, 245, 240)
	clockLabel.Text = ""
	clockLabel.Parent = clockBox

	-- Dòng phụ hiện trên màn tổng kết khi có hạ người chơi tổ đội khác (D-056)
	local summaryKillsLabel = Instance.new("TextLabel")
	summaryKillsLabel.Name = "PvpKillsBadge"
	summaryKillsLabel.AnchorPoint = Vector2.new(0.5, 1)
	summaryKillsLabel.Position = UDim2.new(0.5, 0, 1, -36)
	summaryKillsLabel.Size = UDim2.fromOffset(260, 28)
	summaryKillsLabel.BackgroundColor3 = Color3.fromRGB(36, 42, 52)
	summaryKillsLabel.BorderSizePixel = 0
	summaryKillsLabel.Font = Enum.Font.BuilderSansBold
	summaryKillsLabel.TextSize = 13
	summaryKillsLabel.TextColor3 = Color3.fromRGB(244, 185, 42)
	summaryKillsLabel.Visible = false
	summaryKillsLabel.Parent = gui
	local skCorner = Instance.new("UICorner")
	skCorner.CornerRadius = UDim.new(0, 6)
	skCorner.Parent = summaryKillsLabel

	local raidEnded = false
	Net.event("RaidEnded").OnClientEvent:Connect(function(summary: any)
		raidEnded = true
		clockBox.Visible = false
		if type(summary) == "table" and type(summary.pvpKills) == "number" and summary.pvpKills > 0 then
			summaryKillsLabel.Text = Text.get("pvp.summary_players", { count = Text.number(summary.pvpKills) })
			summaryKillsLabel.Visible = true
		else
			summaryKillsLabel.Visible = false
		end
	end)
	Net.event("RaidStarted").OnClientEvent:Connect(function()
		raidEnded = false
		summaryKillsLabel.Visible = false
	end)

	-- Ẩn tên mặc định của người chơi khác trong trận PvP (D-025)
	local function watchOther(other: Player)
		if other == player then
			return
		end
		other.CharacterAdded:Connect(function(char: Model)
			if ReplicatedStorage:GetAttribute(Attributes.RaidMode) == "pvp" then
				task.defer(hideDefaultTag, char)
			end
		end)
		if other.Character and ReplicatedStorage:GetAttribute(Attributes.RaidMode) == "pvp" then
			hideDefaultTag(other.Character)
		end
	end
	for _, other in Players:GetPlayers() do
		watchOther(other)
	end
	Players.PlayerAdded:Connect(watchOther)

	-- Bước chân khi chạy của người chơi khác trong PvP (chỉ nghe 3D, không có dấu hướng màn hình, D-026)
	local lastStepAt: { [Player]: number } = {}

	local function playFootstep(root: BasePart)
		if PvpConfig.footstepAssetId == "" then
			return -- chờ nạp âm thanh bước chân thật (TẠM)
		end
		local s = Instance.new("Sound")
		s.SoundId = PvpConfig.footstepAssetId
		s.Volume = 0.55
		s.RollOffMinDistance = 6
		s.RollOffMaxDistance = PvpConfig.footstepSprintRange
			* ((player:GetAttribute(Attributes.HearingMul) :: number?) or 1)
		s.Parent = root
		s:Play()
		s.Ended:Connect(function()
			s:Destroy()
		end)
	end

	RunService.Heartbeat:Connect(function()
		local isPvp = ReplicatedStorage:GetAttribute(Attributes.RaidMode) == "pvp"
		local endsAt = ReplicatedStorage:GetAttribute(Attributes.PvpEndsAt)
		if not raidEnded and isPvp and type(endsAt) == "number" then
			local left = math.max(0, endsAt - workspace:GetServerTimeNow())
			clockBox.Visible = true
			clockLabel.Text = Text.get("pvp.clock", { time = fmtClock(left) })
			clockLabel.TextColor3 = if left <= 120 then Color3.fromRGB(235, 68, 68) else Color3.fromRGB(245, 245, 240)
		else
			clockBox.Visible = false
		end

		if not isPvp then
			return
		end

		-- Ẩn tên & phát bước chân 3D khi người chơi khác chạy nhanh trong tầm nghe
		local now = os.clock()
		for _, other in Players:GetPlayers() do
			if other == player then
				continue
			end
			local char = other.Character
			if char == nil then
				continue
			end
			hideDefaultTag(char)
			if char:GetAttribute(Attributes.Sprinting) == true then
				local root = char:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") then
					local prev = lastStepAt[other] or 0
					if now - prev >= PvpConfig.footstepInterval then
						lastStepAt[other] = now
						playFootstep(root)
					end
				end
			end
		end
	end)
end

return PvpController
