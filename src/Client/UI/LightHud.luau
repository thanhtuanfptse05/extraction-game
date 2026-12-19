--!strict
-- Chỉ báo đèn theo bộ khung mẫu C và bản vẽ GĐ1.6 bản 3 (docs/design/GD1/GD1.6-3a-hud-pc.png mục 5,
-- GD1.6-3b-hud-trang-thai.png mục 4, GD1.6-3c-hud-dien-thoai-en.png).
--   * Loại đèn đang dùng (đèn pin trên tay hoặc mũ có đèn), bật hay tắt, thanh độ bền, phím bật tắt.
--   * Bật: ô icon vàng nhạt có quầng sáng, để thấy ngay mình đang lộ vị trí. Dưới 20% thanh cam; hết thì thanh đỏ,
--     chữ "Hết".
--   * Không cầm đèn pin, không đội mũ có đèn thì ẩn.
--   * PC: góc dưới phải, ngay trên ô vũ khí. Ô vũ khí (UI/CombatHud của luồng giáp) cao thấp theo món đang cầm, nên
--     đọc mép trên của nó ở thuộc tính "WeaponTop" của ScreenGui "CombatHud" (offset tính từ đáy, cùng thang UIScale).
--     Máy cảm ứng: góc trên phải, cạnh bản đồ nhỏ; không có ô phím.
-- Chữ đi qua khóa chuỗi; icon là hình, không có chữ.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config.Light)
local Light = require(ReplicatedStorage.Shared.Util.Light)
local Bar = require(script.Parent.Kit.Bar)
local Label = require(script.Parent.Kit.Label)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)

export type View = {
	where: "hand" | "head",
	on: boolean,
	fraction: number, -- độ bền còn lại 0..1
	key: string?, -- chữ trên ô phím; nil khi máy không có bàn phím
}

export type Hud = {
	gui: ScreenGui,
	set: (View?) -> (),
}

local LightHud = {}

local OUTLINE = Color3.fromHex(Tokens.color.outline)
local WHITE = Color3.fromHex(Tokens.color.white)
local ICON_ON = Color3.fromHex("#FFF3B0")
local GLOW = Color3.fromHex("#FFE278")
local BAR_OK = Color3.fromHex("#FFD23C")
local BAR_LOW = Color3.fromHex("#FF9A3C")
local BAR_EMPTY = Color3.fromHex("#FF4D4D")
local KEY_TEXT = Color3.fromHex("#111111")

local ICON = 30
local BAR_WIDTH = 64
local WEAPON_GUI = "CombatHud"
local WEAPON_TOP = "WeaponTop"
local WEAPON_GAP = 10 -- khoảng cách tới mép trên ô vũ khí
local FALLBACK_BOTTOM = 178 -- chưa có ô vũ khí: chỗ của bản vẽ 3a

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent: Instance, thickness: number)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = OUTLINE
	s.Thickness = thickness
	s.Parent = parent
end

local function glyphFor(icon: Light.Icon, parent: Instance): GuiObject
	local glyph: GuiObject
	if icon.asset then
		local picture = Instance.new("ImageLabel")
		picture.Image = icon.asset
		picture.BackgroundTransparency = 1
		glyph = picture
	else
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Text = icon.glyph -- i18n-ignore: icon emoji tạm, không phải chữ
		label.TextScaled = true
		label.Font = Enum.Font.SourceSans
		glyph = label
	end
	glyph.AnchorPoint = Vector2.new(0.5, 0.5)
	glyph.Position = UDim2.fromScale(0.5, 0.5)
	glyph.Size = UDim2.fromOffset(22, 22)
	glyph.ZIndex = 3
	glyph.Visible = false
	glyph.Parent = parent
	return glyph
end

