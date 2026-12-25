--!strict
-- Bản đi thử vỏ map Hồ Marlow (phiếu DM4, điểm dừng 1): cùng điểm vào và điểm rút với Map08 nhưng dùng ảnh bản đồ của
-- map mới, không có địch, không có hòm và luôn là 14 giờ, để đi xem map khi lớp game chưa đặt lại theo mặt bằng mới.
-- Chỉ dùng khi đặt thuộc tính RaidMap = "map08_walk" trên Workspace ở chế độ Edit; không có trong bảng điều khiển.

local Map08 = require("./Map08")
local RaidLayout = require("../Util/RaidLayout")

-- Ảnh chụp thẳng từ trên xuống từ dữ liệu dựng map (tools/map-rework/ban-do/anh_ban_do.py), phủ đúng `bounds` của Map08.
-- Bốn ô theo hàng, từ trái sang phải rồi từ trên xuống; đổi map thì chụp, tải lại và thay bốn mã này.
local TILES: { string } = {
	"rbxassetid://110830315636651",
	"rbxassetid://139358339149325",
	"rbxassetid://77155102006378",
	"rbxassetid://77100114071576",
}

-- Cùng ảnh đó nét gấp đôi (--diem 4096 --o 4), mười sáu ô theo hàng, chỉ nạp khi phóng to bản đồ toàn màn.
local DETAIL: { string } = {
	"rbxassetid://96901687004501",
	"rbxassetid://132428811766478",
	"rbxassetid://93451566975874",
	"rbxassetid://99486477893714",
	"rbxassetid://72970975577254",
	"rbxassetid://75217812873102",
	"rbxassetid://88234470064108",
	"rbxassetid://117416555040623",
	"rbxassetid://75200757256728",
	"rbxassetid://129708941166132",
	"rbxassetid://71801524715980",
	"rbxassetid://88494949357760",
	"rbxassetid://78275415772259",
	"rbxassetid://134181621428129",
	"rbxassetid://133098178335281",
	"rbxassetid://138865240294155",
}

-- Tên 17 khu, đặt ngay trên mép bắc của khu theo mặt bằng mới.
local LABELS: { RaidLayout.MinimapShape } = {
	{ kind = "label", x = 1570, z = -866, w = 1, d = 1, labelKey = "map.poi.p01" },
	{ kind = "label", x = 1973, z = -726, w = 1, d = 1, labelKey = "map.poi.p02" },
	{ kind = "label", x = 2342, z = -530, w = 1, d = 1, labelKey = "map.poi.p03" },
	{ kind = "label", x = 2834, z = -798, w = 1, d = 1, labelKey = "map.poi.p04" },
	{ kind = "label", x = 3274, z = -860, w = 1, d = 1, labelKey = "map.poi.p05" },
	{ kind = "label", x = 1568, z = -306, w = 1, d = 1, labelKey = "map.poi.p06" },
	{ kind = "label", x = 2107, z = -210, w = 1, d = 1, labelKey = "map.poi.p07" },
	{ kind = "label", x = 2697, z = -196, w = 1, d = 1, labelKey = "map.poi.p08" },
	{ kind = "label", x = 3020, z = -346, w = 1, d = 1, labelKey = "map.poi.p09" },
	{ kind = "label", x = 1936, z = 172, w = 1, d = 1, labelKey = "map.poi.p10" },
	{ kind = "label", x = 1573, z = 670, w = 1, d = 1, labelKey = "map.poi.p11" },
	{ kind = "label", x = 2126, z = 526, w = 1, d = 1, labelKey = "map.poi.p12" },
	{ kind = "label", x = 2733, z = 426, w = 1, d = 1, labelKey = "map.poi.p13" },
	{ kind = "label", x = 3198, z = 108, w = 1, d = 1, labelKey = "map.poi.p14" },
	{ kind = "label", x = 3273, z = 658, w = 1, d = 1, labelKey = "map.poi.p15" },
	{ kind = "label", x = 2440, z = 360, w = 1, d = 1, labelKey = "map.poi.p16" },
	{ kind = "label", x = 2831, z = -426, w = 1, d = 1, labelKey = "map.poi.p17" },
}

local Map08Walk: RaidLayout.Layout = table.clone(Map08)
Map08Walk.id = "map08_walk"
Map08Walk.sites = {}
Map08Walk.sitePoolUsed = nil
Map08Walk.fixedClock = 14
Map08Walk.picture = if #TILES == 4
	then { perSide = 2, tiles = TILES, detail = if #DETAIL == 16 then { perSide = 4, tiles = DETAIL } else nil }
	else nil
Map08Walk.minimap = LABELS

return Map08Walk
