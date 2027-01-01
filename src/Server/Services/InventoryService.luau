--!strict
-- Túi đồ của người chơi (bản giao phần 5, D-009; kế hoạch A6). Server giữ bản gốc. Chạy ở trận và căn cứ (GĐ2.1:
-- túi đồ, ô dùng nhanh, ăn uống dùng được ở căn cứ).
--   * Đồ trên người đọc từ hồ sơ khi vào game và ghi lại vào hồ sơ sau mỗi giao dịch (GĐ0.4):
--     rút thì đồ còn nguyên cho trận sau, thoát game ngoài trận cũng giữ nguyên (D-010, D-012).
--   * Gói khởi đầu nhận ở NPC khởi đầu tại căn cứ (GĐ2.4, StarterService); vào trận không còn tự phát bộ đồ mẫu như
--     GĐ0.4. Riêng Play thẳng place trận trong Studio với kho giả (không đi qua căn cứ, lần Play nào cũng là người
--     mới): vẫn tự phát bộ đồ mẫu lúc vào trận để thử trận được. Ngoài Studio, hay khi StudioUseRealData, không phát.
--   * Mọi thay đổi đi qua lớp giao dịch (TransactionService, GĐ0.3) và Util/Inventory.
--   * Gửi bản sao cho client sau mỗi thay đổi.
--   * Trang bị, tháo, gán ô dùng nhanh xử lý ở đây; lấy, bỏ, vứt đồ ở ContainerService.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local InventoryAttachments = require(ReplicatedStorage.Shared.Util.InventoryAttachments)
local InventoryMove = require(ReplicatedStorage.Shared.Util.InventoryMove)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Kit = require(ReplicatedStorage.Shared.Data.Kit)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Util.Place)
local Profile = require(ReplicatedStorage.Shared.Util.Profile)
local Transaction = require(ReplicatedStorage.Shared.Util.Transaction)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local DataService = require(script.Parent.DataService)
local TransactionService = require(script.Parent.TransactionService)

local InventoryService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

InventoryService.defs = Items.byId
InventoryService.baseCells = Config.baseCells

local BASE_SAVE_EVERY = 10 -- giây (TẠM): ở căn cứ ghi lại túi đồ đều đặn, xem Start

local inventories: { [Player]: Types.Inventory } = {}
local leavingListeners: { (Player, Types.Inventory) -> () } = {}
local startTotals: { [Player]: { [string]: number } } = {}
local listeners: { (Player) -> () } = {}

-- Băng đạn đầy cho súng trong bộ đồ mẫu, nạp đạn cấp thấp nhất cùng loại đạn của súng.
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

-- Gọi `callback` khi một người chơi rời server, lúc túi đồ của họ còn đọc được.
function InventoryService.onLeaving(callback: (Player, Types.Inventory) -> ())
	table.insert(leavingListeners, callback)
end

function InventoryService.get(player: Player): Types.Inventory?
	return inventories[player]
end

-- Gọi sau mỗi lần sửa túi đồ: kiểm hợp lệ, gửi bản sao cho client, báo các Service khác.
function InventoryService.changed(player: Player)
	local inv = inventories[player]
	if inv == nil then
		return
	end
	local problems = Inventory.validate(inv, Items.byId, Config.baseCells, Config.safeCells)
	if #problems > 0 then
		-- Không được xảy ra: logic thuần đã test. Ghi lỗi để bắt bug P0.
		Log.error(`Túi đồ của {player.Name} sai: {table.concat(problems, "; ")}`)
	end
	-- Ô trống làm bảng thưa; Remote không giữ được bảng thưa nên đổi khóa số thành chuỗi.
	local copy = Inventory.clone(inv)
	local cells: { [string]: Types.Stack } = {}
	for index, stack in copy.cells do
		cells[tostring(index)] = stack
	end
	local safe: { [string]: Types.Stack } = {}
	for index, stack in copy.safe do
		safe[tostring(index)] = stack
	end
	local quick: { [string]: Types.Stack } = {}
	for index, stack in copy.quick do
		quick[tostring(index)] = stack
	end
	Net.event("Inventory")
		:FireClient(player, { equipment = copy.equipment, cells = cells, safe = safe, quick = quick }, {
			cells = Inventory.cellCount(inv, Items.byId, Config.baseCells),
			quick = Inventory.quickCount(inv, Items.byId),
			capacity = Inventory.capacity(inv, Items.byId, Movement.carryCapacity),
			weight = Inventory.weight(inv, Items.byId),
		})
	for _, callback in listeners do
		task.spawn(callback, player)
	end
end

function InventoryService.onChanged(callback: (Player) -> ())
	table.insert(listeners, callback)
end

