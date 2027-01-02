--!strict
-- Báo ngắn (hình theo bản vẽ GĐ1.6-3a mục 7, 4a khung 3, 5, 6, 8): khung trắng vàng bo 18, viền 3, vạch nhấn đỏ
-- bên trái, chữ 14. Dùng chung cho mọi luồng: Toast.show("khóa.chuỗi", { tham số }).
--   * PC (bản vẽ 3a mục 7, Tuán chọn lại 23/12): góc trên trái, các báo căn trái. Khung chat của Roblox nằm giữa
--     mép trên (UI/ChatSpace) nên không đè.
--   * Máy chỉ có cảm ứng (bản vẽ 9b): giữa mép trên, dưới khung chat.
--   * Cả hai đứng dưới mức đặt (Toast.setTop).
--   * Hiện Config/Hud.toast.show giây rồi mờ dần; tối đa Config/Hud.toast.max báo, báo cũ nhất đi trước.
--   * Cùng một chữ đang hiện thì chỉ hiện lại từ đầu, không chồng thêm báo.
--   * Chữ đi qua khóa chuỗi nên tự đổi khi người chơi đổi ngôn ngữ.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local ChatSpace = require(script.Parent.ChatSpace)
local InputMode = require(script.Parent.InputMode)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

type Entry = {
	root: CanvasGroup,
	id: string,
	token: number,
}

local Toast = {}

local holder: Frame? = nil
local entries: { Entry } = {}
local top = Hud.toast.top -- đỉnh chồng báo; căn cứ đẩy xuống dưới nhãn khu vực (Toast.setTop)
local leftEdge: number? = nil -- px màn hình: mép trái của chồng báo trên PC khi có cột che góc (Toast.setLeft)
local counter = 0
local uiScale: UIScale? = nil

-- Đỉnh chồng báo thật: dưới mức đặt (Toast.setTop) và dưới khung chat của Roblox (UI/ChatSpace).
local function effectiveTop(frame: Frame): number
	local gui = frame:FindFirstAncestorOfClass("ScreenGui")
	local scale = if uiScale then math.max(uiScale.Scale, 0.01) else 1
	local chat = if gui then ChatSpace.bottomIn(gui) / scale else 0
	if chat <= 0 then
		return top
	end
	return math.max(top, chat + Hud.toast.belowChat)
end

local function placeStack()
	local frame = holder
	if frame == nil then
		return
	end
	local list = frame:FindFirstChildOfClass("UIListLayout")
	if InputMode.touchOnly() then
		frame.AnchorPoint = Vector2.new(0.5, 0)
		frame.Position = UDim2.new(0.5, 0, 0, effectiveTop(frame))
		if list then
			list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		end
	else
		frame.AnchorPoint = Vector2.new(0, 0)
		-- Ở căn cứ mức đặt (Toast.setTop) nằm dưới nhãn khu, nên báo cũng không đè nhãn phòng góc trên trái.
		local left = leftEdge
		if left then
			local gui = frame:FindFirstAncestorOfClass("ScreenGui")
			local scale = if uiScale then math.max(uiScale.Scale, 0.01) else 1
			left = math.max(0, left - (if gui then gui.AbsolutePosition.X else 0)) / scale
		end
		frame.Position = UDim2.fromOffset(left or Hud.toast.left, top)
		if list then
			list.HorizontalAlignment = Enum.HorizontalAlignment.Left
		end
	end
end

local function ensureHolder(): Frame
	local existing = holder
	if existing and existing.Parent then
		return existing
	end
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "Toasts"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 90 -- trên mọi màn toàn cảnh (Xây dựng 64, cửa hàng 65, bàn chế 81); báo không chặn bấm
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- dưới thanh của Roblox; đặt sau IgnoreGuiInset
	local scale = Scale.attach(gui)
	uiScale = scale
	local frame = Instance.new("Frame")
	frame.Name = "Stack"
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, top)
	frame.Size = UDim2.fromOffset(0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.XY
	frame.Parent = gui
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Parent = frame
	gui.Parent = player:WaitForChild("PlayerGui")
	holder = frame
	placeStack()
	ChatSpace.onChanged(placeStack)
	InputMode.onChanged(placeStack)
	scale:GetPropertyChangedSignal("Scale"):Connect(placeStack)
	return frame
end

local function remove(entry: Entry)
	local index = table.find(entries, entry)
	if index then
		table.remove(entries, index)
	end
	entry.root:Destroy()
end

local function schedule(entry: Entry)
	counter += 1
	entry.token = counter
	local token = counter
	entry.root.GroupTransparency = 0
	task.delay(Hud.toast.show, function()
		if entry.token ~= token or entry.root.Parent == nil then
			return
		end
		local tween = TweenService:Create(entry.root, TweenInfo.new(Hud.toast.fade), { GroupTransparency = 1 })
		tween:Play()
		tween.Completed:Wait()
		if entry.token == token then
			remove(entry)
		end
	end)
end

local function build(parent: Frame, key: string, args: { [string]: any }?): CanvasGroup
	local size = Tokens.size
	local root = Instance.new("CanvasGroup")
	root.Name = "Toast"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(0, 0)
	root.AutomaticSize = Enum.AutomaticSize.XY
	counter += 1
	root.LayoutOrder = counter

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.fromOffset(0, 0)
	body.AutomaticSize = Enum.AutomaticSize.XY
	Panel.decorate(body, size.panelCorner)
	body.Parent = root
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, size.stroke + 8)
	padding.PaddingBottom = UDim.new(0, size.stroke + 8)
	padding.PaddingLeft = UDim.new(0, size.stroke + 12)
	padding.PaddingRight = UDim.new(0, size.stroke + 12)
	padding.Parent = body
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = body

	local accent = Instance.new("Frame")
	accent.Name = "Accent"
	accent.LayoutOrder = 1
	accent.Size = UDim2.fromOffset(4, 16)
	accent.BackgroundColor3 = Color3.fromHex(Tokens.color.accent)
	accent.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 2)
	corner.Parent = accent
	accent.Parent = body

	local label = Label.create({ name = "Message", style = "note", key = key, args = args, parent = body })
	label.instance.LayoutOrder = 2
	-- Chữ dài (tiếng Đức, tiếng Nga) xuống dòng thay vì tràn ra giữa màn hình.
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(520, math.huge)
	limit.Parent = label.instance
	label.instance.TextWrapped = true

	root.Parent = parent
	return root
end

-- Đặt đỉnh của chồng báo (px ở UIScale 1). Căn cứ (GĐ2.1): báo nằm ngay dưới nhãn khu vực.
function Toast.setTop(y: number)
	top = y
	placeStack()
end

-- Mép trái của chồng báo trên PC (px màn hình), để không đè cột bên trái của một màn toàn cảnh. nil: về chỗ thường.
function Toast.setLeft(x: number?)
	if leftEdge ~= x then
		leftEdge = x
		placeStack()
	end
end

-- Hiện một báo ngắn. `key` là khóa chuỗi (Localization/Strings), `args` là tham số có tên.
function Toast.show(key: string, args: { [string]: any }?)
	local id = Text.get(key, args)
	for _, entry in entries do
		if entry.id == id then
			schedule(entry)
			return
		end
	end
	local parent = ensureHolder()
	while #entries >= Hud.toast.max do
		remove(entries[1])
	end
	local entry: Entry = { root = build(parent, key, args), id = id, token = 0 }
	table.insert(entries, entry)
	schedule(entry)
end

return Toast
