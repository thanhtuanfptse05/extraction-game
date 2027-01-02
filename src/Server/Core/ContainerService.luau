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
--   * Kéo thả, tách chồng, chuyển nhanh (GĐ1.1): Remote MoveItem, SplitStack, QuickMove, logic ở Shared/Core/InventoryMove.
--   * Móc cho luồng khác: ContainerService.newDrop (đồ thừa rơi ra rương đồ rơi trong một giao dịch khác),
--     ContainerService.addOnOpen (đồ có sẵn trên xác, ví dụ giáp đã mòn của lính, sinh ra ở lần mở đầu).
--   * Nguồn vật chứa bên ngoài (hợp đồng GĐ2.0): ContainerService.registerSource(tag, source). Vật mang tag
--     "Container" cùng tag của nguồn thì đồ không bốc theo bảng tỉ lệ mà do nguồn cấp (rương kho đọc từ hồ sơ,
--     hòm nhận đồ...), mở ngay không chờ. Nguồn có thể là lưới ô cố định (`cells`) hoặc chỉ lấy ra (`takeOnly`);
--     vẫn dùng đúng các Remote TakeItem, TakeAll, PutItem, MoveItem, SplitStack, QuickMove và ContainerView.
--   * Ở căn cứ (D-089, GĐ2.1): không vứt đồ ra đất (DropItem bị từ chối, newDrop trả nil); thay vào đó là thùng rác
--     (Remote TrashItem, chỉ ở căn cứ): món bỏ vào bị xóa hẳn cả chồng trong một giao dịch có ghi nhật ký, kể cả món
--     trong vật đang mở (rương kho, hòm nhận đồ). Đồ nhiệm vụ không xóa được (Shared/Systems/Trash).
--   * Mọi lệnh đều được server kiểm: đúng kiểu, đang mở đúng vật chứa, còn đứng gần, còn sống.
--   * Mọi lần chuyển đồ, bốc đồ, vứt đồ là một giao dịch (TransactionService, GĐ0.3).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local CrateLook = require(ReplicatedStorage.Shared.Core.CrateLook)
local DevCrates = require(ReplicatedStorage.Shared.Core.DevCrates)
local DevEconomy = require(ReplicatedStorage.Shared.Core.DevEconomy)
local DropChest = require(ReplicatedStorage.Shared.Core.DropChest)
local Grid = require(ReplicatedStorage.Shared.Core.Grid)
local Inventory = require(ReplicatedStorage.Shared.Core.Inventory)
local InventoryMove = require(ReplicatedStorage.Shared.Core.InventoryMove)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local LootRoll = require(ReplicatedStorage.Shared.Core.LootRoll)
local LootTables = require(ReplicatedStorage.Shared.Data.LootTables)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local MapRay = require(ReplicatedStorage.Shared.Core.MapRay)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local PlacesConfig = require(ReplicatedStorage.Shared.Config.Places)
local PvpConfig = require(ReplicatedStorage.Shared.Config.Pvp)
local PvpMatch = require(ReplicatedStorage.Shared.Systems.PvpMatch)
local Travel = require(ReplicatedStorage.Shared.Core.Travel)
local Trash = require(ReplicatedStorage.Shared.Systems.Trash)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local ActionService = require(script.Parent.ActionService)
local CombatService = require(script.Parent.CombatService)
local InventoryService = require(script.Parent.InventoryService)
local TransactionService = require(script.Parent.TransactionService)

local CONTAINER_TAG = "Container"
local ENEMY_LOOT = "EnemyLoot"
local DROP_TAG = "DropChest"
local GROUND_FOLDER = "GroundItems"

local ContainerService = { Places = { "base", "raid" } } -- căn cứ: thùng rác thay chỗ vứt (docs/places.md)
local useDevLoot = Travel.isDev(PlacesConfig, game.PlaceId, RunService:IsStudio())

local contents: { [Instance]: { Types.Stack } } = {}
local names: { [Instance]: string } = {}
local nameCounter = 0
local slotsByTarget: { [Instance]: number? } = {}
local viewing: { [Player]: Instance } = {}
local random = Random.new()

-- Đồ có sẵn chờ lần mở đầu (addOnOpen).
local pending: { [Instance]: { stacks: { Types.Stack }, reason: string } } = {}

