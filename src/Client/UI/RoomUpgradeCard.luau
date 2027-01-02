--!strict
-- Thẻ phòng và hộp xác nhận nâng phòng của chế độ Xây dựng (D-156, D-176).
-- Bản vẽ đã duyệt: docs/design/GD4/GD4-nang-phong-sua-giap-ban-ve.png, khung 1, 3 và 5.
--   * Thẻ đầy đủ (PC): bậc hiện tại, thanh 5 bậc có dấu bậc nào mở cấp bàn nào, lưới sàn trước và sau, phí,
--     số tiền đang có, nút Nâng phòng.
--   * Thẻ thu gọn (màn thấp như điện thoại): tên, bậc và nút có giá; phần còn lại nằm trong hộp xác nhận.
-- Số liệu là RoomUpgrade.card (logic thuần, có test). Tệp này chỉ vẽ.
local Shared = game:GetService("ReplicatedStorage").Shared
local Crafting = require(Shared.Config.Crafting)
local RoomUpgrade = require(Shared.Systems.RoomUpgrade)
local Text = require(Shared.Util.Text)
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local P = T.Palette

local RoomUpgradeCard = {}

RoomUpgradeCard.WIDTH = 316
local FULL, COMPACT, MAXED = 214, 92, 166
local PAD = 11
local PILL_GREEN, PILL_YELLOW = Color3.fromHex("E4F5EB"), Color3.fromHex("FFF6DC")
local PILL_YELLOW_TEXT = Color3.fromHex("7C5500")
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

local function tr(key: string, args: { [string]: any }?): string
	return Text.get(`buildroom.{key}`, args)
end

function RoomUpgradeCard.height(card: RoomUpgrade.Card, compact: boolean): number
	return if compact then COMPACT elseif card.state == "max_level" then MAXED else FULL
end

local function label(
	parent: Instance,
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	size: number,
	align: Enum.TextXAlignment,
	color: Color3?
): TextLabel
	local l = U.Label(parent, x, y, w, h, value, size, color or P.TextDark)
	l.TextXAlignment = align
	return l
end

-- Sọc chéo vàng của bậc kế tiếp, như bản vẽ.
local function stripes(target: GuiObject)
	local points: { ColorSequenceKeypoint } = {}
	local bands = 8
	for i = 0, bands - 1 do
		local color = if i % 2 == 0 then P.BtnSecondary else T.Button.Secondary.highlight
		table.insert(points, ColorSequenceKeypoint.new(if i == 0 then 0 else i / bands + 0.002, color))
		table.insert(points, ColorSequenceKeypoint.new((i + 1) / bands, color))
	end
	target.BackgroundColor3 = Color3.new(1, 1, 1)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(points)
	gradient.Rotation = 45
	gradient.Parent = target
end

-- Thanh 5 bậc: bậc đã có tô lục, bậc kế tô vàng, còn lại để trống. Dưới bậc mở cấp bàn mới có dòng chú thích.
local function track(parent: Instance, card: RoomUpgrade.Card, x: number, y: number, w: number)
	local gap = 4
	local pip = math.floor((w - gap * (card.maxLevel - 1)) / card.maxLevel)
	local marks = RoomUpgrade.benchMarks(Crafting.roomLevel)
	for level = 1, card.maxLevel do
		local px = x + (level - 1) * (pip + gap)
		local color = if level <= card.level
			then P.BtnConfirm
			elseif level == card.nextLevel then P.BtnSecondary
			else P.EmptySlotBg
		local bar = U.Frame(parent, `Tier{level}`, px, y, pip, 12, color, 3, P.InkBorder, T.Stroke.Thin)
		if level == card.nextLevel then
			stripes(bar)
		end
		local bench = marks[level]
		if bench then
			label(parent, tr("stations", { n = bench }), px - 8, y + 14, pip + 16, 24, 13, LEFT, P.TextMutedDark).TextXAlignment =
				Enum.TextXAlignment.Center
		end
	end
end

local function row(parent: Instance, title: string, x: number, y: number, w: number): number
	label(parent, title, x, y, math.floor(w * 0.42), 22, 17, LEFT, P.TextMutedDark)
	return x + math.floor(w * 0.42)
end