-- Đọc túi đồ từ hồ sơ (một lần mỗi lượt vào server). nil: hồ sơ chưa mở.
function InventoryService.load(player: Player): Types.Inventory?
	local inv = inventories[player]
	if inv then
		return inv
	end
	local data = DataService.get(player)
	if data == nil then
		return nil
	end
	local loaded, orphans = Profile.unpackInventory(data.body, Items.byId)
	DataService.keepOrphans(player, orphans)
	inventories[player] = loaded
	local tray = data.pendingTrade
	if tray and #tray > 0 then
		local Trade = require(ReplicatedStorage.Shared.Util.Trade)
		TransactionService.run(player, "trade_recover", {
			TransactionService.body(player, loaded),
			TransactionService.stacks("pendingTrade", tray),
			TransactionService.stacks("mailbox", data.mailbox),
		}, function()
			Trade.restore(loaded, tray, data.mailbox)
			return true, nil
		end)
	end
	local pending = data.pendingSale
	if pending and #pending > 0 then
		local Shop = require(ReplicatedStorage.Shared.Util.Shop)
		TransactionService.run(player, "shop_recover", {
			TransactionService.body(player, loaded),
			TransactionService.stacks("pendingSale", pending),
			TransactionService.stacks("mailbox", data.mailbox),
		}, function()
			Shop.restore(loaded, pending, data.mailbox)
			return true, nil
		end)
	end
	local history = data.relief
	if history and history.pending and Place.role() == "base" then
		local Relief = require(ReplicatedStorage.Shared.Util.Relief)
		local now = os.time()
		if not Relief.eligible(data, loaded, now) then
			history.pending = nil
		elseif
			TransactionService.run(
				player,
				"relief",
				{ TransactionService.stacks("mailbox", data.mailbox) },
				function(tx)
					for _, stack in Relief.package() do
						table.insert(data.mailbox, stack)
						tx:create(stack.id, stack.count, "relief")
					end
					return true, nil
				end
			)
		then
			history.pending = nil
			history.sentAt = now
			history.sentRaid = history.raids
			Net.event("Notice"):FireClient(player, { key = "starter.aid" })
		end
	end
	-- Ghi lại ngay: món vừa cất vào orphans không được nằm ở hai chỗ nếu server sập trước giao dịch đầu tiên.
	DataService.saveBody(player, loaded)
	InventoryService.changed(player)
	return loaded
end

-- Bộ đồ mẫu, chỉ còn dùng khi thử place trận trong Studio (studioKit). Thêm vào đồ đang có (Inventory.addKit): món trang bị
-- chỉ vào ô trống, ô đã có đồ thì bỏ qua (chết giữ dao thì không phát thêm dao); hết chỗ thì món đó
-- không được phát. Đồ sinh ra ghi vào nhật ký.
local function giveKit(player: Player, inv: Types.Inventory): boolean
	return TransactionService.run(player, "kit", { TransactionService.body(player, inv) }, function(tx)
		for id, count in Inventory.addKit(inv, Kit, Items.byId, Config.baseCells, fullMag) do
			tx:create(id, count, "bộ đồ mẫu")
		end
		-- Ngăn dùng nhanh: chuyển một chồng mỗi loại món dùng được, theo thứ tự trong bộ đồ, vào ngăn còn trống.
		for _, entry in Kit.items do
			local def = Items.byId[entry.item]
			if def and InventoryMove.usable(def) then
				Inventory.toQuick(inv, Items.byId, entry.item)
			end
		end
		return true
	end)
end

-- Play thẳng place trận trong Studio với kho giả (cùng luật chọn kho của DataService): được phát bộ đồ mẫu.
local function studioKit(): boolean
	return Place.role() == "raid"
		and Profile.useMockStore(
			RunService:IsStudio(),
			workspace:GetAttribute("StudioUseRealData"),
			workspace:GetAttribute("StudioTestNoSave")
		)
end

-- Chuẩn bị đồ khi vào trận: ghi lại đồ mang vào (tổng kết chỉ tính phần kiếm thêm). Trả về false nếu hồ sơ chưa
-- mở. Thử trận trong Studio với kho giả: phát bộ đồ mẫu nếu quyền nhận gói khởi đầu đang bật (studioKit).
function InventoryService.prepareRaid(player: Player): boolean
	local inv = InventoryService.load(player)
	if inv == nil then
		return false
	end
	if studioKit() and DataService.takeStarterClaim(player) then
		if giveKit(player, inv) then
			Log.info(`{player.Name}: Studio, kho giả: nhận bộ đồ mẫu để thử trận`)
		end
	end
	startTotals[player] = Inventory.totals(inv)
	DataService.saveBody(player, inv)
	InventoryService.changed(player)
	return true
end

-- Số mỗi loại đồ lúc vào trận; tổng kết chỉ tính phần kiếm thêm.
function InventoryService.startTotals(player: Player): { [string]: number }
	return startTotals[player] or {}
end