function LightHud.create(parent: Instance): Hud
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	local gui = Instance.new("ScreenGui")
	gui.Name = "LightHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10
	Scale.attach(gui)

	-- Khung: nền đen mờ, viền 3, bo 14 (bản vẽ .light).
	local box = Instance.new("Frame")
	box.Name = "Light"
	box.AutomaticSize = Enum.AutomaticSize.XY
	box.Size = UDim2.fromOffset(0, 0)
	box.BackgroundColor3 = Color3.new(0, 0, 0)
	box.BackgroundTransparency = 0.65
	box.BorderSizePixel = 0
	box.Visible = false
	if touch then
		box.AnchorPoint = Vector2.new(1, 0)
		box.Position = UDim2.new(1, -164, 0, 52)
	else
		box.AnchorPoint = Vector2.new(1, 1)
		box.Position = UDim2.new(1, -16, 1, -FALLBACK_BOTTOM)
	end
	corner(box, 14)
	stroke(box, 3)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 6)
	padding.PaddingRight = UDim.new(0, 10)
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.Parent = box
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 8)
	list.Parent = box
	box.Parent = gui

	-- Ô icon trắng 30, viền 2, bo 8; bật thì nền vàng nhạt và quầng sáng phía sau.
	local slot = Instance.new("Frame")
	slot.Name = "Icon"
	slot.LayoutOrder = 1
	slot.Size = UDim2.fromOffset(ICON, ICON)
	slot.BackgroundTransparency = 1
	slot.Parent = box
	local glow = Instance.new("Frame")
	glow.Name = "Glow"
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	glow.Size = UDim2.fromOffset(ICON + 14, ICON + 14)
	glow.BackgroundColor3 = GLOW
	glow.BackgroundTransparency = 0.55
	glow.BorderSizePixel = 0
	glow.Visible = false
	glow.ZIndex = 1
	corner(glow, 14)
	glow.Parent = slot
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.fromScale(1, 1)
	face.BackgroundColor3 = WHITE
	face.BorderSizePixel = 0
	face.ZIndex = 2
	corner(face, 8)
	stroke(face, 2)
	face.Parent = slot
	local glyphs: { [string]: GuiObject } = {
		hand = glyphFor(Config.icons.hand, face),
		head = glyphFor(Config.icons.head, face),
	}

	local bar = Bar.create({ name = "Durability", color = BAR_OK, width = BAR_WIDTH, height = 12, layoutOrder = 2 })
	bar.instance.Parent = box

	local state = Label.create({
		name = "State",
		style = "small",
		bold = true,
		outline = true,
		color = WHITE,
		key = "hud.light_off",
		parent = box,
	})
	state.instance.LayoutOrder = 3
	local minWidth = Instance.new("UISizeConstraint")
	minWidth.MinSize = Vector2.new(30, 0)
	minWidth.Parent = state.instance

	-- Ô phím (bản vẽ .kc.sm): nền trắng, viền 2, bo 5, chữ đen.
	local chip = Instance.new("Frame")
	chip.Name = "Key"
	chip.LayoutOrder = 4
	chip.Size = UDim2.fromOffset(22, 22)
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.BackgroundColor3 = WHITE
	chip.BorderSizePixel = 0
	chip.Visible = false
	corner(chip, 5)
	stroke(chip, 2)
	local chipPadding = Instance.new("UIPadding")
	chipPadding.PaddingLeft = UDim.new(0, 6)
	chipPadding.PaddingRight = UDim.new(0, 6)
	chipPadding.Parent = chip
	local chipSize = Instance.new("UISizeConstraint")
	chipSize.MinSize = Vector2.new(22, 22)
	chipSize.Parent = chip
	local keyLabel = Label.create({ name = "Key", style = "tiny", bold = true, color = KEY_TEXT, parent = chip })
	keyLabel.instance.AnchorPoint = Vector2.new(0, 0.5)
	keyLabel.instance.Position = UDim2.fromScale(0, 0.5)
	chip.Parent = box

	local shown: View? = nil

	local function set(view: View?)
		shown = view
		box.Visible = view ~= nil
		if view == nil then
			return
		end
		for where, glyph in glyphs do
			glyph.Visible = where == view.where
		end
		local level = Light.level(view.fraction, Config.lowFraction)
		glow.Visible = view.on
		face.BackgroundColor3 = if view.on then ICON_ON else WHITE
		bar.set(view.fraction)
		bar.setColor(if level == "empty" then BAR_EMPTY elseif level == "low" then BAR_LOW else BAR_OK)
		state.setKey(if view.on then "hud.light_on" elseif level == "empty" then "hud.light_empty" else "hud.light_off")
		chip.Visible = view.key ~= nil and not touch
		if view.key then
			keyLabel.setValue(view.key)
		end
	end

	-- PC: đi theo mép trên ô vũ khí.
	if not touch then
		local watching: RBXScriptConnection? = nil
		local function follow(child: Instance)
			if child.Name ~= WEAPON_GUI or not child:IsA("ScreenGui") then
				return
			end
			if watching then
				watching:Disconnect()
			end
			local function place()
				local top = child:GetAttribute(WEAPON_TOP)
				local bottom = if type(top) == "number" then top + WEAPON_GAP else FALLBACK_BOTTOM
				box.Position = UDim2.new(1, -16, 1, -bottom)
			end
			watching = child:GetAttributeChangedSignal(WEAPON_TOP):Connect(place)
			place()
		end
		parent.ChildAdded:Connect(follow)
		local existing = parent:FindFirstChild(WEAPON_GUI)
		if existing then
			follow(existing)
		end
	end

	set(shown)
	gui.Parent = parent
	return { gui = gui, set = set }
end

return LightHud
