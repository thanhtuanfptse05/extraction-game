--!strict
-- Tâm ngắm, dấu trúng, ô vũ khí và bảng chọn cấp đạn trong trận, theo bản vẽ GĐ1.6 đã duyệt
-- (docs/design/GD1/: 3a, 3b ô 3 dấu trúng; 4a đổi cấp đạn và chế độ bắn). Px của bản vẽ (màn 1600 x 900) là
-- offset Roblox ở UIScale 1 (Kit/Scale).
--   * Tâm ngắm: bốn vạch, khoảng hở bằng đúng độ lệch hiện tại của súng; mờ khi đang cầm súng lên.
--   * Dấu trúng: X trắng (xuyên hoặc không giáp), X xanh xám có khiên (bị giáp chặn), X đỏ to (hạ gục), thêm vòng
--     tròn khi trúng đầu; súng nhiều viên gộp một dấu kèm số viên (Util/HitMark, Config/Hud.hitMark).
--   * Cụm vũ khí giữa đáy (GĐ2.8, bản vẽ 9a, 9b thay vị trí của bản 8): thanh ba ô vũ khí (UI/WeaponBar) trong cột
--     giữa đáy (UI/Dock); ô súng đang cầm chứa cấp đạn, số viên trong băng / số viên của cấp sẽ nạp (băng dưới 25%
--     thì đỏ nhạt) và chế độ bắn. PC có dòng chữ trên thanh: tên, chế độ bắn kèm phím, cấp đạn kèm phím (mũi tên
--     sang cấp sẽ nạp khi khác). Thanh thay đạn hoặc cầm súng lên ngay trên cụm. Cầm dao chỉ còn tên.
--   * Bảng chọn cấp đạn cạnh ô vũ khí (mở khi nhấn phím đổi cấp đạn, do CombatHudController điều khiển).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Combat)
local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local HitMark = require(ReplicatedStorage.Shared.Util.HitMark)
local HudView = require(ReplicatedStorage.Shared.Util.HudView)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local InputActions = require(ReplicatedStorage.Shared.Util.InputActions)
local Keys = require(ReplicatedStorage.Shared.Config.Keys)
local CancelState = require(script.Parent.CancelState)
local RedButton = require(script.Parent.RedButton)
local Bar = require(script.Parent.Kit.Bar)
local Label = require(script.Parent.Kit.Label)
local Panel = require(script.Parent.Kit.Panel)
local Scale = require(script.Parent.Kit.Scale)
local Tokens = require(script.Parent.Kit.Tokens)
local Dock = require(script.Parent.Dock)
local InputMode = require(script.Parent.InputMode)
local WeaponBar = require(script.Parent.WeaponBar)
local WeaponGlyphs = require(script.Parent.WeaponGlyphs)

export type WeaponView = {
	item: string?,
	mag: number?, -- nil: món đang cầm không phải súng
	reserve: number?,
	infinite: boolean?, -- khu tập bắn ở căn cứ: phần dự trữ ghi ∞ (bản vẽ GĐ2.6-4b ô 4)
	inMag: number?, -- cấp đạn đang nằm trong băng (nil: băng rỗng)
	nextTier: number?, -- cấp đạn lần thay tới sẽ nạp
	fireMode: Types.FireMode?,
	modeCount: number, -- số chế độ bắn của khẩu; 1 thì không hiện phím đổi
	reloadEnds: number?,
	reloadTotal: number?,
	drawEnds: number?,
	drawTotal: number?,
	modeKey: string?, -- chữ trên ô phím (đã lấy theo bàn phím người chơi); nil = không có bàn phím
	tierKey: string?,
	-- Đang cầm đèn pin thay vũ khí (D-083, bản vẽ 3b ô 6): hình đèn và dòng "không bắn được · phím cầm súng".
	lightGlyph: string?,
	gunKey: string?,
	-- Bản vẽ 8: sức chứa băng (số viên đỏ nhạt khi băng dưới ngưỡng) và ba ô của thanh vũ khí.
	magazine: number?,
	slots: { WeaponBar.SlotView }?,
}

export type AmmoRow = {
	tier: number,
	count: number, -- số viên trong balo
	loaded: boolean, -- cấp đang nằm trong băng
	selected: boolean, -- cấp lần thay tới sẽ nạp
}

export type AmmoPanelView = {
	titleKey: string, -- tiêu đề: loại đạn của khẩu đang cầm
	key: string?, -- chữ phím đổi cấp đạn cho dòng gợi ý; nil = không hiện gợi ý
	rows: { AmmoRow },
}

