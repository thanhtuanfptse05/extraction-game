--!strict
-- Bảng số chung của bộ khung UI mẫu C, tổ hợp màu Tuán chốt 19/12/2026 (docs/design/ui-kit/).
-- Mọi số lấy từ nguồn HTML của bản vẽ (docs/design/ui-kit/mau-C-nguon.html):
-- px của bản vẽ = offset Roblox ở UIScale 1. Đổi một số ở đây thì sửa luôn bảng trong README của bản vẽ.
-- Logic thuần (không dùng game, script, Color3) để test được bằng Lune; màu ghi "#RRGGBB".

export type ButtonVariant = "primary" | "secondary" | "danger" | "neutral"

-- Màu một nút: nền chuyển dọc từ top xuống bottom; outlined = chữ trắng có viền chữ và bóng đổ.
export type ButtonColors = { top: string, bottom: string, text: string, outlined: boolean }

export type ButtonPalette = {
	primary: ButtonColors,
	secondary: ButtonColors,
	danger: ButtonColors,
	neutral: ButtonColors,
}

export type TextStyleName =
	"display"
	| "title"
	| "heading"
	| "body"
	| "note"
	| "small"
	| "tiny"
	| "number"
	| "timer"
	| "stat"
	| "button"
	| "count"
	| "key"

-- Cỡ chữ theo px của bản vẽ (font-size CSS) và độ đậm (100 đến 900).
export type TextStyle = { size: number, weight: number }

local Tokens = {}

Tokens.combo = "K12 · O20 · V12 · N6 · X1"

Tokens.color = {
	-- K12: khung trắng vàng. Chữ trong khung tối; tiêu đề bảng vẫn chữ trắng có viền chữ.
	frameTop = "#FFF6D6",
	frameBottom = "#F6E3A6",
	frameText = "#2F2A26",
	frameTextDim = "#6A6055",
	frameLine = "#281E14", -- vạch ngăn giữa các dòng, đậm 22%
	frameLineTransparency = 0.78,
	-- O20: ô đồ trắng phẳng; ô trống là nền đen 30% đè lên khung.
	cell = "#FFFFFF",
	cellText = "#262B3A",
	cellEmpty = "#000000",
	cellEmptyTransparency = 0.7,
	-- V12: viền của bảng, ô, nút, thanh; viền chữ; rãnh thanh.
	outline = "#4A5060",
	-- N6: màu nhấn (ô đang chọn, vạch thông báo).
	accent = "#FF4D4D",
	white = "#FFFFFF",
	keyChip = "#000000", -- ô phím tắt trên nút, đen 22%
	keyChipTransparency = 0.78,
	lock = "#9AA0A6", -- ổ khóa của ô bị khóa
}

-- X1 cho nút chính và nút phụ; nút nguy hiểm, trung tính, bị khóa giống nhau ở mọi tổ hợp.
Tokens.button = {
	primary = { top = "#7BE86A", bottom = "#3FC23F", text = "#FFFFFF", outlined = true },
	secondary = { top = "#5CC8FF", bottom = "#2F9BF0", text = "#FFFFFF", outlined = true },
	danger = { top = "#FF7A6A", bottom = "#EF4040", text = "#FFFFFF", outlined = true },
	neutral = { top = "#F2F5FB", bottom = "#CFD8E8", text = "#4A5060", outlined = false },
} :: ButtonPalette

Tokens.buttonDisabled = { top = "#8793AD", bottom = "#8793AD", text = "#D5DBE8", outlined = false } :: ButtonColors

Tokens.buttonVariants = { "primary", "secondary", "danger", "neutral" } :: { ButtonVariant }

Tokens.bar = {
	health = "#FF4D4D",
	stamina = "#FFD23C",
	hunger = "#FF9A3C",
	thirst = "#4FD0FF",
	weight = "#FFFFFF",
}

-- Bộ màu 7 bậc Tuán chọn 19/12 trên bản vẽ GĐ1.6 (docs/design/GD1/GD1.6-5-bo-mau-7-cap.png):
-- trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng. Dùng cho vạch bậc ở chân ô và ô số cấp của
-- mọi món trừ súng (D-020). Bậc 1..6 một màu; bậc 7 là dải cầu vồng đứng yên, trái sang phải, các
-- mốc cách đều (UIGradient), không chạy, không nhấp nháy. Đọc qua Style.tierColors(bậc).
Tokens.tier = { "#FFFFFF", "#5BBF62", "#4C9BF0", "#A66BF0", "#F5C518", "#FF3B3B" }
Tokens.tierRainbow = { "#FF3B3B", "#FF8A2A", "#F5C518", "#5BBF62", "#4C9BF0", "#A66BF0" }
Tokens.tierCount = 7