type Drop = { part: BasePart, list: { Types.Stack } }
local drops: { Drop } = {}

-- Một lần mở vật chứa của nguồn bên ngoài.
export type SourceView = {
	list: { [number]: Types.Stack }, -- bản gốc: giao dịch sửa thẳng bảng này. Lưới ô: bảng thưa khóa 1..cells
	name: string, -- tên chỗ chứa trong nhật ký giao dịch, ví dụ "chest:<userId>:<uid>"
	titleKey: string,
	kind: string?, -- gửi cho client để chọn cách vẽ: "chest", "mailbox"...
	cells: number?, -- có số: lưới ô cố định (rương kho, D-012); nil: mảng liền như vật chứa trong trận
	takeOnly: boolean?, -- true: chỉ lấy ra (hòm nhận đồ, D-018)
	-- Giá treo bộ đồ (D-089): có bảng này thì vật đang mở là giá, chỗ "rack" trong MoveItem và QuickMove;
	-- `list` để rỗng. Bản gốc: giao dịch sửa thẳng bảng này (đóng gói bằng Profile.packInventory khi ghi).
	rack: Types.Inventory?,
}

export type Source = {
	-- Người chơi bấm mở `target`. Trả nil nếu người này không được mở (không phải chủ, hồ sơ chưa tải...).
	open: (player: Player, target: Instance) -> SourceView?,
	-- Gọi sau mỗi giao dịch xong có nguồn này tham gia, để nguồn ghi lại vào hồ sơ.
	changed: ((player: Player, target: Instance, view: SourceView) -> ())?,
}

local sources: { [string]: Source } = {}
type Opened = { target: Instance, view: SourceView, source: Source }
local sourceViews: { [Player]: Opened } = {}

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
	if math.abs(position.Y - root.Position.Y) > Config.reachHeight then
		return false -- tầng khác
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
local function storeContents(target: Instance, list: { Types.Stack }, slots: number?)
	contents[target] = list
	slotsByTarget[target] = slots
	target.Destroying:Connect(function()
		contents[target] = nil
		slotsByTarget[target] = nil
		names[target] = nil
	end)
end