function InventoryService:Init()
	-- uid của mỗi món (hợp đồng v3): GUID bỏ gạch, 32 ký tự, không trùng giữa các server.
	Inventory.setUidSource(function(): string
		return (string.gsub(HttpService:GenerateGUID(false), "-", ""))
	end)
	Net.event("Inventory")
end

function InventoryService:Start()
	-- Mỗi giao dịch xong: ghi đồ trên người của người gọi vào hồ sơ, và của mọi người khác có túi đồ
	-- bị giao dịch đó đổi (trao đổi GĐ4.6 đổi túi đồ của cả hai bên). Thiếu phần sau thì người thứ hai
	-- rời game trước lần ghi định kỳ sẽ mất món vừa nhận (P0, rà soát 01/01/2027).
	TransactionService.onCommit(function(player: Player, entry: TransactionService.Entry)
		local inv = inventories[player]
		if inv then
			DataService.saveBody(player, inv)
		end
		for _, userId in Transaction.bodyOwners(entry) do
			local owner = Players:GetPlayerByUserId(userId)
			local ownerInv = if owner and owner ~= player then inventories[owner] else nil
			if owner and ownerInv then
				DataService.saveBody(owner, ownerInv)
			end
		end
	end)

	local function onPlayer(player: Player)
		if DataService.waitFor(player) then
			InventoryService.load(player)
		end
	end
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		-- Báo trước khi gỡ túi đồ: service khác cần túi của người đang rời (xác người chơi ở PvP) thì nghe ở đây,
		-- vì thứ tự chạy của các PlayerRemoving riêng lẻ không bảo đảm.
		local leavingInv = inventories[player]
		if leavingInv then
			for _, callback in leavingListeners do
				local ok, err = pcall(callback :: any, player, leavingInv)
				if not ok then
					Log.warn(`onLeaving của {player.Name} lỗi: {err}`)
				end
			end
		end
		inventories[player] = nil
		startTotals[player] = nil
	end)

	-- Căn cứ: độ bền đèn pin đổi ngoài giao dịch (như đạn trong băng trong trận). Trận ghi lại lúc hết trận; căn cứ
	-- không có lúc đó nên ghi đều đặn, để rời game ở căn cứ không trả lại độ bền đã hao.
	if Place.role() == "base" then
		task.spawn(function()
			while true do
				task.wait(BASE_SAVE_EVERY)
				for player, inv in inventories do
					DataService.saveBody(player, inv)
				end
			end
		end)
	end

	Net.on("EquipItem", function(player: Player, cell: any)
		local inv = inventories[player]
		if inv == nil or not Net.isInt(cell, 1, 64) then
			return
		end
		local done = TransactionService.run(player, "equip", { TransactionService.body(player, inv) }, function()
			return Inventory.equipFromCell(inv, Items.byId, Config.baseCells, cell)
		end)
		if done then
			InventoryService.changed(player)
		end
	end)

	Net.on("UnequipItem", function(player: Player, slot: any)
		local inv = inventories[player]
		if inv == nil or type(slot) ~= "string" or table.find(Inventory.EQUIP_SLOTS, slot) == nil then
			return
		end
		local done = TransactionService.run(player, "unequip", { TransactionService.body(player, inv) }, function()
			return Inventory.unequip(inv, Items.byId, Config.baseCells, slot)
		end)
		if done then
			InventoryService.changed(player)
		end
	end)

	Net.on("GunAttachment", function(player: Player, gunUid: any, slot: any, partUid: any, mountedUid: any)
		if
			type(gunUid) ~= "string"
			or #gunUid > 64
			or type(slot) ~= "string"
			or not table.find(Types.ATTACHMENT_SLOTS, slot)
			or (partUid ~= nil and (type(partUid) ~= "string" or #partUid > 64))
			or (mountedUid ~= nil and (type(mountedUid) ~= "string" or #mountedUid > 64))
		then
			return
		end
		local inv = inventories[player]
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local done = false
		if inv and character and humanoid and humanoid.Health > 0 and not character:GetAttribute(Attributes.Downed) then
			done = TransactionService.run(
				player,
				"gun_attachment",
				{ TransactionService.body(player, inv) },
				function(tx)
					local stack = Inventory.gunCandidate(inv, gunUid)
					local mounted = if stack and stack.attachments then stack.attachments[slot] else nil
					if (if mounted then mounted.uid else nil) ~= mountedUid then
						return false
					end
					local ok, ammo, count =
						InventoryAttachments.change(inv, Items.byId, Config.baseCells, gunUid, slot, partUid)
					if ok and ammo and count then
						tx:create(ammo, count, "trả đạn dư từ băng")
					end
					return ok
				end
			)
		end
		if done then
			InventoryService.changed(player)
		end
		Net.event("GunAttachmentResult"):FireClient(player, gunUid, done)
	end)
end

return InventoryService