export type Hud = {
	gui: ScreenGui,
	setSpread: (degrees: number, visible: boolean) -> (),
	addHit: (hit: HitMark.Hit, merge: boolean) -> (),
	setWeapon: (WeaponView) -> (),
	setAmmoPanel: (view: AmmoPanelView?, onPick: ((tier: number) -> ())?) -> (),
	onSlotPick: (callback: (index: number) -> ()) -> (), -- chạm một ô của thanh vũ khí (1, 2, 3)
	onModePick: (callback: () -> ()) -> (), -- chạm nút chế độ bắn trong ô súng (điện thoại)
	-- Ở căn cứ ngoài khu tập bắn: ẩn cụm vũ khí và tâm ngắm (bản vẽ GĐ2.6-4a chú thích 4).
	setPresent: (visible: boolean) -> (),
	tick: () -> (),
}

local CombatHud = {}

local TICK_LENGTH = 8
local TICK_WIDTH = 2
local WHITE = Color3.new(1, 1, 1)
local OUTLINE = Color3.fromHex(Tokens.color.outline)

-- Màu dấu trúng của bản vẽ (lib.js hitmark): mặt dấu và viền tối quanh dấu.
local MARK_COLOR: { [HitMark.Kind]: Color3 } = {
	pen = Color3.fromHex("#FFFFFF"),
	block = Color3.fromHex("#9DB4D3"),
	kill = Color3.fromHex("#FF4D4D"),
}
local MARK_OUTLINE = Color3.fromHex("#20242C")
local SHIELD_FILL = Color3.fromHex("#9DB4D3")
local SHIELD_OUTLINE = Color3.fromHex("#1D2A3D")
local MAG_LOW_COLOR = Color3.fromHex("#FF6B6B")
local KEY_TEXT = Color3.fromHex("#111111")

local function frame(name: string, parent: Instance?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.Size = UDim2.fromOffset(0, 0)
	if parent then
		f.Parent = parent
	end
	return f
end

local function autoFrame(name: string, parent: Instance?): Frame
	local f = frame(name, parent)
	f.AutomaticSize = Enum.AutomaticSize.XY
	return f
end

local function list(
	parent: Instance,
	direction: Enum.FillDirection,
	gap: number,
	horizontal: Enum.HorizontalAlignment?,
	vertical: Enum.VerticalAlignment?
): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = direction
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	layout.HorizontalAlignment = horizontal or Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = vertical or Enum.VerticalAlignment.Top
	layout.Parent = parent
	return layout
end

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(
	parent: Instance,
	color: Color3,
	thickness: number,
	position: Enum.BorderStrokePosition?
): UIStroke
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.BorderStrokePosition = position or Enum.BorderStrokePosition.Inner
	s.Color = color
	s.Thickness = thickness
	s.Parent = parent
	return s
end

-- Ô số cấp và hình chế độ bắn: UI/WeaponGlyphs (dùng chung với thanh vũ khí).
local badge = WeaponGlyphs.badge

-- Ô phím (bản vẽ .kc.sm): nền trắng, viền 2, bo 5, chữ đen 12.
type KeyChip = { instance: Frame, set: (key: string?) -> () }

local function keyChip(name: string, parent: Instance): KeyChip
	local chip = frame(name, parent)
	chip.Size = UDim2.fromOffset(22, 22)
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.BackgroundTransparency = 0
	chip.BackgroundColor3 = WHITE
	corner(chip, 5)
	stroke(chip, OUTLINE, 2)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 6)
	padding.PaddingRight = UDim.new(0, 6)
	padding.Parent = chip
	local label = Label.create({ name = "Key", style = "tiny", bold = true, color = KEY_TEXT, parent = chip })
	label.instance.AnchorPoint = Vector2.new(0, 0.5)
	label.instance.Position = UDim2.fromScale(0, 0.5)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(22, 22)
	constraint.Parent = chip
	return {
		instance = chip,
		set = function(key: string?)
			chip.Visible = key ~= nil
			if key then
				label.setValue(key)
			end
		end,
	}
end

local fireModeIcon = WeaponGlyphs.fireMode

-- Dấu trúng (bản vẽ lib.js hitmark, khung 54 x 54): bốn nét chéo từ bán kính 11 tới 21 (hạ gục 25), dày 3,2
-- (hạ gục 4,2), viền tối 1,5 mỗi bên; vòng tròn bán kính 9,5 khi trúng đầu; khiên giữa khi bị chặn.
type MarkView = { root: Frame, show: (mark: HitMark.Mark, transparency: number) -> (), hide: () -> () }

