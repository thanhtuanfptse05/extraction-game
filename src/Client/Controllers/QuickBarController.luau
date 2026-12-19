--!strict
-- Ô dùng nhanh giữa cạnh dưới màn hình, phím 4 đến 7 (kế hoạch A6, docs/design/ui-chang-a.png màn 1).
-- Mỗi ô giữ một loại đồ dùng được; số góc trên phải là số còn trong balo. Ô đang dùng viền cam.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Net = require(ReplicatedStorage.Shared.Util.Net)

local InventoryController = require(script.Parent.InventoryController)
local ItemCell = require(script.Parent.Parent.UI.ItemCell)
local UIState = require(script.Parent.Parent.UI.UIState)

local KEYS = { Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven }
local CELL = 60

local QuickBarController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

QuickBarController.keys = KEYS

function QuickBarController:Start()
	local player = Players.LocalPlayer :: Player
	local gui = Instance.new("ScreenGui")
	gui.Name = "QuickBar"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	local function rescale()
		local camera = workspace.CurrentCamera
		local height = if camera then camera.ViewportSize.Y else 900
		scale.Scale = math.clamp(height / 900, 0.8, 1.5)
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -14)
	bar.Size = UDim2.fromOffset(0, CELL)
	bar.AutomaticSize = Enum.AutomaticSize.X
	bar.BackgroundTransparency = 1
	bar.Parent = gui
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = bar

	local cells = {}
	for i = 1, Config.quickSlots do
		local cell = ItemCell.create(bar, `Slot{i}`, CELL)
		cell.button.LayoutOrder = i
		cell.button.Active = false
		cell.button.AutoButtonColor = false
		cell.setCorner(UserInputService:GetStringForKeyCode(KEYS[i]))
		cell.setAlwaysCount(true) -- còn bao nhiêu, hết thì hiện 0 và mờ đi
		cells[i] = cell
	end
	gui.Parent = player:WaitForChild("PlayerGui")

	local usingKey: string? = nil

	local function render()
		local inventory = InventoryController.get()
		for i, cell in cells do
			local id = inventory.quick[i]
			if id then
				-- Ô dùng nhanh hiện tổng số của một loại đồ, không phải một món cụ thể: uid rỗng.
				cell.set({ uid = "", id = id, count = InventoryController.countOf(id) }, nil)
			else
				cell.set(nil, nil)
			end
			local def = if id then Items.byId[id] else nil
			cell.setSelected(def ~= nil and usingKey == def.nameKey)
		end
	end

	InventoryController.onChanged(render)
	UIState.onChanged(function()
		bar.Visible = not UIState.anyOpen()
	end)
	Net.event("ActionProgress").OnClientEvent:Connect(function(action: any)
		usingKey = if type(action) == "table" and action.kind == "use" then tostring(action.labelKey) else nil
		render()
	end)

	ContextActionService:BindAction(
		"GameQuickUse",
		function(_: string, inputState: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
			if inputState ~= Enum.UserInputState.Begin or UIState.anyOpen() then
				return Enum.ContextActionResult.Pass
			end
			local slot = table.find(KEYS, input.KeyCode)
			if slot then
				Net.event("UseQuick"):FireServer(slot)
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		table.unpack(KEYS)
	)
	render()
end

return QuickBarController
