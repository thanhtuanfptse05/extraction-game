--!strict
-- Lục đồ, nhặt và vứt đồ (bản giao phần 5, D-009; kế hoạch A6).
--   * Vật chứa: rương trong map (MapService), xác lính và xác quái (EnemyService). Tag "Container",
--     thuộc tính LootTable, TitleKey. Đồ trong vật chứa bốc theo bảng tỉ lệ ở lần mở đầu tiên rồi giữ nguyên:
--     rương đã lục không ra đồ mới.
--   * Mở lần đầu: đứng gần, chờ 1,5 giây (đứng yên, vẫn bị đánh); lúc này mới bốc đồ theo bảng tỉ lệ.
--     Các lần sau mở ngay, như một rương chứa đồ bình thường (Tuán chọn 16/12).
--   * Đang xem đồ trong vật chứa thì đứng yên: server ghi thuộc tính "Looting" lên nhân vật.
--   * Vứt đồ (GĐ1.1, D-026, D-030, D-051 G16): đồ vứt gom vào rương đồ rơi gần nhất trong bán kính
--     Config.dropChestRadius, xa hơn thì tạo rương mới. Rương là vật chứa tag "DropChest", mở ngay không chờ,
--     lấy hết thì biến mất. Nằm trong thư mục workspace.GroundItems (địch không coi là vật che, trận mới dọn).
--   * Kéo thả, tách chồng, chuyển nhanh (GĐ1.1): Remote MoveItem, SplitStack, QuickMove, logic ở Util/InventoryMove.
--   * Móc cho luồng khác: ContainerService.newDrop (đồ thừa rơi ra rương đồ rơi trong một giao dịch khác),
--     ContainerService.addOnOpen (đồ có sẵn trên xác, ví dụ giáp đã mòn của lính, sinh ra ở lần mở đầu).
--   * Mọi lệnh đều được server kiểm: đúng kiểu, đang mở đúng vật chứa, còn đứng gần, còn sống.
--   * Mọi lần chuyển đồ, bốc đồ, vứt đồ là một giao dịch (TransactionService, GĐ0.3).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local DropChest = require(ReplicatedStorage.Shared.Util.DropChest)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
local InventoryMove = require(ReplicatedStorage.Shared.Util.InventoryMove)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LootRoll = require(ReplicatedStorage.Shared.Util.LootRoll)
local LootTables = require(ReplicatedStorage.Shared.Data.LootTables)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local InventoryService = require(script.Parent.InventoryService)
local TransactionService = require(script.Parent.TransactionService)

local CONTAINER_TAG = "Container"
local DROP_TAG = "DropChest"
local GROUND_FOLDER = "GroundItems"

local ContainerService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local contents: { [Instance]: { Types.Stack } } = {}
local names: { [Instance]: string } = {}
local nameCounter = 0
local viewing: { [Player]: Instance } = {}
local random = Random.new()

-- Đồ có sẵn chờ lần mở đầu (addOnOpen).
local pending: { [Instance]: { stacks: { Types.Stack }, reason: string } } = {}

type Drop = { part: BasePart, list: { Types.Stack } }
local drops: { Drop } = {}

local function positionOf(target: Instance): Vector3?
	if target:IsA("BasePart") then
		return target.Position
	elseif target:IsA("Model") then
		return target:GetPivot().Position
	end
	return nil
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	if character == nil or not CombatService.isAlive(character) then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function within(player: Player, target: Instance, range: number): boolean
	local root = rootOf(player)
	local position = positionOf(target)
	if root == nil or position == nil or target.Parent == nil then
		return false
	end
	return (Vector3.new(position.X, root.Position.Y, position.Z) - root.Position).Magnitude <= range
end

-- Tên vật chứa trong nhật ký giao dịch.
local function nameOf(target: Instance): string
	local name = names[target]
	if name == nil then
		nameCounter += 1
		name = `{target.Name}:{nameCounter}`
		names[target] = name
	end
	return name
end

local function placeOf(target: Instance, list: { Types.Stack }): TransactionService.Place
	return TransactionService.stacks(nameOf(target), list)
