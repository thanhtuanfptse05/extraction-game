--!strict
-- Thẻ Sửa của Bàn trang bị: sửa giáp và mũ bằng tiền (D-156).
-- Bản vẽ đã duyệt: docs/design/GD4/GD4-nang-phong-sua-giap-ban-ve.png, khung 2, 4 và 6.
-- Dữ liệu là `view.repair` của CraftView: { money, rows = BenchRepair.rows(...) }. Tệp này chỉ vẽ vào màn
-- CraftScreen (cùng khung 1190 x 770) và gọi lại khi người chơi chọn món hoặc bấm Sửa.
local Shared = game:GetService("ReplicatedStorage").Shared
local BenchRepair = require(Shared.Systems.BenchRepair)
local Items = require(Shared.Data.Items)
local Text = require(Shared.Util.Text)
local U = require(script.Parent.UIComponents)
local T = require(script.Parent.UITheme)
local P = T.Palette

local RepairPane = {}

export type Repair = { money: number, rows: { BenchRepair.Row } }
-- Các hàm vẽ của CraftScreen, để hai thẻ dùng chung một kiểu chữ, khay và ô món.
export type Kit = {
	text: (Instance, string, number, number, number, number, number, boolean?, Color3?) -> TextLabel,
	button: (Instance, string, number, number, number, number, () -> (), string?) -> any,
	box: (Instance, number, number, number, number) -> Frame,
	scroll: (Instance, number, number, number, number) -> ScrollingFrame,
	item: (Instance, string, number, number, number, number?) -> any,
}

local WORN = Color3.fromHex("E3A32B")
local LOW = Color3.fromHex("D94848")
local LOST = Color3.fromHex("5A606B")
local BROKEN_BG = Color3.fromHex("FDEAEA")
local RIGHT = Enum.TextXAlignment.Right
local COMPACT_TEXT = 1.35
local COMPACT_CHIP = 1.8 -- ô số cấp trên ảnh món của điện thoại: số cao khoảng 11 điểm thay vì 6

local function tr(key: string, args: { [string]: any }?): string
	return Text.get(`craft.repair_{key}`, args)
end

-- Mã của một dòng, để nhớ món đang chọn qua các lần vẽ lại.
function RepairPane.keyOf(row: BenchRepair.Row): string
	return `{row.from}:{row.key}`
end

local function fraction(value: number, max: number): number
	return if max > 0 then math.clamp(value / max, 0, 1) else 0
end

local function rowHeight(f: number): number
	return math.floor(92 * f)
end

local function colored(value: string, color: Color3): string
	return `<font color="#{color:ToHex()}">{value}</font>`
end

-- `f`: hệ số cỡ chữ. Điện thoại thu cả cửa sổ còn chưa tới một nửa, nên chữ của thẻ Sửa vẽ to hơn (khung 4 bản vẽ).
local function listRow(
	kit: Kit,
	parent: Instance,
	row: BenchRepair.Row,
	y: number,
	f: number,
	chosen: boolean,
	pick: () -> ()
)
	local h = rowHeight(f)
	local card = U.Card(parent, 4, y, 476, h)
	if chosen then
		local rim = card:FindFirstChildOfClass("UIStroke")
		if rim then
			rim.Color = P.AccentSelect
			rim.Thickness = 3
		end
	end
	kit.item(card, row.id, 10, math.floor((h - 70) / 2) - 1, 70, if f > 1 then COMPACT_CHIP else nil)
	local nameH = math.floor(30 * f)
	kit.text(card, Text.get(Items.byId[row.id].nameKey), 92, 5, 372, nameH, math.floor(21 * f))
	local valueW = math.floor(100 * f)
	local middle = 5 + nameH + math.floor(14 * f)
	U.ProgressBar(
		card,
		"Durability",
		92,
		middle - 7,
		372 - valueW - 6,
		14,
		fraction(row.durability, row.maxDurability),
		if row.broken then LOW else WORN
	)
	kit.text(
		card,
		`{Text.number(row.durability)} / {Text.number(row.maxDurability)}`,
		464 - valueW,
		middle - math.floor(14 * f),
		valueW,
		math.floor(28 * f),
		math.floor(19 * f)
	).TextXAlignment =
		RIGHT
	kit.text(
		card,
		tr(if row.from == "equip" then "worn" else "pack"),
		92,
		middle + math.floor(13 * f),
		372,
		math.floor(24 * f),
		math.floor(17 * f),
		false,
		P.TextMutedDark
	)
	local click = Instance.new("TextButton")
	click.Name = "Pick"
	click.Text = ""
	click.BackgroundTransparency = 1
	click.Size = UDim2.fromOffset(476, h)
	click.ZIndex = 8
	click.Parent = card
	click.Activated:Connect(pick)
end

-- Thanh độ bền của món đang chọn: phần đang có, phần hồi được (lục) và phần độ bền tối đa bị mất (xám).
local function resultBar(
	parent: Instance,
	row: BenchRepair.Row,
	quote: BenchRepair.Quote,
	x: number,
	y: number,
	w: number
)
	local max = row.maxDurability
	local bar = U.Frame(parent, "Result", x, y, w, 18, P.HeaderPillBg, 8, P.InkBorder, T.Stroke.Ink)
	bar.ClipsDescendants = true
	local inner = w - 4
	local nowW = math.floor(inner * fraction(row.durability, max))
	local afterW = math.floor(inner * fraction(quote.durability, max))
	if nowW > 0 then
		U.Frame(bar, "Now", 2, 2, nowW, 14, if row.broken then LOW else WORN, 6)
	end
	if afterW > nowW then
		U.Frame(bar, "Restored", 2 + nowW, 2, afterW - nowW, 14, T.Button.Confirm.highlight, 2)
	end
	if inner > afterW then
		U.Frame(bar, "Lost", 2 + afterW, 2, inner - afterW, 14, LOST, 2)
	end
