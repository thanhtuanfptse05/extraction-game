--!strict
-- Khung hiển thị cơ bản trên đầu kẻ địch cho GĐ5.1 (D-025, D-088, CX-024):
--   * Dấu ? (nghi ngờ / đang điều tra) và ! (đã phát hiện / giao chiến).
--   * Thanh máu hiện trong 5 giây sau khi địch trúng đòn (EnemyLastHit), kèm nhãn cấp giáp/vỏ nếu có.
--   * AlwaysOnTop = false (không hiện xuyên tường theo D-088). Hình ảnh trau chuốt làm sau.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Enemies)
local Enemies = require(ReplicatedStorage.Shared.Data.Enemies)
local EnemyTactics = require(ReplicatedStorage.Shared.Systems.EnemyTactics)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local EnemyOverheadController = { Places = { "raid" } }

type Widget = {
	model: Model,
	humanoid: Humanoid,
	billboard: BillboardGui,
	alertBadge: TextLabel,
	hpBox: Frame,
	hpFill: Frame,
	nameLabel: TextLabel,
	tierLabel: TextLabel,
}

local widgets: { [Model]: Widget } = {}

local function attach(model: Model)
	if widgets[model] then
		return
	end
	local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if head == nil or not head:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return
	end

	local bb = Instance.new("BillboardGui")
	bb.AutoLocalize = false -- chữ đã dịch qua Text.get
	bb.Name = "EnemyOverhead"
	bb.Adornee = head
	bb.AlwaysOnTop = false -- D-088: không bao giờ hiện xuyên vật cản
	bb.MaxDistance = 95
	bb.Size = UDim2.fromOffset(140, 56)
	bb.StudsOffset = Vector3.new(0, 2.4, 0)
	bb.ResetOnSpawn = false
	bb.Parent = head

	local alert = Instance.new("TextLabel")
	alert.Name = "Alert"
	alert.AnchorPoint = Vector2.new(0.5, 0)
	alert.Position = UDim2.fromScale(0.5, 0)
	alert.Size = UDim2.fromOffset(26, 26)
	alert.BackgroundColor3 = Color3.fromRGB(244, 185, 42)
	alert.BorderSizePixel = 0
	alert.Font = Enum.Font.BuilderSansBold
	alert.TextSize = 18
	alert.TextColor3 = Color3.fromRGB(22, 26, 34)
	alert.Text = ""
	alert.Visible = false
	alert.Parent = bb
	local alertCorner = Instance.new("UICorner")
	alertCorner.CornerRadius = UDim.new(0, 6)
	alertCorner.Parent = alert

	local hpBox = Instance.new("Frame")
	hpBox.Name = "HpBox"
	hpBox.AnchorPoint = Vector2.new(0.5, 1)
	hpBox.Position = UDim2.fromScale(0.5, 1)
	hpBox.Size = UDim2.fromOffset(132, 26)
	hpBox.BackgroundColor3 = Color3.fromRGB(27, 32, 42)
	hpBox.BackgroundTransparency = 0.1
	hpBox.BorderSizePixel = 0
	hpBox.Visible = false
	hpBox.Parent = bb
	local hpCorner = Instance.new("UICorner")
	hpCorner.CornerRadius = UDim.new(0, 5)
	hpCorner.Parent = hpBox

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "EnemyName"
	nameLabel.Position = UDim2.fromOffset(5, 2)
	nameLabel.Size = UDim2.new(0.65, -5, 0, 12)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.BuilderSansBold
	nameLabel.TextSize = 10
	nameLabel.TextColor3 = Color3.fromRGB(245, 245, 240)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	nameLabel.Text = ""
	nameLabel.Parent = hpBox

	local tierLabel = Instance.new("TextLabel")
	tierLabel.Name = "Tier"
	tierLabel.AnchorPoint = Vector2.new(1, 0)
	tierLabel.Position = UDim2.new(1, -5, 0, 2)
	tierLabel.Size = UDim2.new(0.35, -5, 0, 12)
	tierLabel.BackgroundTransparency = 1
	tierLabel.Font = Enum.Font.BuilderSansBold
	tierLabel.TextSize = 10
	tierLabel.TextColor3 = Color3.fromRGB(244, 185, 42)
	tierLabel.TextXAlignment = Enum.TextXAlignment.Right
	tierLabel.Text = ""
	tierLabel.Parent = hpBox

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.fromOffset(5, 16)
	track.Size = UDim2.new(1, -10, 0, 6)
	track.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	track.BorderSizePixel = 0
	track.Parent = hpBox
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 3)
	trackCorner.Parent = track

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(217, 62, 62)
	fill.BorderSizePixel = 0
	fill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 3)
	fillCorner.Parent = fill

	widgets[model] = {
		model = model,
		humanoid = humanoid,
		billboard = bb,
		alertBadge = alert,
		hpBox = hpBox,
		hpFill = fill,
		nameLabel = nameLabel,
		tierLabel = tierLabel,
	}