end

-- Đồ trong vật chứa; bốc theo bảng tỉ lệ ở lần đầu người chơi mở (đồ sinh ra ghi vào nhật ký).
local function contentsOf(target: Instance, player: Player): { Types.Stack }
	local list = contents[target]
	if list then
		return list
	end
	local lootId = target:GetAttribute("LootTable")
	local loot = if type(lootId) == "string" then LootTables.byId[lootId] else nil
	local extra = pending[target]
	pending[target] = nil
	local rolled: { Types.Stack } = {}
	if loot or extra then
		local reason = if loot then `loot:{lootId}` else "loot:on_open"
		TransactionService.run(player, reason, { placeOf(target, rolled) }, function(tx)
			if extra then
				for _, stack in extra.stacks do
					table.insert(rolled, stack)
					tx:create(stack.id, stack.count, extra.reason)
				end
			end
			if loot then
				local stacks = LootRoll.split(
					LootRoll.roll(loot, function(a: number, b: number): number
						return random:NextInteger(a, b)
					end),
					Items.byId
				)
				for _, stack in stacks do
					-- Súng trên xác: băng rỗng (đạn rời nằm cạnh).
					local def = Items.byId[stack.id]
					if def and def.kind == "gun" then
						stack.mag = 0
					end
					table.insert(rolled, stack)
					tx:create(stack.id, stack.count, `bốc theo bảng {lootId}`)
				end
			end
			return true
		end)
	else
		Log.warn(`Vật chứa {target:GetFullName()} không có bảng tỉ lệ hợp lệ`)
	end
	contents[target] = rolled
	target.Destroying:Connect(function()
		contents[target] = nil
		names[target] = nil
	end)
	return rolled
end

