--!strict
-- Logic thuần của bộ khung UI: trạng thái nào thì màu gì, cỡ nào. Test bằng Lune (tests/UIKit.spec.luau).
-- Phần dựng Instance nằm ở các mảnh Panel, Button, Cell, Bar, Label và chỉ đọc kết quả ở đây.

local Tokens = require("./Tokens")

export type ButtonState = "idle" | "hover" | "press" | "disabled"

-- Hình của một nút ở một trạng thái.
--   sink: nút lún xuống bao nhiêu (đang nhấn lún đúng bằng gờ dưới, gờ biến mất).
export type ButtonLook = {
	top: string,
	bottom: string,
	text: string,
	outlined: boolean,
	sink: number,
	lipVisible: boolean,
}

export type CellFlags = {
	filled: boolean,
	hovered: boolean,
	selected: boolean,
	locked: boolean,
}

export type CellLook = {
	background: string,
	backgroundTransparency: number,
	stroke: string,
	transparency: number, -- cộng thêm cho mọi thứ trong ô (ô bị khóa mờ 50%)
	selected: boolean,
	showLock: boolean,
	label: string, -- màu chữ góc
}

-- Vùng chữ tên món trong ô chưa có icon, tính bằng px bản vẽ từ mép ô, và TextSize cho tên.
export type NameBox = {
	top: number,
	bottom: number,
	side: number,
	textSize: number,
	visible: boolean,
}

local Style = {}

Style.buttonStates = { "idle", "hover", "press", "disabled" } :: { ButtonState }

-- "#RRGGBB" thành ba số 0 đến 255.
function Style.hexToRgb(hex: string): (number, number, number)
	local r, g, b = string.match(hex, "^#(%x%x)(%x%x)(%x%x)$")
	assert(r and g and b, `màu phải dạng #RRGGBB: {hex}`)
	return tonumber(r, 16) :: number, tonumber(g, 16) :: number, tonumber(b, 16) :: number
end

function Style.rgbToHex(r: number, g: number, b: number): string
	local function channel(value: number): number
		return math.clamp(math.floor(value + 0.5), 0, 255)
	end
	return string.format("#%02X%02X%02X", channel(r), channel(g), channel(b))
end

-- Như filter brightness() của bản vẽ: nhân từng kênh màu, chặn ở 255.
function Style.brighten(hex: string, factor: number): string
	local r, g, b = Style.hexToRgb(hex)
	return Style.rgbToHex(r * factor, g * factor, b * factor)
end

-- Màu gốc của một loại nút (chưa tính trạng thái).
function Style.buttonColors(variant: Tokens.ButtonVariant): Tokens.ButtonColors
	local palette = Tokens.button
	if variant == "primary" then
		return palette.primary
	elseif variant == "secondary" then
		return palette.secondary
	elseif variant == "danger" then
		return palette.danger
	end
	return palette.neutral
end

function Style.button(variant: Tokens.ButtonVariant, state: ButtonState): ButtonLook
	local colors = if state == "disabled" then Tokens.buttonDisabled else Style.buttonColors(variant)
	local top, bottom = colors.top, colors.bottom
	if state == "hover" then
		top = Style.brighten(top, Tokens.motion.hoverBrightness)
		bottom = Style.brighten(bottom, Tokens.motion.hoverBrightness)
	end
	local pressed = state == "press"
	return {
		top = top,
		bottom = bottom,
		text = colors.text,
		outlined = colors.outlined,
		sink = if pressed then Tokens.size.buttonLip else 0,
		lipVisible = not pressed,
	}
end

function Style.cell(flags: CellFlags): CellLook
	local color = Tokens.color
	-- Ô bị khóa giữ nền trắng (mờ 50%) như bản vẽ, kể cả khi không có món.
	local solid = flags.filled or flags.locked
	local background = if solid then color.cell else color.cellEmpty
	local stroke = color.outline
	local hovered = flags.hovered and not flags.locked
	if hovered then
		background = Style.brighten(background, Tokens.motion.cellHoverBrightness)
		stroke = Style.brighten(stroke, Tokens.motion.cellHoverBrightness)
	end
	return {
		background = background,
		backgroundTransparency = if solid then 0 else color.cellEmptyTransparency,
		stroke = stroke,
		transparency = if flags.locked then Tokens.motion.lockedTransparency else 0,
		selected = flags.selected,
		showLock = flags.locked,
		label = if solid then color.cellText else color.frameTextDim,
	}