Tokens.size = {
	stroke = 3, -- viền bảng, ô, nút, thanh (nằm trong khung, như border-box của bản vẽ)
	panelCorner = 18,
	panelLip = 5, -- gờ dưới màu viền
	panelPadding = 14,
	panelHeaderGap = 10,
	buttonHeight = 44,
	buttonPaddingX = 18,
	buttonCorner = 12,
	buttonLip = 4,
	buttonGap = 8, -- giữa chữ và ô phím
	keyChipCorner = 4,
	keyChipPaddingX = 6,
	keyChipPaddingY = 3,
	cell = 62,
	cellQuick = 54, -- ô dùng nhanh trong trận
	cellEquipWidth = 79, -- ô trang bị (rộng hơn, cao 62)
	cellCorner = 12,
	cellGap = 6,
	cellSelectedStroke = 4,
	cellCornerX = 5, -- chữ góc trên trái
	cellCornerY = 4,
	cellCountX = 5, -- số chồng góc dưới phải
	cellCountY = 3,
	-- Tên món thay icon khi chưa có icon (TẠM, tới khi có icon I01-I12): cỡ 9 như nhau ở mọi ô, tối đa
	-- hai dòng, cách chữ góc và số chồng (kể cả viền chữ) 2 px; chỗ trống thấp hơn một dòng thì ẩn tên.
	cellNameGap = 2,
	cellName = 9,
	cellIconScale = 42 / 62, -- ảnh món chiếm 42 px trong ô 62
	tierStrip = 4,
	barHeight = 20,
	barCorner = 9,
	textOutline = 2, -- viền chữ
	textDrop = 4, -- bóng đổ chữ xuống dưới
	touchMin = 44, -- chỗ bấm nhỏ nhất ở UIScale 1
}

Tokens.text = {
	display = { size = 34, weight = 800 }, -- chữ lớn nhất (tổng kết)
	title = { size = 22, weight = 800 }, -- tên món ở bảng thông tin
	heading = { size = 19, weight = 800 }, -- tiêu đề bảng
	body = { size = 15, weight = 600 },
	note = { size = 14, weight = 600 }, -- chữ phụ cạnh tiêu đề
	small = { size = 13, weight = 600 },
	tiny = { size = 12, weight = 600 }, -- chữ góc ô
	number = { size = 40, weight = 800 }, -- số đạn
	timer = { size = 30, weight = 800 }, -- đồng hồ rút
	stat = { size = 15, weight = 800 }, -- số cạnh thanh trạng thái
	button = { size = 18, weight = 800 },
	count = { size = 16, weight = 800 }, -- số chồng trong ô
	key = { size = 12, weight = 700 }, -- chữ trong ô phím tắt
} :: { [TextStyleName]: TextStyle }

Tokens.font = {
	-- Kanit trên Creator Store, có đủ dấu tiếng Việt.
	family = "rbxassetid://12187373592",
	-- TextSize của Roblox là chiều cao một dòng, còn font-size của bản vẽ là cỡ chữ.
	-- Một dòng Kanit cao 1,495 lần cỡ chữ (hhea 1100 + 395 trên 1000), nên TextSize = px bản vẽ × 1,495.
	-- Đã so trong Studio 19/12: chữ "Take" cỡ 18 ra TextSize 27, rộng 40 px như bản vẽ.
	lineRatio = 1.495,
	-- Vị trí trong một dòng, tính từ đỉnh dòng, theo phần của chiều cao dòng:
	baseline = 1100 / 1495, -- chân chữ
	digitTop = (1100 - 654) / 1495, -- đỉnh chữ số và chữ hoa (cao 654 trên 1000)
}

Tokens.motion = {
	hoverBrightness = 1.15, -- nút khi rê chuột (filter brightness của bản vẽ)
	cellHoverBrightness = 1.12, -- ô khi rê chuột
	lockedTransparency = 0.5, -- ô bị khóa mờ 50%
}

-- UIScale theo chiều cao màn hình, như các màn chặng A. TẠM, chỉnh khi làm điện thoại (GĐ6).
Tokens.scale = {
	designHeight = 900,
	min = 0.8,
	max = 1.5,
	touchMin = 1, -- máy cảm ứng không thu nhỏ dưới 1, để chỗ bấm luôn từ 44 trở lên
}

return Tokens
