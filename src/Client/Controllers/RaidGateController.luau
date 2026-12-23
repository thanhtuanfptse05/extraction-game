--!strict
-- Cổng vào trận ở place căn cứ (đợt 2 của phiếu GĐ0.5; GĐ2.1: cổng là xe ở bãi xe).
-- Nhắc là ProximityPrompt mặc định của Roblox (khối xám tạm); server tạo nó với chữ trống và AutoLocalize tắt, client
-- đặt chữ theo ngôn ngữ người chơi qua khóa chuỗi.
-- GĐ2.1 (bản vẽ GĐ2.6-4b ô 5): bấm F ở xe mở bảng "Vào trận" (UI/RaidPanel); nút Vào trận gửi Remote NewRaid,
-- RaidGateService kiểm rồi chuyển place. Đi xa khỏi xe, chết hay đang mở màn khác thì bảng đóng.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Places)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local RaidPanel = require(script.Parent.Parent.UI.RaidPanel)
local UIState = require(script.Parent.Parent.UI.UIState)

local STATE = "raid_panel" -- tên màn trong UIState (nhả chuột, ẩn HUD)
local CHECK_EVERY = 0.25 -- giây giữa hai lần xét còn đứng gần xe không
local LEAVE_SLACK = 2 -- stud thêm ngoài khoảng bấm của nhắc trước khi bảng tự đóng
local SENT_WAIT = 8 -- giây không mở lại bảng sau khi đã bấm Vào trận (đang chuyển place)

local RaidGateController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local function label(instance: Instance)
	if instance:IsA("ProximityPrompt") then
		instance.AutoLocalize = false
		instance.ActionText = Text.get("base.enter_raid")
		instance.ObjectText = "" -- bản vẽ GĐ2.6-4b: xe chỉ ghi "Vào trận"
	end
end

local function labelAll()
	for _, instance in CollectionService:GetTagged(Config.gate.tag) do
		label(instance)
	end
end

local function promptPosition(prompt: ProximityPrompt): Vector3?
	local parent = prompt.Parent
	if parent and parent:IsA("BasePart") then
		return parent.Position
	elseif parent and parent:IsA("Attachment") then
		return parent.WorldPosition
	elseif parent and parent:IsA("Model") then
		return parent:GetPivot().Position
	end
	return nil
end

function RaidGateController:Start()
	local player = Players.LocalPlayer :: Player
	local panel = RaidPanel.create()
	local sentAt = -math.huge
	local openedAt: ProximityPrompt? = nil

	-- Lúc bảng mở, nhắc F của xe tắt ở máy này: nhắc bật thì Roblox nhận phím F cho nhắc, bảng không nhận được
	-- (chạy thử GĐ2 ngày 22/12, bảng gói khởi đầu). Server không đổi gì; đóng bảng thì bật lại.
	local function onClosed()
		local prompt = openedAt
		openedAt = nil
		if prompt then
			prompt.Enabled = true
		end
		UIState.set(STATE, false)
	end

	local function openFor(prompt: ProximityPrompt)
		if panel.isOpen() or os.clock() - sentAt < SENT_WAIT or UIState.anyOpen() then
			return
		end
		openedAt = prompt
		prompt.Enabled = false
		UIState.set(STATE, true)
		panel.open(function()
			sentAt = os.clock()
			Net.event("NewRaid"):FireServer()
		end, onClosed)
	end

	local function watch(instance: Instance)
		label(instance)
		if instance:IsA("ProximityPrompt") then
			local prompt = instance
			prompt.Triggered:Connect(function(who: Player)
				if who == player then
					openFor(prompt)
				end
			end)
		end
	end

	for _, instance in CollectionService:GetTagged(Config.gate.tag) do
		watch(instance)
	end
	CollectionService:GetInstanceAddedSignal(Config.gate.tag):Connect(watch)
	Text.onLanguageChanged(labelAll)

	-- Đóng bảng khi đi xa xe hay nhân vật chết.
	task.spawn(function()
		while true do
			task.wait(CHECK_EVERY)
			local prompt = openedAt
			if prompt == nil or not panel.isOpen() then
				continue
			end
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local at = promptPosition(prompt)
			local far = root == nil
				or not root:IsA("BasePart")
				or at == nil
				or (root.Position - at).Magnitude > prompt.MaxActivationDistance + LEAVE_SLACK
			if humanoid == nil or humanoid.Health <= 0 or far or prompt.Parent == nil then
				panel.close()
			end
		end
	end)
end

return RaidGateController