end

-- Vẽ thẻ Sửa: số dư lên `header` (thanh tiêu đề), hai khay vào `content`; nút và phí nằm trong khay phải.
function RepairPane.render(
	kit: Kit,
	header: Instance,
	content: Instance,
	repair: Repair,
	compact: boolean,
	picked: string?,
	pick: (string) -> (),
	fix: (BenchRepair.Row) -> ()
)
	local f = if compact then COMPACT_TEXT else 1
	local function px(n: number): number
		return math.floor(n * f)
	end
	-- Số dư trên thanh tiêu đề, cạnh nút đóng.
	local pillW = px(256)
	local wallet = U.HeaderPill(header, "Wallet", 1098 - pillW, 28, pillW, 44)
	U.Label(wallet, 12, 0, px(96), 44, tr("have"), px(19), P.TextMutedLight).TextXAlignment = Enum.TextXAlignment.Left
	U.Money(wallet, px(96) + 16, 0, pillW - px(96) - 28, 44, repair.money, px(21), P.TextLight, RIGHT)

	local height = 650
	local list = kit.box(content, 28, 93, 525, height)
	local detail = kit.box(content, 573, 93, 589, height)
	if #repair.rows == 0 then
		kit.text(list, tr("list"), 17, 6, 489, px(36), px(26), true)
		local middle = math.floor(height / 2)
		local head = kit.text(list, tr("none"), 20, middle - px(44), 485, px(36), px(26), true)
		head.TextXAlignment = Enum.TextXAlignment.Center
		local note = kit.text(list, tr("none_note"), 40, middle, 445, px(60), px(19), false, P.TextMutedDark)
		note.TextXAlignment = Enum.TextXAlignment.Center
		note.TextYAlignment = Enum.TextYAlignment.Top
		return
	end
	kit.text(list, tr("list"), 17, 6, 489, px(36), px(26), true)
	local chosen: BenchRepair.Row = repair.rows[1]
	for _, row in repair.rows do
		if RepairPane.keyOf(row) == picked then
			chosen = row
		end
	end
	local listTop = 12 + px(36)
	local step = rowHeight(f) + 10
	local scroller = kit.scroll(list, 12, listTop, 500, height - listTop - 12)
	scroller.Name = "RepairRows"
	scroller.CanvasSize = UDim2.fromOffset(0, #repair.rows * step + 4)
	for i, row in repair.rows do
		listRow(kit, scroller, row, (i - 1) * step + 4, f, row == chosen, function()
			pick(RepairPane.keyOf(row))
		end)
	end

	kit.item(detail, chosen.id, 18, 13, 76, if compact then COMPACT_CHIP else nil)
	kit.text(detail, Text.get(Items.byId[chosen.id].nameKey), 110, 11, 456, 76, px(30), true)
	local function pair(title: string, value: string, y: number, color: Color3?): TextLabel
		kit.text(detail, title, 18, y, px(200), px(30), px(21), false, P.TextMutedDark)
		local x = 18 + px(200)
		local label = kit.text(detail, value, x, y, 571 - x, px(30), px(21), false, color)
		label.TextXAlignment = RIGHT
		label.RichText = true
		return label
	end
	local bottomButton = height - 74
	local function off(title: string)
		kit.button(detail, title, 250, bottomButton, 321, 58, function() end, "disabled")
	end
	local quote = chosen.quote
	if quote == nil then
		pair(tr("max"), Text.number(chosen.maxDurability), 104)
		kit.text(detail, tr("spent"), 18, 110 + px(36), 553, px(34), px(21), false, LOW)
		off(tr("do"))
		return
	end
	local y = 104
	pair(
		tr("durability"),
		tr("change", {
			from = Text.number(chosen.durability),
			to = colored(Text.number(quote.durability), T.Button.Confirm.base),
		}),
		y
	)
	y += px(30) + 6
	resultBar(detail, chosen, quote, 18, y, 553)
	y += 26
	pair(
		tr("max"),
		tr("change", {
			from = Text.number(chosen.maxDurability),
			to = colored(tr("loss", { to = Text.number(quote.maxDurability), n = Text.number(quote.maxLoss) }), LOW),
		}),
		y
	)
	y += px(30) + 10
	if chosen.broken then
		local tag = U.Frame(detail, "Broken", 18, y, 553, px(32), BROKEN_BG, 5, P.BtnDanger, T.Stroke.Thin)
		kit.text(tag, tr("broken"), 10, 0, 533, px(32), px(19), false, T.Button.Danger.base)
		y += px(32) + 10
	end
	kit.text(detail, tr("hint"), 18, y, 553, px(56), px(18), false, P.TextMutedDark).TextYAlignment =
		Enum.TextYAlignment.Top

	-- Chân khay: phí bên trái, nút bên phải. Thiếu tiền thì có thêm dòng số dư màu đỏ phía trên.
	local short = quote.cost - repair.money
	kit.text(detail, tr("cost"), 18, bottomButton - px(36) - 8, px(200), px(34), px(22), false, P.TextMutedDark)
	U.Money(
		detail,
		18 + px(200),
		bottomButton - px(36) - 8,
		553 - px(200),
		px(34),
		quote.cost,
		px(23),
		P.TextDark,
		RIGHT
	)
	if short > 0 then
		local line = pair(tr("have"), Text.number(repair.money), bottomButton - px(36) * 2 - 8, LOW)
		line.Name = "Short"
		off(tr("need", { n = Text.number(short) }))
		return
	end
	kit.button(detail, tr("do_cost", { n = Text.number(quote.cost) }), 250, bottomButton, 321, 58, function()
		fix(chosen)
	end, "green")
end

return RepairPane
