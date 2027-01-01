--!strict
-- Thẻ Sửa của Bàn trang bị: sửa giáp và mũ bằng tiền (D-156).
-- Bản vẽ đã duyệt: docs/design/GD4/GD4-nang-phong-sua-giap-ban-ve.png, khung 2, 4 và 6.
-- Dữ liệu là `view.repair` của CraftView: { money, rows = BenchRepair.rows(...) }. Tệp này chỉ vẽ vào màn
-- CraftScreen (cùng khung 1190 x 770) và gọi lại khi người chơi chọn món hoặc bấm Sửa.
local Shared = game:GetService("ReplicatedStorage").Shared
local BenchRepair = require(Shared.Util.BenchRepair)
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
	item: (Instance, string, number, number, number) -> any,
}

local WORN = Color3.fromHex("E3A32B")
local LOW = Color3.fromHex("D94848")
local LOST = Color3.fromHex("5A606B")
local RIGHT = Enum.TextXAlignment.Right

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

local function listRow(kit: Kit, parent: Instance, row: BenchRepair.Row, y: number, chosen: boolean, pick: () -> ())
	local card = U.Card(parent, 4, y, 476, 92)
	if chosen then
		local rim = card:FindFirstChildOfClass("UIStroke")
		if rim then
			rim.Color = P.AccentSelect
			rim.Thickness = 3
		end
	end
	kit.item(card, row.id, 10, 10, 70)
	kit.text(card, Text.get(Items.byId[row.id].nameKey), 92, 6, 372, 30, 21)
	U.ProgressBar(
		card,
		"Durability",
		92,
		43,
		268,
		14,
		fraction(row.durability, row.maxDurability),
		if row.broken then LOW else WORN
	)
	kit.text(card, `{Text.number(row.durability)} / {Text.number(row.maxDurability)}`, 366, 36, 100, 28, 19).TextXAlignment =
		RIGHT
	kit.text(card, tr(if row.from == "equip" then "worn" else "pack"), 92, 62, 372, 24, 17, false, P.TextMutedDark)
	local click = Instance.new("TextButton")
	click.Name = "Pick"
	click.Text = ""
	click.BackgroundTransparency = 1
	click.Size = UDim2.fromOffset(476, 92)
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

local function pair(kit: Kit, parent: Instance, title: string, value: string, y: number, w: number, color: Color3?)
	kit.text(parent, title, 18, y, 230, 30, 21, false, P.TextMutedDark)
	kit.text(parent, value, 250, y, w - 268, 30, 21, false, color).TextXAlignment = RIGHT
end

-- Vẽ thẻ Sửa: số dư lên `header` (thanh tiêu đề), hai khay và nút vào `content`. Trả về dòng nhắc cho chân màn ("" khi không có).
function RepairPane.render(
	kit: Kit,
	header: Instance,
	content: Instance,
	repair: Repair,
	picked: string?,
	pick: (string) -> (),
	fix: (BenchRepair.Row) -> ()
): string
	-- Số dư trên thanh tiêu đề, cạnh nút đóng.
	local wallet = U.HeaderPill(header, "Wallet", 842, 28, 256, 44)
	U.Label(wallet, 12, 0, 100, 44, tr("have"), 19, P.TextMutedLight).TextXAlignment = Enum.TextXAlignment.Left
	U.Money(wallet, 112, 0, 132, 44, repair.money, 21, P.TextLight, RIGHT)

	local height = 568
	local list = kit.box(content, 28, 93, 525, height)
	local detail = kit.box(content, 573, 93, 589, height)
	kit.text(list, tr("list"), 17, 6, 489, 40, 26, true)
	if #repair.rows == 0 then
		local head = kit.text(list, tr("none"), 20, math.floor(height / 2) - 50, 485, 40, 26, true)
		head.TextXAlignment = Enum.TextXAlignment.Center
		local note =
			kit.text(list, tr("none_note"), 50, math.floor(height / 2) - 6, 425, 60, 19, false, P.TextMutedDark)
		note.TextXAlignment = Enum.TextXAlignment.Center
		return ""
	end
	local chosen: BenchRepair.Row = repair.rows[1]
	for _, row in repair.rows do
		if RepairPane.keyOf(row) == picked then
			chosen = row
		end
	end
	local scroller = kit.scroll(list, 12, 52, 500, height - 64)
	scroller.Name = "RepairRows"
	scroller.CanvasSize = UDim2.fromOffset(0, #repair.rows * 102 + 4)
	for i, row in repair.rows do
		listRow(kit, scroller, row, (i - 1) * 102 + 4, row == chosen, function()
			pick(RepairPane.keyOf(row))
		end)
	end

	kit.item(detail, chosen.id, 18, 13, 76)
	kit.text(detail, Text.get(Items.byId[chosen.id].nameKey), 110, 11, 456, 76, 30, true)
	local quote = chosen.quote
	if quote == nil then
		pair(kit, detail, tr("max"), Text.number(chosen.maxDurability), 104, 589)
		kit.text(detail, tr("spent"), 18, 146, 553, 34, 21, false, LOW)
		kit.button(content, tr("do"), 890, 689, 272, 54, function() end, "disabled")
		return tr("spent")
	end
	pair(
		kit,
		detail,
		tr("durability"),
		tr("change", { from = Text.number(chosen.durability), to = Text.number(quote.durability) }),
		104,
		589
	)
	resultBar(detail, chosen, quote, 18, 140, 553)
	pair(
		kit,
		detail,
		tr("max"),
		tr("change", {
			from = Text.number(chosen.maxDurability),
			to = tr("loss", { to = Text.number(quote.maxDurability), n = Text.number(quote.maxLoss) }),
		}),
		172,
		589,
		LOW
	)
	local y = 212
	if chosen.broken then
		kit.text(detail, tr("broken"), 18, y, 553, 30, 19, false, LOW)
		y += 36
	end
	kit.text(detail, tr("hint"), 18, y, 553, 56, 18, false, P.TextMutedDark).TextYAlignment = Enum.TextYAlignment.Top
	kit.text(detail, tr("cost"), 18, height - 52, 200, 36, 22, false, P.TextMutedDark)
	U.Money(detail, 220, height - 52, 180, 36, quote.cost, 24, P.TextDark, Enum.TextXAlignment.Left)

	local short = quote.cost - repair.money
	if short > 0 then
		kit.button(content, tr("need", { n = Text.number(short) }), 820, 689, 342, 54, function() end, "disabled")
		return Text.get("room.bench_repair_no_money", { cost = Text.number(quote.cost) })
	end
	kit.button(content, tr("do_cost", { n = Text.number(quote.cost) }), 890, 689, 272, 54, function()
		fix(chosen)
	end, "green")
	return ""
end

return RepairPane
