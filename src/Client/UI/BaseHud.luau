--!strict
-- Nhãn khu vực ở căn cứ (bản vẽ GĐ2.6 bảng 4a chú thích 1, đề xuất 7 đã duyệt). PC: góc trên trái như bản vẽ 4a
-- (cụm trạng thái đã xuống góc dưới trái theo D-099, lượt chụp PC 23/12). Máy cảm ứng: giữa mép trên, dưới khung
-- chat (góc trên trái có nút balo, bản vẽ GĐ1.6-9d). Cùng kiểu báo ngắn
-- (khung trắng vàng, vạch nhấn đỏ), chữ đậm "Căn cứ" rồi tên khu chữ nhạt. Ngoài các khu (trên lối đi) chỉ còn
-- chữ đậm. Khu tập bắn ghi "Khu tập bắn" và "Bắn bia không tốn đạn" (bảng 4b ô 4). Báo ngắn nằm ngay dưới nhãn.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Label = require(script.Parent.Kit.Label)
local ChatSpace = require(script.Parent.ChatSpace)
local InputMode = require(script.Parent.InputMode)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

local TOP = 16

export type Hud = {
	gui: ScreenGui,
	-- Chữ đậm và chữ nhạt (khóa chuỗi); `noteKey` nil thì chỉ có chữ đậm.
	set: (titleKey: string, noteKey: string?) -> (),
	setVisible: (boolean) -> (),
	-- Mép dưới của nhãn (px ở UIScale 1), để đặt báo ngắn ngay dưới.
	bottom: () -> number,
	onResized: (() -> ()) -> (),
}

local BaseHud = {}

function BaseHud.create(): Hud
	local size = Tokens.size
	local gui = Instance.new("ScreenGui")
	gui.Name = "BaseHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	-- Vùng an toàn cạnh các nút của Roblox (chạy thử 22/12: chip bị nút menu che, cộng GuiInset vẫn không đủ).
	-- Đặt sau IgnoreGuiInset vì IgnoreGuiInset đổi luôn ScreenInsets.
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10
	local uiScale = Scale.attach(gui)

	local body = Instance.new("Frame")
	body.Name = "Zone"
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.new(0.5, 0, 0, TOP)
	body.Size = UDim2.fromOffset(0, 0)
	body.AutomaticSize = Enum.AutomaticSize.XY
	Panel.decorate(body, size.panelCorner)
	body.Parent = gui
	-- Cảm ứng: nhãn đứng dưới khung chat của Roblox khi khung đang có (khung chat giữa mép trên, UI/ChatSpace).
	local function placeBody()
		if not InputMode.touchOnly() then
			body.AnchorPoint = Vector2.new(0, 0)
			body.Position = UDim2.fromOffset(Hud.toast.left, TOP)
			return
		end
		local chat = ChatSpace.bottomIn(gui) / math.max(uiScale.Scale, 0.01)
		local y = if chat > 0 then math.max(TOP, chat + Hud.toast.belowChat) else TOP
		body.AnchorPoint = Vector2.new(0.5, 0)
		body.Position = UDim2.new(0.5, 0, 0, y)
	end
	placeBody()
	ChatSpace.onChanged(placeBody)
	InputMode.onChanged(placeBody)
	uiScale:GetPropertyChangedSignal("Scale"):Connect(placeBody)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, size.stroke + 8)
	padding.PaddingBottom = UDim.new(0, size.stroke + 8)
	padding.PaddingLeft = UDim.new(0, size.stroke + 12)
	padding.PaddingRight = UDim.new(0, size.stroke + 14)
	padding.Parent = body
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 10)
	list.Parent = body

	local accent = Instance.new("Frame")
	accent.Name = "Accent"
	accent.LayoutOrder = 1
	accent.Size = UDim2.fromOffset(4, 18)
	accent.BackgroundColor3 = Color3.fromHex(Tokens.color.accent)
	accent.BorderSizePixel = 0
	accent.Parent = body
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 2)
	corner.Parent = accent

	local title = Label.create({
		name = "Title",
		style = "note",
		bold = true,
		color = Color3.fromHex(Tokens.color.frameText),
		parent = body,
	})
	title.instance.LayoutOrder = 2
	local note = Label.create({
		name = "Note",
		style = "small",
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = body,
	})
	note.instance.LayoutOrder = 3
	-- Tên khu dài (tiếng Đức, tiếng Nga) xuống dòng thay vì kéo dài nhãn ra giữa màn hình.
	for _, label in { title, note } do
		local limit = Instance.new("UISizeConstraint")
		limit.MaxSize = Vector2.new(320, math.huge)
		limit.Parent = label.instance
		label.instance.TextWrapped = true
	end

	gui.Parent = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	return {
		gui = gui,
		set = function(titleKey: string, noteKey: string?)
			title.setKey(titleKey)
			note.setKey(noteKey)
			note.instance.Visible = noteKey ~= nil
		end,
		setVisible = function(visible: boolean)
			body.Visible = visible
		end,
		bottom = function(): number
			-- Đáy nhãn tính từ mép trên vùng an toàn (báo ngắn dùng cùng vùng an toàn), đổi sang điểm ảnh trước UIScale.
			local scale = math.max(uiScale.Scale, 0.01)
			local y = body.AbsolutePosition.Y - gui.AbsolutePosition.Y + body.AbsoluteSize.Y
			return y / scale
		end,
		onResized = function(callback: () -> ())
			body:GetPropertyChangedSignal("AbsoluteSize"):Connect(callback)
			body:GetPropertyChangedSignal("AbsolutePosition"):Connect(callback)
			uiScale:GetPropertyChangedSignal("Scale"):Connect(callback)
		end,
	}
end

return BaseHud