local function markView(parent: Instance): MarkView
	local size = Hud.hitMark.size
	local u = size / 54
	local root = frame("HitMark", parent)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(size, size)
	root.Visible = false
	local group = Instance.new("CanvasGroup")
	group.Name = "Mark"
	group.BackgroundTransparency = 1
	group.Size = UDim2.fromScale(1, 1)
	group.Parent = root

	local segments: { { frame: Frame, dx: number, dy: number, outline: UIStroke, corner: UICorner } } = {}
	for _, dir in { { -0.7, -0.7 }, { 0.7, -0.7 }, { -0.7, 0.7 }, { 0.7, 0.7 } } do
		local seg = frame("Stroke", group)
		seg.AnchorPoint = Vector2.new(0.5, 0.5)
		seg.BackgroundTransparency = 0
		seg.Rotation = if dir[1] * dir[2] > 0 then 45 else -45
		local c = Instance.new("UICorner")
		c.Parent = seg
		local outline = stroke(seg, MARK_OUTLINE, 1.5 * u, Enum.BorderStrokePosition.Outer)
		table.insert(segments, { frame = seg, dx = dir[1], dy = dir[2], outline = outline, corner = c })
	end

	local ringBack = frame("RingOutline", group)
	local ring = frame("Ring", group)
	for index, circle in { ringBack, ring } do
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.fromOffset(27 * u, 27 * u)
		circle.Size = UDim2.fromOffset(19 * u, 19 * u)
		circle.ZIndex = 2 + index
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = circle
	end
	stroke(ringBack, MARK_OUTLINE, 4.6 * u, Enum.BorderStrokePosition.Center)
	local ringStroke = stroke(ring, WHITE, 2.2 * u, Enum.BorderStrokePosition.Center)

	-- Khiên (sprites g-shield, khung 24): thân chữ nhật và mũi nhọn dưới (hình vuông xoay 45 độ); viền vẽ bằng
	-- cùng hình to hơn một chút nằm sau, để không có nét viền cắt ngang giữa khiên.
	local shield = frame("Shield", group)
	shield.AnchorPoint = Vector2.new(0.5, 0.5)
	shield.Position = UDim2.fromOffset(27 * u, 27 * u)
	shield.ZIndex = 5
	local shieldParts: { { part: Frame, x: number, y: number, w: number, h: number, diamond: boolean } } = {}
	local function shieldPart(
		name: string,
		color: Color3,
		z: number,
		x: number,
		y: number,
		w: number,
		h: number,
		diamond: boolean
	)
		local part = frame(name, shield)
		part.AnchorPoint = Vector2.new(0.5, 0.5)
		part.BackgroundTransparency = 0
		part.BackgroundColor3 = color
		part.ZIndex = z
		if diamond then
			part.Rotation = 45
		else
			corner(part, 2)
		end
		table.insert(shieldParts, { part = part, x = x, y = y, w = w, h = h, diamond = diamond })
	end
	shieldPart("BodyOutline", SHIELD_OUTLINE, 1, 12, 7.5, 18, 11, false)
	shieldPart("TipOutline", SHIELD_OUTLINE, 1, 12, 12, 13.3, 13.3, true)
	shieldPart("Body", SHIELD_FILL, 2, 12, 7.5, 16, 9, false)
	shieldPart("Tip", SHIELD_FILL, 2, 12, 12, 11.3, 11.3, true)

	local count = Label.create({ name = "Count", style = "stat", outline = true, color = WHITE, parent = root })
	count.instance.AnchorPoint = Vector2.new(0, 1)
	count.instance.Position = UDim2.new(1, -6, 0, 14)

	local function layout(kind: HitMark.Kind, head: boolean)
		local kill = kind == "kill"
		local inner, outer, w = 11, if kill then 25 else 21, if kill then 4.2 else 3.2
		local length = (outer - inner) * 0.7 * math.sqrt(2)
		for _, seg in segments do
			local mid = (inner + outer) / 2
			seg.frame.Position = UDim2.fromOffset((27 + seg.dx * mid) * u, (27 + seg.dy * mid) * u)
			seg.frame.Size = UDim2.fromOffset((length + w) * u, w * u)
			seg.frame.BackgroundColor3 = MARK_COLOR[kind]
			seg.corner.CornerRadius = UDim.new(0, w * u / 2)
		end
		ringBack.Visible = head
		ring.Visible = head
		ringStroke.Color = MARK_COLOR[kind]
		shield.Visible = kind == "block"
		local side = (if head then 12 else 16) * u
		shield.Size = UDim2.fromOffset(side, side)
		local s = side / 24
		for _, item in shieldParts do
			item.part.Position = UDim2.fromOffset(item.x * s, item.y * s)
			item.part.Size = UDim2.fromOffset(item.w * s, item.h * s)
		end
	end

	local shown: HitMark.Mark? = nil
	return {
		root = root,
		show = function(mark: HitMark.Mark, transparency: number)
			root.Visible = true
			if mark ~= shown then
				-- Dấu mới hoặc vừa gộp thêm viên: vẽ lại hình; các khung sau chỉ đổi độ mờ.
				shown = mark
				layout(mark.kind, mark.head)
				count.instance.Visible = mark.count > 1
				if mark.count > 1 then
					count.setKey("hud.ammo_count", { count = Text.number(mark.count) })
				end
			end
			group.GroupTransparency = transparency
			count.setTransparency(transparency)
		end,
		hide = function()
			root.Visible = false
			shown = nil
		end,
	}
