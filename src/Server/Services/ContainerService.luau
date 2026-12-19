--!strict
-- Lục đồ, nhặt và vứt đồ (bản giao phần 5, D-009; kế hoạch A6).
--   * Vật chứa: rương trong map (MapService), xác lính và xác quái (EnemyService). Tag "Container",
--     thuộc tính LootTable, TitleKey. Đồ trong vật chứa bốc theo bảng tỉ lệ ở lần mở đầu tiên rồi giữ nguyên:
--     rương đã lục không ra đồ mới.
--   * Mở lần đầu: đứng gần, chờ 1,5 giây (đứng yên, vẫn bị đánh); lúc này mới bốc đồ theo bảng tỉ lệ.
--     Các lần sau mở ngay, như một rương chứa đồ bình thường (Tuán chọn 16/12).
--   * Đang xem đồ trong vật chứa thì đứng yên: server ghi thuộc tính "Looting" lên nhân vật.
--   * Đồ vứt ra đất là một khối nhỏ tag "GroundItem"; bấm F là nhặt ngay.
--   * Mọi lệnh đều được server kiểm: đúng kiểu, đang mở đúng vật chứa, còn đứng gần, còn sống.
--   * Mọi lần chuyển đồ, bốc đồ, vứt đồ là một giao dịch (TransactionService, GĐ0.3).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Inventory = require(ReplicatedStorage.Shared.Util.Inventory)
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
local GROUND_TAG = "GroundItem"

local ContainerService = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local contents: { [Instance]: { Types.Stack } } = {}
local names: { [Instance]: string } = {}
local nameCounter = 0
local viewing: { [Player]: Instance } = {}
local random = Random.new()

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
	local rolled: { Types.Stack } = {}
	if loot then
		TransactionService.run(player, `loot:{lootId}`, { placeOf(target, rolled) }, function(tx)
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

-- Vứt đồ ra đất trước mặt người chơi. `list` là bảng đồ đã chuyển ra bằng giao dịch.
local function spawnGround(player: Player, list: { Types.Stack }, name: string)
	local stack = list[1]
	local root = rootOf(player)
	local character = player.Character
	local position = if root
		then root.Position + root.CFrame.LookVector * Config.dropDistance
		elseif character then character:GetPivot().Position
		else Vector3.zero
	local part = Instance.new("Part")
	part.Name = "Dropped"
	part.Size = Vector3.new(1.2, 0.5, 1.2)
	part.Anchored = true
	part.CanCollide = false
	part.Color = Color3.fromRGB(165, 165, 165)
	part.Material = Enum.Material.SmoothPlastic
	part.CFrame = CFrame.new(position.X, 0.3, position.Z)
	part:SetAttribute("ItemId", stack.id)
	part:SetAttribute("Count", stack.count)
	contents[part] = list
	names[part] = name
	CollectionService:AddTag(part, GROUND_TAG)
	CollectionService:AddTag(part, "VisionTarget")
	part.Destroying:Connect(function()
		contents[part] = nil
		names[part] = nil
	end)
	local folder = workspace:FindFirstChild("GroundItems")
	if folder == nil then
		local created = Instance.new("Folder")
		created.Name = "GroundItems"
		created.Parent = workspace
		folder = created
	end
	part.Parent = folder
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
	if CollectionService:HasTag(instance, GROUND_TAG) then
		local list = contentsOf(instance, player)
		local places = { TransactionService.body(player, inv), placeOf(instance, list) }
		TransactionService.run(player, "pick_up", places, function()
			return Inventory.takeAll(list, inv, Items.byId, Config.baseCells) > 0
		end)
		InventoryService.changed(player)
		if #list == 0 then
			instance:Destroy()
		else
			instance:SetAttribute("Count", list[1].count)
		end
		return
	end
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

-- Kiểm chỗ lấy đồ trong túi do client gửi: ô balo, ô trang bị hoặc ô an toàn.
local function validFrom(from: any, key: any): boolean
	if from == "cell" then
		return Net.isInt(key, 1, 64)
	elseif from == "safe" then
		return Net.isInt(key, 1, Config.safeCells)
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
		local dropped: { Types.Stack } = {}
		nameCounter += 1
		local name = `Dropped:{nameCounter}`
		local places = { TransactionService.body(player, inv), TransactionService.stacks(name, dropped) }
		local done = TransactionService.run(player, "drop", places, function()
			return Inventory.putInto(dropped, inv, Items.byId, Config.baseCells, from, key)
		end)
		if done and dropped[1] then
			spawnGround(player, dropped, name)
			InventoryService.changed(player)
		end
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
