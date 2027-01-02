--!strict
-- Hai thẻ giáp ngay trên thanh máu (bản vẽ GĐ1.6 bản 8, Tuán duyệt 22/12; số đo ở nguon/style.css `.apill`):
-- mũ bên trái, giáp thân bên phải, mỗi thẻ cao 36, chia đều bề rộng 258 (cách 8). Trong thẻ: hình món, ô số cấp,
-- độ bền "còn / tối đa", vạch độ bền (xanh; dưới 25% cam; hết thì đỏ và thẻ nền đỏ nhạt), vạch màu cấp ở đáy.
-- Không mặc: thẻ nền trong, chữ "Không mũ" / "Không giáp". Bản vẽ dùng viền nét đứt; UIStroke không có nét đứt
-- nên ở đây là viền liền mờ.
-- Thẻ không đọc dữ liệu game: nơi gọi đưa HudView.ArmorPill vào `set`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hud = require(ReplicatedStorage.Shared.Config.Hud)
local HudView = require(ReplicatedStorage.Shared.View.HudView)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Art = require(script.Parent.DevCollectibleIcons)
local Label = require(script.Parent.Kit.Label)
local Style = require(script.Parent.Kit.Style)
local Tokens = require(script.Parent.Kit.Tokens)

export type PillView = {
	pill: HudView.ArmorPill,
	image: string?, -- ảnh món đang mặc
	nameKey: string?, -- tên món đang mặc (hiện khi món không có độ bền)
	ghost: string?, -- hình mờ khi không mặc
	emptyKey: string, -- chữ khi không mặc
}

export type ArmorPills = {
	instance: Frame,
	set: (head: PillView, armor: PillView) -> (),
}

local ArmorPills = {}

ArmorPills.WIDTH = 258
ArmorPills.HEIGHT = 36

local GAP = 8
local CORNER = 11
local BADGE = 19
local WHITE = Color3.new(1, 1, 1)
local OUTLINE = Color3.fromHex(Tokens.color.outline)
local TRACK = Color3.fromHex("#D7DBE4")
local BROKEN_FILL = Color3.fromHex("#FFE1E1")
local BROKEN_TEXT = Color3.fromHex("#D92C2C")
local STATE_COLOR: { [string]: Color3 } = {
	ok = Color3.fromHex("#57C46A"),
	low = Color3.fromHex("#FF9A3C"),
	broken = Color3.fromHex("#FF4D4D"),
}