end

function CombatHud.create(parent: Instance): Hud
	local gui = Instance.new("ScreenGui")
	gui.Name = "CombatHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.AutoLocalize = false -- chữ đã dịch qua Text.get
	gui.DisplayOrder = 10
	local scale = Scale.attach(gui)

	-- Tâm ngắm
	local cross = frame("Crosshair", gui)
	cross.AnchorPoint = Vector2.new(0.5, 0.5)
	cross.Position = UDim2.fromScale(0.5, 0.5)
	local ticks: { Frame } = {}
	local tickStrokes: { UIStroke } = {}
	local directions = { Vector2.new(0, -1), Vector2.new(0, 1), Vector2.new(-1, 0), Vector2.new(1, 0) }
	for i, dir in directions do
		local tick = Instance.new("Frame")
		tick.Name = `Tick{i}`
		tick.AnchorPoint = Vector2.new(0.5, 0.5)
		tick.BorderSizePixel = 0
		tick.BackgroundColor3 = WHITE
		tick.Size = if dir.X == 0
			then UDim2.fromOffset(TICK_WIDTH, TICK_LENGTH)
			else UDim2.fromOffset(TICK_LENGTH, TICK_WIDTH)
		local s = Instance.new("UIStroke")
		s.Thickness = 1
		s.Transparency = 0.6
		s.Parent = tick
		tick.Parent = cross
		ticks[i] = tick
		tickStrokes[i] = s
	end

	local marks = markView(gui)
	local mark: HitMark.Mark? = nil

	-- Cụm vũ khí giữa đáy (GĐ2.8, bản vẽ GĐ1.6-9a, 9b): đặt vào cột giữa đáy (UI/Dock), nên chồng ngay trên thanh dùng
	-- nhanh (PC) hoặc ngay dưới dải trạng thái (điện thoại) mà không cần biết hai phần kia.
	--   * PC: dòng chữ nhỏ trên thanh (tên súng; chế độ bắn kèm phím; cấp đạn kèm phím) rồi thanh vũ khí.
	--   * Điện thoại: chỉ thanh vũ khí; số đạn và nút chế độ bắn nằm trong ô súng đang cầm.
	local phone = InputMode.touchOnly()
	local infoSlot = Dock.slot(Dock.order.weaponInfo, "WeaponInfo")
	local barSlot = Dock.slot(Dock.order.weapon, "Weapon")
	local progressSlot = Dock.slot(Dock.order.progress, "WeaponProgress")

	local weaponBar = WeaponBar.create(barSlot, phone)
	local slotPick: ((index: number) -> ())? = nil
	local modePick: (() -> ())? = nil
	weaponBar.onPick(function(index: number)
		if slotPick then
			slotPick(index)
		end
	end)
	weaponBar.onMode(function()
		if modePick then
			modePick()
		end
	end)

	-- Dòng chữ trên thanh (PC): tên bên trái, hai chip bên phải, rộng bằng thanh.
	local info = frame("Info", infoSlot)
	info.Size = UDim2.fromOffset(Hud.dock.width, 0)
	info.AutomaticSize = Enum.AutomaticSize.Y
	info.Visible = not phone
	local infoPadding = Instance.new("UIPadding")
	infoPadding.PaddingLeft = UDim.new(0, 4)
	infoPadding.PaddingRight = UDim.new(0, 4)
	infoPadding.Parent = info
	-- Tên sát trái, hai chip sát phải.
	local infoList = list(info, Enum.FillDirection.Horizontal, 8, nil, Enum.VerticalAlignment.Center)
	infoList.HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween
	local nameRow = autoFrame("NameRow", info)
	nameRow.LayoutOrder = 1
	list(nameRow, Enum.FillDirection.Horizontal, 6, nil, Enum.VerticalAlignment.Center)
	local lightIcon = Label.create({ name = "LightIcon", style = "heading", parent = nameRow })
	lightIcon.instance.LayoutOrder = 1
	local nameLabel = Label.create({ name = "Name", style = "note", outline = true, color = WHITE, parent = nameRow })
	nameLabel.instance.LayoutOrder = 2
	-- Chữ dài (tiếng Đức, tiếng Nga) xuống dòng trong nửa trái, không đè lên hai chip.
	local nameLimit = Instance.new("UISizeConstraint")
	nameLimit.MaxSize = Vector2.new(Hud.dock.width / 2 - 10, math.huge)
	nameLimit.Parent = nameLabel.instance
	nameLabel.instance.TextWrapped = true

	local chips = autoFrame("Chips", info)
	chips.LayoutOrder = 2
	list(chips, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	-- Chip tối viền trắng mờ (bản vẽ 8, 9a): nội dung xếp ngang, cao theo ô phím.
	local function darkChip(name: string, order: number): Frame
		local chip = autoFrame(name, chips)
		chip.LayoutOrder = order
		chip.BackgroundTransparency = 0.65
		chip.BackgroundColor3 = Color3.new(0, 0, 0)
		corner(chip, 9)
		local chipStroke = stroke(chip, WHITE, 2)
		chipStroke.Transparency = 0.65
		local chipPadding = Instance.new("UIPadding")
		chipPadding.PaddingTop = UDim.new(0, 4)
		chipPadding.PaddingBottom = UDim.new(0, 4)
		chipPadding.PaddingLeft = UDim.new(0, 10)
		chipPadding.PaddingRight = UDim.new(0, 6)
		chipPadding.Parent = chip
		list(chip, Enum.FillDirection.Horizontal, 6, nil, Enum.VerticalAlignment.Center)
		return chip
	end

	local modeChip = darkChip("FireMode", 1)
	local modeIcons: { [string]: Frame } = {}
	for _, mode in { "semi", "burst", "auto" } do
		local icon = fireModeIcon(modeChip, mode)
		icon.LayoutOrder = 1
		modeIcons[mode] = icon
	end
	local modeLabel = Label.create({ name = "Mode", style = "small", color = WHITE, parent = modeChip })
	modeLabel.instance.LayoutOrder = 2
	modeLabel.instance.FontFace = Font.new(Tokens.font.family, Enum.FontWeight.Bold)
	local modeKey = keyChip("ModeKey", modeChip)
	modeKey.instance.LayoutOrder = 3

	-- Chip cấp đạn: "Cấp đạn", mũi tên sang cấp sẽ nạp khi khác cấp trong băng, phím đổi cấp.
	local tierChip = darkChip("AmmoTier", 2)
	local tierChipLabel = Label.create({ name = "Label", style = "small", color = WHITE, key = "hud.ammo_tier_chip" })
	tierChipLabel.instance.LayoutOrder = 1
	tierChipLabel.instance.FontFace = Font.new(Tokens.font.family, Enum.FontWeight.Bold)
	tierChipLabel.instance.Parent = tierChip
	local arrow = Label.create({
		name = "Arrow",
		style = "tiny",
		bold = true,
		color = WHITE,
		key = "hud.ammo_next",
		parent = tierChip,
	})
	arrow.instance.LayoutOrder = 2
	local nextBadge = badge("NextTier", 18, tierChip)
	nextBadge.instance.LayoutOrder = 3
	local tierKey = keyChip("TierKey", tierChip)
	tierKey.instance.LayoutOrder = 4

	-- Cầm đèn pin (bản vẽ 3b ô 6): dòng nhắc phím cầm lại súng thay hai chip.
	local lightHint = autoFrame("LightHint", chips)
	lightHint.LayoutOrder = 3
	list(lightHint, Enum.FillDirection.Horizontal, 6, nil, Enum.VerticalAlignment.Center)
	local noFire = Label.create({
		name = "NoFire",
		style = "tiny",
		outline = true,
		drop = false,
		color = WHITE,
		key = "hud.light_no_fire",
		parent = lightHint,
	})
	noFire.instance.LayoutOrder = 1
	local gunKey = keyChip("GunKey", lightHint)
	gunKey.instance.LayoutOrder = 2
	local drawGun = Label.create({
		name = "DrawGun",
		style = "tiny",
		outline = true,
		drop = false,
		color = WHITE,
		key = "hud.light_draw_gun",
		parent = lightHint,
	})
	drawGun.instance.LayoutOrder = 3

	-- Thanh thay đạn hoặc cầm súng lên: ngay trên cụm vũ khí, giữa màn.
	-- Lúc thay đạn có nút hủy tròn đỏ bên phải thanh (bản vẽ GĐ1.6-9e: một nút cho mọi việc có thanh tiến độ).
	local progressRow = autoFrame("ProgressRow", progressSlot)
	list(progressRow, Enum.FillDirection.Horizontal, 8, nil, Enum.VerticalAlignment.Center)
	local progress = frame("Progress", progressRow)
	progress.LayoutOrder = 1
	progress.Size = UDim2.fromOffset(200, 0)
	progress.AutomaticSize = Enum.AutomaticSize.Y
	progress.Visible = false
	list(progress, Enum.FillDirection.Vertical, 5, Enum.HorizontalAlignment.Center)
	local progressLabel = Label.create({
		name = "Label",
		style = "small",
		bold = true,
		outline = true,
		color = WHITE,
		parent = progress,
	})
	progressLabel.instance.LayoutOrder = 1
	local progressBar = Bar.create({ name = "Bar", color = WHITE, width = 200, height = 12, parent = progress })
	progressBar.instance.LayoutOrder = 2
	local reloadCancel = RedButton.create("Cancel", 44, Keys.inputFor("cancel"), progressRow)
	reloadCancel.instance.LayoutOrder = 2
	reloadCancel.instance.Visible = false
	reloadCancel.onClick(function()
		InputActions.trigger("cancel", "begin")
	end)

	-- Bảng chọn cấp đạn (bản vẽ tierPop): khung trắng vàng bo 16, các dòng cao 40, dòng đang chọn nền trắng viền đỏ.
	local panel = autoFrame("AmmoPanel", gui)
	panel.AnchorPoint = Vector2.new(1, 1)
	panel.Visible = false
	Panel.lip(panel, 16, Tokens.size.panelLip)
	local panelBody = autoFrame("Body", panel)
	panelBody.ZIndex = 1
	Panel.decorate(panelBody, 16)
	local panelPadding = Instance.new("UIPadding")
	for _, side in { "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight" } do
		(panelPadding :: any)[side] = UDim.new(0, Tokens.size.stroke + 8)
	end
	panelPadding.Parent = panelBody
	list(panelBody, Enum.FillDirection.Vertical, 5)
	local panelSize = Instance.new("UISizeConstraint")
	panelSize.MinSize = Vector2.new(220, 0)
	panelSize.Parent = panelBody
	-- Gờ dưới của khung tự co theo thân khung.
	panelBody:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		local lip = panel:FindFirstChild("Lip")
		if lip and lip:IsA("Frame") then
			lip.Size = UDim2.fromOffset(panelBody.AbsoluteSize.X / scale.Scale, panelBody.AbsoluteSize.Y / scale.Scale)
		end
	end)
	local panelTitle = Label.create({ name = "Title", style = "body", bold = true, outline = true, color = WHITE })
	panelTitle.instance.LayoutOrder = 1
	panelTitle.instance.Parent = panelBody
	local panelTitlePadding = Instance.new("UIPadding")
	panelTitlePadding.PaddingLeft = UDim.new(0, 6)
	panelTitlePadding.Parent = panelTitle.instance
	local panelHint = Label.create({ name = "Hint", style = "tiny", color = Color3.fromHex(Tokens.color.frameTextDim) })
	panelHint.instance.LayoutOrder = 1000
	panelHint.instance.Parent = panelBody
	local hintPadding = Instance.new("UIPadding")
	hintPadding.PaddingLeft = UDim.new(0, 6)
	hintPadding.PaddingTop = UDim.new(0, 2)
	hintPadding.Parent = panelHint.instance
	local panelRows: { TextButton } = {}

	local view: WeaponView = { modeCount = 0 }

	local present = true

	local function placePanel()
		-- Bảng nằm ngay trên cột giữa đáy, giữa màn.
		panel.AnchorPoint = Vector2.new(0.5, 1)
		panel.Position = UDim2.new(0.5, 0, 1, -(Dock.top() + 12))
	end
	barSlot:GetPropertyChangedSignal("AbsolutePosition"):Connect(placePanel)

	local function render()
		local def = if view.item then Items.byId[view.item] else nil
		if def then
			nameLabel.setKey(def.nameKey)
		else
			nameLabel.setKey("hud.no_weapon")
		end
		local isGun = view.mag ~= nil
		local holdingLight = view.lightGlyph ~= nil
		lightIcon.instance.Visible = holdingLight
		lightHint.Visible = holdingLight
		if view.lightGlyph then
			lightIcon.setValue(view.lightGlyph)
			gunKey.set(view.gunKey)
			drawGun.instance.Visible = view.gunKey ~= nil
		end
		local now = os.clock()
		local reloading = isGun and view.reloadEnds ~= nil and now < (view.reloadEnds :: number)
		local drawing = isGun and view.drawEnds ~= nil and now < (view.drawEnds :: number)

		modeChip.Visible = isGun and view.fireMode ~= nil and not holdingLight
		if view.fireMode then
			for mode, icon in modeIcons do
				icon.Visible = mode == view.fireMode
			end
			modeLabel.setKey(`hud.fire_mode.{view.fireMode}`)
		end
		modeKey.set(if view.modeCount > 1 then view.modeKey else nil)

		tierChip.Visible = isGun and not holdingLight
		local showNext = isGun and view.nextTier ~= nil and view.inMag ~= nil and view.nextTier ~= view.inMag
		arrow.instance.Visible = showNext
		nextBadge.set(if showNext then view.nextTier else nil)
		tierKey.set(view.tierKey)

		-- Số đạn nằm trong ô súng đang cầm (bản vẽ 9a ô 4).
		local slots: { WeaponBar.SlotView } = table.clone(view.slots or {})
		for index, slot: WeaponBar.SlotView in slots do
			if slot.held and isGun then
				local mag = view.mag :: number
				local copy: WeaponBar.SlotView = table.clone(slot)
				copy.mag = mag
				copy.tier = if view.inMag ~= nil then view.inMag else view.nextTier
				copy.reserve = view.reserve
				copy.infinite = view.infinite
				copy.magColor = if mag <= 0
					then Color3.fromHex(Tokens.bar.health)
					elseif HudView.magLow(mag, view.magazine, Hud.weaponBar.lowMag) then MAG_LOW_COLOR
					else nil
				copy.fireMode = view.fireMode
				copy.modeSwitch = view.modeCount > 1
				copy.faded = reloading
				slots[index] = copy
			end
		end
		weaponBar.set(slots)

		progress.Visible = present and (reloading or drawing)
		reloadCancel.instance.Visible = present and reloading
		CancelState.set("reload", present and reloading)
		if reloading then
			local left = math.max(0, (view.reloadEnds :: number) - now)
			progressLabel.setKey("hud.reloading_left", { seconds = Text.fixed(left, 1) })
			progressBar.setColor(WHITE)
			progressBar.set(math.clamp(1 - left / math.max(view.reloadTotal or 1, 0.01), 0, 1))
		elseif drawing then
			local left = math.max(0, (view.drawEnds :: number) - now)
			progressLabel.setKey("hud.drawing")
			progressBar.setColor(Color3.fromHex(Tokens.bar.stamina))
			progressBar.set(math.clamp(1 - left / math.max(view.drawTotal or 1, 0.01), 0, 1))
		end
	end

	local function setSpread(degrees: number, visible: boolean)
		cross.Visible = visible and present
		local camera = workspace.CurrentCamera
		if camera == nil then
			return
		end
		-- Khoảng hở (pixel, trước UIScale) ứng đúng với góc lệch trên màn hình.
		local half = math.tan(math.rad(camera.FieldOfView / 2))
		local pixels = math.tan(math.rad(degrees)) / half * (camera.ViewportSize.Y / 2) / scale.Scale
		local gap = math.max(Config.crosshairMinGap, pixels)
		-- Đang cầm súng lên: tâm ngắm mờ, chưa bắn được (bản vẽ 4a khung 9).
		local drawing = view.drawEnds ~= nil and os.clock() < (view.drawEnds :: number)
		local fade = if drawing then 0.6 else 0
		for i, dir in directions do
			local tick = ticks[i]
			tick.Position = UDim2.fromOffset(dir.X * (gap + TICK_LENGTH / 2), dir.Y * (gap + TICK_LENGTH / 2))
			tick.BackgroundTransparency = fade
			tickStrokes[i].Transparency = 0.6 + fade * 0.4
		end
	end

	local function setAmmoPanel(panelView: AmmoPanelView?, onPick: ((tier: number) -> ())?)
		for _, row in panelRows do
			row:Destroy()
		end
		table.clear(panelRows)
		panel.Visible = panelView ~= nil
		if panelView == nil then
			return
		end
		panelTitle.setKey(panelView.titleKey)
		panelHint.instance.Visible = panelView.key ~= nil
		if panelView.key then
			panelHint.setKey("hud.ammo_panel_hint", { key = panelView.key })
		end
		local rowWidth = 0
		local measured: { { row: TextButton, left: Frame, count: TextLabel } } = {}
		local function sizeRows()
			-- Mọi dòng rộng bằng dòng dài nhất (chữ đã dịch), ít nhất bằng khung 220 trừ đệm.
			rowWidth = 220 - 2 * (Tokens.size.stroke + 8)
			for _, item in measured do
				local natural = (item.left.AbsoluteSize.X + item.count.AbsoluteSize.X) / scale.Scale + 6 + 16 + 10
				rowWidth = math.max(rowWidth, natural)
			end
			for _, item in measured do
				item.row.Size = UDim2.fromOffset(rowWidth, 40)
			end
		end
		for index, rowView in panelView.rows do
			local row = Instance.new("TextButton")
			row.Name = `Tier{rowView.tier}`
			row.LayoutOrder = 1 + index
			row.AutoButtonColor = false
			row.Text = ""
			row.Size = UDim2.fromOffset(rowWidth, 40)
			row.BackgroundColor3 = WHITE
			row.BackgroundTransparency = if rowView.selected then 0 else 1
			row.BorderSizePixel = 0
			corner(row, 10)
			if rowView.selected then
				stroke(row, Color3.fromHex(Tokens.color.accent), 3, Enum.BorderStrokePosition.Outer)
			end
			local left = autoFrame("Left", row)
			left.AnchorPoint = Vector2.new(0, 0.5)
			left.Position = UDim2.new(0, 6, 0.5, 0)
			list(left, Enum.FillDirection.Horizontal, 10, nil, Enum.VerticalAlignment.Center)
			local rowBadge = badge("Badge", 26, left)
			rowBadge.instance.LayoutOrder = 1
			rowBadge.set(rowView.tier)
			local tierLabel = Label.create({
				name = "Tier",
				style = "body",
				bold = true,
				key = "hud.ammo_tier",
				args = { tier = Text.number(rowView.tier) },
				parent = left,
			})
			tierLabel.instance.LayoutOrder = 2
			if rowView.loaded then
				local tag = autoFrame("Loaded", left)
				tag.LayoutOrder = 3
				tag.BackgroundTransparency = 0
				tag.BackgroundColor3 = OUTLINE
				corner(tag, 5)
				local tagPadding = Instance.new("UIPadding")
				tagPadding.PaddingLeft = UDim.new(0, 6)
				tagPadding.PaddingRight = UDim.new(0, 6)
				tagPadding.Parent = tag
				Label.create({ name = "Text", style = "key", color = WHITE, key = "hud.ammo_tag_loaded", parent = tag })
			end
			local count = Label.create({
				name = "Count",
				style = "body",
				color = Color3.fromHex(Tokens.color.frameTextDim),
				key = "hud.ammo_count",
				args = { count = Text.number(rowView.count) },
				parent = row,
			})
			count.instance.AnchorPoint = Vector2.new(1, 0.5)
			count.instance.Position = UDim2.new(1, -10, 0.5, 0)
			row.Activated:Connect(function()
				if onPick then
					onPick(rowView.tier)
				end
			end)
			row.Parent = panelBody
			table.insert(panelRows, row)
			table.insert(measured, { row = row, left = left, count = count.instance })
			left:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeRows)
			count.instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeRows)
		end
		sizeRows()
		placePanel()
	end

	Text.onLanguageChanged(render)
	gui.Parent = parent
	render()
	placePanel()

	return {
		gui = gui,
		setSpread = setSpread,
		addHit = function(hit: HitMark.Hit, merge: boolean)
			mark = HitMark.add(mark, hit, os.clock(), Hud.hitMark.mergeWindow, merge)
		end,
		setWeapon = function(newView: WeaponView)
			view = newView
			render()
		end,
		setAmmoPanel = setAmmoPanel,
		onSlotPick = function(callback: (index: number) -> ())
			slotPick = callback
		end,
		onModePick = function(callback: () -> ())
			modePick = callback
		end,
		setPresent = function(visible: boolean)
			if visible ~= present then
				present = visible
				infoSlot.Visible = visible
				barSlot.Visible = visible
				progressSlot.Visible = visible
				if not visible then
					cross.Visible = false
					progress.Visible = false
					reloadCancel.instance.Visible = false
					CancelState.set("reload", false)
				end
			end
		end,
		tick = function()
			local now = os.clock()
			if
				(view.reloadEnds ~= nil and now < (view.reloadEnds :: number) + 0.1)
				or (view.drawEnds ~= nil and now < (view.drawEnds :: number) + 0.1)
			then
				render()
			end
			local transparency = HitMark.transparency(mark, now, Hud.hitMark.show, Hud.hitMark.fade)
			local current = mark
			if transparency and current then
				marks.show(current, transparency)
			else
				mark = nil
				marks.hide()
			end
		end,
	}
end

return CombatHud
