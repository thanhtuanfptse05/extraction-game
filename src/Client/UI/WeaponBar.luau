--!strict
-- Thanh vũ khí (hình ô theo bản vẽ GĐ1.6 bản 8): khung kem như thanh dùng nhanh, ba ô trắng: súng 1, súng 2, cận
-- chiến.
--   * PC (bản vẽ GĐ1.6-3a, 8; Tuán chọn lại 23/12): góc dưới phải, rộng Config/Hud.weaponBar.width, ô cao 54, viền
--     khung 3, đệm 6; hai ô súng chia đều, ô dao rộng 54; số phím ở góc trên phải. Số đạn, cấp đạn, chế độ bắn nằm
--     ở dòng thông tin phía trên thanh (UI/CombatHud), không nằm trong ô.
--   * Điện thoại (bản vẽ 9b, nguồn nguon/ban-9-hud-hai-ben.html `strip`): rộng Config/Hud.dock.phoneWidth, ô cao 36,
--     viền khung 2, đệm 4; ô súng đang cầm giãn hết chỗ còn lại, ô súng kia 72, ô dao 44; không có số phím. Vùng
--     chạm mỗi ô ít nhất 44. Ô súng đang cầm chứa luôn ô cấp đạn, số viên trong băng / số mang theo (băng dưới
--     ngưỡng thì đỏ nhạt) và nút chế độ bắn (chạm để đổi).
--   * Món đang cầm: hình đủ màu, viền màu nhấn. Ô không cầm: hình xám mờ, số viên trong băng (PC góc dưới trái,
--     điện thoại bên phải). Ô chưa có vũ khí: hình mờ của món hợp ô.
-- Roblox không có bộ lọc xám cho ảnh, nên "xám mờ" là nhân màu tối và tăng độ trong (gần với bản vẽ, không y hệt).
-- Chưa có ảnh món thì hiện tên món (tạm, như ô đồ). Thanh không đọc dữ liệu game: nơi gọi đưa SlotView vào `set`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Art = require(script.Parent.DevCollectibleIcons)
local Tokens = require(script.Parent.Kit.Tokens)
local WeaponGlyphs = require(script.Parent.WeaponGlyphs)