local function gradientOf(hexes: { string }): ColorSequence
	if #hexes == 1 then
		return ColorSequence.new(Color3.fromHex(hexes[1]))
	end
	local points = {}
	for index, hex in hexes do
		table.insert(points, ColorSequenceKeypoint.new((index - 1) / (#hexes - 1), Color3.fromHex(hex)))
	end
	return ColorSequence.new(points)
end

type Pill = { set: (PillView) -> () }

local function makePill(parent: Instance, name: string, order: number): Pill
	local width = (ArmorPills.WIDTH - GAP) / 2
	local pill = Instance.new("Frame")
	pill.Name = name
	pill.LayoutOrder = order
	pill.Size = UDim2.fromOffset(width, ArmorPills.HEIGHT)
	pill.BackgroundColor3 = WHITE
	pill.BorderSizePixel = 0
	pill.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, CORNER)
	corner.Parent = pill
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.Color = OUTLINE
	stroke.Thickness = Tokens.size.stroke
	stroke.Parent = pill

	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, 6, 0.5, -1)
	icon.Size = UDim2.fromOffset(28, 26)
	icon.BackgroundTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = pill

	local badge = Instance.new("Frame")
	badge.Name = "Tier"
	badge.AnchorPoint = Vector2.new(0, 0.5)
	badge.Position = UDim2.new(0, 38, 0.5, -1)
	badge.Size = UDim2.fromOffset(BADGE, BADGE)
	badge.BackgroundColor3 = WHITE
	badge.BorderSizePixel = 0
	badge.Parent = pill
	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(0, 5)
	badgeCorner.Parent = badge
	local badgeStroke = Instance.new("UIStroke")
	badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	badgeStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	badgeStroke.Color = OUTLINE
	badgeStroke.Thickness = 2
	badgeStroke.Parent = badge
	local badgeGradient = Instance.new("UIGradient")
	badgeGradient.Parent = badge
	local badgeNumber =
		Label.create({ name = "Number", style = "tiny", bold = true, outline = true, color = WHITE, parent = badge })
	badgeNumber.instance.AnchorPoint = Vector2.new(0.5, 0.5)
	badgeNumber.instance.Position = UDim2.fromScale(0.5, 0.5)
	badgeNumber.instance.ZIndex = 2

	-- Cột chữ và vạch độ bền, chiếm phần còn lại bên phải ô số cấp.
	local detailLeft = 38 + BADGE + 6
	local detail = Instance.new("Frame")
	detail.Name = "Detail"
	detail.Position = UDim2.fromOffset(detailLeft, 0)
	detail.Size = UDim2.new(1, -(detailLeft + 8), 1, -2)
	detail.BackgroundTransparency = 1
	detail.Parent = pill
	local value = Label.create({ name = "Value", style = "tiny", bold = true, parent = detail })
	value.instance.AnchorPoint = Vector2.new(0, 1)
	value.instance.Position = UDim2.new(0, 0, 0.5, 1)
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.new(0, 0, 0.5, 4)
	track.Size = UDim2.new(1, 0, 0, 5)
	track.BackgroundColor3 = TRACK
	track.BorderSizePixel = 0
	track.Parent = detail
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 3)
	trackCorner.Parent = track
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 3)
	fillCorner.Parent = fill

	-- Chữ cho thẻ không mặc hoặc món không có độ bền: nằm sau hình, xuống dòng trong thẻ.
	local plain = Label.create({ name = "Plain", style = "tiny", bold = true, wrap = true, parent = pill })
	plain.instance.AnchorPoint = Vector2.new(0, 0.5)
	plain.instance.Position = UDim2.new(0, 38, 0.5, 0)
	plain.instance.AutomaticSize = Enum.AutomaticSize.Y
	plain.instance.Size = UDim2.new(1, -44, 0, 0)

	-- Vạch màu cấp ở đáy, nằm trong viền.
	local strip = Instance.new("Frame")
	strip.Name = "TierStrip"
	strip.AnchorPoint = Vector2.new(0.5, 1)
	strip.Position = UDim2.new(0.5, 0, 1, -Tokens.size.stroke)
	strip.Size = UDim2.new(1, -(CORNER + 2), 0, 4)
	strip.BackgroundColor3 = WHITE
	strip.BorderSizePixel = 0
	strip.Parent = pill
	local stripCorner = Instance.new("UICorner")
	stripCorner.CornerRadius = UDim.new(0, 2)
	stripCorner.Parent = strip
	local stripGradient = Instance.new("UIGradient")
	stripGradient.Parent = strip

	local function set(view: PillView)
		local data = view.pill
		local state = data.state
		local worn = state ~= "none"
		local rated = state == "ok" or state == "low" or state == "broken"

		pill.BackgroundColor3 = if state == "broken" then BROKEN_FILL else WHITE
		pill.BackgroundTransparency = if worn then 0 else 0.16
		stroke.Transparency = if worn then 0 else 0.4

		local image = if worn then view.image else view.ghost
		Art.equipment(
			icon,
			if worn then view.nameKey else nil,
			image,
			if name == "Head" then Hud.armorPill.ghosts.head else Hud.armorPill.ghosts.armor
		)
		icon.ImageColor3 = if worn then WHITE else Color3.fromRGB(120, 120, 120)
		icon.ImageTransparency = if worn then 0 else 0.65

		local tier = data.tier
		local showTier = worn and tier ~= nil
		badge.Visible = showTier and rated
		strip.Visible = showTier
		if tier then
			local colors = gradientOf(Style.tierColors(math.clamp(tier, 1, Tokens.tierCount)))
			badgeGradient.Color = colors
			stripGradient.Color = colors
			badgeNumber.setColor(if tier == 4 then WHITE else OUTLINE)
			badgeNumber.setValue(Text.number(tier))
		end

		detail.Visible = rated
		if rated then
			value.setKey("hud.armor_durability", {
				current = Text.number(data.current or 0),
				max = Text.number(data.max or 0),
			})
			value.setColor(if state == "broken" then BROKEN_TEXT else Color3.fromHex(Tokens.color.frameText))
			fill.Size = UDim2.fromScale(data.fraction or 0, 1)
			fill.BackgroundColor3 = STATE_COLOR[state]
		end

		plain.instance.Visible = not rated
		if not worn then
			plain.setKey(view.emptyKey)
			plain.setColor(Color3.fromHex(Tokens.color.frameText))
		elseif not rated then
			plain.setKey(view.nameKey)
			plain.setColor(Color3.fromHex(Tokens.color.frameText))
		end
	end

	return { set = set }
end