local function contentsOf(target: Instance, player: Player): { Types.Stack }
	local list = contents[target]
	if list then
		return list
	end
	local lootId = target:GetAttribute("LootTable")
	local loot = if type(lootId) == "string" then LootTables.byId[lootId] else nil
	local tier = if useDevLoot and type(lootId) == "string" then DevCrates.tier(lootId) else nil
	local extra = pending[target]
	local rolled: { Types.Stack } = {}
	if loot or tier or extra then
		local reason = if loot or tier then `loot:{lootId}` else "loot:on_open"
		local committed = TransactionService.run(player, reason, { placeOf(target, rolled) }, function(tx)
			if extra then
				for _, stack in extra.stacks do
					table.insert(rolled, stack)
					tx:create(stack.id, stack.count, extra.reason)
					for _, mounted in (stack.attachments or {}) :: { [string]: Types.MountedAttachment } do
						tx:create(mounted.id, 1, extra.reason)
					end
				end
			end
			local function rollInt(a: number, b: number): number
				return random:NextInteger(a, b)
			end
			local rolledDrops = if tier
				then DevCrates.roll(
					tier,
					target:GetAttribute("LootCategory"),
					target:GetAttribute("LootAreaCategory"),
					rollInt,
					DevEconomy.lootSettings()
				)
				elseif loot then LootRoll.roll(loot, rollInt)
				else {}
			if #rolledDrops > 0 then
				local stacks = LootRoll.split(rolledDrops, Items.byId)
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
		if not committed then
			return rolled
		end
	else
		Log.warn(`Vật chứa {target:GetFullName()} không có bảng tỉ lệ hợp lệ`)
	end
	pending[target] = nil
	local slots: number? = nil
	if target:GetAttribute(ENEMY_LOOT) == true then
		-- Xác địch là lưới ô cố định vừa đủ đồ: xếp một lần ở đây, súng lớn chiếm 2 ô (D-178).
		local at, last = Grid.flow(rolled, Items.byId, Grid.BOX)
		local stacks = table.clone(rolled)
		table.clear(rolled)
		for order, stack in stacks do
			rolled[at[order]] = stack
		end
		slots = math.max(1, last)
	end
	storeContents(target, rolled, slots)
	return rolled
end

local function sendView(player: Player)
	local target: Instance? = viewing[player]
	if target == nil then
		Net.event("ContainerView"):FireClient(player, nil)
		return
	end
	local own = sourceViews[player]
	if own and own.target == target then
		-- Nguồn bên ngoài. Lưới ô là bảng thưa, Remote không giữ được: gửi mảng liền `items` kèm `slots` (số ô
		-- của từng món, cùng thứ tự).
		local view = own.view
		local items: { Types.Stack } = {}
		local slots: { number } = {}
		if view.cells then
			for index = 1, view.cells do
				local stack = view.list[index]
				if stack then
					table.insert(items, Inventory.copyStack(stack))
					table.insert(slots, index)
				end
			end
		else
			for _, stack in view.list do
				table.insert(items, Inventory.copyStack(stack))
			end
		end
		local rackView = nil
		local rack = view.rack
		if rack then
			-- Sáu ô của giá, cùng đồ trong balo và túi đeo ngực trên giá (chỉ để xem), theo thứ tự ô.
			local equipment: { [string]: Types.Stack } = {}
			for slot, stack in rack.equipment do
				equipment[slot] = Inventory.copyStack(stack)
			end
			local inside: { Types.Stack } = {}
			for _, part in { rack.cells, rack.quick } do
				local keys: { number } = {}
				for index in part do
					table.insert(keys, index)
				end
				table.sort(keys)
				for _, index in keys do
					table.insert(inside, Inventory.copyStack(part[index]))
				end
			end
			rackView = { equipment = equipment, inside = inside }
		end
		Net.event("ContainerView"):FireClient(player, {
			titleKey = view.titleKey,
			items = items,
			target = target,
			kind = view.kind,
			cells = view.cells,
			slots = if view.cells then slots else nil,
			takeOnly = view.takeOnly,
			rack = rackView,
		})
		return
	end
	local list = contentsOf(target, player)
	local copy: { Types.Stack } = {}
	local slots = slotsByTarget[target]
	local occupied: { number } = {}
	for index = 1, slots or #list do
		local stack = list[index]
		if stack then
			table.insert(copy, Inventory.copyStack(stack))
			table.insert(occupied, index)
		end
	end
	local titleKey = target:GetAttribute("TitleKey")
	Net.event("ContainerView"):FireClient(player, {
		titleKey = if type(titleKey) == "string" then titleKey else "container.crate",
		items = copy,
		target = target,
		cells = slots,
		slots = if slots then occupied else nil,
		takeOnly = target:GetAttribute(ENEMY_LOOT) == true,
		kind = if slots then "enemy_loot" else nil,
	})
	target:SetAttribute("Looted", next(list) == nil)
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
	local own = sourceViews[player]
	if own and own.target ~= target then
		sourceViews[player] = nil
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

-- Vật người chơi đang xem (nil nếu không xem gì).
function ContainerService.viewingOf(player: Player): Instance?
	return viewing[player]
end

-- Gửi lại bảng của vật đang xem, sau khi nguồn bên ngoài tự đổi bảng của nó trong một giao dịch riêng
-- (ví dụ giá treo "Mặc bộ này", StashService).
function ContainerService.resend(player: Player)
	if viewing[player] then
		sendView(player)
	end
end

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
	-- Chỉ tính vật của map: tia chạm người, địch, xác hay rương rơi khác thì rương nằm lơ lửng trên đó.
	local solid = MapRay.folders()
	table.insert(solid, workspace.Terrain)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = solid
	MapRay.apply(params)
	local ground = workspace:Raycast(position, Vector3.new(0, -Config.reachHeight, 0), params)
	return Vector3.new(position.X, (if ground then ground.Position.Y else 0) + 0.5, position.Z)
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
-- chỗ người chơi trong bán kính gom thì dùng chung, không có thì rương mới. nil nếu người chơi không còn sống,
-- hoặc ở căn cứ (không vứt đồ ra đất, D-089): giao dịch của bên gọi phải hủy nếu có đồ thừa.
function ContainerService.newDrop(player: Player): DropHandle?
	if Place.role() == "base" then
		return nil
	end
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
local devChests: { [Player]: BasePart } = setmetatable({}, { __mode = "k" }) :: any

function ContainerService.devChest(player: Player, respawn: boolean): boolean
	local character = player.Character
	if Place.role() ~= "raid" or not useDevLoot or not character or not CombatService.isTargetable(character) then
		return false
	end
	local old = devChests[player]
	if old and old.Parent then
		if not respawn or contents[old] then
			return false
		end
	elseif respawn then
		return false
	end
	local root = character:GetPivot()
	local spot = (root * CFrame.new(0, 0, -5)).Position
	local ray = RaycastParams.new()
	ray.FilterDescendantsInstances = { character }
	MapRay.apply(ray)
	if workspace:Raycast(root.Position, spot - root.Position, ray) then
		return false
	end
	local ground = workspace:Raycast(spot, Vector3.new(0, -10, 0), ray)
	if not ground then
		return false
	end
	local part = Instance.new("Part")
	part.Name = "DevTestChest"
	part.Size = Vector3.new(1.6, 1, 1.2)
	part.Anchored = true
	part.CanCollide = false
	part.Color = Color3.fromRGB(116, 151, 139)
	part.Position = ground.Position + Vector3.new(0, 0.5, 0)
	part:SetAttribute("LootTable", "loot_crate_basic")
	part:SetAttribute("TitleKey", "container.drop_chest")
	CollectionService:AddTag(part, CONTAINER_TAG)
	if old and old.Parent then
		old:Destroy()
	end
	devChests[player] = part
	part.Parent = groundFolder()
	return true
end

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

-- Đăng ký nguồn vật chứa bên ngoài cho mọi vật mang tag `tag` (vật đó vẫn phải mang tag "Container").
function ContainerService.registerSource(tag: string, source: Source)
	if sources[tag] ~= nil then
		Log.error(`registerSource: tag {tag} đã có nguồn, bỏ qua lần đăng ký sau`)
		return
	end
	sources[tag] = source
end

function ContainerService.prepareEnemyLoot(target: Instance)
	target:SetAttribute(ENEMY_LOOT, true)
end

local function canOpen(target: Instance): boolean
	return CollectionService:HasTag(target, CONTAINER_TAG)
		and (not target:IsA("Model") or not CombatService.isAlive(target) or CombatService.isDowned(target))
end

local function sourceOf(target: Instance): Source?
	for tag, source in sources do
		if CollectionService:HasTag(target, tag) then
			return source
		end
	end
	return nil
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
	if not canOpen(instance) or viewing[player] == instance then
		return
	end
	-- GĐ7.3 (D-023): xác người chơi trong PvP — đồng đội không lục được xác đồng đội; đội khác lục được hết.
	local corpseSquad = instance:GetAttribute(Attributes.CorpseSquad)
	if type(corpseSquad) == "string" and corpseSquad ~= "" then
		local looterSquad = player:GetAttribute(Attributes.Squad)
		if not PvpMatch.canLootCorpse(if type(looterSquad) == "string" then looterSquad else nil, corpseSquad) then
			Net.event("Notice"):FireClient(player, { key = "pvp.no_loot_teammate" })
			return
		end
	end
	local root = rootOf(player)
	if root == nil then
		return
	end
	local source = sourceOf(instance)
	if source then
		-- Nguồn bên ngoài: mở ngay, không chờ, không bốc bảng tỉ lệ. Nguồn tự quyết người này có được mở không.
		local view = source.open(player, instance)
		if view == nil then
			return
		end
		close(player)
		sourceViews[player] = { target = instance, view = view, source = source }
		setViewing(player, instance)
		sendView(player)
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
				and canOpen(instance)
				and (current.Position - start).Magnitude <= Config.stillTolerance
				and within(player, instance, Config.interactRange)
		end,
		onDone = function()
			if not canOpen(instance) then
				return
			end
			if instance:GetAttribute(CrateLook.LOOK) ~= nil then
				instance:SetAttribute(CrateLook.OPENED, true) -- nắp mở để tới hết trận, ai cũng thấy (Tuán 26/12)
			end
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
	if not canOpen(target) or not within(player, target, Config.closeRange) then
		close(player)
		return nil, nil
	end
	local own = sourceViews[player]
	if own and own.target == target then
		return target, own.view.list :: { Types.Stack }
	end
	return target, contentsOf(target, player)
end

-- Chỗ chứa của vật người chơi đang mở, cho lớp giao dịch.
local function viewedPlace(player: Player, target: Instance, list: { Types.Stack }): TransactionService.Place
	local own = sourceViews[player]
	if own and own.target == target then
		local rack = own.view.rack
		if rack then
			return TransactionService.inventory(own.view.name, rack)
		end
		return TransactionService.stacks(own.view.name, own.view.list)
	end
	return placeOf(target, list)
end

-- Ngữ cảnh chuyển đồ: túi đồ của người chơi và vật đang mở (nếu có).
local function contextOf(
	player: Player,
	inv: Types.Inventory,
	target: Instance?,
	list: { Types.Stack }?
): InventoryMove.Context
	local own = sourceViews[player]
	local view = if own and own.target == target then own.view else nil
	return {
		inv = inv,
		defs = Items.byId,
		baseCells = Config.baseCells,
		safeCells = Config.safeCells,
		-- Giá treo không có danh sách vật chứa (view.list rỗng, không nằm trong giao dịch).
		container = if view and view.rack then nil else list,
		containerCells = if view then view.cells elseif target then slotsByTarget[target] else nil,
		containerTakeOnly = if view then view.takeOnly else target ~= nil and target:GetAttribute(ENEMY_LOOT) == true,
		rack = if view then view.rack else nil,
	}
end

-- Sau một giao dịch xong có vật đang mở tham gia: nguồn bên ngoài ghi lại vào hồ sơ.
local function sourceChanged(player: Player, target: Instance?)
	local own = sourceViews[player]
	if own and own.target == target and own.source.changed then
		own.source.changed(player, own.target, own.view)
	end
end

-- Học trực tiếp trên danh sách đang mở để không ghi đè thay đổi khi đóng rương.
function ContainerService.openChestCells(player: Player): { [number]: Types.Stack }?
	local target = viewed(player)
	local own = sourceViews[player]
	if target and own and own.target == target and own.view.kind == "chest" then
		return own.view.list
	end
	return nil
end
function ContainerService.saveOpenChest(player: Player)
	sourceChanged(player, viewing[player])
	sendView(player)
end

local PLACES = { cell = true, safe = true, equip = true, quick = true, container = true, rack = true }

local function validPlace(place: any): boolean
	return type(place) == "string" and PLACES[place] == true
end

-- Kiểu của khóa theo chỗ (giới hạn thật do Shared/Core/InventoryMove kiểm).
local function validKey(place: string, key: any): boolean
	if place == "equip" then
		return type(key) == "string" and table.find(Inventory.EQUIP_SLOTS, key) ~= nil
	elseif place == "rack" then
		return type(key) == "string" and table.find(InventoryMove.RACK_SLOTS, key) ~= nil
	elseif place == "safe" then
		return Net.isInt(key, 1, Config.safeCells)
	elseif place == "quick" then
		return Net.isInt(key, 1, Config.quickMax)
	end
	return Net.isInt(key, 1, 999)
end

-- Chạy một thao tác chuyển đồ trong một giao dịch: túi đồ, cộng vật đang mở nếu có.
-- `needsContainer`: thao tác đụng vật đang mở thì phải đang mở một vật còn trong tầm.
-- Chặn cả đổi ô, chuyển nhanh, tách chồng và vứt vào rương công cộng.
local Relief = require(ReplicatedStorage.Shared.Systems.Relief)
local removed: { [Player]: { [string]: number } } = {}
function ContainerService.takeTransfers(player: Player)
	local counts = removed[player]
	removed[player] = nil
	return counts
end
local function publicSafe(list: { Types.Stack }?): boolean
	if list and Place.role() ~= "base" then
		for _, s in list do
			if s.lock == "starter" or (s.magLock and (s.mag or 0) > 0) then
				return false
			end
		end
	end
	return true
end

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
		table.insert(places, viewedPlace(player, target, list))
	end
	local ctx = contextOf(player, inv, target, list)
	local before = if Place.role() == "raid" then Relief.snapshot(inv) else nil
	local done = TransactionService.run(player, reason, places, function()
		return apply(ctx) and publicSafe(list)
	end)
	if done then
		if before then
			local counts = removed[player] or {}
			Relief.transfer(counts, before, Relief.snapshot(inv))
			removed[player] = counts
		end

		sourceChanged(player, target)
	end
	-- Gửi lại túi đồ cả khi giao dịch bị hủy: client có thể đã vẽ trước nước đi.
	InventoryService.changed(player)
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

-- GĐ7.3 (D-023): dựng Xác người chơi (vật chứa tạm) tại vị trí chết trong PvP chứa mọi món người đó mất.
-- Đồng đội cùng tổ đội bị chặn mở ở onInteract (thuộc tính CorpseSquad); tổ đội khác lục bình thường.
function ContainerService.spawnPlayerCorpse(
	victim: Player,
	squadId: string,
	position: Vector3,
	stacks: { Types.Stack }
): Part?
	if Place.role() ~= "raid" or #stacks == 0 then
		return nil
	end
	local folder = workspace:FindFirstChild(GROUND_FOLDER)
	if folder == nil then
		local created = Instance.new("Folder")
		created.Name = GROUND_FOLDER
		created.Parent = workspace
		folder = created
	end
	local box = Instance.new("Part")
	box.Name = `PlayerCorpse_{victim.UserId}`
	box.Size = Vector3.new(2.2, 1.0, 2.2)
	box.Anchored = true
	box.CanCollide = false
	box.Color = Color3.fromRGB(92, 86, 78)
	box.Material = Enum.Material.SmoothPlastic
	box.CFrame = CFrame.new(position.X, position.Y - 1.5, position.Z)
	box:SetAttribute("TitleKey", "pvp.corpse_title")
	box:SetAttribute(Attributes.CorpseSquad, squadId)
	CollectionService:AddTag(box, CONTAINER_TAG)
	CollectionService:AddTag(box, PvpConfig.corpseTag)
	box.Parent = folder
	pending[box] = { stacks = stacks, reason = `xác người chơi {victim.Name}` }
	return box
end

function ContainerService:Init()
	Net.event("ContainerView")
end

function ContainerService:Start()
	Net.on("Interact", onInteract)

	Net.on("CloseContainer", function(player: Player)
		-- Đóng balo lúc vật còn đang mở (1,5 giây): hủy việc mở, không thì mở xong màn lại bật lên.
		if ActionService.current(player) == "open" then
			ActionService.cancel(player)
		end
		close(player)
	end)

	Net.on("TakeItem", function(player: Player, index: any)
		local target, list = viewed(player)
		local inv = InventoryService.get(player)
		if target == nil or list == nil or inv == nil then
			return
		end
		local ctx = contextOf(player, inv, target, list)
		if not Net.isInt(index, 1, ctx.containerCells or #list) then
			return
		end
		local places = { TransactionService.body(player, inv), viewedPlace(player, target, list) }
		local before = if Place.role() == "raid" then Relief.snapshot(inv) else nil
		local done = TransactionService.run(player, "take", places, function()
			return InventoryMove.take(ctx, index) > 0
		end)
		if done then
			if before then
				local counts = removed[player] or {}
				Relief.transfer(counts, before, Relief.snapshot(inv))
				removed[player] = counts
			end

			InventoryService.changed(player)
			sourceChanged(player, target)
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
		local ctx = contextOf(player, inv, target, list)
		local places = { TransactionService.body(player, inv), viewedPlace(player, target, list) }
		local before = if Place.role() == "raid" then Relief.snapshot(inv) else nil
		local done = TransactionService.run(player, "take_all", places, function()
			return InventoryMove.takeAll(ctx) > 0
		end)
		if done then
			if before then
				local counts = removed[player] or {}
				Relief.transfer(counts, before, Relief.snapshot(inv))
				removed[player] = counts
			end

			InventoryService.changed(player)
			sourceChanged(player, target)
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
		local ctx = contextOf(player, inv, target, list)
		local places = { TransactionService.body(player, inv), viewedPlace(player, target, list) }
		local before = if Place.role() == "raid" then Relief.snapshot(inv) else nil
		local done = TransactionService.run(player, "put", places, function()
			return InventoryMove.put(ctx, from, key) and publicSafe(list)
		end)
		if done then
			if before then
				local counts = removed[player] or {}
				Relief.transfer(counts, before, Relief.snapshot(inv))
				removed[player] = counts
			end

			InventoryService.changed(player)
			sourceChanged(player, target)
			refresh(target)
		end
	end)

	Net.on("DropItem", function(player: Player, from: any, key: any)
		if Place.role() == "base" then
			return -- căn cứ không vứt đồ ra đất (D-089): dùng thùng rác
		end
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
		local before = if Place.role() == "raid" then Relief.snapshot(inv) else nil
		local done = TransactionService.run(player, "drop", places, function()
			return Inventory.putInto(drop.list, inv, Items.byId, Config.baseCells, from, key) and publicSafe(drop.list)
		end)
		if done then
			if before then
				local counts = removed[player] or {}
				Relief.transfer(counts, before, Relief.snapshot(inv))
				removed[player] = counts
			end

			InventoryService.changed(player)
		end
		drop.open()
	end)

	-- Thùng rác ở căn cứ (D-089): xóa hẳn cả chồng ở (from, key), một giao dịch có ghi nhật ký.
	Net.on("TrashItem", function(player: Player, from: any, key: any)
		if Place.role() ~= "base" then
			return
		end
		if from == "container" then
			if not Net.isInt(key, 1, 999) then
				return
			end
		elseif not validFrom(from, key) then
			return
		end
		local inv = InventoryService.get(player)
		if inv == nil or rootOf(player) == nil then
			return
		end
		local target, list = viewed(player)
		if from == "container" and list == nil then
			return
		end
		local places = { TransactionService.body(player, inv) }
		if target and list then
			table.insert(places, viewedPlace(player, target, list))
		end
		local ctx = contextOf(player, inv, target, list)
		local data = require(script.Parent.DataService).get(player)
		if not data then
			return
		end
		local mailbox = data.mailbox
		if list ~= mailbox then
			table.insert(places, TransactionService.stacks("mailbox", mailbox))
		end
		local trashed: Types.Stack? = nil
		local done = TransactionService.run(player, "trash", places, function(tx)
			local stack = Trash.take(ctx, from, key)
			if stack == nil then
				return false
			end
			tx:destroy(stack.id, stack.count, "thùng rác")
			for _, part in stack.attachments or ({} :: { [string]: Types.MountedAttachment }) do
				if stack.lock == "starter" then
					table.insert(mailbox, { uid = part.uid, id = part.id, count = 1 })
				else
					tx:destroy(part.id, 1, "phụ kiện trên súng bỏ vào thùng rác")
				end
			end
			trashed = stack
			return true
		end)
		if done then
			InventoryService.changed(player)
			sourceChanged(player, target)
			local gone = trashed :: Types.Stack
			Log.info(`{player.Name} bỏ vào thùng rác: {gone.id} x{gone.count}`)
		end
		if target then
			refresh(target)
		end
	end)

	-- Kéo thả, tách chồng, chuyển nhanh (GĐ1.1, D-026).
	Net.on("MoveItem", function(player: Player, from: any, key: any, to: any, toKey: any, rot: any)
		if not validPlace(from) or not validPlace(to) or not validKey(from, key) then
			return
		end
		if (toKey ~= nil and not validKey(to, toKey)) or (rot ~= nil and type(rot) ~= "boolean") then
			return
		end
		local needsContainer = from == "container" or to == "container" or from == "rack" or to == "rack"
		runMove(player, "move", needsContainer, function(ctx)
			return InventoryMove.move(ctx, from, key, to, toKey, rot)
		end)
	end)

	Net.on("RotateItem", function(player: Player, from: any, key: any)
		if (from ~= "cell" and from ~= "container") or not validKey(from, key) then
			return
		end
		runMove(player, "rotate", from == "container", function(ctx)
			return InventoryMove.rotate(ctx, from, key)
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
		runMove(player, "quick_move", from == "container" or from == "rack", function(ctx)
			return InventoryMove.quickMove(ctx, from, key)
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		removed[player] = nil
		viewing[player] = nil
		sourceViews[player] = nil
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
