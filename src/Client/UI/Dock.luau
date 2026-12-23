--!strict
-- Cụm giữa đáy màn (GĐ2.8, bản vẽ GĐ1.6-9a, 9b): một cột căn giữa, các phần xếp chồng theo thứ tự, cách nhau
-- Config/Hud.dock.gap. Phần nào ẩn thì cột tự co, nên các phần không cần biết nhau.
--   * PC: dòng tên súng, thanh vũ khí, hàng thanh dùng nhanh và ô balo (rộng Config/Hud.dock.width).
--   * Điện thoại (UI/InputMode.touchOnly): dải trạng thái rồi thanh vũ khí (rộng Config/Hud.dock.phoneWidth). Cột
--     đặt tâm ở giữa khoảng trống mà cụm nút cảm ứng để lại ở đáy (UI/Touch/Space) và co lại khi khoảng trống hẹp
--     hơn (Util/DockFit; lỗi P1 22/12 màn 780 x 360: thanh vũ khí đè nút thay đạn và nút dùng nhanh).
-- Dùng: Dock.slot(Dock.order.weapon, "Weapon") trả về một khung tự co theo nội dung, đặt nội dung vào đó.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DockFit = require(ReplicatedStorage.Shared.Util.DockFit)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local InputMode = require(script.Parent.InputMode)
local Scale = require(script.Parent.Kit.Scale)
local Space = require(script.Parent.Touch.Space)

local Dock = {}

-- Thứ tự từ trên xuống.
Dock.order = table.freeze({
	status = 10, -- điện thoại: dải giáp, máu, thể lực
	progress = 15, -- thanh thay đạn, cầm súng lên
	weaponInfo = 20, -- PC: tên súng, chế độ bắn, cấp đạn
	weapon = 30, -- thanh vũ khí
	quick = 40, -- PC: thanh dùng nhanh và ô balo
})

local stack: Frame? = nil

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

	local frame = Instance.new("Frame")
	frame.Name = "Stack"
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Size = UDim2.fromOffset(0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.XY
	frame.BackgroundTransparency = 1
	frame.Parent = gui
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Bottom
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, Hud.dock.gap)
	list.Parent = frame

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
	local parent = ensure()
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

-- Mép trên của cột tính từ đáy vùng an toàn (px ở UIScale 1), để đặt bảng chọn cấp đạn ngay trên.
function Dock.top(): number
	local frame = ensure()
	local gui = frame:FindFirstAncestorOfClass("ScreenGui") :: ScreenGui
	local uiScale = gui:FindFirstChildOfClass("UIScale")
	local scale = if uiScale then math.max(uiScale.Scale, 0.01) else 1
	return (gui.AbsoluteSize.Y - (frame.AbsolutePosition.Y - gui.AbsolutePosition.Y)) / scale
end

return Dock
