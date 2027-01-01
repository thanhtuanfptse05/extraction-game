--!strict
-- Shared by the Roblox renderer and the offline layout tests.
local palette: { [string]: string } = {
	-- Khung vỏ & Header chiến thuật
	ChassisBg = "#2C323D",
	ChassisDark = "#1B202A",
	ChassisBorder = "#151E29",
	ChassisHighlight = "#596370",
	BadgeBg = "#343C4B",
	BadgeHighlight = "#647087",
	HeaderPillBg = "#1C222C",

	-- Bề mặt thân & Khay lõm
	BodyBg = "#F2EFE7",
	DotPatternColor = "#8A8475",
	TrayWellBg = "#DFDCD2",
	TrayWellBorder = "#BDB8AA",
	EmptySlotBg = "#CCC8BC",
	EmptySlotBorder = "#B0ABA0",

	-- Thẻ nổi & Bóng cứng 2D
	CardBg = "#FFFFFF",
	InkBorder = "#161A22",
	CardBevelShadow = "#C5C2B7",
	SlotBevelShadow = "#C5C2B7",

	-- Chữ phẳng (KHÔNG VIỀN)
	TextDark = "#161920",
	TextMutedDark = "#5C6270",
	TextLight = "#F5F5F0",
	TextMutedLight = "#A4ACB9",

	-- Màu nhấn & Đồng xu
	AccentSelect = "#F05D23",
	BtnSecondary = "#F4B92A",
	BtnConfirm = "#2F8A56",
	BtnDanger = "#C93737",
	CoinInk = "#633705",
	CoinBorder = "#9E6A0C",
	CoinRim = "#FFE07D",
}

return palette
