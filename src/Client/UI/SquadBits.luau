--!strict
-- Mảnh hình dùng chung cho bảng điều khiển ở bãi xe, danh sách mời và thẻ lời mời (bản vẽ GĐ3.1-1a, 1b, 2; nguồn
-- docs/design/GD3/nguon/gd3.html). Px của bản vẽ = offset Roblox ở UIScale 1 (như bộ khung UI mẫu C).
--   * Chữ Kanit cỡ theo px bản vẽ (Style.textSize), không viết cứng chữ: bên gọi truyền chữ đã dịch hay tên người.
--   * Dấu tích, dấu nhân, gạch ngang, dấu cộng vẽ bằng thanh Frame (không phụ thuộc font).
--   * Viền nét đứt (ô mức độ không có, chỗ trống) dựng lại khi khung đổi cỡ (UI/Dashed).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MateView = require(ReplicatedStorage.Shared.Util.MateView)
local SquadPanel = require(ReplicatedStorage.Shared.Util.SquadPanel)
local Dashed = require(script.Parent.Dashed)
local KeyChip = require(script.Parent.KeyChip)
local Panel = require(script.Parent.Kit.Panel)
local Style = require(script.Parent.Kit.Style)
local Tokens = require(script.Parent.Kit.Tokens)

local SquadBits = {}

SquadBits.OUTLINE = Color3.fromHex(Tokens.color.outline)
SquadBits.TEXT = Color3.fromHex(Tokens.color.frameText)
SquadBits.DIM = Color3.fromHex(Tokens.color.frameTextDim)
SquadBits.ACCENT = Color3.fromHex(Tokens.color.accent)
SquadBits.RED = Color3.fromHex("#C62828") -- chữ và viền báo lỗi (.cr.bad, .mb.bad)
SquadBits.RED_BG = Color3.fromHex("#FFE9E6")
SquadBits.WHITE = Color3.new(1, 1, 1)
-- Màu nhãn mức độ (gd3-js.js LVC).
SquadBits.LEVEL = {
	easy = Color3.fromHex("#3FAE6A"),
	normal = Color3.fromHex("#E0A020"),
	hard = Color3.fromHex("#E0483C"),
} :: { [string]: Color3 }
-- Màu ảnh đại diện theo người (bản vẽ dùng màu cố định theo tên; ở đây theo userId cho ổn định).
local AVATAR = { "#F08A3C", "#4C9BF0", "#A66BF0", "#3FAE6A", "#E25A8A", "#7D8796" }

local WEIGHT: { [number]: Enum.FontWeight } = {
	[600] = Enum.FontWeight.SemiBold,
	[700] = Enum.FontWeight.Bold,
	[800] = Enum.FontWeight.ExtraBold,
}

export type TextOptions = {
	name: string,
	text: string,
	px: number,
	weight: number?,
	color: Color3?,
	wrap: boolean?,
	xAlign: Enum.TextXAlignment?,
	order: number?,
	parent: Instance?,
}

