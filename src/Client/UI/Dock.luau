--!strict
-- Cụm đáy màn: các phần xếp chồng theo thứ tự, cách nhau Config/Hud.dock.gap. Phần nào ẩn thì cột tự co, nên các
-- phần không cần biết nhau.
--   * PC (bản vẽ GĐ1.6-3a, Tuán chọn lại 23/12): giữa đáy chỉ có hàng thanh dùng nhanh và ô balo; chỉ báo đèn, thanh
--     cầm súng lên, dòng thông tin súng và thanh vũ khí nằm trong cột góc dưới phải, căn phải (Dock.corner).
--   * Điện thoại (UI/InputMode.touchOnly): dải trạng thái rồi thanh vũ khí (rộng Config/Hud.dock.phoneWidth). Cột
--     đặt tâm ở giữa khoảng trống mà cụm nút cảm ứng để lại ở đáy (UI/Touch/Space) và co lại khi khoảng trống hẹp
--     hơn (Shared/View/DockFit; lỗi P1 22/12 màn 780 x 360: thanh vũ khí đè nút thay đạn và nút dùng nhanh).
-- Dùng: Dock.slot(Dock.order.weapon, "Weapon") trả về một khung tự co theo nội dung, đặt nội dung vào đó. Phần nằm
-- ở cột nào do Dock chọn theo kiểu máy lúc gọi; HUD dựng lại khi đổi kiểu máy (UI/HudSwap) nên gọi lại là đúng cột.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DockFit = require(ReplicatedStorage.Shared.View.DockFit)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local Space = require(script.Parent.Touch.Space)

local UIState = require(script.Parent.UIState)
local Dock = {}

-- Thứ tự từ trên xuống.
Dock.order = table.freeze({
	light = 5, -- PC: chỉ báo đèn trên cụm vũ khí
	status = 10, -- điện thoại: dải giáp, máu, thể lực
	progress = 15, -- thanh thay đạn, cầm súng lên
	weaponInfo = 20, -- PC: tên súng, chế độ bắn, cấp đạn
	weapon = 30, -- thanh vũ khí
	quick = 40, -- PC: thanh dùng nhanh và ô balo
})

-- Phần vào cột góc dưới phải trên PC.
local CORNER: { [number]: boolean } = {
	[Dock.order.light] = true,
	[Dock.order.progress] = true,
	[Dock.order.weaponInfo] = true,
	[Dock.order.weapon] = true,
}

local stack: Frame? = nil
local cornerStack: Frame? = nil

local function column(gui: ScreenGui, name: string, align: Enum.HorizontalAlignment): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = UDim2.fromOffset(0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.XY
	frame.BackgroundTransparency = 1
	frame.Parent = gui
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.HorizontalAlignment = align
	list.VerticalAlignment = Enum.VerticalAlignment.Bottom
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, Hud.dock.gap)
	list.Parent = frame
	return frame
end

local function ensure(): Frame
	local existing = stack
	if existing and existing.Parent then
		return existing
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "Dock"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- tránh tai thỏ, thanh vuốt; đặt sau IgnoreGuiInset
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10
	-- Con vẽ trên cha (chạy thử 22/12: kiểu Global để số đạn ZIndex 1 nằm dưới nền ô ZIndex 2 nên không hiện).
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local kitScale = Scale.attach(gui)
	local frame = column(gui, "Stack", Enum.HorizontalAlignment.Center)
	frame.AnchorPoint = Vector2.new(0.5, 1)

	-- Cột góc dưới phải (PC): neo góc dưới phải, các phần căn phải.
	local corner = column(gui, "Corner", Enum.HorizontalAlignment.Right)
	corner.AnchorPoint = Vector2.new(1, 1)
	corner.Position = UDim2.new(1, -Hud.dock.cornerRight, 1, -Hud.dock.bottom)
	cornerStack = corner
	-- InspectHud owns ScreenGui.Enabled. Only hide the two HUD columns here.
	local function refreshDock()
		local visible = not UIState.isOpen("watch") and not UIState.isOpen("summary")
		frame.Visible = visible
		corner.Visible = visible
	end
	UIState.onChanged(refreshDock)
	refreshDock()

	-- Co thêm khi khoảng trống ở đáy hẹp hơn cột (UIScale riêng, co quanh điểm neo giữa đáy).
	local fit = Instance.new("UIScale")
	fit.Name = "Fit"
	fit.Parent = frame

	local function place()
		local touch = InputMode.touchOnly()
		local bottom = if touch then Hud.dock.phoneBottom else Hud.dock.bottom
		local spot = DockFit.place(
			if touch then Space.get() else nil,
			gui.AbsolutePosition.X,
			gui.AbsoluteSize.X,
			Hud.dock.phoneWidth,
			kitScale.Scale
		)
		frame.Position = UDim2.new(spot.x, 0, 1, -bottom)
		fit.Scale = spot.fit
	end
	place()
	InputMode.onChanged(place)
	Space.onChanged(place)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	gui:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	kitScale:GetPropertyChangedSignal("Scale"):Connect(place)

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
	stack = frame
	return frame
end

-- Một chỗ trong cột, tự co theo nội dung. Gọi lại với cùng tên thì trả về chỗ cũ.
function Dock.slot(order: number, name: string): Frame
	local center = ensure()
	local parent = if CORNER[order] and not InputMode.touchOnly() then cornerStack :: Frame else center
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("Frame") then
		return existing
	end
	local holder = Instance.new("Frame")
	holder.Name = name
	holder.LayoutOrder = order
	holder.Size = UDim2.fromOffset(0, 0)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	return holder
end

-- Chiều rộng các thanh trong cột (px ở UIScale 1).
function Dock.width(): number
	return if InputMode.touchOnly() then Hud.dock.phoneWidth else Hud.dock.width
end

-- Mép trên của cột chứa `slot`, mép trái của cột, và mép trên của chính `slot`; tính từ đáy và mép phải vùng an
-- toàn (px ở UIScale 1), để đặt bảng chọn cấp đạn cạnh cụm vũ khí.
function Dock.edges(slot: Frame): (number, number, number)
	local frame = slot.Parent :: Frame
	local gui = frame:FindFirstAncestorOfClass("ScreenGui") :: ScreenGui
	local uiScale = gui:FindFirstChildOfClass("UIScale")
	local scale = if uiScale then math.max(uiScale.Scale, 0.01) else 1
	local top = (gui.AbsoluteSize.Y - (frame.AbsolutePosition.Y - gui.AbsolutePosition.Y)) / scale
	local left = (gui.AbsoluteSize.X - (frame.AbsolutePosition.X - gui.AbsolutePosition.X)) / scale
	local slotTop = (gui.AbsoluteSize.Y - (slot.AbsolutePosition.Y - gui.AbsolutePosition.Y)) / scale
	return top, left, slotTop
end

return Dock
