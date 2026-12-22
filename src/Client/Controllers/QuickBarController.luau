--!strict
-- Ngăn dùng nhanh giữa cạnh dưới màn hình, phím 4, 5, 6..., theo bản vẽ GĐ1.6 3a và bản 6 ô 4 (Tuán duyệt 20/12):
-- một thanh khung kem liền (viền 3, bo 16, đệm 6, gờ 4) chứa mọi ngăn; mọi ngăn là ô trắng 54 giống hệt nhau
-- ("toàn bộ phải có màu giống nhau"), ngăn trống hiện số phím to màu xám giữa ô, ngăn có đồ hiện số phím nhỏ
-- góc trên phải. Từ hợp đồng v5 (D-084) mỗi ngăn chứa đồ thật: dùng hết thì ngăn trống. Túi đeo ngực nối thêm
-- ngăn vào bên phải cùng thanh (tối đa 7, phím tới 0). Ô đang dùng có viền màu nhấn. Ẩn khi đang mở một màn
-- (balo, lục đồ...). Trên máy cảm ứng chạm vào ô là dùng; trên PC ô không nhận chuột để khỏi chặn nút bắn.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local BagView = require(ReplicatedStorage.Shared.Util.BagView)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)

local InventoryController = require(script.Parent.InventoryController)
local BagScreen = require(script.Parent.Parent.UI.BagScreen)
local Cell = require(script.Parent.Parent.UI.Kit.Cell)
local Panel = require(script.Parent.Parent.UI.Kit.Panel)
local Scale = require(script.Parent.Parent.UI.Kit.Scale)
local Tokens = require(script.Parent.Parent.UI.Kit.Tokens)
local UIState = require(script.Parent.Parent.UI.UIState)

-- Phím của ngăn 1..Config.quickMax: phím của hành động quick_use có arg là số trên ô (BagView.quickKey; Config/Keys).
local KEYS: { Enum.KeyCode } = {}
for slot = 1, Config.quickMax do
	local name = Keys.inputFor("quick_use", BagView.quickKey(slot))
	KEYS[slot] = if name then (Enum.KeyCode :: any)[name] else nil
end
local BOTTOM = 16 -- cách cạnh dưới (bản vẽ 3a)
local BAR_CORNER = 16
local BAR_PADDING = 6
local BAR_LIP = 4

local QuickBarController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

QuickBarController.keys = KEYS

function QuickBarController:Start()
	local player = Players.LocalPlayer :: Player
	local size = Tokens.size
	local gui = Instance.new("ScreenGui")
	gui.Name = "QuickBar"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10
	Scale.attach(gui)

	-- Khung kem: gờ màu viền phía sau, mặt kem chuyển dọc, đệm 6 quanh các ngăn.
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -(BOTTOM + BAR_LIP))
	bar.Size = UDim2.fromOffset(0, 0)
	bar.AutomaticSize = Enum.AutomaticSize.XY
	bar.BackgroundTransparency = 1
	bar.Parent = gui
	Panel.lip(bar, BAR_CORNER, BAR_LIP)
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.fromOffset(0, 0)
	face.AutomaticSize = Enum.AutomaticSize.XY
	face.ZIndex = 1
	Panel.decorate(face, BAR_CORNER)
	face.Parent = bar
	local pad = Instance.new("UIPadding")
	local inset = UDim.new(0, size.stroke + BAR_PADDING)
	pad.PaddingLeft = inset
	pad.PaddingRight = inset
	pad.PaddingTop = inset
	pad.PaddingBottom = inset
	pad.Parent = face
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.Padding = UDim.new(0, size.cellGap)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = face

	local touch = UserInputService.TouchEnabled
	local cells: { Cell.Cell } = {}
	for slot = 1, Config.quickMax do
		local cell = Cell.create({
			name = `Slot{slot}`,
			width = size.cellQuick,
			layoutOrder = slot,
			pouch = true,
			parent = face,
		})
		cell.instance.Visible = slot <= Config.quickSlots
		cell.instance.Active = touch
		cell.instance.Selectable = false
		if touch then
			cell.activated:Connect(function()
				if not UIState.anyOpen() then
					Net.event("UseQuick"):FireServer(slot)
				end
			end)
		end
		cells[slot] = cell
	end
	local function setKeys()
		for slot, cell in cells do
			local key = KEYS[slot]
			cell.setKeyMark(
				if key then UserInputService:GetStringForKeyCode(key) else Text.number(BagView.quickKey(slot))
			)
		end
	end
	setKeys()
	gui.Parent = player:WaitForChild("PlayerGui")

	local usingKey: string? = nil

	local function render()
		local inventory, info = InventoryController.get()
		for slot, cell in cells do
			cell.instance.Visible = slot <= info.quick
			local stack = inventory.quick[slot]
			local def = if stack then Items.byId[stack.id] else nil
			cell.set(BagScreen.viewOf(stack))
			cell.setSelected(def ~= nil and usingKey == def.nameKey)
		end
	end

	InventoryController.onChanged(render)
	Text.onLanguageChanged(render)
	UIState.onChanged(function()
		bar.Visible = not UIState.anyOpen()
	end)
	Net.event("ActionProgress").OnClientEvent:Connect(function(action: any)
		usingKey = if type(action) == "table" and action.kind == "use" then tostring(action.labelKey) else nil
		render()
	end)

	-- Hành động quick_use (GĐ2.8): arg là số trên ô (4..9, 0); nil thì bỏ qua (nút dùng nhanh trên điện thoại tự
	-- chọn món rồi gửi số ngăn).
	InputActions.bind("quick_use", function(_: InputActions.State, key: any?)
		if UIState.anyOpen() or type(key) ~= "number" then
			return
		end
		for slot = 1, Config.quickMax do
			if BagView.quickKey(slot) == key then
				Net.event("UseQuick"):FireServer(slot)
				return
			end
		end
	end)
	render()
end

return QuickBarController
