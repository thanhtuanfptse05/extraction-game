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
	tierColor: Color3?, -- màu vạch cấp; nil thì không có vạch
}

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
}

local Cell = {}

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

	-- Chưa có icon thì hiện tên món (TẠM, tới khi có icon) trong chỗ trống giữa chữ góc và số chồng.
	-- Chữ tự thu nhỏ cho vừa (không ngắt giữa một từ); chỗ trống quá thấp thì ẩn (Style.cellNameBox).
	local nameLabel = Label.create({
		name = "ItemName",
		style = "tiny",
		color = Color3.fromHex(Tokens.color.cellText),
		xAlign = Enum.TextXAlignment.Center,
		wrap = true,
		parent = face,
	})
	nameLabel.instance.AutomaticSize = Enum.AutomaticSize.None
	nameLabel.instance.TextScaled = true
	nameLabel.instance.ZIndex = 2
	local nameFit = Instance.new("UITextSizeConstraint")
	nameFit.MaxTextSize = Label.textSize("tiny")
	nameFit.MinTextSize = Style.textSize(size.cellNameMin)
	nameFit.Parent = nameLabel.instance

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
		face.BackgroundColor3 = Color3.fromHex(look.background)
		face.BackgroundTransparency = Style.fade(look.backgroundTransparency, look.transparency)
		stroke.Color = Color3.fromHex(look.stroke)
		stroke.Transparency = look.transparency
		ring.Visible = look.selected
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
		local box = Style.cellNameBox(height, cornerLabel.instance.Visible, count ~= nil)
		nameLabel.instance.Position = UDim2.fromOffset(box.side, box.top)
		nameLabel.instance.Size = UDim2.new(1, -box.side * 2, 1, -(box.top + box.bottom))
		nameLabel.instance.Visible = current ~= nil and image == nil and box.visible
		nameLabel.setKey(if current and image == nil then current.nameKey else nil)
		countLabel.instance.Visible = count ~= nil
		countLabel.setValue(if count then Text.number(count) else "")
		local tier = if current then current.tierColor else nil
		strip.Visible = tier ~= nil
		if tier then
			strip.BackgroundColor3 = tier
		end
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
	}
end

return Cell
