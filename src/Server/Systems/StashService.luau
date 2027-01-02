--!strict
-- Rương kho, hòm nhận đồ, giá treo bộ đồ trong phòng riêng (phiếu docs/demos/GD2.2-phong-rieng.md; D-012, D-018,
-- D-059, D-089; bản vẽ GĐ2.6 bảng 1a, 1b, 2a, 2b, Tuán duyệt 22/12).
--   * Ba loại là nguồn vật chứa của ContainerService (hợp đồng GĐ2.0, registerSource): cất, lấy, kéo, tách chồng,
--     chuyển nhanh dùng chung Remote và luật của InventoryMove; màn túi đồ vẽ theo `kind`.
--       - Rương kho (tag StashChest, kind "chest"): lưới ô cố định đúng số ô của loại rương (Data/RoomObjects),
--         đầy thì không cất thêm (D-012). Ghi lại `data.chests[uid]` sau mỗi giao dịch.
--       - Hòm nhận đồ (tag StashMailbox, kind "mailbox"): `data.mailbox`, không giới hạn, chỉ lấy ra (D-018).
--       - Giá treo (tag GearRack, kind "rack"): sáu ô của bộ đồ, đồ trong balo và túi ngực trên giá chỉ để xem.
--         Ghi lại `data.racks[uid]`.
--   * Chỉ chủ phòng đứng trong phòng mình mới mở được (D-012); khách nhìn thấy nhưng không mở.
--   * "Mặc" ở giá treo (RackWear, D-089): đổi cả bộ đang mặc với bộ trên giá trong một giao dịch (Shared/Systems/GearRack).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local GearRack = require(ReplicatedStorage.Shared.Systems.GearRack)
local InventoryConfig = require(ReplicatedStorage.Shared.Config.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Profile = require(ReplicatedStorage.Shared.Core.Profile)
local RoomConfig = require(ReplicatedStorage.Shared.Config.Room)
local RoomObjects = require(ReplicatedStorage.Shared.Data.RoomObjects)
local Stash = require(ReplicatedStorage.Shared.Systems.Stash)

local ContainerService = require(script.Parent.Parent.Core.ContainerService)
local DataService = require(script.Parent.Parent.Core.DataService)
local InventoryService = require(script.Parent.Parent.Core.InventoryService)
local StationHost = require(script.Parent.Parent.Core.StationHost)
local Events = require(script.Parent.Parent.Core.Events)
local TransactionService = require(script.Parent.Parent.Core.TransactionService)

local StashService = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local SLACK = 2 -- stud cộng thêm vào khoảng bấm khi server kiểm (lệch mạng)

-- Vật thuộc phòng của chính người chơi, và người đó đang đứng trong phòng mình.
local function ownTarget(player: Player, target: Instance): boolean
	return target:GetAttribute(Attributes.RoomOwner) == player.UserId and StationHost.canUse(player)
end

local function uidOf(target: Instance): string?
	local uid = target:GetAttribute("ObjectUid")
	return if type(uid) == "string" then uid else nil
end

-- Món đọc lại không được vào orphans của hồ sơ, súng lớn không còn chỗ vào hòm nhận đồ (D-178). true: bên gọi phải ghi
-- lại chỗ chứa ngay (không giữ hai bản).
local function keep(player: Player, orphans: { any }, overflow: { any }): boolean
	DataService.keepOrphans(player, orphans)
	DataService.sendOverflow(player, overflow)
	return #orphans + #overflow > 0
end

local function openChest(player: Player, target: Instance): any
	local uid = uidOf(target)
	local data = DataService.get(player)
	if uid == nil or data == nil or not ownTarget(player, target) then
		return nil
	end
	local chest = data.chests[uid]
	local def = chest and RoomObjects.byId[chest.kind]
	if chest == nil or def == nil then
		return nil
	end
	local list, orphans, limit, overflow = Stash.open(chest, RoomObjects.byId, Items.byId)
	if keep(player, orphans, overflow) then
		Stash.save(chest, list)
	end
	return {
		list = list,
		name = `chest:{player.UserId}:{uid}`,
		titleKey = def.nameKey,
		kind = "chest",
		cells = limit,
	}
end

local function chestChanged(player: Player, target: Instance, view: any)
	local uid = uidOf(target)
	local data = DataService.get(player)
	local chest = if uid and data then data.chests[uid] else nil
	if chest then
		Stash.save(chest, view.list)
		if next(view.list) ~= nil then
			-- Nhiệm vụ tự ghi việc này (QuestService nghe bước "BaseAction").
			Events.step("BaseAction", { player = player, action = "stash_item" })
		end
	end
end

local function openMailbox(player: Player, target: Instance): any
	local data = DataService.get(player)
	if data == nil or not ownTarget(player, target) then
		return nil
	end
	-- Bản gốc là chính `data.mailbox` (mảng liền): giao dịch sửa thẳng, không cần ghi lại.
	return {
		list = data.mailbox,
		name = `mailbox:{player.UserId}`,
		titleKey = "stash.mailbox",
		kind = "mailbox",
		takeOnly = true,
	}
end

-- Bộ đồ trên giá `uid` dạng túi đồ (chưa có thì giá trống).
local function rackOf(player: Player, data: Profile.Data, uid: string): any
	local packed = if data.racks then data.racks[uid] else nil
	-- Giá chỉ có ô của balo: các ô gốc là của người (Shared/Systems/GearRack).
	local rack, orphans, overflow = Profile.unpackInventory(packed, Items.byId, InventoryConfig.baseCells + 1)
	if keep(player, orphans, overflow) then
		DataService.update(player, "rack", function(profile)
			local racks = profile.racks or {}
			racks[uid] = Profile.packInventory(rack)
			profile.racks = racks
		end)
	end
	return rack
end

local function saveRack(player: Player, uid: string, rack: any)
	DataService.update(player, "rack", function(profile)
		local racks = profile.racks or {}
		racks[uid] = if GearRack.isEmpty(rack) then nil else Profile.packInventory(rack)
		profile.racks = racks
	end)
end

-- Giá đang mở trên màn túi đồ của từng người: bảng túi đồ của giá là đúng bảng ContainerService đang giữ, để
-- "Mặc bộ này" đổi thẳng trên đó rồi gửi lại, không phải đóng màn.
local openRacks: { [Player]: { target: Instance, uid: string, rack: any } } = {}

local function openRack(player: Player, target: Instance): any
	local uid = uidOf(target)
	local data = DataService.get(player)
	if uid == nil or data == nil or not ownTarget(player, target) then
		return nil
	end
	local kind = target:GetAttribute("ObjectKind")
	local def = if type(kind) == "string" then RoomObjects.byId[kind] else nil
	if def == nil then
		return nil
	end
	local rack = rackOf(player, data, uid)
	openRacks[player] = { target = target, uid = uid, rack = rack }
	return {
		list = {},
		name = `rack:{player.UserId}:{uid}`,
		titleKey = def.nameKey,
		kind = "rack",
		rack = rack,
	}
end

local function rackChanged(player: Player, target: Instance, view: any)
	local uid = uidOf(target)
	local data = DataService.get(player)
	if uid and data and view.rack then
		saveRack(player, uid, view.rack)
	end
end

-- Tìm khối giá treo `uid` trong phòng của người chơi, người chơi đang đứng gần.
local function rackPart(player: Player, uid: string): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return nil
	end
	for _, instance in CollectionService:GetTagged(RoomConfig.tags.rack) do
		if instance:IsA("BasePart") and uidOf(instance) == uid and ownTarget(player, instance) then
			local reach = RoomConfig.interactRange + SLACK + instance.Size.Magnitude / 2
			if (instance.Position - root.Position).Magnitude <= reach then
				return instance
			end
		end
	end
	return nil
end

local function onRackWear(player: Player, uid: any)
	if type(uid) ~= "string" or #uid > 64 then
		return
	end
	local data = DataService.get(player)
	local body = InventoryService.get(player)
	if data == nil or body == nil or rackPart(player, uid) == nil then
		return
	end
	-- Đang mở đúng giá này: đổi trên bảng màn đang giữ rồi gửi lại. Không thì đóng vật đang mở (nó có thể giữ bản
	-- cũ của giá, hợp đồng GĐ2.0) và đổi trên bản đọc từ hồ sơ.
	local open = openRacks[player]
	local viewing = ContainerService.viewingOf(player)
	local rack
	if open and open.uid == uid and viewing == open.target then
		rack = open.rack
	else
		ContainerService.close(player)
		rack = rackOf(player, data, uid)
	end
	local places = {
		TransactionService.body(player, body),
		TransactionService.inventory(`rack:{player.UserId}:{uid}`, rack),
	}
	local full = false
	local done = TransactionService.run(player, "rack.wear", places, function()
		local moved, why = GearRack.wear(body, rack, InventoryConfig.baseCells, InventoryConfig.quickSlots, Items.byId)
		if moved then
			return true, nil
		end
		full = why == "full"
		return false, "rack.nothing_to_swap" -- i18n-ignore: lý do giao dịch, chỉ ghi log
	end)
	if done then
		saveRack(player, uid, rack)
		InventoryService.changed(player)
		ContainerService.resend(player)
	elseif full then
		Net.event("Notice"):FireClient(player, { key = "bag.reason.full" })
	end
end

function StashService:Start()
	ContainerService.registerSource(RoomConfig.tags.chest, { open = openChest, changed = chestChanged })
	ContainerService.registerSource(RoomConfig.tags.mailbox, { open = openMailbox })
	ContainerService.registerSource(RoomConfig.tags.rack, { open = openRack, changed = rackChanged })
	Net.on("RackWear", onRackWear)
	Players.PlayerRemoving:Connect(function(player: Player)
		openRacks[player] = nil
	end)
end

return StashService