-- Một dòng chữ (đã dịch, hay tên người). wrap = true: rộng theo khung cha, cao theo chữ.
function SquadBits.text(options: TextOptions): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = options.name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.FontFace = Font.new(Tokens.font.family, WEIGHT[options.weight or 600] or Enum.FontWeight.SemiBold)
	label.TextSize = Style.textSize(options.px)
	label.TextColor3 = options.color or SquadBits.TEXT
	label.TextXAlignment = options.xAlign or Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Text = options.text
	label.LayoutOrder = options.order or 0
	if options.wrap then
		label.TextWrapped = true
		label.Size = UDim2.fromScale(1, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
	else
		label.Size = UDim2.fromOffset(0, 0)
		label.AutomaticSize = Enum.AutomaticSize.XY
	end
	if options.parent then
		label.Parent = options.parent
	end
	return label
end

export type BoxOptions = {
	name: string,
	parent: Instance?,
	order: number?,
	color: Color3?,
	transparency: number?,
	stroke: Color3?,
	strokeWidth: number?,
	strokeTransparency: number?,
	radius: number?,
	padX: number?,
	padY: number?,
	-- Bố cục con: "v" xếp dọc, "h" xếp ngang, nil không có.
	list: ("v" | "h")?,
	gap: number?,
	width: UDim?, -- mặc định cả bề rộng cha
	height: number?, -- mặc định cao theo nội dung
}

-- Khung bo góc có viền trong, đệm và bố cục con.
function SquadBits.box(options: BoxOptions): Frame
	local frame = Instance.new("Frame")
	frame.Name = options.name
	frame.LayoutOrder = options.order or 0
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = options.color or SquadBits.WHITE
	frame.BackgroundTransparency = options.transparency or (if options.color then 0 else 1)
	local width = options.width or UDim.new(1, 0)
	if options.height then
		frame.Size = UDim2.new(width, UDim.new(0, options.height))
	else
		frame.Size = UDim2.new(width, UDim.new(0, 0))
		frame.AutomaticSize = Enum.AutomaticSize.Y
	end
	if options.radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, options.radius)
		corner.Parent = frame
	end
	if options.stroke then
		local stroke = Instance.new("UIStroke")
		stroke.Name = "Rim"
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
		stroke.Color = options.stroke
		stroke.Thickness = options.strokeWidth or 2
		stroke.Transparency = options.strokeTransparency or 0
		stroke.Parent = frame
	end
	local inset = if options.stroke then options.strokeWidth or 2 else 0
	if options.padX or options.padY or inset > 0 then
		local padding = Instance.new("UIPadding")
		local x = UDim.new(0, (options.padX or 0) + inset)
		local y = UDim.new(0, (options.padY or 0) + inset)
		padding.PaddingLeft, padding.PaddingRight = x, x
		padding.PaddingTop, padding.PaddingBottom = y, y
		padding.Parent = frame
	end
	if options.list then
		local list = Instance.new("UIListLayout")
		list.FillDirection = if options.list == "h" then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, options.gap or 0)
		if options.list == "h" then
			list.VerticalAlignment = Enum.VerticalAlignment.Center
		end
		list.Parent = frame
	end
	if options.parent then
		frame.Parent = options.parent
	end
	return frame
end

-- Tích mọi UIScale từ khung lên tới ScreenGui (UIScale của màn và FitScale của bảng): đổi AbsoluteSize về px ở
-- UIScale 1. Chạy thử 23/12: chỉ chia UIScale của màn thì nét đứt nhỏ hơn khung khi bảng bị thu nhỏ.
function SquadBits.totalScale(object: Instance): number
	local scale = 1
	local node: Instance? = object
	while node do
		local own = node:FindFirstChildOfClass("UIScale")
		if own then
			scale *= own.Scale
		end
		if node:IsA("ScreenGui") then
			break
		end
		node = node.Parent
	end
	return math.max(scale, 0.01)
end

-- Vùng chạm trong suốt quanh một nút nhỏ, luôn ít nhất `min` px THẬT trên màn (sau mọi UIScale): nút vẽ nhỏ và bảng
-- thu nhỏ cho vừa màn thì vùng chạm vẫn đủ ngón tay (chạy thử hai người 23/12: ✕ trên điện thoại còn khoảng 28).
function SquadBits.hitArea(parent: GuiObject, min: number, onClick: () -> ()): TextButton
	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.Text = ""
	hit.BackgroundTransparency = 1
	hit.AnchorPoint = Vector2.new(0.5, 0.5)
	hit.Position = UDim2.fromScale(0.5, 0.5)
	hit.Size = UDim2.fromOffset(min, min)
	hit.ZIndex = 5
	hit.Activated:Connect(onClick)
	local function fit()
		local offset = hit.Size.X.Offset
		local real = hit.AbsoluteSize.X
		if offset <= 0 or real <= 0 then
			return
		end
		-- real / offset là tỉ lệ của mọi UIScale phía trên; cỡ mới không đổi tỉ lệ đó nên chỉ đặt lại một lần.
		local want = math.ceil(math.max(min, parent.AbsoluteSize.X) / (real / offset))
		if math.abs(want - offset) >= 1 then
			hit.Size = UDim2.fromOffset(want, want)
		end
	end
	hit:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	hit.Parent = parent
	fit()
	return hit
end

-- Viền nét đứt theo cỡ thật của khung (chia UIScale của màn), dựng lại khi khung đổi cỡ.
function SquadBits.dashed(frame: GuiObject, color: Color3, thickness: number, transparency: number?)
	local style: Dashed.Style = { color = color, thickness = thickness, dash = 7, gap = 5, transparency = transparency }
	local function rebuild()
		local size = frame.AbsoluteSize / SquadBits.totalScale(frame)
		if size.X > 0 and size.Y > 0 then
			Dashed.rect(frame, math.floor(size.X), math.floor(size.Y), style)
		end
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(rebuild)
	frame.AncestryChanged:Connect(rebuild)
	task.defer(rebuild)
