--!strict
-- Màn túi đồ (Tab) và lục đồ (GĐ1.1 đợt 2; bản vẽ GĐ1.6 bản 1 và bản 2 đã duyệt). Chuyển thao tác của người
-- chơi lên server; server giữ túi đồ và vật chứa, máy người chơi chỉ hiện bản sao và gửi yêu cầu.
--   * Hành động bag (Tab, ô balo, nút balo trên điện thoại; GĐ2.8) mở hay đóng màn. Mở balo gần một rương đồ rơi thì bảng phải là rương đó, không chờ (D-026).
--   * Server mở xong một vật chứa thì màn mở với vật đó ở bảng phải.
--   * Hàng thẻ trên bảng phải: các thứ lục được ở gần; bấm thẻ khác để đổi mà không đóng màn. Đổi sang vật
--     chưa lục thì vẫn chờ mở như thường (bảng phải ghi "Đang mở").
--   * F khi màn mở: lấy món đang chọn trong vật chứa.
--   * Đang gục (thuộc tính Downed, GĐ3.5): đóng màn và không mở được (Tuán 23/12: người gục chỉ chờ hoặc bỏ cuộc).
--   * Căn cứ (GĐ2.1): Tab mở túi đồ ở đâu cũng được; cột 3 là thùng rác (Remote TrashItem sau khi người chơi đồng ý
--     ở hộp hỏi lại); rương kho, hòm nhận đồ của phòng riêng mở qua cùng các Remote của vật chứa.
--   * Vật chứa lưới ô cố định (rương kho, hợp đồng GĐ2.0): server gửi mảng liền `items` kèm `slots` (số ô của từng
--     món); ở đây dựng lại bảng thưa khóa số ô, nên khóa gửi lên server là số ô thật.

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Blueprints = require(ReplicatedStorage.Shared.Systems.Blueprints)
local BagView = require(ReplicatedStorage.Shared.View.BagView)
local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local DropChest = require(ReplicatedStorage.Shared.Core.DropChest)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Place = require(ReplicatedStorage.Shared.Core.Place)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local InteractController = require(script.Parent.InteractController)
local CombatController = require(script.Parent.CombatController)
local InventoryController = require(script.Parent.InventoryController)
local BagScreen = require(script.Parent.Parent.UI.BagScreen)
local UIState = require(script.Parent.Parent.UI.UIState)

local TAKE_KEY = Enum.KeyCode.F
local DROP_CHEST_TAG = "DropChest"
local OPENING_TIMEOUT = Config.openTime + 2 -- giây chờ vật mới mở; quá thì bảng phải về chỗ vứt
local TABS_EVERY = 0.25

local LootController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

local open = false
local container: BagScreen.ContainerView? = nil
local switching: { target: Instance, since: number }? = nil
local selection: BagScreen.Ref? = nil
local screen: BagScreen.Screen? = nil
local blocked = false -- hết trận (màn tổng kết đang mở): không mở balo
local downed = false -- nhân vật đang gục: không mở balo
local tabs: { BagScreen.Tab } = {}
local rotating: string? = nil -- uid của khẩu vừa bấm Xoay, chờ server gửi chỗ mới

local function render()
	local current = screen
	if current == nil then
		return
	end
	local inventory, info = InventoryController.get()
	-- Món đang chọn đã biến mất (bị lấy, bị vứt, đổi vật chứa): bỏ chọn.
	local sel = selection
	if sel then
		local opened = if container and not container.opening then container else nil
		local now = BagView.stackIn(inventory, opened, sel.area, sel.key)
		if rotating and (now == nil or now.uid ~= rotating) then
			local list: { [any]: Types.Stack } = if sel.area == "cell"
				then inventory.cells
				elseif opened then opened.items
				else {}
			now = nil
			for key, stack in list do
				if stack.uid == rotating then
					now = stack
					selection = { area = sel.area, key = key }
				end
			end
			rotating = nil
		end
		if now == nil then
			selection = nil
		end
	end
	local view = container
	local pending = switching
	if pending and (view == nil or view.target ~= pending.target) then
		local titleKey = pending.target:GetAttribute("TitleKey")
		view = {
			titleKey = if type(titleKey) == "string" then titleKey else "container.crate",
			items = {},
			target = pending.target,
			opening = true,
		}
	end
	current.render({
		inventory = inventory,
		cells = info.cells,
		quick = info.quick,
		capacity = info.capacity,
		weight = info.weight,
		container = view,
		tabs = if view then tabs else {},
		selection = selection,
		atBase = Place.role() == "base",
	})
end

