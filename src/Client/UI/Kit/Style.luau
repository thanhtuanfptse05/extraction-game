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

-- Độ rộng nút: viền, đệm hai bên, chữ, ô phím (nếu có); không nhỏ hơn chỗ bấm tối thiểu.
function Style.buttonWidth(textWidth: number, keyChipWidth: number?, minWidth: number?): number
	local size = Tokens.size
	local width = (size.stroke + size.buttonPaddingX) * 2 + textWidth
	if keyChipWidth then
		width += size.buttonGap + keyChipWidth
	end
	return math.max(math.ceil(width), size.touchMin, minWidth or 0)
end

-- UIScale cho một màn hình cao viewportHeight; máy cảm ứng không thu nhỏ dưới Tokens.scale.touchMin.
function Style.scaleFor(viewportHeight: number, touch: boolean): number
	local scale = Tokens.scale
	local low = if touch then math.max(scale.min, scale.touchMin) else scale.min
	return math.clamp(viewportHeight / scale.designHeight, low, scale.max)
end

return Style
