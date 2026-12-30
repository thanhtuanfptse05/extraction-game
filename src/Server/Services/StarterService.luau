--!strict
-- Gói khởi đầu ở NPC nhiệm vụ khởi đầu (phiếu docs/demos/GD2.4-goi-khoi-dau.md; D-012, D-051 G1, D-066, D-082;
-- bản vẽ GĐ2.6 bảng 4a, 4b, Tuán duyệt 22/12). Thay cách tạm của GĐ0.4 (tự phát bộ mẫu lúc vào trận).
--   * StarterOpen: đứng gần NPC (tag StarterNpc) thì gửi StarterView: quyền nhận đang bật không, và
--     số món khởi đầu cũ sẽ thu lại (Util/Starter.countOld).
--   * StarterClaim: đứng gần NPC và quyền nhận đang bật. Một giao dịch gồm người, mọi rương kho, mọi giá treo, hòm
--     nhận đồ: thu lại mọi món khởi đầu cũ, thêm gói mới mang mác khóa vào balo, không vừa thì vào hòm nhận đồ
--     (Util/Starter.claim). Xong thì tắt quyền nhận; không xong thì quyền nhận giữ nguyên, không món nào đổi.
-- Gói tạm: Data/Kit (bộ mẫu GĐ0.4); đồ thật của gói làm ở vòng thiết kế map.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearRack = require(ReplicatedStorage.Shared.Util.GearRack)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local BaseMarkers = require(ReplicatedStorage.Shared.Contracts.BaseMarkers)
local InventoryConfig = require(ReplicatedStorage.Shared.Config.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Kit = require(ReplicatedStorage.Shared.Data.Kit)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Profile = require(ReplicatedStorage.Shared.Util.Profile)
local Starter = require(ReplicatedStorage.Shared.Util.Starter)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local ContainerService = require(script.Parent.ContainerService)
local DataService = require(script.Parent.DataService)
local InventoryService = require(script.Parent.InventoryService)
local QuestService = require(script.Parent.QuestService)
local TransactionService = require(script.Parent.TransactionService)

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
		if part and (part.Position - root.Position).Magnitude <= RANGE + SLACK + part.Size.Magnitude / 2 then
			return true
		end
	end
	return false
end

-- Mọi chỗ chứa đồ của người chơi, dạng Util/Starter cần. Giá treo đọc ra túi đồ (ghi lại sau khi xong).
local function storesOf(player: Player, data: Profile.Data, body: Types.Inventory): Starter.Stores
	local racks: { [string]: Types.Inventory } = {}
	local saved: { [string]: Profile.PackedInventory } = data.racks or {}
	for uid, packed in saved do
		local rack, orphans = Profile.unpackInventory(packed, Items.byId)
		if #orphans > 0 then
			-- Món đọc lại không được: cất vào orphans và ghi lại giá ngay, không giữ hai bản.
			DataService.keepOrphans(player, orphans)
			saved[uid] = Profile.packInventory(rack)
		end
		racks[uid] = rack
	end
	return { body = body, chests = data.chests, racks = racks, mailbox = data.mailbox }
end

local function sendView(player: Player)
	local data = DataService.get(player)
	local body = InventoryService.get(player)
	if data == nil or body == nil then
		return
	end
	local view: Types.StarterView = {
		claimable = data.starter.claim,
		recall = Starter.countOld(storesOf(player, data, body)),
	}
	Net.event("StarterView"):FireClient(player, view)
end

local function claim(player: Player)
	local data = DataService.get(player)
	local body = InventoryService.get(player)
	if data == nil or body == nil or not data.starter.claim or not nearNpc(player) then
		return
	end
	-- Rương hay giá đang mở giữ bản cũ của chỗ chứa: đóng trước khi sửa (hợp đồng GĐ2.0).
	ContainerService.close(player)
	local stores = storesOf(player, data, body)
	local places: { TransactionService.Place } = { TransactionService.body(player, body) }
	for uid, rack in stores.racks do
		table.insert(places, TransactionService.inventory(`rack:{player.UserId}:{uid}`, rack))
	end
	for uid, chest in stores.chests do
		table.insert(places, TransactionService.stacks(`chest:{player.UserId}:{uid}`, chest.cells))
	end
	table.insert(places, TransactionService.stacks(`mailbox:{player.UserId}`, stores.mailbox))
	local mailed = 0
	local done = TransactionService.run(player, "starter.claim", places, function(tx)
		local ok, recalled, added, reason, toMailbox = Starter.claim(stores, Kit, {
			defs = Items.byId,
			baseCells = InventoryConfig.baseCells,
			magFor = fullMag,
		})
		if not ok then
			return false, reason
		end
		for id, count in recalled do
			tx:destroy(id, count, "thu lại đồ khởi đầu cũ")
		end
		for id, count in added do
			tx:create(id, count, "gói khởi đầu")
		end
		mailed = toMailbox
		return true, nil
	end)
	if not done then
		return
	end
	Profile.takeStarterClaim(data)
	local racks = data.racks or {}
	for uid, rack in stores.racks do
		racks[uid] = if GearRack.isEmpty(rack) then nil else Profile.packInventory(rack)
	end
	data.racks = racks
	InventoryService.changed(player)
	QuestService.recordBaseAction(player, "claim_starter")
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
	prompt.MaxActivationDistance = RANGE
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
		if nearNpc(player) then
			sendView(player)
		end
	end)
	Net.on("StarterClaim", claim)
end

return StarterService
