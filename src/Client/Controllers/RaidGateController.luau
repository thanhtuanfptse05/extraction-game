--!strict
-- Cổng vào trận ở place căn cứ: xe ở bãi xe (GĐ2.1) mở bảng điều khiển (GĐ3.3, bản vẽ GĐ3.1-1a, 1b, 2).
-- Nhắc là ProximityPrompt mặc định của Roblox (khối xám tạm); server tạo nó với chữ trống và AutoLocalize tắt, client
-- đặt chữ theo ngôn ngữ người chơi qua khóa chuỗi.
--   * Bấm F ở xe: gửi RaidPanelOpen; server kiểm đứng gần xe rồi gửi SquadState(open = true), bảng mở.
--   * Bảng vẽ theo bản tổ đội server gửi (SquadController) cộng số của chính mình tính từ túi đồ ở máy này
--     (Shared/Systems/EntryRules: cấp cao nhất, giáp thân, giá trị). Server vẫn xét lại điều kiện khi vào trận.
--   * Nút trong bảng gửi Remote: SquadPick, SquadReady, NewRaid, InviteListOpen, SquadInvite, SquadGiveLead,
--     SquadLeave. Danh sách mời mở đè lên cột Tổ đội.
--   * Đi xa khỏi xe, chết, mở menu Roblox hay server báo đóng: bảng và danh sách mời đóng.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config.Places)
local EntryRules = require(ReplicatedStorage.Shared.Systems.EntryRules)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local RaidMaps = require(ReplicatedStorage.Shared.Config.RaidMaps)
local RaidPick = require(ReplicatedStorage.Shared.Systems.RaidPick)
local SquadConfig = require(ReplicatedStorage.Shared.Config.Squad)
local SquadPanel = require(ReplicatedStorage.Shared.View.SquadPanel)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Travel = require(ReplicatedStorage.Shared.Core.Travel)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local RaidPanel = require(script.Parent.Parent.UI.RaidPanel)
local SquadInviteList = require(script.Parent.Parent.UI.SquadInviteList)
local UIState = require(script.Parent.Parent.UI.UIState)

local InventoryController = require(script.Parent.InventoryController)
local SquadController = require(script.Parent.SquadController)

local STATE = "raid_panel" -- tên màn trong UIState (nhả chuột, ẩn HUD)
local CHECK_EVERY = 0.25 -- giây giữa hai lần xét còn đứng gần xe không
local LEAVE_SLACK = 2 -- stud thêm ngoài khoảng bấm của nhắc trước khi bảng tự đóng
local SENT_WAIT = 8 -- giây không mở lại bảng sau khi đã bấm Vào trận (đang chuyển place)
-- Báo ngắn server gửi khi từ chối "Vào trận": không chuyển place nữa, cho mở lại bảng ngay.
local REFUSED = { ["base.raid_failed"] = true, ["squad.not_all_here"] = true, ["squad.blocked"] = true }
local OPEN_WAIT = 3 -- giây chờ server mở bảng sau khi bấm F; quá thì bật lại nhắc

local CATALOG: RaidPick.Catalog = { maps = RaidMaps.catalog, panel = RaidMaps.panel }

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

-- Số của chính mình cho dòng "Bạn: ..." trong Điều kiện vào trận.
local function mine(): SquadPanel.Mine
	local inventory = InventoryController.get()
	local worn, carried = EntryRules.gearValue(inventory, Items.byId, SquadConfig.entry)
	return {
		tier = EntryRules.maxTier(inventory, Items.byId),
		armorTier = EntryRules.armorTier(inventory, Items.byId),
		worn = worn,
		carried = carried,
	}
end

local function itemName(id: string): string
	local def = Items.byId[id]
	return if def then Text.get(def.nameKey) else id
end

