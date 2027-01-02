--!strict
-- Ô đồ của bộ khung UI mẫu C: 62 × 62 (ô trang bị 79 × 62, ô dùng nhanh 54), bo 12, viền 3.
-- Trạng thái: trống, có đồ, có số chồng, rê chuột, đang chọn (viền màu nhấn 4), bị khóa (ổ khóa, mờ 50%),
-- vạch cấp 4 px ở chân ô. Ô không đọc dữ liệu game: màn gọi đổi món thành View rồi gọi `set`.
-- Bấm (chuột, chạm, tay cầm): nối `activated`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Art = require(script.Parent.Parent.DevCollectibleIcons)
local Label = require(script.Parent.Label)
local Style = require(script.Parent.Style)
local Tokens = require(script.Parent.Tokens)

export type View = {
	nameKey: string?, -- tên món (khóa chuỗi), hiện khi chưa có ảnh
	itemId: string?,
	atlasArt: { key: string?, content: Content, offset: Vector2, size: Vector2 }?,
	ammoArt: boolean?,
	modelIcon: ((GuiObject) -> ())?,
	image: string?, -- ảnh món (rbxassetid://...), khi đã có icon
	count: number?, -- số chồng; nil thì không hiện
	-- Chữ góc dưới phải đã định dạng (độ bền "55/60", số viên trong băng); có thì thay cho count.
	countText: string?,
	tierColor: Color3?, -- màu vạch cấp; nil thì không có vạch
	-- Vạch bậc nhiều màu (bậc 7 cầu vồng, Style.tierColors): có thì thay cho tierColor (GĐ1.6).
	tierColors: { Color3 }?,
	chip: number?, -- số cấp trong ô màu góc trên trái (giáp, đạn, đồ sửa giáp; bản vẽ GĐ1.6 1a chú thích 2)
	chipColors: { Color3 }?, -- màu ô số cấp (một màu, hoặc các mốc cầu vồng)
	tagged: boolean?, -- mác khóa vàng góc trên phải (đồ khởi đầu, đồ nhiệm vụ; bản vẽ 1b khung 1)
	dimmed: boolean?, -- mờ cả ô như ô bị khóa nhưng không có ổ khóa (ô dùng nhanh đã hết món)
	-- Độ bền thấp (bản vẽ 1b khung 1): "low" số góc dưới màu cam, "broken" số đỏ và vết nứt đỏ cạnh trái.
	wear: string?,
	big: boolean?, -- món 2 ô (súng lớn, D-178)
	turn: boolean?, -- món 2 ô đang xoay dọc: ô cao gấp đôi, ảnh vẽ đứng (nòng lên trên)
	plus: number?, -- chip tối "+N" góc dưới phải: số ngăn dùng nhanh túi đeo ngực thêm (bản vẽ GĐ1.6 bản 6)
}

-- Khi đang kéo một món qua ô: nhận được (viền xanh lá) hay không (mờ, dấu cấm). Bản vẽ GĐ1.6 1b khung 2.
export type DropState = "accept" | "reject"

export type Options = {
	name: string,
	width: number?, -- mặc định 62
	height: number?, -- mặc định bằng width
	chipScale: number?, -- phóng to ô số cấp khi cả cửa sổ bị thu nhỏ (thẻ Sửa trên điện thoại); mặc định 1
	layoutOrder: number?,
	parent: Instance?,
	-- Ngăn dùng nhanh (bản vẽ GĐ1.6 bản 6, Tuán 20/12 "toàn bộ phải có màu giống nhau"): ô luôn trắng, có đồ
	-- hay trống; số phím to màu xám giữa ô khi trống, nhỏ ở góc trên phải khi có đồ (setKeyMark).
	pouch: boolean?,
}

export type Cell = {
	instance: TextButton,
	activated: RBXScriptSignal,
	set: (View?) -> (),
	setSelected: (boolean) -> (),
	setLocked: (boolean) -> (),
	-- Chữ nhỏ góc trên trái: tên ô trang bị (khóa chuỗi) hoặc số phím của ô dùng nhanh.
	setCornerKey: (key: string?) -> (),
	setCornerValue: (value: string?) -> (),
	-- Số phím của ngăn dùng nhanh (ô tạo với pouch = true).
	setKeyMark: (value: string?) -> (),
	-- Hình mờ của món hợp ô khi ô trống (ô trang bị, bản vẽ 1a: "ô trống ghi tên ô và hình mờ").
	setGhost: (image: string?) -> (),
	-- Đổi cỡ ô (ô túi ngực, ô balo 100 trên máy tính, 62 trên điện thoại); ảnh món đổi theo.
	setSize: (width: number, height: number?) -> (),
	-- Giữ trạng thái rê chuột (màn xem thử); nil thì theo chuột.
	forceHover: (boolean?) -> (),
	setDropState: (DropState?) -> (),
}

local Cell = {}

-- Studio có thể đổi IsLoaded mà không phát tín hiệu. Dùng chung một lượt kiểm tra
-- cho các ô có cả ảnh lẫn tên, chỉ cập nhật nhãn khi trạng thái ảnh thay đổi.
local watched: { [ImageLabel]: (boolean) -> () } = {}
local checking = false

local function watch(icon: ImageLabel, update: (boolean) -> ())
	watched[icon] = update
	if checking then
		return
	end
	checking = true
	task.defer(function()
		while next(watched) do
			task.wait(0.2)
			for image, sync in watched do
				sync(image.IsLoaded)
			end
		end
		checking = false
	end)
end

local CHIP = 18 -- ô số cấp (bản vẽ: 18 px, bo 5, viền 2)
-- Mác khóa vàng góc trên phải (bản vẽ GĐ2.6-1b ô 4): thẻ chữ nhật nhỏ có đầu nhọn bên phải và lỗ tròn, không
-- phải hình thoi to (lượt chụp PC 23/12).
local TAG_WIDTH = 18
local TAG_HEIGHT = 12
local ACCEPT = "#3FC23F" -- viền ô nhận được món đang kéo (màu nút chính)
local KEY_MARK = "#B4BAC6" -- số phím to của ngăn dùng nhanh trống
local GHOST_TRANSPARENCY = 0.82 -- hình mờ của ô trang bị trống
local BIG_ICON = 0.8 -- ô từ 90 trở lên (ô trang bị 110, ô túi ngực và balo 100): ảnh chiếm 80% như bản vẽ
local WIDE = 1.6 -- ô rộng (súng 226 × 110): ảnh rộng 87%, cao 80%
local TAG_COLOR = "#F5C518"
local WEAR_LOW = Tokens.bar.hunger -- cam, như số "12/60" của bản vẽ
local WEAR_BROKEN = Tokens.color.accent -- đỏ, như số "0/60" và vết nứt của bản vẽ

-- Vết nứt đỏ hình tia chớp cạnh trái ô (món hết độ bền: vẫn mặc, không chặn gì).
local function makeCrack(parent: Instance): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Crack"
	holder.AnchorPoint = Vector2.new(0, 0.5)
	holder.Position = UDim2.new(0, 7, 0.5, 4)
	holder.Size = UDim2.fromOffset(8, 18)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 4
	holder.Visible = false
	local segments = { { 4, 2, 25 }, { 4, 9, -35 }, { 4, 16, 25 } }
	for index, segment in segments do
		local bar = Instance.new("Frame")
		bar.Name = `Segment{index}`
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromOffset(segment[1], segment[2])
		bar.Size = UDim2.fromOffset(3, 8)
		bar.Rotation = segment[3]
		bar.BackgroundColor3 = Color3.fromHex(WEAR_BROKEN)
		bar.BorderSizePixel = 0
		bar.ZIndex = 4
		bar.Parent = holder
	end
	holder.Parent = parent
	return holder
end

-- Tô một khung một màu, hoặc nhiều màu trái sang phải bằng UIGradient (mốc cách đều, đứng yên).
function Cell.paint(frame: GuiObject, colors: { Color3 })
	local gradient = frame:FindFirstChildOfClass("UIGradient")
	if #colors <= 1 then
		frame.BackgroundColor3 = colors[1] or Color3.new(1, 1, 1)
		if gradient then
			gradient:Destroy()
		end
		return
	end
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	if gradient == nil then
		local made = Instance.new("UIGradient")
		made.Parent = frame
		gradient = made
	end
	local keys: { ColorSequenceKeypoint } = {}
	for index, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	(gradient :: UIGradient).Color = ColorSequence.new(keys)
end

local LOCK_BOX = 42 -- ổ khóa vẽ trong hộp 42 px như icon của bản vẽ

local function makeLock(parent: Instance, box: number): Frame
	local lockColor = Color3.fromHex(Tokens.color.lock)
	local holder = Instance.new("Frame")
	holder.Name = "Lock"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(LOCK_BOX, LOCK_BOX)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 3
	local scale = Instance.new("UIScale")
	scale.Scale = box / LOCK_BOX
	scale.Parent = holder

	-- Quai: vòng chữ U, nửa dưới nằm sau thân khóa.
	local shackle = Instance.new("Frame")
	shackle.Name = "Shackle"
	shackle.AnchorPoint = Vector2.new(0.5, 0)
	shackle.Position = UDim2.new(0.5, 0, 0, 5)
	shackle.Size = UDim2.fromOffset(18, 24)
	shackle.BackgroundTransparency = 1
	shackle.ZIndex = 3
	local shackleCorner = Instance.new("UICorner")
	shackleCorner.CornerRadius = UDim.new(0, 9)
	shackleCorner.Parent = shackle
	local shackleStroke = Instance.new("UIStroke")
	shackleStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	shackleStroke.Color = lockColor
	shackleStroke.Thickness = 4
	shackleStroke.Parent = shackle
	shackle.Parent = holder

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.new(0.5, 0, 0, 19)
	body.Size = UDim2.fromOffset(24, 18)
	body.BackgroundColor3 = lockColor
	body.BorderSizePixel = 0
	body.ZIndex = 4
	local bodyCorner = Instance.new("UICorner")
	bodyCorner.CornerRadius = UDim.new(0, 3)
	bodyCorner.Parent = body
	body.Parent = holder

	holder.Parent = parent
	return holder
end

-- Hộp ảnh món trong ô rộng `width`, cao `height`.
local function iconBoxOf(width: number, height: number): (number, number)
	if width >= height * WIDE then
		return math.floor(width * 0.87 + 0.5), math.floor(height * BIG_ICON + 0.5)
	end
	local side = math.min(width, height)
	local box = math.floor(side * (if side >= 90 then BIG_ICON else Tokens.size.cellIconScale) + 0.5)
	return box, box
end

function Cell.create(options: Options): Cell
	local size = Tokens.size
	local width = options.width or size.cell
	local height = options.height or width
	local iconWidth, iconBox = iconBoxOf(width, height)
	local pouch = options.pouch == true
	local keyMark: string? = nil
	local ghost: string? = nil

	local view: View? = nil
	local selected, locked = false, false
	local hoverForced: boolean? = nil

	local root = Instance.new("TextButton")
	root.Name = options.name
	root.Text = ""
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Selectable = true
	root.LayoutOrder = options.layoutOrder or 0
	root.Size = UDim2.fromOffset(width, height)

	local face = Instance.new("Frame")
	face.Name = "Face"
	face.Size = UDim2.fromScale(1, 1)
	face.BorderSizePixel = 0
	face.ZIndex = 1
	face.Parent = root
	local faceCorner = Instance.new("UICorner")
	faceCorner.CornerRadius = UDim.new(0, size.cellCorner)
	faceCorner.Parent = face
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Thickness = size.stroke
	stroke.Parent = face

	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromOffset(iconWidth, iconBox)
	icon.BackgroundTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.ZIndex = 2
	icon.Visible = false
	icon.Parent = face

	-- Khi ảnh chưa tải xong hoặc bị từ chối, hiện tên món trong chỗ trống giữa chữ góc và số chồng,
	-- tối đa hai dòng, dài hơn thì cắt bằng dấu ba chấm; chỗ trống quá thấp thì ẩn (Style.cellNameBox).
	local nameLabel = Label.create({
		name = "ItemName",
		style = "tiny",
		color = Color3.fromHex(Tokens.color.cellText),
		xAlign = Enum.TextXAlignment.Center,
		wrap = true,
		truncate = true,
		parent = face,
	})
	nameLabel.instance.AutomaticSize = Enum.AutomaticSize.None
	nameLabel.instance.ZIndex = 2

	local cornerLabel = Label.create({ name = "Corner", style = "tiny", parent = face })
	cornerLabel.instance.Position = UDim2.fromOffset(size.stroke + size.cellCornerX, size.stroke + size.cellCornerY)
	cornerLabel.instance.ZIndex = 3
	cornerLabel.instance.Visible = false
	if pouch then
		-- Ngăn có đồ: số phím nhỏ góc trên phải (góc trên trái để cho ô số cấp).
		cornerLabel.instance.AnchorPoint = Vector2.new(1, 0)
		cornerLabel.instance.Position =
			UDim2.new(1, -(size.stroke + size.cellCornerX), 0, size.stroke + size.cellCornerY)
	end

	-- Ngăn trống: số phím to màu xám giữa ô.
	local bigKey = Label.create({
		name = "KeyMark",
		style = "title",
		color = Color3.fromHex(KEY_MARK),
		xAlign = Enum.TextXAlignment.Center,
		parent = face,
	})
	bigKey.instance.AutomaticSize = Enum.AutomaticSize.None
	bigKey.instance.Size = UDim2.fromScale(1, 1)
	bigKey.instance.ZIndex = 2
	bigKey.instance.Visible = false

	-- Chip "+N" của túi đeo ngực: nền màu viền, chữ trắng, góc dưới phải.
	local plus = Instance.new("Frame")
	plus.Name = "Plus"
	plus.AnchorPoint = Vector2.new(1, 1)
	plus.Position = UDim2.new(1, -(size.stroke + 4), 1, -(size.stroke + 5))
	plus.AutomaticSize = Enum.AutomaticSize.XY
	plus.Size = UDim2.fromOffset(0, 0)
	plus.BackgroundColor3 = Color3.fromHex(Tokens.color.outline)
	plus.BorderSizePixel = 0
	plus.ZIndex = 4
	plus.Visible = false
	local plusCorner = Instance.new("UICorner")
	plusCorner.CornerRadius = UDim.new(0, 6)
	plusCorner.Parent = plus
	local plusPad = Instance.new("UIPadding")
	plusPad.PaddingLeft = UDim.new(0, 4)
	plusPad.PaddingRight = UDim.new(0, 4)
	plusPad.PaddingTop = UDim.new(0, 1)
	plusPad.PaddingBottom = UDim.new(0, 1)
	plusPad.Parent = plus
	plus.Parent = face
	local plusLabel = Label.create({
		name = "Text",
		style = "tiny",
		bold = true,
		color = Color3.fromHex(Tokens.color.white),
		parent = plus,
	})
	plusLabel.instance.ZIndex = 5

	local countLabel = Label.create({
		name = "Count",
		style = "count",
		color = Color3.fromHex(Tokens.color.cellText),
		xAlign = Enum.TextXAlignment.Right,
		parent = face,
	})
	countLabel.instance.AnchorPoint = Vector2.new(1, 1)
	countLabel.instance.Position = UDim2.new(1, -(size.stroke + size.cellCountX), 1, -(size.stroke + size.cellCountY))
	countLabel.instance.ZIndex = 3
	-- Số góc dưới phải không bao giờ tràn khỏi ô: hộp rộng bằng ô trừ lề, chữ dài ("300/300") tự nhỏ lại
	-- (lần chơi thử 20/12: số của hai ô cạnh nhau dính liền).
	local countSize = countLabel.instance.TextSize
	countLabel.instance.AutomaticSize = Enum.AutomaticSize.None
	countLabel.instance.Size = UDim2.new(1, -(size.stroke + size.cellCountX) * 2, 0, countSize)
	for _, text in { countLabel.instance :: Instance, table.unpack(countLabel.instance:GetChildren()) } do
		if text:IsA("TextLabel") then
			text.TextScaled = true
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = countSize
			limit.MinTextSize = 8
			limit.Parent = text
		end
	end

	local strip = Instance.new("Frame")
	strip.Name = "Tier"
	strip.AnchorPoint = Vector2.new(0, 1)
	strip.Position = UDim2.new(0, size.stroke, 1, -size.stroke)
	strip.Size = UDim2.new(1, -size.stroke * 2, 0, size.tierStrip)
	strip.BorderSizePixel = 0
	strip.ZIndex = 2
	strip.Visible = false
	local stripCorner = Instance.new("UICorner")
	stripCorner.CornerRadius = UDim.new(0, size.tierStrip)
	stripCorner.Parent = strip
	strip.Parent = face

	local lock = makeLock(face, iconBox)
	local crack = makeCrack(face)

	-- Ô số cấp: nền màu cấp, viền màu viền, số trắng có viền chữ.
	local chip = Instance.new("Frame")
	chip.Name = "Chip"
	chip.Position = UDim2.fromOffset(size.stroke + 2, size.stroke + 2)
	chip.Size = UDim2.fromOffset(CHIP, CHIP)
	chip.BorderSizePixel = 0
	chip.ZIndex = 4
	chip.Visible = false
	local chipCorner = Instance.new("UICorner")
	chipCorner.CornerRadius = UDim.new(0, 5)
	chipCorner.Parent = chip
	local chipStroke = Instance.new("UIStroke")
	chipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	chipStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	chipStroke.Color = Color3.fromHex(Tokens.color.outline)
	chipStroke.Thickness = 2
	chipStroke.Parent = chip
	if options.chipScale then
		local grow = Instance.new("UIScale")
		grow.Scale = options.chipScale
		grow.Parent = chip
	end
	chip.Parent = face
	local chipLabel = Label.create({
		name = "Number",
		style = "tiny",
		bold = true,
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
		drop = false,
		xAlign = Enum.TextXAlignment.Center,
		parent = chip,
	})
	chipLabel.instance.AutomaticSize = Enum.AutomaticSize.None
	chipLabel.instance.Size = UDim2.fromScale(1, 1)
	chipLabel.instance.ZIndex = 5

	local tag = Instance.new("Frame")
	tag.Name = "Tag"
	tag.AnchorPoint = Vector2.new(1, 0)
	tag.Position = UDim2.new(1, -(size.stroke + 3), 0, size.stroke + 3)
	tag.Size = UDim2.fromOffset(TAG_WIDTH, TAG_HEIGHT)
	tag.BackgroundTransparency = 1
	tag.ZIndex = 4
	tag.Visible = false
	local tagOutline = Color3.fromHex(Tokens.color.outline)
	-- Đầu nhọn: hình vuông xoay 45 độ nằm sau thân, chỉ lộ nửa bên phải.
	local tip = Instance.new("Frame")
	tip.Name = "Tip"
	tip.AnchorPoint = Vector2.new(0.5, 0.5)
	local side = math.floor(TAG_HEIGHT / math.sqrt(2) + 0.5)
	tip.Position = UDim2.new(1, -side / 2 - 1, 0.5, 0)
	tip.Size = UDim2.fromOffset(side, side)
	tip.Rotation = 45
	tip.BackgroundColor3 = Color3.fromHex(TAG_COLOR)
	tip.BorderSizePixel = 0
	tip.ZIndex = 4
	local tipStroke = Instance.new("UIStroke")
	tipStroke.Color = tagOutline
	tipStroke.Thickness = 2
	tipStroke.Parent = tip
	tip.Parent = tag
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, -side / 2 - 1, 1, 0)
	body.BackgroundColor3 = Color3.fromHex(TAG_COLOR)
	body.BorderSizePixel = 0
	body.ZIndex = 5
	local bodyCorner = Instance.new("UICorner")
	bodyCorner.CornerRadius = UDim.new(0, 2)
	bodyCorner.Parent = body
	local bodyStroke = Instance.new("UIStroke")
	bodyStroke.Color = tagOutline
	bodyStroke.Thickness = 2
	bodyStroke.Parent = body
	body.Parent = tag
	-- Che đường viền giữa thân và đầu nhọn để hai phần liền một khối.
	local seam = Instance.new("Frame")
	seam.Name = "Seam"
	seam.AnchorPoint = Vector2.new(0.5, 0.5)
	seam.Position = UDim2.new(1, -side / 2 - 1, 0.5, 0)
	seam.Size = UDim2.fromOffset(4, TAG_HEIGHT - 2)
	seam.BackgroundColor3 = Color3.fromHex(TAG_COLOR)
	seam.BorderSizePixel = 0
	seam.ZIndex = 6
	seam.Parent = tag
	local hole = Instance.new("Frame")
	hole.Name = "Hole"
	hole.AnchorPoint = Vector2.new(0.5, 0.5)
	hole.Position = UDim2.new(1, -side / 2 - 1, 0.5, 0)
	hole.Size = UDim2.fromOffset(4, 4)
	hole.BackgroundColor3 = tagOutline
	hole.BorderSizePixel = 0
	hole.ZIndex = 7
	local holeCorner = Instance.new("UICorner")
	holeCorner.CornerRadius = UDim.new(0.5, 0)
	holeCorner.Parent = hole
	hole.Parent = tag
	tag.Parent = face

	-- Dấu cấm khi kéo món vào ô không nhận được: vòng tròn đỏ có gạch chéo.
	local ban = Instance.new("Frame")
	ban.Name = "Ban"
	ban.AnchorPoint = Vector2.new(0.5, 0.5)
	ban.Position = UDim2.fromScale(0.5, 0.5)
	ban.Size = UDim2.fromOffset(28, 28)
	ban.BackgroundTransparency = 1
	ban.ZIndex = 6
	ban.Visible = false
	local banCorner = Instance.new("UICorner")
	banCorner.CornerRadius = UDim.new(0.5, 0)
	banCorner.Parent = ban
	local banStroke = Instance.new("UIStroke")
	banStroke.Color = Color3.fromHex(Tokens.color.accent)
	banStroke.Thickness = 4
	banStroke.Parent = ban
	local slash = Instance.new("Frame")
	slash.Name = "Slash"
	slash.AnchorPoint = Vector2.new(0.5, 0.5)
	slash.Position = UDim2.fromScale(0.5, 0.5)
	slash.Size = UDim2.new(1, 0, 0, 4)
	slash.Rotation = -45
	slash.BackgroundColor3 = Color3.fromHex(Tokens.color.accent)
	slash.BorderSizePixel = 0
	slash.ZIndex = 6
	slash.Parent = ban
	ban.Parent = root
	local dropState: DropState? = nil

	-- Viền đang chọn nằm ngoài ô (như outline của bản vẽ), bo theo góc ô.
	local ring = Instance.new("Frame")
	ring.Name = "Selected"
	ring.Position = UDim2.fromOffset(-size.cellSelectedStroke, -size.cellSelectedStroke)
	ring.Size = UDim2.new(1, size.cellSelectedStroke * 2, 1, size.cellSelectedStroke * 2)
	ring.BackgroundTransparency = 1
	ring.ZIndex = 2
	ring.Visible = false
	local ringCorner = Instance.new("UICorner")
	ringCorner.CornerRadius = UDim.new(0, size.cellCorner + size.cellSelectedStroke)
	ringCorner.Parent = ring
	local ringStroke = Instance.new("UIStroke")
	ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ringStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	ringStroke.Color = Color3.fromHex(Tokens.color.accent)
	ringStroke.Thickness = size.cellSelectedStroke
	ringStroke.Parent = ring
	ring.Parent = root

	local function hovered(): boolean
		if hoverForced ~= nil then
			return hoverForced
		end
		local state = root.GuiState
		return state == Enum.GuiState.Hover or state == Enum.GuiState.Press
	end

	local mountedIcon: ((GuiObject) -> ())? = nil
	local loaded = false
	local function syncName(ready: boolean)
		if loaded ~= ready then
			loaded = ready
			nameLabel.instance.Visible = not ready
			nameLabel.setKey(if view and not ready then view.nameKey else nil)
		end
	end

	local function refresh()
		local current = view
		local look = Style.cell({
			filled = current ~= nil or pouch,
			hovered = hovered(),
			selected = selected,
			locked = locked,
		})
		if dropState == "reject" or (current ~= nil and current.dimmed == true) then
			look.transparency = math.max(look.transparency, Tokens.motion.lockedTransparency)
		end
		face.BackgroundColor3 = if current and current.ammoArt
			then Color3.new(1, 1, 1)
			else Color3.fromHex(look.background)
		face.BackgroundTransparency = Style.fade(look.backgroundTransparency, look.transparency)
		stroke.Color = Color3.fromHex(look.stroke)
		stroke.Transparency = look.transparency
		ring.Visible = look.selected or dropState == "accept"
		ringStroke.Color = Color3.fromHex(if dropState == "accept" then ACCEPT else Tokens.color.accent)
		ban.Visible = dropState == "reject"
		lock.Visible = look.showLock
		cornerLabel.setColor(Color3.fromHex(look.label))
		cornerLabel.setTransparency(look.transparency)
		nameLabel.setTransparency(look.transparency)
		countLabel.setTransparency(look.transparency)
		icon.ImageTransparency = look.transparency
		strip.BackgroundTransparency = look.transparency

		local image = if current then current.image else nil
		local modelIcon = if current then current.modelIcon else nil
		if modelIcon ~= mountedIcon then
			icon:ClearAllChildren()
			mountedIcon = modelIcon
			if modelIcon then
				modelIcon(icon)
			end
		end
		-- Ô trống của ô trang bị: hình mờ tối của món hợp ô.
		local ghostShown = current == nil and ghost ~= nil
		local atlasArt = if current then current.atlasArt else nil
		if current and current.itemId and (iconWidth > 88 or iconWidth >= iconBox * 1.5) then
			if game:GetService("UserInputService").TouchEnabled then
				atlasArt = atlasArt or Art.forItem(current.itemId)
			else
				atlasArt = Art.forItem(current.itemId, iconWidth >= iconBox * 1.5, iconWidth > 154 or iconBox > 88)
					or atlasArt
			end
		end
		Art.display(icon, atlasArt)
		if not atlasArt then
			icon.ImageRectSize = Vector2.zero
			icon.ImageRectOffset = Vector2.zero
			local source = image or (if ghostShown then ghost else nil) or ""
			if icon.Image ~= source or icon.ImageContent.SourceType == Enum.ContentSourceType.Object then
				icon.Image = source
			end
		end
		icon.Visible = atlasArt ~= nil or modelIcon ~= nil or image ~= nil or ghostShown
		icon.ImageColor3 = if ghostShown then Color3.new(0, 0, 0) else Color3.new(1, 1, 1)
		if ghostShown then
			icon.ImageTransparency = Style.fade(GHOST_TRANSPARENCY, look.transparency)
		end
		if pouch then
			bigKey.instance.Visible = current == nil and keyMark ~= nil
			bigKey.setValue(keyMark or "")
			bigKey.setTransparency(look.transparency)
			cornerLabel.instance.Visible = current ~= nil and keyMark ~= nil
			cornerLabel.setValue(keyMark or "")
		end
		local plusCount = if current then current.plus else nil
		plus.Visible = plusCount ~= nil
		if plusCount then
			plusLabel.setValue(Text.get("bag.pouch_plus", { count = Text.number(plusCount) }))
		end
		local count = if current then current.count else nil
		local countText = if current then current.countText else nil
		local chipNumber = if current and not current.ammoArt then current.chip else nil
		-- Tên món nằm giữa chữ góc (hoặc ô số cấp) và số góc dưới, không bị chúng đè (chơi thử 20/12).
		local box = Style.cellNameBox(
			height,
			cornerLabel.instance.Visible and not pouch,
			count ~= nil or countText ~= nil or plusCount ~= nil
		)
		local top = box.top
		if chipNumber ~= nil then
			top = math.max(top, size.stroke + 2 + CHIP + size.cellNameGap)
		end
		-- Ô đạn có cả cấp lẫn số lượng. Tận dụng khoảng đệm giữa hai nhãn.
		local bottom = box.bottom
		if chipNumber ~= nil and height - top - bottom < box.textSize then
			top -= size.cellNameGap
			bottom -= size.cellNameGap
		end
		local fits = height - top - bottom >= box.textSize
		nameLabel.instance.Position = UDim2.fromOffset(box.side, top)
		nameLabel.instance.Size = UDim2.new(1, -box.side * 2, 1, -(top + bottom))
		nameLabel.instance.TextSize = box.textSize
		loaded = atlasArt ~= nil or modelIcon ~= nil or (image ~= nil and icon.IsLoaded)
		if fits and current and current.nameKey and image and not atlasArt and not modelIcon then
			watch(icon, syncName)
		else
			watched[icon] = nil
		end
		local showName = fits and not loaded
		nameLabel.instance.Visible = current ~= nil and showName
		nameLabel.setKey(if current and showName then current.nameKey else nil)
		countLabel.instance.Visible = count ~= nil or countText ~= nil
		-- Reserve a separate baseline for the count, including translated ratios.
		local footer = if countLabel.instance.Visible
			then math.min(countSize + size.cellCountY, math.floor(height * 0.35))
			else 0
		icon.Position = UDim2.new(0.5, 0, 0.5, -math.floor(footer / 2))
		icon.Size = UDim2.fromOffset(iconWidth, math.max(1, math.min(iconBox, height - footer - 2 * size.stroke)))
		local wear = if current then current.wear else nil
		countLabel.setColor(
			Color3.fromHex(
				if wear == "broken" then WEAR_BROKEN elseif wear == "low" then WEAR_LOW else Tokens.color.cellText
			)
		)
		crack.Visible = wear == "broken"
		countLabel.setValue(countText or (if count then Text.number(count) else ""))
		local tiers = if current then current.tierColors else nil
		local tier = if current then current.tierColor else nil
		strip.Visible = tiers ~= nil or tier ~= nil
		if tiers then
			Cell.paint(strip, tiers)
		elseif tier then
			Cell.paint(strip, { tier })
		end
		chip.Visible = chipNumber ~= nil
		if chipNumber then
			chipLabel.setColor(Color3.fromHex(if chipNumber == 4 then Tokens.color.white else Tokens.color.cellText))
			chipLabel.setValue(Text.number(chipNumber))
			Cell.paint(chip, if current and current.chipColors then current.chipColors else { Color3.new(1, 1, 1) })
		end
		chip.BackgroundTransparency = look.transparency
		chipLabel.setTransparency(look.transparency)
		tag.Visible = current ~= nil and current.tagged == true
	end

	root.Destroying:Connect(function()
		watched[icon] = nil
	end)
	root:GetPropertyChangedSignal("GuiState"):Connect(refresh)
	local unsubscribe = Text.onLanguageChanged(refresh) -- số chồng định dạng theo ngôn ngữ
	root.Destroying:Connect(unsubscribe)
	refresh()

	if options.parent then
		root.Parent = options.parent
	end

	return {
		instance = root,
		activated = root.Activated,
		set = function(value: View?)
			view = value
			refresh()
		end,
		setSelected = function(value: boolean)
			selected = value
			refresh()
		end,
		setLocked = function(value: boolean)
			locked = value
			refresh()
		end,
		setCornerKey = function(key: string?)
			cornerLabel.setKey(key)
			cornerLabel.instance.Visible = key ~= nil
			refresh()
		end,
		setCornerValue = function(value: string?)
			cornerLabel.setValue(value or "")
			cornerLabel.instance.Visible = value ~= nil
			refresh()
		end,
		setKeyMark = function(value: string?)
			keyMark = value
			refresh()
		end,
		setGhost = function(image: string?)
			if ghost ~= image then
				ghost = image
				refresh()
			end
		end,
		setSize = function(newWidth: number, newHeight: number?)
			local h = newHeight or newWidth
			if newWidth == width and h == height then
				return
			end
			width, height = newWidth, h
			root.Size = UDim2.fromOffset(width, height)
			iconWidth, iconBox = iconBoxOf(width, height)
			icon.Size = UDim2.fromOffset(iconWidth, iconBox)
			local lockScale = lock:FindFirstChildOfClass("UIScale")
			if lockScale then
				lockScale.Scale = iconBox / LOCK_BOX
			end
			refresh()
		end,
		forceHover = function(value: boolean?)
			hoverForced = value
			refresh()
		end,
		setDropState = function(value: DropState?)
			if dropState ~= value then
				dropState = value
				refresh()
			end
		end,
	}
end

return Cell