local function setOpen(value: boolean)
	if open == value then
		return
	end
	open = value
	if not value then
		local pending = switching
		selection = nil
		switching = nil
		-- Đang chờ mở (1,5 giây) cũng báo: server hủy việc mở, không thì mở xong màn tự bật lại.
		if container or pending then
			container = nil
			Net.event("CloseContainer"):FireServer()
		end
	end
	UIState.set("inventory", value)
	if screen then
		screen.setOpen(value)
	end
	render()
end

-- Rương đồ rơi gần nhất trong tầm lục (mở balo gần rương thì thấy rương, D-026).
local function nearbyDropChest(): Instance?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		return nil
	end
	local chests: { DropChest.Chest } = {}
	local byId: { [string]: Instance } = {}
	for index, chest in CollectionService:GetTagged(DROP_CHEST_TAG) do
		if chest:IsA("BasePart") then
			local id = tostring(index)
			byId[id] = chest
			local p = chest.Position
			table.insert(chests, { id = id, position = { x = p.X, y = p.Y, z = p.Z } })
		end
	end
	local at = root.Position
	local nearest = DropChest.nearest(chests, { x = at.X, y = at.Y, z = at.Z }, Config.interactRange)
	return if nearest then byId[nearest.id] else nil
end

local function openTarget(target: Instance)
	if container and container.target == target then
		return
	end
	switching = { target = target, since = os.clock() }
	selection = nil
	Net.event("Interact"):FireServer(target)
	render()
end

local function refreshBlocked()
	local off = blocked or downed
	InputActions.setAvailable("bag", not off)
	if off then
		setOpen(false)
	end
end

-- Hết trận: đóng màn và không cho mở lại tới trận sau (RaidController gọi).
function LootController.setBlocked(value: boolean)
	blocked = value
	refreshBlocked()
end

local function stackOf(ref: BagScreen.Ref): Types.Stack?
	return BagView.stackIn(InventoryController.get(), container, ref.area, ref.key)
end

local function onAction(name: string, ref: BagScreen.Ref)
	if name == "take" then
		if ref.area == "container" or ref.area == "rack" then
			Net.event("MoveItem"):FireServer(ref.area, ref.key, "cell", nil)
		end
	elseif name == "wear" or name == "equip" then
		Net.event("MoveItem"):FireServer(ref.area, ref.key, "equip", nil)
	elseif name == "unequip" then
		Net.event("MoveItem"):FireServer("equip", ref.key, "cell", nil)
	elseif name == "rotate" then
		-- Xoay có thể đổi ô neo: nhớ món để thẻ vẫn mở đúng khẩu đó.
		local stack = stackOf(ref)
		rotating = if stack then stack.uid else nil
		Net.event("RotateItem"):FireServer(ref.area, ref.key)
	elseif name == "use" then
		local stack = stackOf(ref)
		if stack and Blueprints.isBlueprint(stack.id) then
			Net.event("LearnBlueprint"):FireServer(ref.area, ref.key, stack.uid)
		elseif stack and ref.area == "quick" then
			-- Món trong ngăn dùng nhanh: dùng đúng món ở ngăn đó, như bấm phím của ngăn.
			Net.event("UseQuick"):FireServer(ref.key)
		elseif stack then
			Net.event("UseItem"):FireServer(stack.id)
		end
	elseif name == "drop" then
		if ref.area ~= "container" then
			Net.event("DropItem"):FireServer(ref.area, ref.key)
		end
	end
end

