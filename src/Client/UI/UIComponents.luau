--!strict
local AssetService = game:GetService("AssetService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local T = require(script.Parent.UITheme)
local Art = require(script.Parent.DevCollectibleIcons)
local Cell = require(script.Parent.Kit.Cell)
local Text = require(game:GetService("ReplicatedStorage").Shared.Util.Text)

local P, R, S = T.Palette, T.Radius, T.Stroke
local Rim = require(script.Parent.WindowRim)
local U = {}
local offset = UDim2.fromOffset

local function corner(obj: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = obj
end

local function stroke(obj: GuiObject, color: Color3, thickness: number)
	local line = Instance.new("UIStroke")
	line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	line.LineJoinMode = Enum.LineJoinMode.Round
	line.Thickness = thickness
	line.Color = color
	line.Parent = obj
	return line
end

function U.Frame(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	r: number?,
	border: Color3?,
	weight: number?
)
	local f = Instance.new("Frame")
	f.Name = name
	f.Position = offset(x, y)
	f.Size = offset(w, h)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	if r and r > 0 then
		corner(f, r)
	end
	if border then
		stroke(f, border, weight or S.Thin)
	end
	f.Parent = parent
	return f
end

function U.Label(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	value: string,
	size: number,
	color: Color3?,
	font: Enum.Font?
)
	local l = Instance.new("TextLabel")
	l.AutoLocalize = false
	l.BackgroundTransparency = 1
	l.Position = offset(x, y)
	l.Size = offset(w, h)
	l.TextColor3 = color or P.TextDark
	l.Font = font or T.Typography.Bold
	l.TextScaled = true
	l.TextSize = size
	l.Text = value
	local limit = Instance.new("UITextSizeConstraint")
	limit.MinTextSize = 6
	limit.MaxTextSize = size
	limit.Parent = l
	l.Parent = parent
	return l
end

-- Generate six shared images once when the client requires this module.
type Paint = (number, number) -> (Color3, number)
local images: { [string]: EditableImage } = {}
local function coverage(distance: number): number
	return math.clamp(0.5 - distance, 0, 1)
end
local function raster(name: string, w: number, h: number, paint: Paint)
	local size = Vector2.new(w, h)
	local img = assert(AssetService:CreateEditableImage({ Size = size }))
	images[name] = img
	local pixels = buffer.create(w * h * 4)
	for y = 0, h - 1 do
		for x = 0, w - 1 do
			local color, alpha = paint(x + 0.5, y + 0.5)
			local i = (y * w + x) * 4
			buffer.writeu8(pixels, i, math.round(color.R * 255))
			buffer.writeu8(pixels, i + 1, math.round(color.G * 255))
			buffer.writeu8(pixels, i + 2, math.round(color.B * 255))
			buffer.writeu8(pixels, i + 3, math.round(alpha * 255))
		end
	end
	img:WritePixelsBuffer(Vector2.zero, size, pixels)
end
-- Signed distance to the closest straight or diagonal edge.
local function chamfer(x: number, y: number, size: number, pad: number, cut: number): number
	local u = math.min(x, size - x) - pad
	local v = math.min(y, size - y) - pad
	return math.max(-u, -v, (cut - u - v) / math.sqrt(2))
end
local function notch(w: number, inset: boolean): Paint
	return function(x, y)
		local shell, cut, stripe = Rim.sample(x, y, w, inset)
		local color = P.ChassisDark:Lerp(P.BtnSecondary, coverage(stripe))
		color = color:Lerp(P.ChassisBorder, coverage(-shell))
		color = color
			:Lerp(P.ChassisHighlight, coverage(S.Outer - shell))
			:Lerp(P.ChassisBg, coverage(S.Outer + S.ChassisRim - shell))
		-- Continue both layers down the outside corner, including the final vertical pixels.
		if not inset and x > w - 20 then
			local edge = math.max(x - w, (17 - w + x - y) / math.sqrt(2))
			color = color:Lerp(P.ChassisHighlight, coverage(-edge - S.Outer - S.ChassisRim))
			color = color:Lerp(P.ChassisBorder, coverage(-edge - S.Outer))
		end
		if shell < 0 then
			color = color:Lerp(P.ChassisBorder, coverage(y - 5.5))
		end
		return color, coverage(cut)
	end
end
local available = pcall(function()
	raster("ChassisChamfer", 96, 96, function(x, y)
		local d = chamfer(x, y, 96, 4, 13)
		local color = P.ChassisBorder:Lerp(P.ChassisHighlight, coverage(d + S.Outer))
		color = color:Lerp(P.ChassisBg, coverage(d + S.Outer + S.ChassisRim))
		return color, math.max(coverage(d), 0.42 * math.clamp(1 - d / 4, 0, 1) ^ 2)
	end)
	raster("BodyChamfer", 64, 64, function(x, y)
		local d = chamfer(x, y, 64, 0, 9)
		local body = P.BodyBg:Lerp(P.InkBorder, 0.13 * math.clamp((6 - y) / 4, 0, 1))
		return P.InkBorder:Lerp(body, coverage(d + S.Ink)), coverage(d)
	end)
	raster("NotchWide", Rim.wideWidth, Rim.height, notch(Rim.wideWidth, true))
	raster("NotchNarrow", Rim.edgeWidth, Rim.height, notch(Rim.edgeWidth, false))
	raster("DotTile", T.Pattern.Tile, T.Pattern.Tile, function(x, y)
		local mid = T.Pattern.Tile / 2
		return P.CardBg, coverage(math.sqrt((x - mid) ^ 2 + (y - mid) ^ 2) - T.Pattern.Radius)
	end)
	raster("SoftShadow", 48, 48, function(x, y)
		local dx, dy = math.max(0, math.abs(x - 24) - 10), math.max(0, math.abs(y - 24) - 10)
		local d = math.sqrt(dx * dx + dy * dy) - 8
		return P.ChassisBorder, 0.37 * math.clamp(1 - d / 6, 0, 1) ^ 2
	end)
end)
if not available then
	for _, img in images do
		img:Destroy()
	end
	table.clear(images)
end

local function image(parent: Instance, name: string, x: number, y: number, w: number, h: number, slice: Rect?)
	local obj = Instance.new("ImageLabel")
	obj.Name = name
	obj.BackgroundTransparency = 1
	obj.Position = offset(x, y)
	obj.Size = offset(w, h)
	obj.Active = false
	obj.ImageContent = Content.fromObject(images[name])
	if slice then
		obj.ScaleType = Enum.ScaleType.Slice
		obj.SliceCenter = slice
	end
	obj.Parent = parent
	return obj
end
local function shadow(parent: Instance, x: number, y: number, w: number, h: number)
	if available then
		image(parent, "SoftShadow", x - 6, y - 4, w + 12, h + 12, Rect.new(16, 16, 32, 32))
	else
		for i = 1, 2 do
			U.Frame(parent, "SoftShadow", x - i, y + 2, w + i * 2, h + i, P.ChassisBorder, 7).BackgroundTransparency = 0.86
				+ i * 0.03
		end
	end
end
local function clear(parent: Instance, name: string, x: number, y: number, w: number, h: number)
	local f = U.Frame(parent, name, x, y, w, h, P.ChassisBg)
	f.BackgroundTransparency = 1
	return f
end

-- Flat fallback uses the same two masks. Combine adjacent pixels of the same color.
local function flatNotch(parent: Frame, nx: number, w: number, inset: boolean)
	local paint = notch(w, inset)
	local clip = clear(parent, if inset then "NotchWide" else "NotchNarrow", nx, 0, w, Rim.height)
	for y = 0, Rim.height - 1 do
		local start = 0
		local last: Color3? = nil
		for x = 0, w do
			local color, alpha = paint(x + 0.5, y + 0.5)
			local nextColor = if x < w and alpha >= 0.5 then color else nil
			if nextColor ~= last then
				if last then
					U.Frame(clip, "Run", start, y, x - start, 1, last)
				end
				start = x
				last = nextColor
			end
		end
	end
end

function U.Chassis(parent: Instance, w: number, h: number)
	local wide, nx, nw = Rim.layout(w)
	local window = clear(parent, "Chassis", 0, 0, w, h)
	if available then
		-- Clip the top edge on either side of the cutout, leaving the world visible above it.
		local function section(x: number, y: number, width: number, height: number)
			local clip = clear(window, "ShellSection", x, y, width, height)
			clip.ClipsDescendants = true
			image(clip, "ChassisChamfer", -4 - x, -4 - y, w + 8, h + 8, Rect.new(32, 32, 64, 64))
		end
		section(-4, -4, nx + 4, 26)
		if wide then
			section(nx + nw, -4, w - nx - nw + 4, 26)
		end
		section(-4, Rim.height, w + 8, h + 4 - Rim.height)
		image(window, if wide then "NotchWide" else "NotchNarrow", nx, 0, nw, Rim.height, nil)
	else
		-- Leave the sky visible above the cut even without EditableImage.
		local function block(x: number, y: number, width: number, height: number)
			U.Frame(window, "Rim", x, y, width, height, P.ChassisBorder)
			U.Frame(window, "Light", x + 2, y + 2, width - 4, height - 4, P.ChassisHighlight)
			U.Frame(window, "Fill", x + 5, y + 5, width - 10, height - 10, P.ChassisBg)
		end
		local function wing(x: number, width: number, left: boolean)
			local gap = if left then 2 else 0
			U.Frame(window, "Wing", x, 0, width, 27, P.ChassisBorder)
			U.Frame(window, "WingRim", x + gap, 2, width - 2, 25, P.ChassisHighlight)
			U.Frame(window, "WingFill", x + (if left then 5 else 0), 5, width - 5, 22, P.ChassisBg)
		end
		block(0, Rim.height, w, h - Rim.height)
		wing(0, nx, true)
		if wide then
			wing(nx + nw, w - nx - nw, false)
		end
		U.Frame(window, "Join", nx, Rim.height, nw - (if wide then 0 else 5), 5, P.ChassisBg)
		flatNotch(window, nx, nw, wide)
	end
	return window
end

function U.Window(parent: Instance, w: number, h: number, headerHeight: number?, quiet: boolean?)
	local wide = Rim.layout(w)
	local titleHeight = headerHeight or T.HeaderHeight
	local bodyY = titleHeight + 26
	if not available then
		shadow(parent, 0, 0, w, h)
	end
	local window = U.Chassis(parent, w, h)
	local body: Frame
	if available then
		image(window, "BodyChamfer", 8, bodyY, w - 16, h - bodyY - 8, Rect.new(20, 20, 44, 44))
		body = clear(window, "Body", 8, bodyY, w - 16, h - bodyY - 8)
		local dots = image(body, "DotTile", 6, 5, w - 28, h - bodyY - 18, nil)
		dots.ScaleType = Enum.ScaleType.Tile
		dots.TileSize = offset(T.Pattern.Tile, T.Pattern.Tile)
		dots.ImageColor3 = P.DotPatternColor
		dots.ImageTransparency = if wide and not quiet then T.Pattern.Transparency else 0.93
		dots.ZIndex = 0
	else
		body = U.Frame(window, "Body", 8, bodyY, w - 16, h - bodyY - 8, P.BodyBg, 4)
		stroke(body, P.InkBorder, S.Ink).LineJoinMode = Enum.LineJoinMode.Bevel
	end
	local header = clear(window, "Header", 0, 16, w, titleHeight)
	U.Frame(window, "SeparatorLight", 4, bodyY - S.Separator - 2, w - 8, S.Separator, P.ChassisHighlight)
	U.Frame(window, "SeparatorDark", 4, bodyY - 2, w - 8, 2, P.ChassisBorder)
	body.ClipsDescendants = true
	return header, body
end

-- Huy hiệu kim loại trên Header (VD: "Xa lạ")
function U.Badge(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	title: string,
	size: number?
)
	local root = Instance.new("Frame")
	root.Name = name
	root.Position = offset(x, y)
	root.Size = offset(w, h)
	root.BackgroundTransparency = 1
	root.Parent = parent

	U.Frame(root, "Base", 0, 2, w, h - 2, P.ChassisBorder, 5, P.ChassisBorder, S.Thin)
	local face = U.Frame(root, "Face", 0, 0, w, h - 2, P.BadgeBg, 5, P.ChassisBorder, S.Thin)
	local rim = U.Frame(face, "Rim", 4, 1, w - 8, 1, P.BadgeHighlight)
	rim.BackgroundTransparency = 0.25
	U.Label(face, 6, 0, w - 12, h - 2, title, size or 21, P.TextLight, T.Typography.Bold)
	return root
end

-- Khung lõm trên Header (VD: khung "Ví 1.950")
function U.HeaderPill(parent: Instance, name: string, x: number, y: number, w: number, h: number)
	local pill = U.Frame(parent, name, x, y, w, h, P.HeaderPillBg, 7, P.ChassisHighlight, S.Thin)
	local inner = U.Frame(pill, "InnerShade", 4, 1, w - 8, 2, P.ChassisBorder)
	inner.BackgroundTransparency = 0.4
	return pill
end

-- CX-065: B is a currency emblem, independent of the display language.
function U.Coin(parent: Instance, x: number, y: number, diameter: number)
	local coin = U.Frame(parent, "Coin", x, y, diameter, diameter, P.BtnSecondary, diameter, P.CoinBorder, 1.5)
	local inner = U.Frame(coin, "Inner", 2, 2, diameter - 4, diameter - 4, P.BtnSecondary, diameter, P.CoinRim, 1)
	inner.BackgroundTransparency = 1

	local glyph =
		U.Label(coin, 0, 0, diameter, diameter, "B", math.floor(diameter * 0.82), P.CoinInk, T.Typography.Title)
	glyph.Name = "CurrencyMark"
	glyph.ZIndex = 2
	return coin
end

-- Đồng xu vàng sắc nét + số tiền dùng chung toàn game
function U.Money(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	value: number,
	size: number,
	color: Color3?,
	align: Enum.TextXAlignment?
)
	local text = Text.number(value)
	local diameter = math.min(h - 2, math.max(17, math.floor(size * 1.02)))
	local gap = math.max(4, math.floor(size * 0.22))

	local textW = math.ceil(#text * size * 0.56)
	local ok, measured = pcall(function()
		return TextService:GetTextSize(text, size, T.Typography.Bold, Vector2.new(w, h)).X
	end)
	if ok and measured > 0 then
		textW = math.ceil(measured) + 2
	end

	local maxTextW = math.max(16, w - diameter - gap)
	local usedW = math.min(maxTextW, textW)
	local start = if align == Enum.TextXAlignment.Left
		then x
		elseif align == Enum.TextXAlignment.Right then x + math.max(0, w - usedW - diameter - gap)
		else x + math.floor((w - usedW - diameter - gap) / 2)

	U.Coin(parent, start, y + math.floor((h - diameter) / 2), diameter)

	local labelW = if align == Enum.TextXAlignment.Left then maxTextW else usedW
	local lbl =
		U.Label(parent, start + diameter + gap, y, labelW, h, text, size, color or P.TextDark, T.Typography.Bold)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	return lbl
end

-- Khay lõm (lưới hàng bán, giỏ mua, túi ngực, balo, ô nhập số)
function U.Tray(parent: Instance, x: number, y: number, w: number, h: number)
	local tray = U.Frame(parent, "Well", x, y, w, h, P.TrayWellBg, R.Tray, P.TrayWellBorder, S.Thin)
	local topLip = U.Frame(tray, "TopLip", 4, 1, w - 8, 3, P.InkBorder, 2)
	topLip.BackgroundTransparency = 0.90
	local botLip = U.Frame(tray, "BottomLip", 4, h - 2, w - 8, 1, P.CardBg)
	botLip.BackgroundTransparency = 0.55
	return tray
end

-- Thẻ trắng nổi khối 2D (khung chi tiết món, panel phụ)
function U.Card(parent: Instance, x: number, y: number, w: number, h: number, r: number?, depth: number?)
	local d = depth or T.Depth.Card
	local radius = r or R.Card
	shadow(parent, x, y, w, h)
	U.Frame(parent, "Shadow", x, y + d, w, h, if depth then P.SlotBevelShadow else P.CardBevelShadow, radius)
	local card = U.Frame(parent, "Card", x, y, w, h, P.CardBg, radius, P.InkBorder, S.Ink)
	return card
end

-- Phím tắt dạng Keycap nổi khối 2D
function U.Keycap(parent: Instance, x: number, y: number, w: number, h: number, title: string)
	local root = Instance.new("Frame")
	root.Name = "Keycap_" .. title
	root.Position = offset(x, y)
	root.Size = offset(w, h)
	root.BackgroundTransparency = 1
	root.Parent = parent

	local d = T.Depth.Keycap
	U.Frame(root, "KeyBase", 0, d, w, h - d, P.CardBevelShadow, R.Button, P.InkBorder, S.Thin)
	local face = U.Frame(root, "KeyFace", 0, 0, w, h - d, P.CardBg, R.Button, P.InkBorder, S.Thin)
	U.Label(face, 3, 0, w - 6, h - d, title, 16, P.TextDark, T.Typography.Bold)
	return root
end

-- A single outlined shell surrounds the moving face and its highlight.
function U.Button(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	title: string,
	style: T.ButtonStyle,
	callback: () -> (),
	size: number?,
	touchHeight: number?
)
	local d = if h <= 34 then T.Depth.SmallButton else T.Depth.Button
	local root = clear(parent, name, x, y, w, h)
	shadow(root, 0, 0, w, h)
	local b = Instance.new("ImageButton")
	b.Name = "FaceButton"
	b.Image = ""
	b.Size = offset(w, h)
	b.BackgroundColor3 = style.base
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	corner(b, R.Button)
	stroke(b, P.InkBorder, S.Ink)
	b.Parent = root
	local top = U.Frame(b, "TopHighlight", 0, 0, w, h - d, style.highlight, R.Button)
	local face = U.Frame(b, "MainFace", 1, 2, w - 2, h - d - 2, style.face, R.Button - 1)
	-- Center against the complete button, independently of lip depth.
	local caption = U.Label(b, 4, 0, w - 8, h, title, size or 24, style.text, T.Typography.Bold)
	caption.Name = "Caption"
	caption.ZIndex = face.ZIndex + 1
	caption.TextXAlignment = Enum.TextXAlignment.Center
	caption.TextYAlignment = Enum.TextYAlignment.Center
	-- Keep the hit target stationary while the visible face moves on press.
	local inputButton = b
	if touchHeight and touchHeight > h then
		local target = Instance.new("ImageButton")
		target.Name = "TouchTarget"
		target.BackgroundTransparency = 1
		target.Image = ""
		target.AutoButtonColor = false
		target.Position = offset(0, (h - touchHeight) / 2)
		target.Size = offset(w, touchHeight)
		target.ZIndex = b.ZIndex + 1
		target.Parent = root
		b.Selectable = false
		b.Active = false
		inputButton = target
	end
	local isOver = false
	local isDown = false
	local function animate()
		local move = if isDown then 2 else 0
		local height = h - (if isDown then 1 else d)
		local info = TweenInfo.new(T.Motion.Press, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(b, info, { Position = offset(0, move) }):Play()
		TweenService:Create(top, info, { Size = offset(w, height) }):Play()
		TweenService:Create(face, info, {
			Size = offset(w - 2, height - 2),
			BackgroundColor3 = if isOver and not isDown
				then style.face:Lerp(style.highlight, T.Motion.Hover)
				else style.face,
		}):Play()
	end
	inputButton.MouseEnter:Connect(function()
		isOver = true
		animate()
	end)
	inputButton.MouseLeave:Connect(function()
		isOver = false
		isDown = false
		animate()
	end)

	local function isPress(input: InputObject)
		return input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.ButtonA
	end

	inputButton.InputBegan:Connect(function(input)
		if isPress(input) then
			isDown = true
			animate()
		end
	end)
	inputButton.InputEnded:Connect(function(input)
		if isPress(input) then
			isDown = false
			animate()
		end
	end)
	inputButton.Activated:Connect(callback)

	return root
end

-- Ô vật phẩm (ô trống chìm xuống, ô có đồ bật nổi trắng, ô chọn ôm sát viền cam chiến thuật)
function U.ItemSlot(
	parent: Instance,
	x: number,
	y: number,
	s: number,
	view: Cell.View?,
	footer: number,
	selected: boolean?,
	plain: boolean?,
	width: number?
)
	local w = width or s
	if not view then
		local empty = U.Frame(parent, "Empty", x, y, w, s, P.EmptySlotBg, R.Slot, P.EmptySlotBorder, S.Thin)
		local shade = U.Frame(empty, "TopShade", 3, 1, w - 6, 2, P.InkBorder)
		shade.BackgroundTransparency = 0.92
		return empty
	end

	local slot = if plain
		then U.Frame(parent, "Preview", x, y, w, s, P.CardBg, R.Slot, P.InkBorder, S.Ink)
		else U.Card(parent, x, y, w, s, R.Slot, T.Depth.Slot)

	if selected then
		local border = slot:FindFirstChildOfClass("UIStroke")
		if border then
			border.Color = P.AccentSelect
			border.Thickness = S.Selected
		end
		for _, dx in { -1, 1 } do
			for _, dy in { -1, 1 } do
				local left = if dx < 0 then -6 else w + 3
				local top = if dy < 0 then -6 else s + 3
				local hx = if dx < 0 then -1 else w - 15
				local vy = if dy < 0 then -1 else s - 15
				U.Frame(slot, "Bracket", hx, top, 16, 3, P.AccentSelect, 1).ZIndex = 4
				U.Frame(slot, "Bracket", left, vy, 3, 16, P.AccentSelect, 1).ZIndex = 4
				local diagonal = U.Frame(slot, "Bracket", left - dx * 2.5, top - dy * 2.5, 3, 9, P.AccentSelect)
				diagonal.Rotation = 45 * dx * dy
				diagonal.ZIndex = 4
			end
		end
	end

	local h = s - footer - 10
	local art = view.atlasArt
	local wide = w >= s * 1.5
	local large = if wide then w > 154 else s > 72
	if view.itemId and (wide or large) then
		if game:GetService("UserInputService").TouchEnabled then
			art = art or Art.forItem(view.itemId)
		else
			art = Art.forItem(view.itemId, wide, large) or art
		end
	end
	local turned = view.turn == true and view.itemId ~= nil and Art.hasTurned(view.itemId)
	if turned or art or view.image or view.modelIcon then
		local icon = Instance.new("ImageLabel")
		icon.Name = "Icon"
		icon.BorderSizePixel = 0
		icon.BackgroundTransparency = 1
		icon.Position = offset(5, 4)
		icon.Size = offset(w - 10, h)
		icon.ScaleType = Enum.ScaleType.Fit
		icon.Parent = slot
		if turned then
			Art.displayTurned(icon, view.itemId :: string)
		elseif art then
			Art.display(icon, art)
		elseif view.image then
			icon.Image = view.image
			if view.nameKey then
				local fallback = U.Label(slot, 4, 3, w - 8, h, Text.get(view.nameKey), 15)
				-- IsLoaded can change without a property signal in Studio. Only show a name if loading fails.
				fallback.Visible = false
				task.spawn(function()
					local ok = pcall(function()
						game:GetService("ContentProvider"):PreloadAsync({ icon })
					end)
					if icon.Parent and (not ok or not icon.IsLoaded) then
						icon:GetPropertyChangedSignal("IsLoaded"):Connect(function()
							fallback.Visible = not icon.IsLoaded
						end)
						fallback.Visible = not icon.IsLoaded
					end
				end)
			end
		elseif view.modelIcon then
			view.modelIcon(icon)
		end
	elseif view.nameKey then
		U.Label(slot, 4, 3, w - 8, h, Text.get(view.nameKey), 15)
	end

	if not plain and view.tierColors then
		local strip = U.Frame(slot, "Tier", 3, s - 6, w - 6, 4, P.CardBg, R.Strip)
		Cell.paint(strip, view.tierColors)
	end

	return slot
end

-- Các component chuẩn cho màn hình tiếp theo (Trang bị, Bản đồ, Menu Dev)
function U.ProgressBar(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	fraction: number,
	fillColor: Color3?
)
	local bar = U.Frame(parent, name, x, y, w, h, P.EmptySlotBg, math.floor(h / 2), P.EmptySlotBorder, S.Thin)
	bar.ClipsDescendants = true
	local clamped = math.clamp(fraction, 0, 1)
	if clamped > 0 then
		local fillW = math.max(h, math.floor((w - 2) * clamped))
		local fill = U.Frame(bar, "Fill", 1, 1, fillW, h - 2, fillColor or P.AccentSelect, math.floor(h / 2))
		local rim = U.Frame(fill, "Rim", 3, 1, math.max(2, fillW - 6), 2, P.CardBg, 1)
		rim.BackgroundTransparency = 0.65
	end
	return bar
end

function U.Toggle(parent: Instance, name: string, x: number, y: number, on: boolean, callback: () -> ())
	local w, h = 52, 28
	local track = Instance.new("ImageButton")
	track.Name = name
	track.Position = offset(x, y)
	track.Size = offset(w, h)
	track.BackgroundColor3 = if on then P.BtnConfirm else P.EmptySlotBg
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.Image = ""
	corner(track, h)
	stroke(track, P.InkBorder, S.Ink)
	track.Parent = parent

	local knobX = if on then w - h + 3 else 3
	U.Frame(track, "Knob", knobX, 3, h - 6, h - 6, P.CardBg, h, P.InkBorder, S.Thin)
	track.Activated:Connect(callback)
	return track
end

function U.Tab(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	title: string,
	active: boolean,
	callback: () -> (),
	size: number?
)
	return U.Button(
		parent,
		name,
		x,
		y,
		w,
		h,
		title,
		if active then T.Button.Dark else T.Button.Neutral,
		callback,
		size or 20
	)
end

return U