end

local function updateAll()
	local now = workspace:GetServerTimeNow()
	for model, w in widgets do
		if model.Parent == nil or w.humanoid.Health <= 0 or not w.billboard:IsDescendantOf(model) then
			w.billboard:Destroy()
			widgets[model] = nil
			continue
		end

		local alert = model:GetAttribute(Attributes.EnemyAlert)
		if alert == "alerted" then
			w.alertBadge.Visible = true
			w.alertBadge.Text = "!"
			w.alertBadge.BackgroundColor3 = Color3.fromRGB(217, 62, 62)
			w.alertBadge.TextColor3 = Color3.fromRGB(245, 245, 240)
		elseif alert == "suspicious" then
			w.alertBadge.Visible = true
			w.alertBadge.Text = "?"
			w.alertBadge.BackgroundColor3 = Color3.fromRGB(244, 185, 42)
			w.alertBadge.TextColor3 = Color3.fromRGB(22, 26, 34)
		else
			w.alertBadge.Visible = false
		end

		local lastHit = model:GetAttribute(Attributes.EnemyLastHit)
		local showHp = EnemyTactics.showHealthBar(
			now,
			if type(lastHit) == "number" then lastHit else nil,
			Config.healthBarDuration
		)
		w.hpBox.Visible = showHp
		if showHp then
			local ratio = math.clamp(w.humanoid.Health / math.max(1, w.humanoid.MaxHealth), 0, 1)
			w.hpFill.Size = UDim2.fromScale(ratio, 1)

			local enemyId = model:GetAttribute("EnemyId")
			local def = if type(enemyId) == "string" then Enemies.byId[enemyId] else nil
			w.nameLabel.Text = if def then Text.get(def.nameKey) else ""

			local armorTier = model:GetAttribute(Attributes.EnemyArmorTier)
			local shellTier = model:GetAttribute(Attributes.EnemyShellTier)
			if type(shellTier) == "number" and shellTier > 0 then
				w.tierLabel.Text = Text.get("enemy.hud.shell_tier", { tier = Text.number(shellTier) })
				w.tierLabel.TextColor3 = Color3.fromRGB(244, 185, 42)
			elseif type(armorTier) == "number" and armorTier > 0 then
				w.tierLabel.Text = Text.get("enemy.hud.armor_tier", { tier = Text.number(armorTier) })
				w.tierLabel.TextColor3 = Color3.fromRGB(79, 143, 234)
			else
				w.tierLabel.Text = ""
			end
		end
	end
end

local function watchFolder(folder: Instance)
	-- Khi streaming, Model có thể đến trước Head và Humanoid. Thử gắn lại khi đủ thành phần.
	folder.DescendantAdded:Connect(function(child)
		if child:IsA("Humanoid") or child.Name == "Head" or child.Name == "HumanoidRootPart" then
			local model = child.Parent
			if model and model:IsA("Model") and model.Parent == folder then
				task.defer(attach, model)
			end
		end
	end)
	for _, child in folder:GetChildren() do
		if child:IsA("Model") then
			attach(child)
		end
	end
	folder.ChildAdded:Connect(function(child: Instance)
		if child:IsA("Model") then
			task.defer(attach, child)
		end
	end)
end

function EnemyOverheadController:Start()
	local existing = workspace:FindFirstChild("Enemies")
	if existing then
		watchFolder(existing)
	end
	workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == "Enemies" then
			watchFolder(child)
		end
	end)

	local accum = 0
	local reconcile = 0
	RunService.Heartbeat:Connect(function(dt: number)
		reconcile += dt
		if reconcile >= 1 then
			reconcile = 0
			local folder = workspace:FindFirstChild("Enemies")
			if folder then
				for _, model in folder:GetChildren() do
					if model:IsA("Model") and not widgets[model] then
						attach(model)
					end
				end
			end
		end
		accum += dt
		if accum >= 0.1 then
			accum = 0
			updateAll()
		end
	end)
end

return EnemyOverheadController
