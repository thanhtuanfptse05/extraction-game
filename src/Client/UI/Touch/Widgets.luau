--!strict
-- Khối dựng của màn cảm ứng (GĐ2.9, bản vẽ GĐ1.6-9b, 9c): nút tròn trong mờ viền trắng, vành tiến độ, nhãn chữ
-- cạnh nút. Chỉ vẽ, không đọc dữ liệu game; TouchController nối dữ liệu và hành động.
-- Số đo theo nguồn bản vẽ (docs/design/GD1/nguon/style.css: .tbtn, .stick; ban-9-hud-hai-ben.html: chip, ring).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local Text = require(ReplicatedStorage.Shared.Util.Text)

local Config = require(ReplicatedStorage.Shared.Config.Touch)
local TouchMath = require(ReplicatedStorage.Shared.View.TouchMath)
local Art = require(script.Parent.Parent.DevCollectibleIcons)
local P = require(script.Parent.Parent.UITheme).Palette
local Tokens = require(script.Parent.Parent.Kit.Tokens)

export type ButtonState = "normal" | "on" | "disabled"

export type RoundButton = {
	frame: Frame, -- khung đặt vị trí (cỡ nút)
	hit: TextButton, -- vùng chạm (ít nhất 44)
	setState: (ButtonState) -> (),
	setVisible: (boolean) -> (),
	setSweep: (fraction: number?, seconds: number?) -> (),
	setBlocked: (boolean) -> (), -- dấu cấm góc trên phải (gãy xương)
	setBadge: (text: string?, color: Color3?) -> (), -- ô số nhỏ góc trên phải (cấp đạn)
}

export type Ring = {
	frame: Frame,
	set: (fraction: number, color: Color3?) -> (),
}

export type Chip = {
	frame: Frame,
	set: (text: string?, urgent: boolean?) -> (),
}

local Widgets = {}
local Glyph = require(script.Parent.Glyph)
local Precision = require(script.Parent.Precision)

local WHITE = Color3.new(1, 1, 1)
local OUTLINE = Color3.fromHex(Tokens.color.outline)
local ACCENT = Color3.fromHex(Tokens.color.accent)
local FRAME_TOP = Color3.fromHex(Tokens.color.frameTop)
local FRAME_BOTTOM = Color3.fromHex(Tokens.color.frameBottom)
local FRAME_TEXT = Color3.fromHex(Tokens.color.frameText)
local TRACK = Color3.fromRGB(20, 24, 32)

-- Nền nút theo .tbtn: trắng 22%, viền trắng 75% dày 3. Đang bật sáng hơn; không dùng được mờ 45%.
local FILL = { normal = 0.45, on = 0.1, disabled = 0.55 }
local STROKE = { normal = 0.22, on = 0, disabled = 0.25 }
local FADE = 0.55 -- phần mờ thêm khi không dùng được (còn 45%)

-- Ký tự tạm khi icon chưa tải lên (Config/Touch.icons). Không phải chữ cần dịch. Chạy thử 22/12: ⌖ ↻ ⟲ ⊘ hiện ô
-- vuông rỗng trên Roblox, nên chỉ dùng emoji và ký tự đã thấy hiện đúng (◉ ▲).
local GLYPHS: { [string]: string } = {
	fire = "🎯", -- i18n-ignore: ký tự icon tạm
	aim = "◉", -- i18n-ignore: ký tự icon tạm
	reload = "🔄", -- i18n-ignore: ký tự icon tạm
	roll = "💨", -- i18n-ignore: ký tự icon tạm
	crouch = "🧎", -- i18n-ignore: ký tự icon tạm
	run = "🏃", -- i18n-ignore: ký tự icon tạm
	hand = "✋", -- i18n-ignore: ký tự icon tạm
	bag = "🎒", -- i18n-ignore: ký tự icon tạm
	bulb = "💡", -- i18n-ignore: ký tự icon tạm
}

