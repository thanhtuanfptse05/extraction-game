--!strict
-- Ngăn dùng nhanh giữa cạnh dưới màn hình, phím 4, 5, 6..., theo bản vẽ GĐ1.6 3a và bản 6 ô 4 (Tuán duyệt 20/12):
-- một thanh khung kem liền (viền 3, bo 16, đệm 6, gờ 4) chứa mọi ngăn; mọi ngăn là ô trắng 54 giống hệt nhau
-- ("toàn bộ phải có màu giống nhau"), ngăn trống hiện số phím to màu xám giữa ô, ngăn có đồ hiện số phím nhỏ
-- góc trên phải. Từ hợp đồng v5 (D-084) mỗi ngăn chứa đồ thật: dùng hết thì ngăn trống. Túi đeo ngực nối thêm
-- ngăn vào bên phải cùng thanh (tối đa 7, phím tới 0). Ô đang dùng có viền màu nhấn. Ẩn khi đang mở một màn
-- (balo, lục đồ...). Trên máy cảm ứng chạm vào ô là dùng; trên PC ô không nhận chuột để khỏi chặn nút bắn.
-- GĐ2.8 (bản vẽ GĐ1.6-9a ô 5, 7): thanh nằm trong cột giữa đáy (UI/Dock), cuối thanh có ô balo bấm được (hành
-- động bag, phím Tab). Thanh vũ khí trên PC nằm ở góc dưới phải (bản vẽ 3a, Tuán chọn lại 23/12). Máy chỉ có cảm ứng không có thanh này: một nút dùng nhanh thay cho hàng
-- ngăn (GĐ2.9, bản vẽ 9b).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config.Inventory)
local BagView = require(ReplicatedStorage.Shared.View.BagView)
local InputActions = require(ReplicatedStorage.Shared.View.InputActions)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local KeyHint = require(ReplicatedStorage.Shared.View.KeyHint)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)

local InventoryController = require(script.Parent.InventoryController)
local BagScreen = require(script.Parent.Parent.UI.BagScreen)
local Cell = require(script.Parent.Parent.UI.Kit.Cell)
local Dock = require(script.Parent.Parent.UI.Dock)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local KeyLabel = require(script.Parent.Parent.UI.KeyLabel)
local Panel = require(script.Parent.Parent.UI.Kit.Panel)
local Tokens = require(script.Parent.Parent.UI.Kit.Tokens)
local UIState = require(script.Parent.Parent.UI.UIState)

-- Phím của ngăn 1..Config.quickMax: phím của hành động quick_use có arg là số trên ô (BagView.quickKey; Config/Keys).
local KEYS: { Enum.KeyCode } = {}
for slot = 1, Config.quickMax do
	local name = KeyHint.inputFor("quick_use", BagView.quickKey(slot))
	KEYS[slot] = if name then (Enum.KeyCode :: any)[name] else nil
end
local BAR_CORNER = 16
local BAR_PADDING = 6
local BAR_LIP = 4

local Place = require(ReplicatedStorage.Shared.Core.Place)
local ThrowMath = require(ReplicatedStorage.Shared.Core.ThrowMath)
local QuickBarController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

QuickBarController.keys = KEYS

-- N1: giữ phím để xem chỗ rơi, thả mới dùng một món. Không gửi hướng từ client nếu đã đổi ô.
local aiming = false
local focusLost = false
local function useSlot(slot: number, keyboard: boolean)
	local inv = InventoryController.get()
	local stack = inv.quick[slot]
	local def = stack and Items.byId[stack.id]
	local spec = def and def.throwable
	if not spec or not stack or Place.role() ~= "raid" then
		Net.event("UseQuick"):FireServer(slot)
		return
	end
	if aiming then
		return
	end
	local uid = stack.uid
	focusLost = false
	aiming = true
	task.spawn(function()
		local key = KEYS[slot]
		local start = os.clock()
		local points: { BasePart } = {}
		local character = game:GetService("Players").LocalPlayer.Character
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = if character then { character } else {}
		local cancelled = false
		while keyboard and key and UserInputService:IsKeyDown(key) do
			local camera = workspace.CurrentCamera
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if UIState.anyOpen() or not camera or not root or not root:IsA("BasePart") or focusLost then
				cancelled = true
				break
			end
			if os.clock() - start >= 0.2 then
				local pos = root.Position + Vector3.new(0, 1.5, 0)
				local velocity = camera.CFrame.LookVector * ThrowMath.DEFAULT_SPEED + Vector3.new(0, ThrowMath.LIFT, 0)
				local last = 0
				for step = 1, math.ceil((if spec.fuse > 0 then spec.fuse else ThrowMath.MAX_FLIGHT) / ThrowMath.STEP_DT) do
					local delta = velocity * ThrowMath.STEP_DT
					local hit = workspace:Raycast(pos, delta, params)
					pos = if hit then hit.Position else pos + delta
					velocity -= Vector3.new(0, ThrowMath.GRAVITY * ThrowMath.STEP_DT, 0)
					if hit or step % 2 == 0 then
						last += 1
						local dot: BasePart
						local oldDot: BasePart? = points[last]
						if oldDot then
							dot = oldDot
						else
							local made = Instance.new("Part")
							made.Name = "ThrowPreview"
							made.Shape = Enum.PartType.Ball
							made.Anchored = true
							made.CanCollide = false
							made.CanTouch = false
							made.CanQuery = false
							made.Material = Enum.Material.Neon
							made.Parent = camera
							points[last] = made
							dot = made
						end
						dot.Size = Vector3.one * (if hit then 0.5 else 0.12)
						dot.Position = pos
						dot.Transparency = 0.2
					end
					if hit then
						break
					end
				end
				for i = last + 1, #points do
					points[i].Transparency = 1
				end
			end
			task.wait(0.05)
		end
		for _, dot in points do
			dot:Destroy()
		end
		aiming = false
		local current = InventoryController.get().quick[slot]
		local camera = workspace.CurrentCamera
		if
			not focusLost
			and not cancelled
			and not UIState.anyOpen()
			and current
			and current.uid == uid
			and camera
			and character == game:GetService("Players").LocalPlayer.Character
		then
			Net.event("ThrowItem"):FireServer("quick", slot, camera.CFrame.LookVector)
		end
	end)