end

-- Thanh bo tròn, quay `angle` độ quanh tâm, đặt ở (x, y) theo phần của khung cha.
local function bar(parent: Instance, x: number, y: number, length: number, width: number, angle: number, color: Color3)
	local piece = Instance.new("Frame")
	piece.Name = "Bar"
	piece.AnchorPoint = Vector2.new(0.5, 0.5)
	piece.Position = UDim2.fromScale(x, y)
	piece.Size = UDim2.fromOffset(length, width)
	piece.Rotation = angle
	piece.BackgroundColor3 = color
	piece.BorderSizePixel = 0
	piece.ZIndex = 3
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = piece
	piece.Parent = parent
end

export type Glyph = "check" | "x" | "minus" | "plus"

-- Dấu vẽ bằng thanh trong khung vuông `size`.
function SquadBits.glyph(parent: Instance, kind: Glyph, size: number, color: Color3)
	local width = math.max(2, math.floor(size / 5 + 0.5))
	if kind == "check" then
		bar(parent, 0.38, 0.6, size * 0.42, width, 45, color)
		bar(parent, 0.6, 0.46, size * 0.7, width, -50, color)
	elseif kind == "x" then
		bar(parent, 0.5, 0.5, size * 0.72, width, 45, color)
		bar(parent, 0.5, 0.5, size * 0.72, width, -45, color)
	elseif kind == "minus" then
		bar(parent, 0.5, 0.5, size * 0.62, width, 0, color)
	else
		bar(parent, 0.5, 0.5, size * 0.7, width, 0, color)
		bar(parent, 0.5, 0.5, size * 0.7, width, 90, color)
	end
end

-- Chấm tròn đầu dòng điều kiện (gd3-js.js dot): xanh tích, đỏ nhân, xám gạch.
function SquadBits.dot(parent: Instance, kind: "ok" | "bad" | "none", size: number, order: number?): Frame
	local frame = Instance.new("Frame")
	frame.Name = "Dot"
	frame.LayoutOrder = order or 0
	frame.Size = UDim2.fromOffset(size, size)
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 =
		Color3.fromHex(if kind == "ok" then "#57C46A" elseif kind == "bad" then "#EF4040" else "#CFD4DC")
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = frame
	local rim = Instance.new("UIStroke")
	rim.Color = SquadBits.OUTLINE
	rim.Thickness = 2
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Parent = frame
	local glyph: Glyph = if kind == "ok" then "check" elseif kind == "bad" then "x" else "minus"
	SquadBits.glyph(frame, glyph, size * 0.62, if kind == "none" then SquadBits.OUTLINE else SquadBits.WHITE)
	frame.Parent = parent
	return frame
end

