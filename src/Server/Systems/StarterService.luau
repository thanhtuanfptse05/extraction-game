--!strict
-- CX-049 · Quà nhiệm vụ một lần tại NPC.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rewards = require(ReplicatedStorage.Shared.Data.Quests).byId.q_start_01.rewards
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local InventoryConfig = require(ReplicatedStorage.Shared.Config.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Kit = require(ReplicatedStorage.Shared.Config.Relief).kit
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local NpcTalk = require(ReplicatedStorage.Shared.Systems.NpcTalk)
local Profile = require(ReplicatedStorage.Shared.Core.Profile)
local Starter = require(ReplicatedStorage.Shared.Systems.Starter)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local ContainerService = require(script.Parent.Parent.Core.ContainerService)
local DataService = require(script.Parent.Parent.Core.DataService)
local Events = require(script.Parent.Parent.Core.Events)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local StarterService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local NPC_TAG = BaseMarkers.Tags.StarterNpc -- khối NPC khởi đầu trên map căn cứ (docs/base-map.md)
local RANGE = 8 -- stud, khoảng bấm được (TẠM, như thang máy và giường của phòng riêng)
local SLACK = 2 -- stud cộng thêm vào khoảng bấm khi server kiểm (lệch mạng)

-- Băng đạn đầy cho súng của gói, nạp đạn cấp thấp nhất cùng loại (như bộ mẫu GĐ0.4).
local function fullMag(id: string): (number?, string?)
	local item = Items.byId[id]
	if item and item.weapon then
		local gun = Weapons.guns[item.weapon]
		if gun then
			return gun.magazine, Inventory.lowestAmmo(Items.byId, gun.ammoType)
		end
	end
	return nil, nil
end

local function partOf(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	elseif instance:IsA("Model") then
		return instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function nearNpc(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	for _, instance in CollectionService:GetTagged(NPC_TAG) do
		local part = partOf(instance)
		if part then
			local reach = NpcTalk.reach(part:GetAttribute("TalkRange"), RANGE + SLACK)
			if (part.Position - root.Position).Magnitude <= reach + part.Size.Magnitude / 2 then
				return true
			end
		end
	end
	return false
end

local function sendView(player: Player)
	local data = DataService.get(player)
	local body = InventoryService.get(player)
	if data == nil or body == nil then
		return
	end
	local view: Types.StarterView = {
		claimable = data.starter.claim,
		recall = 0,
	}
	Net.event("StarterView"):FireClient(player, view)
end

local function claim(player: Player)
	local data = DataService.get(player)
	local body = InventoryService.get(player)
	if data == nil or body == nil or not data.starter.claim or not nearNpc(player) then
		return
	end
	local q = data.quests
	if q.done.q_start_01 or not q.active.q_start_01 then
		return
	end
	ContainerService.close(player)
	local stores = { body = body, chests = {}, racks = {}, mailbox = data.mailbox }
	local places =
		{ TransactionService.body(player, body), TransactionService.stacks(`mailbox:{player.UserId}`, data.mailbox) }
	local mailed = 0
	local done = TransactionService.run(player, "starter.claim", places, function(tx)
		local ok, added, reason, toMailbox = Starter.give(stores, Kit, {
			defs = Items.byId,
			baseCells = InventoryConfig.baseCells,
			magFor = fullMag,
		})
		if not ok then
			return false, reason
		end
		-- Cận chiến là quyền sẵn có, không tính trong sáu nhóm quà.
		if not body.equipment.melee then
			local knife = Inventory.newStack(Items.byId.wpn_knife, 1)
			knife.lock = "starter"
			body.equipment.melee = knife
			tx:create(knife.id, 1, "melee")
		end
		local money = Rewards.money or 0
		tx:money(money, "quest_reward")
		data.money += money
		for id, count in added do
			tx:create(id, count, "gói khởi đầu")
		end
		mailed = toMailbox
		return true, nil
	end, data)
	if not done then
		return
	end
	DataService.update(player, "starter_claim", function(profile)
		Profile.takeStarterClaim(profile)
		local quests = profile.quests
		quests.active["q_start_01"] = nil
		quests.done.q_start_01 = true
		if quests.pinned == "q_start_01" then
			quests.pinned = nil
		end
	end)
	-- Kinh nghiệm của phần thưởng do ProgressionService cộng, sổ nhiệm vụ do QuestService gửi lại (hai bước nối).
	Events.step("XpReward", { player = player, amount = Rewards.xp or 0 })
	InventoryService.changed(player)
	Events.step("QuestsChanged", { player = player })
	if mailed > 0 then
		Log.info(`{player.Name}: gói khởi đầu, {mailed} chồng không vừa balo vào hòm nhận đồ`)
	end
	sendView(player)
end

-- Nhắc bấm F ở NPC khởi đầu: server tạo với chữ trống, máy người chơi đặt chữ (StarterController).
local function addPrompt(instance: Instance)
	local part = partOf(instance)
	if part == nil or part:FindFirstChild("StarterPrompt") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "StarterPrompt"
	prompt.AutoLocalize = false
	prompt.ActionText = ""
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = NpcTalk.range(part:GetAttribute("TalkRange"), RANGE)
	prompt.Parent = part
end

function StarterService:Init()
	Net.event("StarterView")
end

function StarterService:Start()
	for _, instance in CollectionService:GetTagged(NPC_TAG) do
		addPrompt(instance)
	end
	CollectionService:GetInstanceAddedSignal(NPC_TAG):Connect(addPrompt)

	Net.on("StarterOpen", function(player: Player)
		if not nearNpc(player) then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.far" })
		elseif DataService.get(player) == nil or InventoryService.get(player) == nil then
			Net.event("Notice"):FireClient(player, { key = "interact.notice.loading" })
		else
			sendView(player)
		end
	end)
	Net.on("StarterClaim", claim)
end

return StarterService