function ArmorPills.create(parent: Instance?): ArmorPills
	local row = Instance.new("Frame")
	row.Name = "ArmorRow"
	row.Size = UDim2.fromOffset(ArmorPills.WIDTH, ArmorPills.HEIGHT)
	row.BackgroundTransparency = 1
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, GAP)
	layout.Parent = row
	local head = makePill(row, "Head", 1)
	local armor = makePill(row, "Armor", 2)
	if parent then
		row.Parent = parent
	end
	return {
		instance = row,
		set = function(headView: PillView, armorView: PillView)
			head.set(headView)
			armor.set(armorView)
		end,
	}
end

-- Hai ô giáp nhỏ của dải giữa đáy trên điện thoại (GĐ2.8, bản vẽ GĐ1.6-9b ô 9, `miniArmor`): mỗi ô rộng 24, hình món
-- trong ô trắng cao 20 có vạch màu cấp ở đáy, vạch độ bền ngay dưới ô (xanh; dưới 25% cam; hết thì đỏ).
-- Không mặc: ô mờ, không có vạch.
ArmorPills.MINI_WIDTH = 24 * 2 + 5
ArmorPills.MINI_HEIGHT = 26

local function makeMini(parent: Instance, name: string, order: number): Pill
	local column = Instance.new("Frame")
	column.Name = name
	column.LayoutOrder = order
	column.Size = UDim2.fromOffset(24, ArmorPills.MINI_HEIGHT)
	column.BackgroundTransparency = 1
	column.Parent = parent

	local box = Instance.new("Frame")
	box.Name = "Box"
	box.Size = UDim2.fromOffset(24, 20)
	box.BackgroundColor3 = WHITE
	box.BorderSizePixel = 0
	box.ClipsDescendants = true
	box.Parent = column
	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 6)
	boxCorner.Parent = box
	local boxStroke = Instance.new("UIStroke")
	boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	boxStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	boxStroke.Color = OUTLINE
	boxStroke.Thickness = 2
	boxStroke.Parent = box
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.new(0.5, 0, 0.5, -1)
	icon.Size = UDim2.fromOffset(16, 14)
	icon.BackgroundTransparency = 1
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = box
	local strip = Instance.new("Frame")
	strip.Name = "TierStrip"
	strip.AnchorPoint = Vector2.new(0.5, 1)
	strip.Position = UDim2.new(0.5, 0, 1, -2)
	strip.Size = UDim2.new(1, -6, 0, 3)
	strip.BackgroundColor3 = WHITE
	strip.BorderSizePixel = 0
	strip.Parent = box
	local stripGradient = Instance.new("UIGradient")
	stripGradient.Parent = strip

	local track = Instance.new("Frame")
	track.Name = "Durability"
	track.AnchorPoint = Vector2.new(0, 1)
	track.Position = UDim2.fromScale(0, 1)
	track.Size = UDim2.fromOffset(24, 4)
	track.BackgroundColor3 = TRACK
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.Parent = column
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 2)
	trackCorner.Parent = track
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track

	return {
		set = function(view: PillView)
			local data = view.pill
			local state = data.state
			local worn = state ~= "none"
			local rated = state == "ok" or state == "low" or state == "broken"
			box.BackgroundColor3 = if state == "broken" then BROKEN_FILL else WHITE
			box.BackgroundTransparency = if worn then 0 else 0.16
			boxStroke.Transparency = if worn then 0 else 0.4
			local image = if worn then view.image else view.ghost
			Art.equipment(
				icon,
				if worn then view.nameKey else nil,
				image,
				if name == "Head" then Hud.armorPill.ghosts.head else Hud.armorPill.ghosts.armor
			)
			icon.ImageColor3 = if worn then WHITE else Color3.fromRGB(120, 120, 120)
			icon.ImageTransparency = if worn then 0 else 0.65
			local tier = data.tier
			strip.Visible = worn and tier ~= nil
			if tier then
				stripGradient.Color = gradientOf(Style.tierColors(math.clamp(tier, 1, Tokens.tierCount)))
			end
			track.Visible = rated
			if rated then
				fill.Size = UDim2.fromScale(data.fraction or 0, 1)
				fill.BackgroundColor3 = STATE_COLOR[state]
			end
		end,
	}
end

function ArmorPills.createMini(parent: Instance?): ArmorPills
	local row = Instance.new("Frame")
	row.Name = "ArmorMini"
	row.Size = UDim2.fromOffset(ArmorPills.MINI_WIDTH, ArmorPills.MINI_HEIGHT)
	row.BackgroundTransparency = 1
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 5)
	layout.Parent = row
	local head = makeMini(row, "Head", 1)
	local armor = makeMini(row, "Armor", 2)
	if parent then
		row.Parent = parent
	end
	return {
		instance = row,
		set = function(headView: PillView, armorView: PillView)
			head.set(headView)
			armor.set(armorView)
		end,
	}
end

return ArmorPills