function LootController:Start()
	UIState.onYield(function()
		setOpen(false)
	end)
	local player = Players.LocalPlayer :: Player
	screen = BagScreen.create(player:WaitForChild("PlayerGui") :: PlayerGui, {
		select = function(ref: BagScreen.Ref?)
			selection = ref
			rotating = nil
			render()
		end,
		held = function()
			local held = CombatController.state()
			if not InputActions.isAvailable("inspect") then
				return nil, nil
			end
			return held.slot, held.item
		end,
		inspect = function(uid, gun)
			setOpen(false)
			if gun then
				InputActions.trigger("inspect", "begin")
			else
				Net.event("InspectItem"):FireServer(uid)
			end
		end,
		action = onAction,
		move = function(from: BagScreen.Ref, to: BagScreen.Area, toKey: any, rot: boolean?)
			Net.event("MoveItem"):FireServer(from.area, from.key, to, toKey, rot)
		end,
		split = function(from: BagScreen.Ref, count: number, to: BagScreen.Area?, toKey: any)
			Net.event("SplitStack"):FireServer(from.area, from.key, count, to, toKey)
		end,
		quickMove = function(ref: BagScreen.Ref)
			Net.event("QuickMove"):FireServer(ref.area, ref.key)
		end,
		drop = function(ref: BagScreen.Ref)
			Net.event("DropItem"):FireServer(ref.area, ref.key)
		end,
		trash = function(ref: BagScreen.Ref)
			Net.event("TrashItem"):FireServer(ref.area, ref.key)
		end,
		takeAll = function()
			Net.event("TakeAll"):FireServer()
		end,
		openTab = openTarget,
		-- Giá treo đang mở: đổi cả bộ (StashService, RackWear; khóa là uid của giá trong phòng).
		wearRack = function()
			local target = if container then container.target else nil
			local uid = if target then target:GetAttribute("ObjectUid") else nil
			if type(uid) == "string" then
				Net.event("RackWear"):FireServer(uid)
			end
		end,
		close = function()
			setOpen(false)
		end,
	})

	InventoryController.onChanged(render)

	Net.event("ContainerView").OnClientEvent:Connect(function(view: any)
		if downed and type(view) == "table" then
			return -- tin mở tới muộn sau lúc gục: server đã đóng vật chứa, không mở màn
		end
		if type(view) == "table" and type(view.titleKey) == "string" and type(view.items) == "table" then
			local target = if typeof(view.target) == "Instance" then view.target else nil
			if container == nil or container.target ~= target then
				selection = nil
			end
			local cells = if type(view.cells) == "number" then view.cells else nil
			local items: { Types.Stack } = view.items
			if cells and type(view.slots) == "table" then
				-- Lưới ô cố định: món thứ i nằm ở ô slots[i].
				local placed: { [number]: Types.Stack } = {}
				for index, stack in view.items do
					local slot = view.slots[index]
					if type(slot) == "number" then
						placed[slot] = stack
					end
				end
				items = placed :: any
			end
			container = {
				titleKey = view.titleKey,
				items = items,
				target = target,
				kind = if type(view.kind) == "string" then view.kind else nil,
				cells = cells,
				takeOnly = view.takeOnly == true,
				rack = if type(view.rack) == "table" then view.rack else nil,
			}
			switching = nil
			setOpen(true)
		else
			local had = container ~= nil
			container = nil
			if had and open and switching == nil then
				-- Server đóng (đi xa, chết): đóng cả màn.
				open = false
				selection = nil
				UIState.set("inventory", false)
				if screen then
					screen.setOpen(false)
				end
			end
		end
		render()
	end)

	-- Hành động bag (GĐ2.8): Tab trên PC, ô balo cuối thanh dùng nhanh, nút balo trên điện thoại. Hết trận thì tắt.
	InputActions.bind("bag", function()
		if blocked or downed then
			return
		end
		local opening = not open
		setOpen(opening)
		if opening and container == nil then
			local chest = nearbyDropChest()
			if chest then
				openTarget(chest)
			end
		end
	end)
	refreshBlocked()

	-- F khi màn đang mở: lấy món đang chọn trong vật chứa. Phím riêng của màn, ưu tiên cao hơn F tương tác.
	ContextActionService:BindActionAtPriority(
		"GameInventoryTake",
		function(_: string, inputState: Enum.UserInputState): Enum.ContextActionResult
			if inputState ~= Enum.UserInputState.Begin or not open then
				return Enum.ContextActionResult.Pass
			end
			local sel = selection
			if sel and (sel.area == "container" or sel.area == "rack") then
				onAction("take", sel)
			end
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.ContextActionPriority.High.Value,
		TAKE_KEY
	)

	-- Hàng thẻ và hết giờ chờ mở.
	task.spawn(function()
		while true do
			task.wait(TABS_EVERY)
			if not open then
				continue
			end
			local fresh: { BagScreen.Tab } = {}
			for _, candidate in InteractController.nearby() do
				table.insert(fresh, { target = candidate.target, titleKey = candidate.titleKey })
			end
			local changed = #fresh ~= #tabs
			for index, tab in fresh do
				if tabs[index] == nil or tabs[index].target ~= tab.target then
					changed = true
				end
			end
			tabs = fresh
			local pending = switching
			if pending and os.clock() - pending.since > OPENING_TIMEOUT then
				switching = nil
				changed = true
			end
			if changed then
				render()
			end
		end
	end)

	-- Gục (DownService đặt thuộc tính Downed trên nhân vật): đóng màn, tắt balo tới khi dậy hay nhân vật mới.
	local function watchCharacter(character: Model)
		downed = character:GetAttribute(Attributes.Downed) == true
		refreshBlocked()
		character:GetAttributeChangedSignal(Attributes.Downed):Connect(function()
			if player.Character ~= character then
				return
			end
			downed = character:GetAttribute(Attributes.Downed) == true
			refreshBlocked()
		end)
	end
	player.CharacterAdded:Connect(function(character: Model)
		setOpen(false)
		watchCharacter(character)
	end)
	if player.Character then
		watchCharacter(player.Character)
	end
end

return LootController