local function sendView(player: Player)
	local target: Instance? = viewing[player]
	if target == nil then
		Net.event("ContainerView"):FireClient(player, nil)
		return
	end
	local list = contentsOf(target, player)
	local copy: { Types.Stack } = {}
	for _, stack in list do
		table.insert(copy, Inventory.copyStack(stack))
	end
	local titleKey = target:GetAttribute("TitleKey")
	Net.event("ContainerView"):FireClient(player, {
		titleKey = if type(titleKey) == "string" then titleKey else "container.crate",
		items = copy,
		target = target,
	})
	target:SetAttribute("Looted", #list == 0)
end

-- Gửi lại cho mọi người đang xem cùng vật chứa.
local function refresh(target: Instance)
	for player, current in viewing do
		if current == target then
			sendView(player)
		end
	end
end

-- Ghi người chơi đang xem vật chứa nào; thuộc tính "Looting" trên nhân vật giữ họ đứng yên.
local function setViewing(player: Player, target: Instance?)
	if target then
		viewing[player] = target
	else
		viewing[player] = nil
	end
	local character = player.Character
	if character then
		character:SetAttribute("Looting", if target then true else nil)
	end
end

local function close(player: Player)
	if viewing[player] then
		setViewing(player, nil)
		sendView(player)
	end
end

-- Đóng vật chứa người chơi đang xem (A7 gọi khi rút hoặc chết).
ContainerService.close = close

local function groundFolder(): Instance
	local folder = workspace:FindFirstChild(GROUND_FOLDER)
	if folder == nil then
		local created = Instance.new("Folder")
		created.Name = GROUND_FOLDER
		created.Parent = workspace
		folder = created
	end
	return folder :: Instance
end

local function point(position: Vector3): DropChest.Point
	return { x = position.X, y = position.Y, z = position.Z }
end

-- Chỗ đặt đồ vứt: trước mặt người chơi, sát đất.
local function dropPosition(player: Player): Vector3?
	local root = rootOf(player)
	if root == nil then
		return nil
	end
	local position = root.Position + root.CFrame.LookVector * Config.dropDistance
	return Vector3.new(position.X, 0.5, position.Z)
end

local function nearestDrop(position: Vector3): Drop?
	local chests: { DropChest.Chest } = {}
	local byName: { [string]: Drop } = {}
	for _, drop in drops do
		local name = nameOf(drop.part)
		byName[name] = drop
		table.insert(chests, { id = name, position = point(drop.part.Position) })
	end
	local found = DropChest.nearest(chests, point(position), Config.dropChestRadius)
	return if found then byName[found.id] else nil
end

-- Dựng rương đồ rơi (khối xám tạm) giữ bảng đồ `list` đã chuyển vào bằng giao dịch.
local function spawnDrop(position: Vector3, list: { Types.Stack }, name: string): BasePart
	local part = Instance.new("Part")
	part.Name = "DropChest"
	part.Size = Vector3.new(1.6, 1, 1.2)
	part.Anchored = true
	part.CanCollide = false
	part.Color = Color3.fromRGB(165, 165, 165)
	part.Material = Enum.Material.SmoothPlastic
	part.CFrame = CFrame.new(position)
	part:SetAttribute("TitleKey", "container.drop_chest")
	contents[part] = list
	names[part] = name
	local drop: Drop = { part = part, list = list }
	table.insert(drops, drop)
	CollectionService:AddTag(part, CONTAINER_TAG)
	CollectionService:AddTag(part, DROP_TAG)
	CollectionService:AddTag(part, "VisionTarget")
	part.Destroying:Connect(function()
		contents[part] = nil
		names[part] = nil
		local index = table.find(drops, drop)
		if index then
			table.remove(drops, index)
		end
	end)
	part.Parent = groundFolder()
	return part
end

-- Rương đồ rơi lấy hết thì biến mất (D-051 G16).
local function removeIfEmpty(target: Instance)
	local list = contents[target]
	if not CollectionService:HasTag(target, DROP_TAG) or list == nil or #list > 0 then
		return
	end
	for player, current in viewing do
		if current == target then
			close(player)
		end
	end
	target:Destroy()
end

export type DropHandle = {
	list: { Types.Stack }, -- bỏ đồ vào đây trong giao dịch
	place: TransactionService.Place, -- đưa vào TransactionService.run cùng các chỗ khác
	open: () -> (), -- gọi sau khi giao dịch xong: dựng rương mới nếu có đồ, cập nhật người đang xem
}

-- Rương đồ rơi cho đồ người chơi vứt ra hay đồ thừa (ví dụ đạn cũ khi thay đạn mà balo đầy): rương gần
-- chỗ người chơi trong bán kính gom thì dùng chung, không có thì rương mới. nil nếu người chơi không còn sống.
function ContainerService.newDrop(player: Player): DropHandle?
	local position = dropPosition(player)
	if position == nil then
		return nil
	end
	local existing = nearestDrop(position)
	if existing then
		local part = existing.part
		return {
			list = existing.list,
			place = placeOf(part, existing.list),
			open = function()
				refresh(part)
				removeIfEmpty(part)
			end,
		}
	end
	nameCounter += 1
	local name = `DropChest:{nameCounter}`
	local list: { Types.Stack } = {}
	local opened = false
	return {
		list = list,
		place = TransactionService.stacks(name, list),
		open = function()
			if not opened and #list > 0 then
				opened = true
				spawnDrop(position, list, name)
			end
		end,
	}
end

-- Đồ có sẵn trên một vật chứa (ví dụ giáp, mũ của lính với độ bền đã mòn trong trận): sinh ra bằng
-- tx:create trong cùng giao dịch với lần bốc bảng tỉ lệ ở lần mở đầu tiên. Gọi trước lần mở đầu.
function ContainerService.addOnOpen(target: Instance, stacks: { Types.Stack }, reason: string)
	if contents[target] ~= nil then
		Log.warn(`addOnOpen: {target:GetFullName()} đã mở rồi, bỏ qua {#stacks} món`)
		return
	end
	local entry = pending[target]
	if entry == nil then
		entry = { stacks = {}, reason = reason }
		pending[target] = entry
		target.Destroying:Connect(function()
			pending[target] = nil
		end)
	end
	for _, stack in stacks do
		table.insert((entry :: any).stacks, stack)
	end
end

local function onInteract(player: Player, target: any)
	if typeof(target) ~= "Instance" or not within(player, target, Config.interactRange) then
		return
	end
	local inv = InventoryService.get(player)
	if inv == nil then
		return
	end
	local instance = target :: Instance
	if not CollectionService:HasTag(instance, CONTAINER_TAG) or viewing[player] == instance then
		return
	end
	-- Xác: chỉ lục được khi đã chết.
	if instance:IsA("Model") and CombatService.isAlive(instance) then
		return
	end
	local root = rootOf(player)
	if root == nil then
		return
	end
	close(player)
	-- Đã mở (đã bốc đồ) rồi thì mở ngay, không chờ.
	if contents[instance] ~= nil then
		setViewing(player, instance)
		sendView(player)
		return
	end
	local start = root.Position
	ActionService.start(player, {
		kind = "open",
		labelKey = "action.searching",
		duration = Config.openTime,
		onTick = function(): boolean
			local current = rootOf(player)
			return current ~= nil
				and (current.Position - start).Magnitude <= Config.stillTolerance
				and within(player, instance, Config.interactRange)
		end,
		onDone = function()
			setViewing(player, instance)
			sendView(player)
		end,
	})
end

local function viewed(player: Player): (Instance?, { Types.Stack }?)
	local target: Instance? = viewing[player]
	if target == nil then
		return nil, nil
	end
	if not within(player, target, Config.closeRange) then
		close(player)
		return nil, nil
	end
	return target, contentsOf(target, player)
end

local PLACES = { cell = true, safe = true, equip = true, quick = true, container = true }

local function validPlace(place: any): boolean
	return type(place) == "string" and PLACES[place] == true
end

-- Kiểu của khóa theo chỗ (giới hạn thật do Util/InventoryMove kiểm).
local function validKey(place: string, key: any): boolean
	if place == "equip" then
		return type(key) == "string" and table.find(Inventory.EQUIP_SLOTS, key) ~= nil
	elseif place == "safe" then
		return Net.isInt(key, 1, Config.safeCells)
	elseif place == "quick" then
		return Net.isInt(key, 1, Config.quickMax)
	end
	return Net.isInt(key, 1, 999)
end

-- Chạy một thao tác chuyển đồ trong một giao dịch: túi đồ, cộng vật đang mở nếu có.
-- `needsContainer`: thao tác đụng vật đang mở thì phải đang mở một vật còn trong tầm.
local function runMove(player: Player, reason: string, needsContainer: boolean, apply: (any) -> boolean)
	local inv = InventoryService.get(player)
	if inv == nil or rootOf(player) == nil then
		return
	end
	local target, list = viewed(player)
	if needsContainer and list == nil then
		return
	end
	local places = { TransactionService.body(player, inv) }
	if target and list then
		table.insert(places, placeOf(target, list))
	end
	local ctx: InventoryMove.Context = {
		inv = inv,
		defs = Items.byId,
		baseCells = Config.baseCells,
		safeCells = Config.safeCells,
		container = list,
	}
	local done = TransactionService.run(player, reason, places, function()
		return apply(ctx)
	end)
	if done then
		InventoryService.changed(player)
	end
	if target then
		refresh(target)
		removeIfEmpty(target)
	end
end

-- Kiểm chỗ lấy đồ trong túi do client gửi: ô balo, ô trang bị, ô an toàn hoặc ngăn dùng nhanh.
local function validFrom(from: any, key: any): boolean
	if from == "cell" then
		return Net.isInt(key, 1, 64)
	elseif from == "safe" then
		return Net.isInt(key, 1, Config.safeCells)
	elseif from == "quick" then
		return Net.isInt(key, 1, Config.quickMax)
	elseif from == "equip" then
		return type(key) == "string" and table.find(Inventory.EQUIP_SLOTS, key) ~= nil
	end
	return false
end

function ContainerService:Init()
	Net.event("ContainerView")
end

function ContainerService:Start()
	Net.on("Interact", onInteract)

	Net.on("CloseContainer", function(player: Player)
		close(player)
	end)

	Net.on("TakeItem", function(player: Player, index: any)
		local target, list = viewed(player)
		local inv = InventoryService.get(player)
		if target == nil or list == nil or inv == nil or not Net.isInt(index, 1, #list) then
			return
		end
		local places = { TransactionService.body(player, inv), placeOf(target, list) }
		local done = TransactionService.run(player, "take", places, function()
			return Inventory.takeFrom(list, index, inv, Items.byId, Config.baseCells) > 0
		end)
		if done then
			InventoryService.changed(player)
		end
		refresh(target)
		removeIfEmpty(target)
	end)

	Net.on("TakeAll", function(player: Player)
		local target, list = viewed(player)
		local inv = InventoryService.get(player)
		if target == nil or list == nil or inv == nil then
			return
		end
		local places = { TransactionService.body(player, inv), placeOf(target, list) }
		local done = TransactionService.run(player, "take_all", places, function()
			return Inventory.takeAll(list, inv, Items.byId, Config.baseCells) > 0
		end)
		if done then
			InventoryService.changed(player)
		end
		refresh(target)
		removeIfEmpty(target)
	end)

	Net.on("PutItem", function(player: Player, from: any, key: any)
		local target, list = viewed(player)
		local inv = InventoryService.get(player)
		if target == nil or list == nil or inv == nil then
			return
		end
		if not validFrom(from, key) then
			return
		end
		local places = { TransactionService.body(player, inv), placeOf(target, list) }
		local done = TransactionService.run(player, "put", places, function()
			return Inventory.putInto(list, inv, Items.byId, Config.baseCells, from, key)
		end)
		if done then
			InventoryService.changed(player)
			refresh(target)
		end
	end)

	Net.on("DropItem", function(player: Player, from: any, key: any)
		local inv = InventoryService.get(player)
		if inv == nil or rootOf(player) == nil then
			return
		end
		if not validFrom(from, key) then
			return
		end
		local drop = ContainerService.newDrop(player)
		if drop == nil then
			return
		end
		local places = { TransactionService.body(player, inv), drop.place }
		local done = TransactionService.run(player, "drop", places, function()
			return Inventory.putInto(drop.list, inv, Items.byId, Config.baseCells, from, key)
		end)
		if done then
			InventoryService.changed(player)
		end
		drop.open()
	end)

	-- Kéo thả, tách chồng, chuyển nhanh (GĐ1.1, D-026).
	Net.on("MoveItem", function(player: Player, from: any, key: any, to: any, toKey: any)
		if not validPlace(from) or not validPlace(to) or not validKey(from, key) then
			return
		end
		if toKey ~= nil and not validKey(to, toKey) then
			return
		end
		local needsContainer = from == "container" or to == "container"
		runMove(player, "move", needsContainer, function(ctx)
			return InventoryMove.move(ctx, from, key, to, toKey)
		end)
	end)

	Net.on("SplitStack", function(player: Player, from: any, key: any, count: any, to: any, toKey: any)
		if from == "equip" or not validPlace(from) or not validKey(from, key) or not Net.isInt(count, 1, 9999) then
			return
		end
		if to ~= nil and (to == "equip" or not validPlace(to) or not validKey(to, toKey)) then
			return
		end
		runMove(player, "split", from == "container" or to == "container", function(ctx)
			return InventoryMove.split(ctx, from, key, count, to, toKey)
		end)
	end)

	Net.on("QuickMove", function(player: Player, from: any, key: any)
		if not validPlace(from) or not validKey(from, key) then
			return
		end
		runMove(player, "quick_move", from == "container", function(ctx)
			return InventoryMove.quickMove(ctx, from, key)
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		viewing[player] = nil
	end)

	-- Đi xa hoặc chết thì màn chuyển đồ tự đóng.
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < 0.25 then
			return
		end
		elapsed = 0
		for player, target in viewing do
			if not within(player, target, Config.closeRange) then
				close(player)
			end
		end
	end)
end

return ContainerService