end

-- Độ trong suốt sau khi cộng độ mờ của cả ô: 1 - (1 - a)(1 - b).
function Style.fade(transparency: number, extra: number): number
	return 1 - (1 - transparency) * (1 - extra)
end

-- TextSize của Roblox cho một cỡ chữ của bản vẽ (xem Tokens.font.lineRatio).
function Style.textSize(designPx: number): number
	return math.floor(designPx * Tokens.font.lineRatio + 0.5)
end

-- Vùng cho tên món trong ô cao `height` khi chưa có icon: dưới chữ góc trên trái (nếu có), trên đỉnh số
-- chồng góc dưới phải (nếu có). Đo theo chân chữ và đỉnh chữ số của Kanit, không theo hộp dòng.
-- Chỗ trống thấp hơn một dòng cỡ tối thiểu thì ẩn tên.
function Style.cellNameBox(height: number, hasCorner: boolean, hasCount: boolean): NameBox
	local size = Tokens.size
	local font = Tokens.font
	local cornerStyle: Tokens.TextStyleName = "tiny"
	local countStyle: Tokens.TextStyleName = "count"
	local edge = size.stroke + size.cellCornerX
	local top = edge
	if hasCorner then
		local line = Style.textSize(Tokens.text[cornerStyle].size)
		top = math.ceil(size.stroke + size.cellCornerY + line * font.baseline + size.cellNameGap)
	end
	local bottom = edge
	if hasCount then
		local line = Style.textSize(Tokens.text[countStyle].size)
		bottom =
			math.ceil(size.stroke + size.cellCountY + line * (1 - font.digitTop) + size.textOutline + size.cellNameGap)
	end
	-- Cùng một cỡ ở mọi ô (lần chụp 19/12: cỡ theo chỗ trống làm tên ô to, ô nhỏ không đều).
	local free = height - top - bottom
	local nameSize = Style.textSize(size.cellName)
	return {
		top = top,
		bottom = bottom,
		side = edge,
		textSize = nameSize,
		visible = free >= nameSize,
	}
end

-- Độ rộng nút: viền, đệm hai bên, chữ, ô phím (nếu có); không nhỏ hơn chỗ bấm tối thiểu.
function Style.buttonWidth(textWidth: number, keyChipWidth: number?, minWidth: number?): number
	local size = Tokens.size
	local width = (size.stroke + size.buttonPaddingX) * 2 + textWidth
	if keyChipWidth then
		width += size.buttonGap + keyChipWidth
	end
	return math.max(math.ceil(width), size.touchMin, minWidth or 0)
end

-- Màu của một bậc (1..7): một màu cho bậc 1..6; nhiều màu cho bậc 7 (dải cầu vồng, làm bằng
-- UIGradient với các mốc cách đều). Bậc ngoài khoảng thì lỗi, để dữ liệu sai lộ ra sớm.
function Style.tierColors(tier: number): { string }
	assert(tier == math.floor(tier) and tier >= 1 and tier <= Tokens.tierCount, `bậc không hợp lệ: {tier}`)
	if tier == Tokens.tierCount then
		return table.clone(Tokens.tierRainbow)
	end
	return { Tokens.tier[tier] }
end

-- UIScale cho một màn hình cao viewportHeight; máy cảm ứng không thu nhỏ dưới Tokens.scale.touchMin.
function Style.scaleFor(viewportHeight: number, touch: boolean): number
	local scale = Tokens.scale
	local low = if touch then math.max(scale.min, scale.touchMin) else scale.min
	return math.clamp(viewportHeight / scale.designHeight, low, scale.max)
end

return Style