-- Ảnh đại diện tròn: chữ cái đầu của tên (tên người, không dịch).
function SquadBits.avatar(parent: Instance, userId: number, name: string, size: number, order: number?): Frame
	local frame = Instance.new("Frame")
	frame.Name = "Avatar"
	frame.LayoutOrder = order or 0
	frame.Size = UDim2.fromOffset(size, size)
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = Color3.fromHex(AVATAR[(userId % #AVATAR) + 1])
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = frame
	local rim = Instance.new("UIStroke")
	rim.Color = SquadBits.OUTLINE
	rim.Thickness = 2
	rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	rim.Parent = frame
	local first = MateView.initial(name) -- tên rỗng (server chưa tra được) thì "?"
	local letter = SquadBits.text({
		name = "Letter",
		text = first,
		px = math.floor(size * 0.43 + 0.5),
		weight = 800,
		color = SquadBits.WHITE,
		xAlign = Enum.TextXAlignment.Center,
		parent = frame,
	})
	letter.AutomaticSize = Enum.AutomaticSize.None
	letter.Size = UDim2.fromScale(1, 1)
	frame.Parent = parent
	return frame
end

export type ButtonVariant = "primary" | "secondary" | "danger" | "neutral" | "disabled"

export type ButtonOptions = {
	name: string,
	text: string,
	variant: ButtonVariant,
	height: number,
	px: number,
	radius: number,
	lip: number?, -- bóng dưới (mặc định 2 như .sbtn; nút lớn 4)
	padX: number?,
	width: UDim?, -- nil: rộng theo chữ
	stroke: number?,
	glyph: Glyph?,
	keyName: string?, -- chữ phím cạnh chữ (Enum.KeyCode), chỉ hiện khi có bàn phím
	order: number?,
	parent: Instance?,
}

export type SquadButton = {
	instance: TextButton,
	activated: RBXScriptSignal,
	setText: (text: string) -> (),
}

-- Nút có mặt chuyển màu, viền, bóng dưới như bộ khung (màu theo Kit/Style, trạng thái rê, nhấn).
function SquadBits.button(options: ButtonOptions): SquadButton
	local lipDepth = options.lip or 2
	local stroke = options.stroke or 2
	local root = Instance.new("TextButton")
	root.Name = options.name
	root.Text = ""
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.LayoutOrder = options.order or 0
	root.Selectable = true
	local width = options.width
	if width then
		root.Size = UDim2.new(width, UDim.new(0, options.height))
	else
		root.Size = UDim2.fromOffset(0, options.height)
		root.AutomaticSize = Enum.AutomaticSize.X
	end
	local disabled = options.variant == "disabled"
	root.Interactable = not disabled

	-- Gờ và mặt theo cỡ nút (Scale); hàng chữ nằm trên cùng và quyết bề rộng khi nút rộng theo chữ (AutomaticSize
	-- bỏ qua con cỡ theo Scale).
	local lip = Panel.lip(root, options.radius, lipDepth)
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.fromScale(1, 1)
	face.ZIndex = 1
	local look = if disabled then Tokens.buttonDisabled else Style.buttonColors(options.variant :: Tokens.ButtonVariant)
	local gradient = Panel.decorate(face, options.radius, look.top, look.bottom)
	local rim = face:FindFirstChildOfClass("UIStroke")
	if rim then
		rim.Thickness = stroke
	end
	face.Parent = root

	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundTransparency = 1
	row.ZIndex = 2
	row.Size = if width then UDim2.fromScale(1, 1) else UDim2.fromScale(0, 1)
	row.AutomaticSize = if width then Enum.AutomaticSize.None else Enum.AutomaticSize.X
	row.Parent = root
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, (options.padX or 10) + stroke)
	padding.PaddingRight = UDim.new(0, (options.padX or 10) + stroke)
	padding.Parent = row
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 5)
	list.Parent = row

	local color = Color3.fromHex(look.text)
	if options.glyph then
		local holder = Instance.new("Frame")
		holder.Name = "Glyph"
		holder.BackgroundTransparency = 1
		local size = math.floor(options.px * 0.95 + 0.5)
		holder.Size = UDim2.fromOffset(size, size)
		holder.LayoutOrder = 1
		holder.Parent = row
		SquadBits.glyph(holder, options.glyph, size, color)
	end
	local label = SquadBits.text({
		name = "Label",
		text = options.text,
		px = options.px,
		weight = 800,
		color = color,
		order = 2,
		parent = row,
	})
	if look.outlined then
		local outline = Instance.new("UIStroke")
		outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		outline.Color = SquadBits.OUTLINE
		outline.Thickness = if options.px >= 16 then 2 else 1.5
		outline.LineJoinMode = Enum.LineJoinMode.Round
		outline.Parent = label
	end
	if options.keyName then
		local chip = KeyChip(options.keyName, row)
		chip.LayoutOrder = 3
	end

	local function refresh()
		if disabled then
			return
		end
		local state = root.GuiState
		local now: Style.ButtonState = if state == Enum.GuiState.Press
			then "press"
			elseif state == Enum.GuiState.Hover then "hover"
			else "idle"
		local colors = Style.button(options.variant :: Tokens.ButtonVariant, now)
		gradient.Color = ColorSequence.new(Color3.fromHex(colors.top), Color3.fromHex(colors.bottom))
		local sink = UDim2.fromOffset(0, if now == "press" then lipDepth else 0)
		face.Position = sink
		row.Position = sink
		lip.Visible = now ~= "press"
	end
	root:GetPropertyChangedSignal("GuiState"):Connect(refresh)
	refresh()
	if disabled then
		lip.Visible = false
	end
	if options.parent then
		root.Parent = options.parent
	end
	return {
		instance = root,
		activated = root.Activated,
		setText = function(text: string)
			label.Text = text
		end,
	}
end

-- Vương miện nhỏ cạnh "Trưởng tổ đội" (gd3-js.js crown: vàng #FFD23C, viền màu viền), vẽ bằng khung: thân và ba răng.
function SquadBits.crown(parent: Instance, size: number, order: number?): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Crown"
	holder.LayoutOrder = order or 0
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(size, size)
	local gold = Color3.fromHex("#FFD23C")
	local function piece(x: number, y: number, w: number, h: number, rotation: number)
		local part = Instance.new("Frame")
		part.BorderSizePixel = 0
		part.BackgroundColor3 = gold
		part.AnchorPoint = Vector2.new(0.5, 0.5)
		part.Position = UDim2.fromScale(x, y)
		part.Size = UDim2.fromScale(w, h)
		part.Rotation = rotation
		local rim = Instance.new("UIStroke")
		rim.Color = SquadBits.OUTLINE
		rim.Thickness = 1.5
		rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rim.Parent = part
		part.Parent = holder
	end
	piece(0.2, 0.42, 0.22, 0.22, 45)
	piece(0.5, 0.32, 0.24, 0.24, 45)
	piece(0.8, 0.42, 0.22, 0.22, 45)
	piece(0.5, 0.7, 0.86, 0.36, 0)
	holder.Parent = parent
	return holder
end

-- Ổ khóa nhỏ (ô PvP "Sắp có"): quai tròn và thân.
function SquadBits.lock(parent: Instance, size: number, color: Color3, order: number?): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Lock"
	holder.LayoutOrder = order or 0
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(size, size)
	local shackle = Instance.new("Frame")
	shackle.Name = "Shackle"
	shackle.BackgroundTransparency = 1
	shackle.AnchorPoint = Vector2.new(0.5, 0)
	shackle.Position = UDim2.fromScale(0.5, 0)
	shackle.Size = UDim2.fromScale(0.56, 0.6)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = shackle
	local ring = Instance.new("UIStroke")
	ring.Color = color
	ring.Thickness = math.max(1.5, size / 7)
	ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ring.Parent = shackle
	shackle.Parent = holder
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BorderSizePixel = 0
	body.BackgroundColor3 = color
	body.AnchorPoint = Vector2.new(0.5, 1)
	body.Position = UDim2.fromScale(0.5, 1)
	body.Size = UDim2.fromScale(0.8, 0.55)
	local bodyRound = Instance.new("UICorner")
	bodyRound.CornerRadius = UDim.new(0, 2)
	bodyRound.Parent = body
	body.ZIndex = 2
	body.Parent = holder
	holder.Parent = parent
	return holder
end

-- Thu nhỏ `root` (một khung giữa màn của `gui`) cho vừa màn khi nội dung cao hay rộng hơn chỗ trống, chừa `margin` px mỗi
-- phía. `gui` đặt ScreenInsets = CoreUISafeInsets nên vùng của nó đã trừ thanh trên của Roblox (chạy thử 23/12: bảng
-- điện thoại cao 538 tràn màn; lần sửa đầu tính GetGuiInset ra 0, nút ✕ nằm dưới thanh Roblox, không bấm được).
function SquadBits.fitToScreen(gui: ScreenGui, root: GuiObject, margin: number)
	local fit = root:FindFirstChild("FitScale") :: UIScale?
	if fit == nil then
		local made = Instance.new("UIScale")
		made.Name = "FitScale"
		made.Parent = root
		fit = made
	end
	local scale = fit :: UIScale
	local function apply()
		local kit = gui:FindFirstChildOfClass("UIScale")
		local kitScale = if kit then math.max(kit.Scale, 0.01) else 1
		local current = math.max(scale.Scale, 0.01)
		local natural = root.AbsoluteSize / current -- px màn hình khi chưa thu nhỏ
		local available = gui.AbsoluteSize - Vector2.one * (2 * margin * kitScale)
		if natural.X <= 0 or natural.Y <= 0 or available.X <= 0 or available.Y <= 0 then
			return
		end
		local wanted = math.min(1, available.X / natural.X, available.Y / natural.Y)
		local nextScale = SquadPanel.fitScale(scale.Scale, wanted)
		if nextScale ~= scale.Scale then
			scale.Scale = nextScale
		end
	end
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		task.defer(apply)
	end)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(apply)
	task.defer(apply)
end

return SquadBits