export type SlotView = {
	image: string?, -- ảnh món (rbxassetid://...)
	nameKey: string?, -- tên món, hiện khi chưa có ảnh; nil là ô chưa có vũ khí
	ghost: string?, -- hình mờ khi ô chưa có vũ khí
	held: boolean,
	mag: number?, -- số viên trong băng (súng)
	key: string?, -- chữ phím; nil = không có bàn phím
	-- Chỉ cho ô súng đang cầm:
	tier: number?, -- cấp đạn trong băng (hoặc cấp sẽ nạp khi băng rỗng)
	reserve: number?, -- số viên mang theo của cấp sẽ nạp
	infinite: boolean?, -- khu tập bắn: số mang theo ghi ∞
	magColor: Color3?, -- màu số trong băng (đỏ khi hết, đỏ nhạt khi thấp)
	fireMode: string?, -- "semi" | "burst" | "auto"
	modeSwitch: boolean?, -- khẩu có hơn một chế độ (điện thoại: hiện nút đổi)
	faded: boolean?, -- đang thay đạn: số mờ đi
}

export type WeaponBar = {
	instance: Frame,
	set: (slots: { SlotView }) -> (),
	onPick: (callback: (index: number) -> ()) -> (),
	onMode: (callback: () -> ()) -> (), -- chạm nút chế độ bắn (điện thoại)
}

export type Look = {
	slotHeight: number,
	stroke: number, -- viền khung
	padding: number, -- đệm trong khung
	gap: number, -- khoảng giữa hai ô
	corner: number, -- bo ô
	ring: number, -- viền màu nhấn của ô đang cầm
	knife: number, -- rộng ô dao
	other: number?, -- điện thoại: rộng ô súng không cầm
	keys: boolean,
	ammoInSlot: boolean, -- số đạn, cấp đạn, chế độ bắn nằm trong ô súng đang cầm
	icon: Vector2, -- khung hình súng
	magSize: number, -- cỡ số trong băng của ô đang cầm
	reserveSize: number,
	idleMagSize: number,
	tierSize: number,
}

local WeaponBar = {}

local BAR_CORNER = 16
local BAR_LIP = 4
local MIN_TOUCH = 44

WeaponBar.lip = BAR_LIP

WeaponBar.looks = {
	pc = {
		slotHeight = 54,
		stroke = Tokens.size.stroke,
		padding = 6,
		gap = 6,
		corner = 12,
		ring = 4,
		knife = 54,
		keys = true,
		ammoInSlot = false,
		icon = Vector2.new(92, 40),
		magSize = 26,
		reserveSize = 15,
		idleMagSize = 15,
		tierSize = 20,
	} :: Look,
	phone = {
		slotHeight = 36,
		stroke = 2,
		padding = 4,
		gap = 4,
		corner = 9,
		ring = 3,
		knife = 44,
		other = 72,
		keys = false,
		ammoInSlot = true,
		icon = Vector2.new(62, 26),
		magSize = 21,
		reserveSize = 13,
		idleMagSize = 12,
		tierSize = 16,
	} :: Look,
}

local WHITE = Color3.new(1, 1, 1)
local OUTLINE = Color3.fromHex(Tokens.color.outline)
local ACCENT = Color3.fromHex(Tokens.color.accent)
local TEXT = Color3.fromHex(Tokens.color.frameText)
local KEY_IDLE = Color3.fromHex("#B4BAC6")
local MAG_COLOR = Color3.fromHex("#8B919E")
local DIM = Color3.fromHex(Tokens.color.frameTextDim)
local MODE_GREY = Color3.fromHex("#7A808C")
local MODE_BUTTON = Color3.fromHex("#3C4250")
local IDLE_TINT = Color3.fromRGB(224, 224, 224)
local IDLE_TRANSPARENCY = 0.18
local GHOST_TRANSPARENCY = 0.84

type Slot = {
	holder: Frame,
	button: TextButton,
	ring: Frame,
	icon: ImageLabel,
	name: Label.Label,
	key: Label.Label,
	idleMag: Label.Label,
	ammo: Frame,
	tier: WeaponGlyphs.Badge,
	mag: Label.Label,
	reserve: Label.Label,
	modes: { [string]: Frame },
	modeHolder: Frame,
	taps: { GuiButton }, -- chạm vào đây là chọn ô
	modeTaps: { GuiButton }, -- chạm vào đây là đổi chế độ bắn (điện thoại)
}

local function label(name: string, size: number, color: Color3, parent: Instance): Label.Label
	local made = Label.create({ name = name, style = "number", color = color, parent = parent })
	made.instance.TextSize = size
	return made
end

local function makeSlot(parent: Instance, index: number, look: Look, knife: boolean): Slot
	local holder = Instance.new("Frame")
	holder.Name = `Slot{index}`
	holder.LayoutOrder = index
	holder.Size = UDim2.fromOffset(look.knife, look.slotHeight)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	-- Viền màu nhấn là khối to hơn nằm sau mặt ô, để không đẩy các ô bên cạnh.
	local ring = Instance.new("Frame")
	ring.Name = "HeldRing"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.new(1, look.ring * 2, 1, look.ring * 2)
	ring.BackgroundColor3 = ACCENT
	ring.BorderSizePixel = 0
	ring.Visible = false
	local ringCorner = Instance.new("UICorner")
	ringCorner.CornerRadius = UDim.new(0, look.corner + look.ring)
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
	corner.CornerRadius = UDim.new(0, look.corner)
	corner.Parent = button
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Color = OUTLINE
	stroke.Thickness = look.stroke
	stroke.Parent = button
	button.Parent = holder
	local taps: { GuiButton } = { button }
	-- Ô thấp hơn 44 trên điện thoại: vùng chạm cao hơn hình vẽ.
	if look.slotHeight < MIN_TOUCH then
		local touchArea = Instance.new("TextButton")
		touchArea.Name = "TouchArea"
		touchArea.Text = ""
		touchArea.BackgroundTransparency = 1
		touchArea.AnchorPoint = Vector2.new(0.5, 0.5)
		touchArea.Position = UDim2.fromScale(0.5, 0.5)
		touchArea.Size = UDim2.new(1, 0, 0, MIN_TOUCH)
		touchArea.ZIndex = 1
		touchArea.Selectable = false
		touchArea.Parent = holder
		table.insert(taps, touchArea)
	end

	-- Hình món: dao ở giữa ô; súng ở giữa ô (PC) hoặc sát mép trái, chừa bên phải cho số đạn (điện thoại).
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.BackgroundTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.ZIndex = 3
	icon.Visible = false
	if not knife and not look.ammoInSlot then
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = UDim2.fromOffset(look.icon.X, look.icon.Y)
	elseif knife then
		local side = math.min(look.knife - 10, look.slotHeight - 10)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = UDim2.fromOffset(side, side)
	else
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, look.padding + 2, 0.5, 0)
		icon.Size = UDim2.fromOffset(look.icon.X, look.icon.Y)
	end
	icon.Parent = button

	-- Tên món khi chưa có ảnh: xuống dòng trong bề rộng ô, không cắt chữ.
	local name = Label.create({
		name = "Name",
		style = "tiny",
		wrap = true,
		xAlign = Enum.TextXAlignment.Left,
		color = DIM,
		parent = button,
	})
	name.instance.AnchorPoint = Vector2.new(0, 0.5)
	name.instance.Position = UDim2.new(0, look.padding + 2, 0.5, 0)
	name.instance.AutomaticSize = Enum.AutomaticSize.Y
	name.instance.Size = UDim2.fromOffset(look.icon.X, 0)
	name.instance.ZIndex = 3
	name.instance.Visible = false

	local key = Label.create({ name = "Key", style = "tiny", bold = true, color = KEY_IDLE, parent = button })
	key.instance.AnchorPoint = Vector2.new(1, 0)
	key.instance.Position = UDim2.new(1, -5, 0, 3)
	key.instance.ZIndex = 4

	local idleMag = label("Mag", look.idleMagSize, MAG_COLOR, button)
	if look.ammoInSlot then
		idleMag.instance.AnchorPoint = Vector2.new(1, 0.5)
		idleMag.instance.Position = UDim2.new(1, -(look.padding + 4), 0.5, 0)
	else
		idleMag.instance.AnchorPoint = Vector2.new(0, 1)
		idleMag.instance.Position = UDim2.new(0, look.padding, 1, -2)
	end
	idleMag.instance.ZIndex = 4
	idleMag.instance.Visible = false

	-- Ô súng đang cầm: [cấp đạn][băng / mang theo] rồi hình chế độ (PC, dòng dưới) hoặc nút chế độ (điện thoại).
	local ammo = Instance.new("Frame")
	ammo.Name = "Ammo"
	ammo.BackgroundTransparency = 1
	ammo.AnchorPoint = Vector2.new(1, 0.5)
	ammo.Position = UDim2.new(1, -(if look.keys then 12 else 4), 0.5, 0)
	ammo.Size = UDim2.fromOffset(0, 0)
	ammo.AutomaticSize = Enum.AutomaticSize.XY
	ammo.ZIndex = 4
	ammo.Visible = false
	ammo.Parent = button
	local ammoList = Instance.new("UIListLayout")
	ammoList.FillDirection = if look.keys then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
	ammoList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	ammoList.VerticalAlignment = Enum.VerticalAlignment.Center
	ammoList.SortOrder = Enum.SortOrder.LayoutOrder
	ammoList.Padding = UDim.new(0, if look.keys then 3 else 5)
	ammoList.Parent = ammo

	local row = Instance.new("Frame")
	row.Name = "Row"
	row.LayoutOrder = 1
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromOffset(0, 0)
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Parent = ammo
	local rowList = Instance.new("UIListLayout")
	rowList.FillDirection = Enum.FillDirection.Horizontal
	rowList.VerticalAlignment = Enum.VerticalAlignment.Center
	rowList.SortOrder = Enum.SortOrder.LayoutOrder
	rowList.Padding = UDim.new(0, 5)
	rowList.Parent = row
	local tier = WeaponGlyphs.badge("Tier", look.tierSize, row)
	tier.instance.LayoutOrder = 1
	local numbers = Instance.new("Frame")
	numbers.Name = "Numbers"
	numbers.LayoutOrder = 2
	numbers.BackgroundTransparency = 1
	numbers.Size = UDim2.fromOffset(0, 0)
	numbers.AutomaticSize = Enum.AutomaticSize.XY
	numbers.Parent = row
	local numberList = Instance.new("UIListLayout")
	numberList.FillDirection = Enum.FillDirection.Horizontal
	numberList.VerticalAlignment = Enum.VerticalAlignment.Bottom
	numberList.SortOrder = Enum.SortOrder.LayoutOrder
	numberList.Padding = UDim.new(0, 3)
	numberList.Parent = numbers
	local mag = label("Mag", look.magSize, TEXT, numbers)
	mag.instance.LayoutOrder = 1
	local reserveHolder = Instance.new("Frame")
	reserveHolder.Name = "ReserveHolder"
	reserveHolder.LayoutOrder = 2
	reserveHolder.BackgroundTransparency = 1
	reserveHolder.Size = UDim2.fromOffset(0, 0)
	reserveHolder.AutomaticSize = Enum.AutomaticSize.XY
	reserveHolder.Parent = numbers
	local reservePadding = Instance.new("UIPadding")
	reservePadding.PaddingBottom = UDim.new(0, math.floor((look.magSize - look.reserveSize) * 0.3))
	reservePadding.Parent = reserveHolder
	local reserve = label("Reserve", look.reserveSize, DIM, reserveHolder)

	local modeHolder = Instance.new("Frame")
	modeHolder.Name = "FireMode"
	modeHolder.LayoutOrder = 2
	modeHolder.BackgroundTransparency = 1
	modeHolder.Size = UDim2.fromOffset(26, 14)
	modeHolder.Parent = ammo
	local modeButton: TextButton? = nil
	local modeTaps: { GuiButton } = {}
	if not look.keys then
		-- Nút chế độ bắn trên điện thoại: chip tối trong ô, vùng chạm 44 dù hình nhỏ hơn.
		local chip = Instance.new("TextButton")
		chip.Name = "ModeButton"
		chip.Text = ""
		chip.AutoButtonColor = false
		chip.Selectable = false
		chip.BackgroundColor3 = MODE_BUTTON
		chip.Size = UDim2.fromOffset(38, look.slotHeight - 10)
		chip.ZIndex = 5
		local chipCorner = Instance.new("UICorner")
		chipCorner.CornerRadius = UDim.new(0, 7)
		chipCorner.Parent = chip
		chip.Parent = modeHolder
		modeHolder.Size = chip.Size
		local area = Instance.new("TextButton")
		area.Name = "TouchArea"
		area.Text = ""
		area.BackgroundTransparency = 1
		area.AnchorPoint = Vector2.new(0.5, 0.5)
		area.Position = UDim2.fromScale(0.5, 0.5)
		area.Size = UDim2.fromOffset(MIN_TOUCH, MIN_TOUCH)
		area.ZIndex = 6
		area.Selectable = false
		area.Parent = chip
		modeTaps = { chip, area }
		modeButton = chip
	end
	local modes: { [string]: Frame } = {}
	for _, mode in { "semi", "burst", "auto" } do
		local glyph = WeaponGlyphs.fireMode(modeButton or modeHolder, mode, if look.keys then MODE_GREY else WHITE)
		glyph.AnchorPoint = Vector2.new(0.5, 0.5)
		glyph.Position = UDim2.fromScale(0.5, 0.5)
		glyph.ZIndex = 6
		glyph.Visible = false
		modes[mode] = glyph
	end

	if look.ammoInSlot and not knife then
		-- The displayed ammo row can change width after translation, reloading or switching mode.
		local function fitHeld()
			if not ammo.Visible or button.AbsoluteSize.X <= 0 then
				return
			end
			local scale = button.AbsoluteSize.Y / look.slotHeight
			if scale <= 0 then
				return
			end
			local room = (button.AbsoluteSize.X - ammo.AbsoluteSize.X) / scale - look.padding - 10
			icon.Size = UDim2.fromOffset(math.clamp(math.floor(room), 1, look.icon.X), look.icon.Y)
		end
		ammo:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHeld)
		button:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHeld)
		ammo:GetPropertyChangedSignal("Visible"):Connect(fitHeld)
	end
	return {
		holder = holder,
		button = button,
		ring = ring,
		icon = icon,
		name = name,
		key = key,
		idleMag = idleMag,
		ammo = ammo,
		tier = tier,
		mag = mag,
		reserve = reserve,
		modes = modes,
		modeHolder = modeHolder,
		taps = taps,
		modeTaps = modeTaps,
	}