function RaidGateController:Start()
	local player = Players.LocalPlayer :: Player
	local panel = RaidPanel.create()
	local inviteList = SquadInviteList.create()
	local isDev = Travel.isDev(Config, game.PlaceId, RunService:IsStudio())
	local sentAt = -math.huge
	local openedAt: ProximityPrompt? = nil -- nhắc của xe đang mở bảng (tắt ở máy này lúc bảng mở)
	local requestedAt = -math.huge
	local sentUntil: { [number]: number } = {} -- giờ (os.clock) hết hạn lời mời mình đã gửi

	local function render()
		local view = SquadController.view()
		if view == nil or not panel.isOpen() then
			return
		end
		local model = SquadPanel.build({
			view = view,
			me = player.UserId,
			catalog = CATALOG,
			isDev = isDev,
			mine = mine(),
			t = Text.get,
			itemName = itemName,
			number = Text.number,
		})
		panel.render(model, view.pick, CATALOG)
		-- Tổ đội đủ người (bên kia vừa nhận lời) hay mình không còn là trưởng: không mời được nữa, đóng danh sách mời
		-- (chạy thử hai người 23/12: danh sách vẫn mở, đếm "Đã mời" về 0).
		if not model.canInvite and inviteList.isOpen() then
			inviteList.close()
		end
	end

	local function renderList()
		inviteList.render(SquadController.targets(), sentUntil, os.clock())
	end

	-- Lúc bảng mở, nhắc F của xe tắt ở máy này: nhắc bật thì Roblox nhận phím F cho nhắc, bảng không nhận được
	-- (chạy thử GĐ2 ngày 22/12, bảng gói khởi đầu). Server không đổi gì; đóng bảng thì bật lại.
	local function onClosed()
		local prompt = openedAt
		openedAt = nil
		if prompt then
			prompt.Enabled = true
		end
		inviteList.close()
		UIState.set(STATE, false)
	end

	local handlers: RaidPanel.Handlers = {
		pick = function(pick: Types.RaidPick)
			Net.event("SquadPick"):FireServer(pick)
		end,
		ready = function(on: boolean)
			Net.event("SquadReady"):FireServer(on)
		end,
		enter = function()
			sentAt = os.clock()
			Net.event("NewRaid"):FireServer()
		end,
		invite = function()
			Net.event("InviteListOpen"):FireServer()
			inviteList.open({
				invite = function(userId: number)
					sentUntil[userId] = os.clock() + SquadConfig.inviteSeconds
					Net.event("SquadInvite"):FireServer(userId)
					renderList()
				end,
				closed = function() end,
			})
			renderList()
		end,
		giveLead = function(userId: number)
			Net.event("SquadGiveLead"):FireServer(userId)
		end,
		leave = function()
			inviteList.close()
			Net.event("SquadLeave"):FireServer()
		end,
		closed = onClosed,
	}

	local function openFor(prompt: ProximityPrompt)
		if panel.isOpen() or os.clock() - sentAt < SENT_WAIT or UIState.anyOpen() then
			return
		end
		openedAt = prompt
		prompt.Enabled = false
		requestedAt = os.clock()
		Net.event("RaidPanelOpen"):FireServer()
		-- Server không mở bảng (đứng xa, chưa tải xong hồ sơ...): bật lại nhắc.
		task.delay(OPEN_WAIT, function()
			if openedAt == prompt and not panel.isOpen() then
				openedAt = nil
				prompt.Enabled = true
			end
		end)
	end

	SquadController.onView(function(view: Types.SquadView?, open: boolean)
		if panel.isOpen() then
			if view == nil or not open then
				panel.close()
			else
				render()
			end
		elseif view and open and openedAt and os.clock() - requestedAt < OPEN_WAIT then
			UIState.set(STATE, true)
			panel.open(handlers)
			render()
		end
	end)
	Net.event("Notice").OnClientEvent:Connect(function(notice: any)
		if type(notice) == "table" and REFUSED[notice.key] then
			sentAt = -math.huge
		end
	end)
	-- Danh sách mới từ server là gốc: người không còn được đánh dấu đã mời (bị từ chối, hết hạn, đã nhận lời) thì bỏ
	-- giờ đếm ở máy này để nút Mời hiện lại. Lời mời vừa bấm chưa kịp tới server thì giữ (2 giây).
	SquadController.onTargets(function(targets: { Types.InviteTarget }?)
		local flagged: { [number]: boolean } = {}
		local list: { Types.InviteTarget } = targets or {}
		for _, target in list do
			if target.invited then
				flagged[target.userId] = true
			end
		end
		local now = os.clock()
		for userId, untilAt in sentUntil do
			local invitedAt = untilAt - SquadConfig.inviteSeconds
			if not flagged[userId] and now - invitedAt > 2 then
				sentUntil[userId] = nil
			end
		end
		renderList()
	end)
	InventoryController.onChanged(render)
	Text.onLanguageChanged(function()
		labelAll()
		render()
	end)
	InputMode.onChanged(function()
		render()
	end)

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

	-- Đóng bảng khi đi xa xe hay nhân vật chết; đếm giây "Đã mời" trong danh sách mời.
	task.spawn(function()
		local nextList = 0
		while true do
			task.wait(CHECK_EVERY)
			if inviteList.isOpen() and os.clock() >= nextList then
				nextList = os.clock() + 1
				renderList()
			end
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