local function round(frame: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
end

-- Đặt khung theo một chỗ trong Config/Touch.spots (khoảng cách tới mép vùng an toàn).
function Widgets.place(frame: GuiObject, spot: Config.Spot, size: number?)
	local s = size or spot.size
	local grow = (s - spot.size) / 2 -- vành to hơn nút: lùi ra để tâm trùng tâm nút
	local right = spot.corner == "topRight" or spot.corner == "bottomRight"
	local bottom = spot.corner == "bottomLeft" or spot.corner == "bottomRight"
	frame.AnchorPoint = Vector2.new(if right then 1 else 0, if bottom then 1 else 0)
	frame.Position = UDim2.new(
		if right then 1 else 0,
		if right then -(spot.x - grow) else spot.x - grow,
		if bottom then 1 else 0,
		if bottom then -(spot.y - grow) else spot.y - grow
	)
	frame.Size = UDim2.fromOffset(s, s)
end

local function icon(parent: GuiObject, sizeFraction: number): (ImageLabel, TextLabel)
	local image = Instance.new("ImageLabel")
	image.ScaleType = Enum.ScaleType.Fit
	image.Name = "Icon"
	image.BackgroundTransparency = 1
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.Size = UDim2.fromScale(sizeFraction, sizeFraction)
	image.ZIndex = 3
	image.Parent = parent
	local glyph = Instance.new("TextLabel")
	glyph.Name = "Glyph"
	glyph.Text = ""
	glyph.BackgroundTransparency = 1
	glyph.AnchorPoint = Vector2.new(0.5, 0.5)
	glyph.Position = UDim2.fromScale(0.5, 0.5)
	glyph.Size = UDim2.fromScale(sizeFraction, sizeFraction)
	glyph.TextScaled = true
	glyph.TextColor3 = WHITE
	glyph.Font = Enum.Font.BuilderSansBold
	glyph.ZIndex = 3
	glyph.Parent = parent
	return image, glyph
end

-- Studio có thể đổi IsLoaded mà không phát tín hiệu. Theo dõi chung như Kit/Cell.
local watched: { [ImageLabel]: TextLabel } = {}
local checking = false

local function refreshIcon(image: ImageLabel, glyph: TextLabel)
	local fallback = image.ImageRectSize == Vector2.zero and (image.Image == "" or not image.IsLoaded)
	if glyph.Visible ~= fallback then
		glyph.Visible = fallback
	end
end

local function bindIcon(image: ImageLabel, glyph: TextLabel): (string) -> ()
	watched[image] = glyph
	image.Destroying:Once(function()
		watched[image] = nil
	end)
	if not checking then
		checking = true
		task.defer(function()
			while next(watched) do
				task.wait(0.2)
				for iconImage, label in watched do
					refreshIcon(iconImage, label)
				end
			end
			checking = false
		end)
	end
	return function(name: string)
		if Art.apply(image, "ui_touch_" .. name) then
			glyph.Visible = false
			return
		end
		image.ImageRectSize = Vector2.zero
		image.ImageRectOffset = Vector2.zero
		glyph.Text = GLYPHS[name] or ""
		image.Image = (Config.icons :: any)[name] or ""
		refreshIcon(image, glyph)
	end
end

-- Vành tiến độ đi theo chiều kim đồng hồ từ đỉnh (vành trọng lượng của balo, pin của đèn, kim quét lúc chờ).
-- Hai nửa cắt, mỗi nửa chứa cả vành có UIGradient trong suốt nửa sau (TouchMath.ringRotations).
function Widgets.ring(parent: Instance, name: string, thickness: number, zIndex: number?): Ring
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.ZIndex = zIndex or 1
	frame.Parent = parent

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.BackgroundTransparency = 1
	track.Size = UDim2.fromScale(1, 1)
	track.ZIndex = frame.ZIndex
	track.Parent = frame
	round(track)
	local trackStroke = Instance.new("UIStroke")
	trackStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	trackStroke.Thickness = thickness
	trackStroke.Color = TRACK
	trackStroke.Transparency = 0.45
	trackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trackStroke.Parent = track

	local gradients: { UIGradient } = {}
	local strokes: { UIStroke } = {}
	for index, side in { "Right", "Left" } do
		local half = Instance.new("Frame")
		half.Name = side
		half.BackgroundTransparency = 1
		half.ClipsDescendants = true
		half.Position = UDim2.fromScale(if index == 1 then 0.5 else 0, 0)
		half.Size = UDim2.fromScale(0.5, 1)
		half.ZIndex = frame.ZIndex + 1
		half.Parent = frame
		local circle = Instance.new("Frame")
		circle.Name = "Circle"
		circle.BackgroundTransparency = 1
		circle.Position = UDim2.fromScale(if index == 1 then -1 else 0, 0)
		circle.Size = UDim2.fromScale(2, 1)
		circle.ZIndex = half.ZIndex
		circle.Parent = half
		round(circle)
		local stroke = Instance.new("UIStroke")
		stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
		stroke.Thickness = thickness
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = circle
		local gradient = Instance.new("UIGradient")
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.499, 0),
			NumberSequenceKeypoint.new(0.501, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		gradient.Parent = stroke
		table.insert(gradients, gradient)
		table.insert(strokes, stroke)
	end

	local function set(fraction: number, color: Color3?)
		local right, left = TouchMath.ringRotations(fraction)
		gradients[1].Rotation = right
		gradients[2].Rotation = left
		for _, stroke in strokes do
			stroke.Color = color or Color3.fromHex(Tokens.bar.stamina)
		end
	end
	set(0)
	return { frame = frame, set = set }
end

-- Tách mặt Precision khỏi TouchArea để giữ nguyên vùng chạm và cỡ tùy chỉnh.
function Widgets.roundButton(parent: Instance, name: string, spot: Config.Spot, iconName: string): RoundButton
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	Widgets.place(frame, spot)
	frame.Parent = parent

	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.BackgroundColor3 = P.ChassisBg
	hit.Size = UDim2.fromScale(1, 1)
	hit.ZIndex = 2
	hit.Selectable = false
	hit.Parent = frame
	round(hit)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = if name == "Fire" then 2 else 1.4
	stroke.Color = WHITE
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = hit

	local key = if iconName == "run" then "sprintLock" elseif iconName == "hand" then "interact" else iconName
	local face = if key == "" or key == "bulb" then nil else Precision.mount(hit, key, 2)
	local image: ImageLabel? = nil
	local glyph: TextLabel? = nil
	if face then
		hit.BackgroundTransparency = 1
		stroke.Enabled = false
	elseif key == "inspect" then
		require(script.Parent.Parent.InspectEye)(hit, WHITE, UDim.new(0.5, 0))
	elseif table.find({ "fire", "aim", "roll", "reload", "settings", "ping", "skills" }, iconName) then
		Glyph(hit, iconName)
	elseif iconName ~= "" then
		local fallback, symbol = icon(hit, 0.55)
		image, glyph = fallback, symbol
		bindIcon(fallback, symbol)(iconName)
	end

	local sweep = Widgets.ring(hit, "Sweep", 3, 4)
	sweep.frame.Visible = false
	local countdown: TextLabel? = nil
	local tenths = 0
	if face and key == "roll" then
		local label = Instance.new("TextLabel")
		label.Name = "Cooldown"
		label.Text = ""
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.BuilderSansBold
		label.TextColor3 = WHITE
		label.TextScaled = true
		label.Size = UDim2.fromScale(0.76, 0.42)
		label.Position = UDim2.fromScale(0.12, 0.29)
		label.ZIndex = 5
		label.Parent = hit
		countdown = label
	end

	local blocked = Instance.new("TextLabel")
	blocked.Font = Enum.Font.BuilderSansBold
	blocked.Name = "Blocked"
	blocked.Text = "🚫" -- i18n-ignore: dấu cấm, không phải chữ
	blocked.TextScaled = true
	blocked.BackgroundTransparency = 1
	blocked.AnchorPoint = Vector2.new(0.5, 0.5)
	blocked.Position = UDim2.new(1, -4, 0, 4)
	blocked.Size = UDim2.fromOffset(22, 22)
	blocked.ZIndex = 6
	blocked.Visible = false
	blocked.Parent = frame
	round(blocked)

	local badge = Instance.new("TextLabel")
	badge.Name = "Badge"
	badge.BackgroundColor3 = OUTLINE
	badge.TextColor3 = WHITE

	badge.Font = Enum.Font.BuilderSansExtraBold
	badge.TextSize = 11
	badge.AnchorPoint = Vector2.new(0.5, 0.5)
	badge.Position = UDim2.new(1, -5, 0, 5)
	badge.Size = UDim2.fromOffset(15, 15)
	badge.ZIndex = 6
	badge.Visible = false
	badge.Parent = frame
	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(0, 5)
	badgeCorner.Parent = badge
	local badgeStroke = Instance.new("UIStroke")
	badgeStroke.Thickness = if face then 1 else 2
	badgeStroke.Color = if face then Color3.fromHex("192334") else WHITE
	badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	badgeStroke.Parent = badge

	local last: ButtonState? = nil
	local function setState(state: ButtonState)
		if state == last then
			return
		end
		last = state
		local fade = if state == "disabled" then FADE else 0
		if face then
			Precision.set(face, if state == "on" then key .. "On" else key)
			face.ImageTransparency = fade
			return
		end
		hit.BackgroundColor3 = if state == "on" then Color3.fromHex("81581E") else Color3.fromHex("142031")
		stroke.Color = if state == "on" or name == "Fire" then Color3.fromHex("FFCA68") else WHITE
		hit.BackgroundTransparency = FILL[state] + (1 - FILL[state]) * fade
		stroke.Transparency = STROKE[state] + (1 - STROKE[state]) * fade
		if image and glyph then
			image.ImageTransparency = fade
			glyph.TextTransparency = fade
		end
	end
	setState("normal")

	return {
		frame = frame,
		hit = hit,
		setState = setState,
		setVisible = function(visible: boolean)
			frame.Visible = visible
		end,
		setSweep = function(fraction: number?, seconds: number?)
			if countdown and face then
				local value = if fraction and seconds then math.ceil(seconds * 10) else 0
				if tenths ~= value then
					if tenths == 0 or value == 0 then
						Precision.set(face, if value > 0 then "cooldown" else key)
					end
					tenths = value
					countdown.Text = if value > 0 then Text.fixed(value / 10, 1) else ""
				end
			end
			sweep.frame.Visible = fraction ~= nil
			if fraction then
				sweep.set(fraction, if face then Color3.fromHex("FFCA66") else WHITE)
			end
		end,
		setBlocked = function(value: boolean)
			blocked.Visible = value
		end,
		setBadge = function(text: string?, color: Color3?)
			badge.Visible = text ~= nil
			badge.Text = text or ""
			local fill = if face and name == "Reload" then Color3.fromHex("FFCA66") else color or OUTLINE
			badge.BackgroundColor3 = fill
			-- Màu cấp sáng (cấp 1 trắng, cấp 5 vàng) thì chữ tối (chạy thử lần 3: trắng trên trắng khó đọc).
			local light = 0.299 * fill.R + 0.587 * fill.G + 0.114 * fill.B > 0.6
			badge.TextColor3 = if light then OUTLINE else WHITE
		end,
	}
end

-- Bề rộng của chữ một dòng (điểm ảnh ở tỉ lệ 1).
function Widgets.textWidth(text: string, size: number, font: Enum.Font): number
	return math.ceil(TextService:GetTextSize(text, size, font, Vector2.new(2000, size * 2)).X)
end

local CHIP_TEXT = 12
local CHIP_PAD = 9
local CHIP_FONT = Enum.Font.BuilderSansBold

-- Nhãn chữ kem cạnh nút (bản vẽ: chip "Cầm máu", "Mở thùng"): mép phải nhãn chạm điểm neo, cao 22, bo tròn,
-- viền xám, viền đỏ khi gấp. Rộng theo độ dài chữ (đo bằng TextService), không cắt, không co chữ. Chạy thử 22/12:
-- AutomaticSize làm nhãn hẹp và chữ co còn khoảng 6 điểm ảnh, nên giờ đặt bề rộng theo số đo.
function Widgets.chip(parent: Instance, name: string): Chip
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(1, 0.5)
	frame.Size = UDim2.fromOffset(0, 22)
	frame.BackgroundColor3 = WHITE
	frame.Visible = false
	frame.ZIndex = 5
	frame.Parent = parent
	round(frame)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(FRAME_TOP, FRAME_BOTTOM)
	gradient.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = OUTLINE
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = frame
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Font = CHIP_FONT
	text.TextSize = CHIP_TEXT
	text.TextScaled = false
	text.TextColor3 = FRAME_TEXT
	text.ZIndex = 6
	text.Parent = frame

	return {
		frame = frame,
		set = function(value: string?, urgent: boolean?)
			frame.Visible = value ~= nil and value ~= ""
			text.Text = value or ""
			frame.Size = UDim2.fromOffset(Widgets.textWidth(text.Text, CHIP_TEXT, CHIP_FONT) + CHIP_PAD * 2, 22)
			stroke.Color = if urgent then ACCENT else OUTLINE
		end,
	}
end

return Widgets