end

function WeaponBar.create(parent: Instance, phone: boolean?): WeaponBar
	if phone then
		-- Thanh của điện thoại cùng giao diện; Loadout không khai kiểu trả về (nó không require ngược lại tệp này).
		return require(script.Parent.Touch.Loadout).create(parent) :: any
	end
	local look = if phone then WeaponBar.looks.phone else WeaponBar.looks.pc
	local total = if phone then Hud.dock.phoneWidth else Hud.weaponBar.width
	local inner = total - 2 * (look.stroke + look.padding)

	local bar = Instance.new("Frame")
	bar.Name = "WeaponBar"
	bar.Size = UDim2.fromOffset(total, 0)
	bar.AutomaticSize = Enum.AutomaticSize.Y
	bar.BackgroundTransparency = 1
	bar.Parent = parent
	Panel.lip(bar, BAR_CORNER, BAR_LIP)
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.fromOffset(total, 0)
	face.AutomaticSize = Enum.AutomaticSize.Y
	face.ZIndex = 1
	Panel.decorate(face, if phone then 12 else BAR_CORNER)
	face.Parent = bar
	local padding = Instance.new("UIPadding")
	local inset = UDim.new(0, look.stroke + look.padding)
	padding.PaddingLeft = inset
	padding.PaddingRight = inset
	padding.PaddingTop = inset
	padding.PaddingBottom = inset
	padding.Parent = face
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, look.gap)
	layout.Parent = face

	local pick: ((index: number) -> ())? = nil
	local mode: (() -> ())? = nil
	local slots: { Slot } = {}
	for index = 1, 3 do
		local slot = makeSlot(face, index, look, index == 3)
		local function tapped()
			if pick then
				pick(index)
			end
		end
		for _, tap in slot.taps do
			tap.Activated:Connect(tapped)
		end
		for _, tap in slot.modeTaps do
			tap.Activated:Connect(function()
				if mode then
					mode()
				end
			end)
		end
		slots[index] = slot
	end

	-- Bề rộng ô: PC hai ô súng chia đều; điện thoại ô súng đang cầm giãn, ô súng kia hẹp.
	local function widths(views: { SlotView }): { number }
		local rest = inner - look.knife - 2 * look.gap
		if look.other then
			for index = 1, 2 do
				local view = views[index]
				if view and view.held and view.nameKey ~= nil then
					local other = look.other :: number
					return if index == 1
						then { rest - other, other, look.knife }
						else { other, rest - other, look.knife }
				end
			end
		end
		return { math.floor(rest / 2), rest - math.floor(rest / 2), look.knife }
	end

	local function set(views: { SlotView })
		local sizes = widths(views)
		for index, slot in slots do
			local view: SlotView = views[index] or { held = false }
			slot.holder.Size = UDim2.fromOffset(sizes[index], look.slotHeight)
			local has = view.nameKey ~= nil
			local image = if has then view.image else view.ghost
			slot.ring.Visible = view.held and has
			local hasIcon = Art.equipment(
				slot.icon,
				view.nameKey,
				image,
				Hud.weaponBar.ghosts[if index == 1 then "gun1" elseif index == 2 then "gun2" else "melee"]
			)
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
			slot.name.instance.Visible = has and not hasIcon
			if has and not hasIcon then
				slot.name.setKey(view.nameKey)
				slot.name.setTransparency(if view.held then 0 else 0.45)
			end
			slot.key.instance.Visible = look.keys and view.key ~= nil
			if view.key then
				slot.key.setValue(view.key)
				slot.key.setColor(if view.held then TEXT else KEY_IDLE)
			end

			local heldGun = has and view.held and view.mag ~= nil and look.ammoInSlot
			slot.ammo.Visible = heldGun
			local showIdle = has and not view.held and view.mag ~= nil
			slot.idleMag.instance.Visible = showIdle
			if index <= 2 then
				-- Keep the other weapon clear of the count, including a full 400-round drum.
				local digits = if showIdle then #tostring(view.mag) else 0
				local reserve = if showIdle then math.ceil(digits * look.idleMagSize * 0.8) + 4 else 0
				if look.ammoInSlot and not heldGun then
					local available = sizes[index] - 2 * look.padding - 6 - reserve
					slot.icon.Size = UDim2.fromOffset(math.min(look.icon.X, available), look.icon.Y)
				elseif not look.ammoInSlot then
					local left = look.padding + reserve
					local right = if view.key then 19 else look.padding
					slot.icon.Size = UDim2.fromOffset(math.min(look.icon.X, sizes[index] - left - right), look.icon.Y)
					slot.icon.Position = UDim2.new(0.5, math.floor((left - right) / 2), 0.5, 0)
				end
			end
			if showIdle then
				slot.idleMag.setValue(Text.number(view.mag :: number))
			end
			if heldGun then
				slot.tier.set(view.tier)
				slot.mag.setValue(Text.number(view.mag :: number))
				slot.mag.setColor(view.magColor or TEXT)
				if view.infinite then
					slot.reserve.setKey("hud.ammo_reserve_infinite")
				else
					slot.reserve.setKey("hud.ammo_reserve", { count = Text.number(view.reserve or 0) })
				end
				local fade = if view.faded then 0.45 else 0
				slot.mag.setTransparency(fade)
				slot.reserve.setTransparency(fade)
				for name, modeIcon in slot.modes do
					modeIcon.Visible = name == view.fireMode
				end
				-- Điện thoại: nút đổi chế độ chỉ hiện khi khẩu có hơn một chế độ.
				slot.modeHolder.Visible = view.fireMode ~= nil and (look.keys or view.modeSwitch == true)
			end
		end
	end

	return {
		instance = bar,
		set = set,
		onPick = function(callback: (index: number) -> ())
			pick = callback
		end,
		onMode = function(callback: () -> ())
			mode = callback
		end,
	}
end

return WeaponBar
