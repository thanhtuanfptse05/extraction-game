--!strict
-- Thanh vũ khí góc dưới phải (bản vẽ GĐ1.6 bản 8, Tuán duyệt 22/12; số đo ở nguon/style.css `.wbar`, `.ws`):
-- khung kem như thanh dùng nhanh (viền 3, bo 16, đệm 6, cách 6), ba ô trắng cao 54: súng 1 và súng 2 rộng 124,
-- cận chiến rộng 54, số phím ở góc trên phải.
--   * Món đang cầm: hình đủ màu, viền màu nhấn 4 quanh ô.
--   * Món không cầm: hình xám mờ, số viên trong băng ở góc dưới trái.
--   * Ô chưa có vũ khí: hình mờ của món hợp ô.
-- Roblox không có bộ lọc xám cho ảnh, nên "xám mờ" là nhân màu tối và tăng độ trong (gần với bản vẽ, không y hệt).
-- Chưa có ảnh món thì hiện tên món (tạm, như ô đồ). Thanh không đọc dữ liệu game: nơi gọi đưa SlotView vào `set`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Tokens = require(script.Parent.Kit.Tokens)

export type SlotView = {
	image: string?, -- ảnh món (rbxassetid://...)
	nameKey: string?, -- tên món, hiện khi chưa có ảnh; nil là ô chưa có vũ khí
	ghost: string?, -- hình mờ khi ô chưa có vũ khí
	held: boolean,
	mag: number?, -- số viên trong băng của súng không cầm
	key: string?, -- chữ phím; nil = không có bàn phím
}

export type WeaponBar = {
	instance: Frame,
	set: (slots: { SlotView }) -> (),
	onPick: (callback: (index: number) -> ()) -> (),
}

local WeaponBar = {}

local SLOT_HEIGHT = 54
local WIDE = 124
local NARROW = 54
local CORNER = 12
local BAR_CORNER = 16
local BAR_PADDING = 6
local BAR_LIP = 4
local RING = 4

local WHITE = Color3.new(1, 1, 1)
local OUTLINE = Color3.fromHex(Tokens.color.outline)
local ACCENT = Color3.fromHex(Tokens.color.accent)
local KEY_IDLE = Color3.fromHex("#B4BAC6")
local MAG_COLOR = Color3.fromHex("#8B919E")
local IDLE_TINT = Color3.fromRGB(140, 140, 140)
local IDLE_TRANSPARENCY = 0.55
local GHOST_TRANSPARENCY = 0.84

WeaponBar.lip = BAR_LIP

type Slot = {
	button: TextButton,
	ring: Frame,
	icon: ImageLabel,
	name: Label.Label,
	key: Label.Label,
	mag: Label.Label,
}

local function makeSlot(parent: Instance, index: number, width: number): Slot
	-- Ô giữ chỗ trong hàng; viền màu nhấn là khối to hơn nằm sau mặt ô, để không đẩy các ô bên cạnh.
	local holder = Instance.new("Frame")
	holder.Name = `Slot{index}`
	holder.LayoutOrder = index
	holder.Size = UDim2.fromOffset(width, SLOT_HEIGHT)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local ring = Instance.new("Frame")
	ring.Name = "HeldRing"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.new(1, RING * 2, 1, RING * 2)
	ring.BackgroundColor3 = ACCENT
	ring.BorderSizePixel = 0
	ring.Visible = false
	local ringCorner = Instance.new("UICorner")
	ringCorner.CornerRadius = UDim.new(0, CORNER + RING)
	ringCorner.Parent = ring
	ring.Parent = holder

	local button = Instance.new("TextButton")
	button.Name = "Face"
	button.Text = ""
	button.AutoButtonColor = false
	button.Selectable = false
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundColor3 = WHITE
	button.BorderSizePixel = 0
	button.ZIndex = 2
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, CORNER)
	corner.Parent = button
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Color = OUTLINE
	stroke.Thickness = Tokens.size.stroke
	stroke.Parent = button
	button.Parent = holder

	local wide = width > NARROW
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = if wide then UDim2.fromOffset(100, 40) else UDim2.fromOffset(44, 44)
	icon.BackgroundTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.ZIndex = 3
	icon.Visible = false
	icon.Parent = button

	-- Tên món khi chưa có ảnh: xuống dòng trong bề rộng ô, không cắt chữ.
	local name = Label.create({
		name = "Name",
		style = "tiny",
		wrap = true,
		xAlign = Enum.TextXAlignment.Center,
		color = Color3.fromHex(Tokens.color.frameTextDim),
		parent = button,
	})
	name.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	name.instance.Position = UDim2.fromScale(0.5, 0.5)
	name.instance.AutomaticSize = Enum.AutomaticSize.Y
	name.instance.Size = UDim2.fromOffset(width - 16, 0)
	name.instance.ZIndex = 3
	name.instance.Visible = false

	local key = Label.create({ name = "Key", style = "tiny", bold = true, color = KEY_IDLE, parent = button })
	key.instance.AnchorPoint = Vector2.new(1, 0)
	key.instance.Position = UDim2.new(1, -6, 0, 4)
	key.instance.ZIndex = 4

	local mag = Label.create({ name = "Mag", style = "tiny", bold = true, color = MAG_COLOR, parent = button })
	mag.instance.AnchorPoint = Vector2.new(0, 1)
	mag.instance.Position = UDim2.new(0, 6, 1, -4)
	mag.instance.ZIndex = 4
	mag.instance.Visible = false

	return { button = button, ring = ring, icon = icon, name = name, key = key, mag = mag }
