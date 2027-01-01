--!strict
local rgb = Color3.fromHex

export type ButtonStyle = {
	face: Color3,
	base: Color3,
	text: Color3,
	highlight: Color3,
}

local hex = require(script.Parent.Palette)
local p: { [string]: Color3 } = {}
for name, value in hex do
	p[name] = rgb(value)
end

local Theme = {
	Palette = p,
	Typography = {
		Title = Enum.Font.BuilderSansExtraBold,
		Bold = Enum.Font.BuilderSansBold,
		Body = Enum.Font.BuilderSansMedium,
	},
	Radius = {
		Window = 10,
		Body = 6,
		Tray = 8,
		Card = 8,
		Slot = 6,
		Button = 7,
		Strip = 2,
	},
	Stroke = {
		Outer = 2.5,
		ChassisRim = 2.5,
		Separator = 2,
		Thin = 1.5,
		Ink = 2,
		Selected = 2.5,
	},
	Depth = {
		Window = 4,
		Card = 4,
		Slot = 3,
		Button = 4,
		SmallButton = 3,
		Keycap = 2,
	},
	Motion = { Press = 0.06, Hover = 0.10 },
	Pattern = {
		Tile = 12,
		Radius = 1.6,
		Transparency = 0.72,
	},
	HeaderHeight = 52,
	Button = {
		Secondary = { highlight = rgb("FFD466"), face = p.BtnSecondary, base = rgb("C98F14"), text = p.TextDark } :: ButtonStyle,
		Confirm = { highlight = rgb("4EB378"), face = p.BtnConfirm, base = rgb("1E603A"), text = p.TextLight } :: ButtonStyle,
		Danger = { highlight = rgb("E45C5C"), face = p.BtnDanger, base = rgb("8E2020"), text = p.TextLight } :: ButtonStyle,
		Neutral = { highlight = p.CardBg, face = rgb("FAF9F6"), base = rgb("C9C7BE"), text = p.TextDark } :: ButtonStyle,
		-- Nút đang tắt: nền xám như ô trống, chữ mờ.
		Disabled = { highlight = rgb("D8D4C9"), face = p.EmptySlotBg, base = p.EmptySlotBorder, text = rgb("7E7A70") } :: ButtonStyle,
		Dark = { highlight = rgb("505B70"), face = p.BadgeBg, base = rgb("181C24"), text = p.TextLight } :: ButtonStyle,
	},
}

-- Paint the bevel inside the same rounded face as the border. No offset
-- sibling can leak out or overlap the next row, including at fractional scale.
function Theme.buttonFill(
	variant: string,
	top: Color3,
	bottom: Color3,
	height: number,
	depth: number,
	stroke: number
): ColorSequence
	if depth <= 0 then
		return ColorSequence.new(top, bottom)
	end
	local base = if variant == "primary"
		then Theme.Button.Confirm.base
		elseif variant == "secondary" then Theme.Button.Secondary.base
		elseif variant == "danger" then Theme.Button.Danger.base
		else Theme.Button.Neutral.base
	local edge = math.clamp(1 - (depth + stroke) / height, 0.55, 0.96)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, top),
		ColorSequenceKeypoint.new(edge - 0.01, bottom),
		ColorSequenceKeypoint.new(edge, base),
		ColorSequenceKeypoint.new(1, base),
	})
end

return Theme