-- `showAdded`: kèm số ô có thêm. Hộp xác nhận trên PC bỏ phần này vì thẻ bên trái đã hiện.
local function floorRow(parent: Instance, card: RoomUpgrade.Card, x: number, y: number, w: number, showAdded: boolean)
	local valueX = row(parent, tr("floor"), x, y, w)
	local valueW = x + w - valueX
	local now = tr("floor_size", { w = card.width, d = card.depth })
	if card.nextWidth and card.nextDepth and card.addedTiles then
		local after = if showAdded
			then tr("floor_next", { w = card.nextWidth, d = card.nextDepth, n = card.addedTiles })
			else tr("floor_size", { w = card.nextWidth, d = card.nextDepth })
		local line = label(
			parent,
			tr("floor_change", { from = now, to = `<font color="#{T.Button.Confirm.base:ToHex()}">{after}</font>` }),
			valueX,
			y,
			valueW,
			22,
			17,
			RIGHT
		)
		line.RichText = true
	else
		label(
			parent,
			tr("floor_total", { w = card.width, d = card.depth, n = card.width * card.depth }),
			valueX,
			y,
			valueW,
			22,
			17,
			RIGHT
		)
	end
end

local function moneyRows(parent: Instance, card: RoomUpgrade.Card, x: number, y: number, w: number)
	local cost = card.cost
	if cost == nil then
		return
	end
	local valueX = row(parent, tr("cost"), x, y, w)
	U.Money(parent, valueX, y, x + w - valueX, 22, cost, 19, P.TextDark, RIGHT)
	valueX = row(parent, tr("have"), x, y + 26, w)
	label(
		parent,
		Text.number(card.money),
		valueX,
		y + 26,
		x + w - valueX,
		22,
		17,
		RIGHT,
		if card.state == "no_money" then P.BtnDanger else P.TextDark
	)
end

-- Ngôi nhà nhỏ trước tên phòng: mái là ô vuông xoay 45 độ, thân che nửa dưới.
local function house(parent: Instance, x: number, y: number)
	local roof = U.Frame(parent, "Roof", x + 5, y + 2, 14, 14, P.InkBorder)
	roof.Rotation = 45
	U.Frame(parent, "House", x + 4, y + 9, 16, 12, P.CardBg, 1, P.InkBorder, T.Stroke.Ink)
end

local function header(parent: Instance, card: RoomUpgrade.Card, w: number)
	house(parent, PAD, 9)
	label(parent, tr("room"), PAD + 30, 8, w - PAD * 2 - 138, 26, 21, LEFT)
	local maxed = card.state == "max_level"
	local pill = U.Frame(
		parent,
		"Tier",
		w - PAD - 100,
		9,
		100,
		24,
		if maxed then PILL_GREEN else PILL_YELLOW,
		5,
		if maxed then P.BtnConfirm else T.Button.Secondary.base,
		T.Stroke.Thin
	)
	label(
		pill,
		tr("tier", { n = card.level, max = card.maxLevel }),
		5,
		0,
		90,
		24,
		15,
		LEFT,
		if maxed then T.Button.Confirm.base else PILL_YELLOW_TEXT
	).TextXAlignment =
		Enum.TextXAlignment.Center
end

-- Nút của thẻ: vàng khi nâng được; mờ kèm số còn thiếu khi thiếu tiền; mờ kèm "đã tối đa" ở bậc cuối.
local function action(
	parent: Instance,
	card: RoomUpgrade.Card,
	x: number,
	y: number,
	w: number,
	h: number,
	withPrice: boolean,
	press: () -> ()
)
	if card.state == "ready" then
		local cost = card.cost
		if withPrice and cost then
			local button = U.Button(parent, "UpgradeRoom", x, y, w, h, "", T.Button.Secondary, press, 19)
			local face = button:FindFirstChild("FaceButton") or button
			local half = math.floor(w * 0.56)
			local caption = label(face, tr("upgrade_room") .. "  ·", 6, 0, half - 8, h - 3, 19, RIGHT)
			caption.ZIndex = 4
			U.Money(face, half + 2, 0, w - half - 8, h - 3, cost, 19, P.TextDark, LEFT).ZIndex = 4
		else
			U.Button(parent, "UpgradeRoom", x, y, w, h, tr("upgrade_room"), T.Button.Secondary, press, 19)
		end
		return
	end
	local title = if card.state == "no_money" then tr("need_more", { n = Text.number(card.short) }) else tr("max_tier")
	local off =
		U.Frame(parent, "UpgradeRoomOff", x, y, w, h, P.EmptySlotBg, T.Radius.Button, P.EmptySlotBorder, T.Stroke.Thin)
	label(off, title, 6, 0, w - 12, h, 17, LEFT, P.TextMutedDark).TextXAlignment = Enum.TextXAlignment.Center