end

function QuickBarController:Start()
	UserInputService.WindowFocusReleased:Connect(function()
		focusLost = true
	end)
	local size = Tokens.size
	-- Hàng trong cột giữa đáy: thanh các ngăn rồi ô balo, cách nhau 8.
	local row = Dock.slot(Dock.order.quick, "QuickRow")
	local rowList = Instance.new("UIListLayout")
	rowList.FillDirection = Enum.FillDirection.Horizontal
	rowList.VerticalAlignment = Enum.VerticalAlignment.Top
	rowList.SortOrder = Enum.SortOrder.LayoutOrder
	rowList.Padding = UDim.new(0, 8)
	rowList.Parent = row
	local rowPadding = Instance.new("UIPadding")
	rowPadding.PaddingBottom = UDim.new(0, BAR_LIP) -- gờ dưới của khung kem
	rowPadding.Parent = row

	-- Khung kem: gờ màu viền phía sau, mặt kem chuyển dọc, đệm 6 quanh các ngăn.
	local function creamBox(name: string, order: number): (Frame, Frame)
		local box = Instance.new("Frame")
		box.Name = name
		box.LayoutOrder = order
		box.Size = UDim2.fromOffset(0, 0)
		box.AutomaticSize = Enum.AutomaticSize.XY
		box.BackgroundTransparency = 1
		box.Parent = row
		Panel.lip(box, BAR_CORNER, BAR_LIP)
		local inner = Instance.new("Frame")
		inner.Name = "Face"
		inner.Size = UDim2.fromOffset(0, 0)
		inner.AutomaticSize = Enum.AutomaticSize.XY
		inner.ZIndex = 1
		Panel.decorate(inner, BAR_CORNER)
		inner.Parent = box
		local innerPad = Instance.new("UIPadding")
		local innerInset = UDim.new(0, size.stroke + BAR_PADDING)
		innerPad.PaddingLeft = innerInset
		innerPad.PaddingRight = innerInset
		innerPad.PaddingTop = innerInset
		innerPad.PaddingBottom = innerInset
		innerPad.Parent = inner
		return box, inner
	end

	-- Ô balo: hình balo mờ, chữ phím ở góc; bấm là hành động bag (như Tab).
	local _, bagFace = creamBox("Bag", 2)
	local bagCell = Cell.create({ name = "Bag", width = size.cellQuick, parent = bagFace })
	bagCell.instance.Selectable = false
	bagCell.setGhost(Spawner.icon(Hud.dock.bagGhost))
	bagCell.activated:Connect(function()
		InputActions.trigger("bag", "begin")
	end)
	local function setBagKey()
		local name = KeyHint.inputFor("bag")
		bagCell.setCornerValue(
			if name and not InputMode.touchOnly() then KeyLabel((Enum.KeyCode :: any)[name]) else nil
		)
	end
	setBagKey()
	Text.onLanguageChanged(setBagKey)

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.LayoutOrder = 1
	bar.Size = UDim2.fromOffset(0, 0)
	bar.AutomaticSize = Enum.AutomaticSize.XY
	bar.BackgroundTransparency = 1
	bar.Parent = row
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

	local touch = InputMode.touchOnly()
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
					useSlot(slot, false)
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
	-- Ẩn khi đang mở một màn, và trên máy chỉ có cảm ứng (nút dùng nhanh của GĐ2.9 thay hàng ngăn).
	local function refreshVisible()
		row.Visible = not UIState.anyOpenExcept({ "map" }) and not InputMode.touchOnly()
	end
	UIState.onChanged(refreshVisible)
	InputMode.onChanged(refreshVisible)
	refreshVisible()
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
				useSlot(slot, true)
				return
			end
		end
	end)
	render()
end

return QuickBarController