end

function WeaponBar.create(parent: Instance): WeaponBar
	local bar = Instance.new("Frame")
	bar.Name = "WeaponBar"
	bar.Size = UDim2.fromOffset(0, 0)
	bar.AutomaticSize = Enum.AutomaticSize.XY
	bar.BackgroundTransparency = 1
	bar.Parent = parent
	Panel.lip(bar, BAR_CORNER, BAR_LIP)
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.fromOffset(0, 0)
	face.AutomaticSize = Enum.AutomaticSize.XY
	face.ZIndex = 1
	Panel.decorate(face, BAR_CORNER)
	face.Parent = bar
	local padding = Instance.new("UIPadding")
	local inset = UDim.new(0, Tokens.size.stroke + BAR_PADDING)
	padding.PaddingLeft = inset
	padding.PaddingRight = inset
	padding.PaddingTop = inset
	padding.PaddingBottom = inset
	padding.Parent = face
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, Tokens.size.cellGap)
	layout.Parent = face

	local pick: ((index: number) -> ())? = nil
	local slots: { Slot } = {}
	for index, width in { WIDE, WIDE, NARROW } do
		local slot = makeSlot(face, index, width)
		slot.button.Activated:Connect(function()
			if pick then
				pick(index)
			end
		end)
		slots[index] = slot
	end

	local function set(views: { SlotView })
		for index, slot in slots do
			local view: SlotView = views[index] or { held = false }
			local has = view.nameKey ~= nil
			local image = if has then view.image else view.ghost
			slot.ring.Visible = view.held
			slot.icon.Visible = image ~= nil
			slot.icon.Image = image or ""
			if has and view.held then
				slot.icon.ImageColor3 = WHITE
				slot.icon.ImageTransparency = 0
			elseif has then
				slot.icon.ImageColor3 = IDLE_TINT
				slot.icon.ImageTransparency = IDLE_TRANSPARENCY
			else
				slot.icon.ImageColor3 = Color3.new(0, 0, 0)
				slot.icon.ImageTransparency = GHOST_TRANSPARENCY
			end
			slot.name.instance.Visible = has and view.image == nil
			if has and view.image == nil then
				slot.name.setKey(view.nameKey)
				slot.name.setTransparency(if view.held then 0 else 0.45)
			end
			slot.key.instance.Visible = view.key ~= nil
			if view.key then
				slot.key.setValue(view.key)
				slot.key.setColor(if view.held then Color3.fromHex(Tokens.color.frameText) else KEY_IDLE)
			end
			local showMag = has and not view.held and view.mag ~= nil
			slot.mag.instance.Visible = showMag
			if showMag then
				slot.mag.setValue(Text.number(view.mag :: number))
			end
		end
	end

	return {
		instance = bar,
		set = set,
		onPick = function(callback: (index: number) -> ())
			pick = callback
		end,
	}
end

return WeaponBar