end

-- Vẽ thẻ tại (x, y) trong `parent`. `press` chạy khi bấm nút Nâng phòng (mở hộp xác nhận).
function RoomUpgradeCard.build(
	parent: Instance,
	x: number,
	y: number,
	card: RoomUpgrade.Card,
	compact: boolean,
	press: () -> ()
)
	local w = RoomUpgradeCard.WIDTH
	local face = U.Card(parent, x, y, w, RoomUpgradeCard.height(card, compact))
	face.Name = "RoomCard"
	header(face, card, w)
	local inner = w - PAD * 2
	if compact then
		action(face, card, PAD, 42, inner, 40, true, press)
		return
	end
	track(face, card, PAD, 42, inner)
	floorRow(face, card, PAD, 84, inner, true)
	moneyRows(face, card, PAD, 110, inner)
	action(face, card, PAD, RoomUpgradeCard.height(card, false) - 48, inner, 40, false, press)
end

-- Hộp xác nhận nằm giữa màn hình, che phần còn lại. Trả về khung gốc để màn gọi tự hủy khi đóng.
-- `compact`: hộp mang cả thanh 5 bậc và số tiền đang có, vì thẻ thu gọn không hiện.
function RoomUpgradeCard.confirm(
	gui: Instance,
	card: RoomUpgrade.Card,
	compact: boolean,
	scale: number,
	yes: () -> (),
	no: () -> ()
): Instance
	local shade = Instance.new("TextButton")
	shade.Name = "RoomUpgradeConfirm"
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.Modal = true
	shade.BackgroundColor3 = P.ChassisBg
	shade.BackgroundTransparency = 0.55
	shade.Size = UDim2.fromScale(1, 1)
	shade.ZIndex = 20
	shade.Parent = gui
	local w, h = 470, if compact then 356 else 262
	local root = Instance.new("Frame")
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	root.ZIndex = 21
	root.Parent = shade
	local fit = Instance.new("UIScale")
	fit.Scale = scale
	fit.Parent = root
	local head, body = U.Window(root, w, h, 44, true)
	local title =
		label(head, tr("confirm_title", { n = card.nextLevel or card.level }), 20, 0, w - 40, 44, 24, LEFT, P.TextLight)
	title.Font = T.Typography.Title
	local inner = w - 16 - 28
	local y = 12
	if compact then
		track(body, card, 14, y, inner)
		y += 46
	end
	floorRow(body, card, 14, y, inner, compact)
	y += 28
	local cost = card.cost
	if cost then
		local valueX = row(body, tr("cost"), 14, y, inner)
		U.Money(body, valueX, y, 14 + inner - valueX, 22, cost, 19, P.TextDark, RIGHT)
		y += 28
	end
	if compact then
		local valueX = row(body, tr("have"), 14, y, inner)
		label(body, Text.number(card.money), valueX, y, 14 + inner - valueX, 22, 17, RIGHT)
		y += 28
	end
	local note = label(body, tr("confirm_note"), 14, y, inner, 44, 15, LEFT, P.TextMutedDark)
	note.TextWrapped = true
	note.TextYAlignment = Enum.TextYAlignment.Top
	local bodyHeight = h - (44 + 26) - 8
	U.Button(
		body,
		"Cancel",
		inner + 14 - 150 - 10 - 130,
		bodyHeight - 54,
		130,
		42,
		tr("cancel"),
		T.Button.Neutral,
		no,
		19
	)
	U.Button(
		body,
		"Confirm",
		inner + 14 - 150,
		bodyHeight - 54,
		150,
		42,
		tr("upgrade_room"),
		T.Button.Secondary,
		yes,
		19
	)
	return shade
end

return RoomUpgradeCard
