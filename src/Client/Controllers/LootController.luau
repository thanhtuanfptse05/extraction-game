--!strict
-- Mở màn balo (Tab) và màn lục đồ (khi server mở xong vật chứa); chuyển lệnh của người chơi lên server.
-- Server giữ túi đồ và vật chứa; máy người chơi chỉ hiện bản sao và gửi yêu cầu (kế hoạch A6).

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)

local InventoryController = require(script.Parent.InventoryController)
local LootScreen = require(script.Parent.Parent.UI.LootScreen)
local UIState = require(script.Parent.Parent.UI.UIState)

local TOGGLE_KEY = Enum.KeyCode.Tab
local TAKE_KEY = Enum.KeyCode.F

local LootController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

local open = false
local container: LootScreen.ContainerView? = nil
local selection: LootScreen.Selection? = nil
local screen: LootScreen.Screen? = nil
local blocked = false -- hết trận (màn tổng kết đang mở): không mở balo

local function render()
	local current = screen
	if current == nil then
		return
	end
	local inventory, info = InventoryController.get()
	-- Món đang chọn đã biến mất (bị lấy, bị vứt): bỏ chọn.
	local sel = selection
	if sel then
		local exists = if sel.area == "equip"
			then inventory.equipment[sel.key] ~= nil
			elseif sel.area == "cell" then inventory.cells[sel.key] ~= nil
			else container ~= nil and (container :: LootScreen.ContainerView).items[sel.key] ~= nil
		if not exists then
			selection = nil
		end
	end
	current.render({
		inventory = inventory,
		cells = info.cells,
		capacity = info.capacity,
		weight = info.weight,
		container = container,
		selection = selection,
	})
end

local function setOpen(value: boolean)
	if open == value then
		return
	end
	open = value
	if not value then
		selection = nil
		if container then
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

-- Hết trận: đóng màn và không cho mở lại tới trận sau (RaidController gọi).
function LootController.setBlocked(value: boolean)
	blocked = value
	if value then
		setOpen(false)
	end
end

local function onAction(action: LootScreen.Action)
	local sel = selection
	if action == "close" then
		setOpen(false)
		return
	elseif action == "take_all" then
		Net.event("TakeAll"):FireServer()
		return
	end
	if sel == nil then
		return
	end
	local fromContainer = sel.area == "container"
	local fromCell = sel.area == "cell"
	local fromEquip = sel.area == "equip"
	if action == "take" then
		if fromContainer then
			Net.event("TakeItem"):FireServer(sel.key)
		end
	elseif action == "put" then
		if not fromContainer then
			Net.event("PutItem"):FireServer(sel.area, sel.key)
		end
	elseif action == "equip" then
		if fromCell then
			Net.event("EquipItem"):FireServer(sel.key)
		end
	elseif action == "unequip" then
		if fromEquip then
			Net.event("UnequipItem"):FireServer(sel.key)
		end
	elseif action == "drop" then
		if not fromContainer then
			Net.event("DropItem"):FireServer(sel.area, sel.key)
		end
	elseif string.sub(action, 1, 5) == "quick" and not fromContainer then
		local inventory = InventoryController.get()
		local stack = if sel.area == "cell" then inventory.cells[sel.key] else inventory.equipment[sel.key]
		local slot = tonumber(string.sub(action, 6))
		if stack and slot then
			-- Bấm lại ô đang gán thì bỏ gán.
			local item = if inventory.quick[slot] == stack.id then nil else stack.id
			Net.event("SetQuick"):FireServer(slot, item)
		end
	end
end

function LootController:Start()
	local player = Players.LocalPlayer :: Player
	screen = LootScreen.create(player:WaitForChild("PlayerGui"), function(newSelection)
		selection = newSelection
		render()
	end, onAction)

	InventoryController.onChanged(render)

	Net.event("ContainerView").OnClientEvent:Connect(function(view: any)
		if type(view) == "table" and type(view.titleKey) == "string" and type(view.items) == "table" then
			container = { titleKey = view.titleKey, items = view.items }
			setOpen(true)
		else
			local had = container ~= nil
			container = nil
			if had and open then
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

	ContextActionService:BindActionAtPriority(
		"GameInventory",
		function(_: string, inputState: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
			if inputState ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Pass
			end
			if input.KeyCode == TOGGLE_KEY then
				if blocked then
					return Enum.ContextActionResult.Pass
				end
				setOpen(not open)
				return Enum.ContextActionResult.Sink
			end
			-- F khi màn đang mở: lấy món đang chọn trong vật chứa.
			if input.KeyCode == TAKE_KEY and open then
				onAction("take")
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		Enum.ContextActionPriority.High.Value,
		TOGGLE_KEY,
		TAKE_KEY
	)

	player.CharacterAdded:Connect(function()
		setOpen(false)
	end)
end

return LootController
