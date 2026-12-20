--!strict
-- Ô đồ của bộ khung UI mẫu C: 62 × 62 (ô trang bị 79 × 62, ô dùng nhanh 54), bo 12, viền 3.
-- Trạng thái: trống, có đồ, có số chồng, rê chuột, đang chọn (viền màu nhấn 4), bị khóa (ổ khóa, mờ 50%),
-- vạch cấp 4 px ở chân ô. Ô không đọc dữ liệu game: màn gọi đổi món thành View rồi gọi `set`.
-- Bấm (chuột, chạm, tay cầm): nối `activated`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Text = require(ReplicatedStorage.Shared.Util.Text)
local Label = require(script.Parent.Label)
local Style = require(script.Parent.Style)
local Tokens = require(script.Parent.Tokens)

export type View = {
	nameKey: string?, -- tên món (khóa chuỗi), hiện khi chưa có ảnh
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
}

-- Khi đang kéo một món qua ô: nhận được (viền xanh lá) hay không (mờ, dấu cấm). Bản vẽ GĐ1.6 1b khung 2.
export type DropState = "accept" | "reject"

export type Options = {
	name: string,
	width: number?, -- mặc định 62
	height: number?, -- mặc định bằng width
	layoutOrder: number?,
	parent: Instance?,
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
	-- Giữ trạng thái rê chuột (màn xem thử); nil thì theo chuột.
	forceHover: (boolean?) -> (),
	setDropState: (DropState?) -> (),
}

local Cell = {}

local CHIP = 18 -- ô số cấp (bản vẽ: 18 px, bo 5, viền 2)
local TAG = 14 -- mác khóa vàng góc trên phải
local ACCEPT = "#3FC23F" -- viền ô nhận được món đang kéo (màu nút chính)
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

function Cell.create(options: Options): Cell
	local size = Tokens.size
	local width = options.width or size.cell
	local height = options.height or width
	local iconBox = math.floor(math.min(width, height) * size.cellIconScale + 0.5)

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
	icon.Size = UDim2.fromOffset(iconBox, iconBox)
	icon.BackgroundTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.ZIndex = 2
	icon.Visible = false
	icon.Parent = face

	-- Chưa có icon thì hiện tên món (TẠM, tới khi có icon) trong chỗ trống giữa chữ góc và số chồng,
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

	local countLabel = Label.create({
		name = "Count",
		style = "count",
		color = Color3.fromHex(Tokens.color.white),
		outline = true,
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
	tag.Position = UDim2.new(1, -(size.stroke + 2), 0, size.stroke + 2)
	tag.Size = UDim2.fromOffset(TAG, TAG)
	tag.BackgroundColor3 = Color3.fromHex(TAG_COLOR)
	tag.BorderSizePixel = 0
	tag.Rotation = 45
	tag.ZIndex = 4
	tag.Visible = false
	local tagStroke = Instance.new("UIStroke")
	tagStroke.Color = Color3.fromHex(Tokens.color.outline)
	tagStroke.Thickness = 2
	tagStroke.Parent = tag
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

	local function refresh()
		local current = view
		local look = Style.cell({
			filled = current ~= nil,
			hovered = hovered(),
			selected = selected,
			locked = locked,
		})
		if dropState == "reject" or (current ~= nil and current.dimmed == true) then
			look.transparency = math.max(look.transparency, Tokens.motion.lockedTransparency)
		end
		face.BackgroundColor3 = Color3.fromHex(look.background)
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
		icon.Image = image or ""
		icon.Visible = image ~= nil
		local count = if current then current.count else nil
		local countText = if current then current.countText else nil
		local chipNumber = if current then current.chip else nil
		-- Tên món nằm giữa chữ góc (hoặc ô số cấp) và số góc dưới, không bị chúng đè (chơi thử 20/12).
		local box = Style.cellNameBox(height, cornerLabel.instance.Visible, count ~= nil or countText ~= nil)
		local top = box.top
		if chipNumber ~= nil then
			top = math.max(top, size.stroke + 2 + CHIP + size.cellNameGap)
		end
		local fits = height - top - box.bottom >= box.textSize
		nameLabel.instance.Position = UDim2.fromOffset(box.side, top)
		nameLabel.instance.Size = UDim2.new(1, -box.side * 2, 1, -(top + box.bottom))
		nameLabel.instance.TextSize = box.textSize
		nameLabel.instance.Visible = current ~= nil and image == nil and fits
		nameLabel.setKey(if current and image == nil then current.nameKey else nil)
		countLabel.instance.Visible = count ~= nil or countText ~= nil
		local wear = if current then current.wear else nil
		countLabel.setColor(
			Color3.fromHex(
				if wear == "broken" then WEAR_BROKEN elseif wear == "low" then WEAR_LOW else Tokens.color.white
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
			chipLabel.setValue(Text.number(chipNumber))
			Cell.paint(chip, if current and current.chipColors then current.chipColors else { Color3.new(1, 1, 1) })
		end
		chip.BackgroundTransparency = look.transparency
		chipLabel.setTransparency(look.transparency)
		tag.Visible = current ~= nil and current.tagged == true
	end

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
