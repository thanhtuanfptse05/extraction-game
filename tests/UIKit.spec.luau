--!strict
-- Bộ khung UI mẫu C (phiếu GĐ0.6): bảng số khớp nguồn bản vẽ đã duyệt, trạng thái nút và ô,
-- chỗ bấm đủ lớn cho ngón tay.
local fs = require("@lune/fs")

local Style = require("../src/Client/UI/Kit/Style")
local Tokens = require("../src/Client/UI/Kit/Tokens")

local SHEET = "docs/design/ui-kit/mau-C-nguon.html"
local TIER_SOURCE = "docs/design/GD1/nguon/lib.js"

local function upper(value: string): string
	return string.upper(value)
end

-- Màu của một lựa chọn trong nguồn bản vẽ, ví dụ K("K12",...,"#fff6d6","#f6e3a6",LT).
-- Lấy từ mã đó tới hết dòng; màu đầu tiên là của mã đó (một dòng có thể có nhiều mã).
local function option(source: string, part: string, code: string): { string }
	local line = string.match(source, part .. '%("' .. code .. '",[^\n]*')
	assert(line, `không thấy {code} trong {SHEET}`)
	local colors = {}
	for color in string.gmatch(line, '"(#%x%x%x%x%x%x)"') do
		table.insert(colors, upper(color))
	end
	return colors
end

-- Một luật CSS của bản vẽ, ví dụ ".btn{...}".
local function rule(source: string, selector: string): string
	local body = string.match(source, "\n" .. selector .. "{([^}]*)}")
	assert(body, `không thấy luật {selector} trong {SHEET}`)
	return body
end

local function px(body: string, property: string): number
	local value = string.match(body, property .. ":(%d+)px")
	assert(value, `không thấy {property} trong luật CSS`)
	return tonumber(value) :: number
end

return function(t)
	local source = fs.readFile(SHEET)

	t.test("tổ hợp màu trong code là tổ hợp đang chọn trong nguồn bản vẽ", function()
		local k, o, v, n, x = string.match(source, 'let state={K:"(%w+)",O:"(%w+)",V:"(%w+)",N:"(%w+)",X:"(%w+)"}')
		t.ok(k, "nguồn bản vẽ phải có dòng let state={...}")
		t.eq(`{k} · {o} · {v} · {n} · {x}`, Tokens.combo)
	end)

	t.test("màu khung, ô, viền, màu nhấn, nút khớp các mã đã chốt", function()
		local frame = option(source, "K", "K12")
		t.eq(Tokens.color.frameTop, frame[1], "khung trên")
		t.eq(Tokens.color.frameBottom, frame[2], "khung dưới")
		local light = string.match(source, 'const LT={tx:"(#%x+)",dim:"(#%x+)"')
		t.eq(Tokens.color.frameText, upper(light :: string), "chữ trong khung sáng")
		local cell = option(source, "O", "O20")
		t.eq(Tokens.color.cell, cell[1], "ô đồ")
		t.eq(Tokens.color.cell, cell[2], "ô đồ phẳng")
		t.eq(Tokens.color.outline, option(source, "V", "V12")[1], "viền")
		t.eq(Tokens.color.accent, option(source, "N", "N6")[1], "màu nhấn")
		local buttons = option(source, "X", "X1")
		t.eq(Tokens.button.primary.top, buttons[1])
		t.eq(Tokens.button.primary.bottom, buttons[2])
		t.eq(Tokens.button.secondary.top, buttons[3])
		t.eq(Tokens.button.secondary.bottom, buttons[4])
	end)

	t.test("nút nguy hiểm, trung tính, bị khóa và màu thanh khớp bản vẽ", function()
		local danger = rule(source, "%.dan")
		t.ok(string.find(string.upper(danger), Tokens.button.danger.top, 1, true), "nút nguy hiểm trên")
		t.ok(string.find(string.upper(danger), Tokens.button.danger.bottom, 1, true), "nút nguy hiểm dưới")
		local neutral = string.upper(rule(source, "%.neu"))
		t.ok(string.find(neutral, Tokens.button.neutral.top, 1, true), "nút trung tính trên")
		t.ok(string.find(neutral, Tokens.button.neutral.bottom, 1, true), "nút trung tính dưới")
		local disabled = string.upper(rule(source, "%.dis"))
		t.ok(string.find(disabled, Tokens.buttonDisabled.top, 1, true), "nút bị khóa")
		t.ok(string.find(disabled, Tokens.buttonDisabled.text, 1, true), "chữ nút bị khóa")
		local bars = {
			{ Tokens.bar.health, "hp" },
			{ Tokens.bar.stamina, "st" },
			{ Tokens.bar.hunger, "hu" },
			{ Tokens.bar.thirst, "th" },
		}
		for _, pair in bars do
			local color = string.match(source, "%-%-" .. pair[2] .. ":(#%x+)")
			t.eq(pair[1], upper(color :: string), `thanh {pair[2]}`)
		end
	end)

	t.test("cỡ bảng, nút, ô, thanh khớp CSS của bản vẽ", function()
		local size = Tokens.size
		local panel = rule(source, "%.panel")
		t.eq(size.stroke, px(panel, "border"), "viền bảng")
		t.eq(size.panelCorner, px(panel, "border%-radius"), "bo bảng")
		t.eq(size.panelPadding, px(panel, "padding"), "đệm bảng")
		t.eq(size.panelLip, tonumber(string.match(panel, "box%-shadow:0 (%d+)px")), "gờ bảng")
		local button = rule(source, "%.btn")
		t.eq(size.buttonHeight, px(button, "height"), "cao nút")
		t.eq(size.buttonCorner, px(button, "border%-radius"), "bo nút")
		t.eq(size.buttonPaddingX, tonumber(string.match(button, "padding:0 (%d+)px")), "đệm nút")
		t.eq(size.buttonLip, tonumber(string.match(button, "box%-shadow:0 (%d+)px")), "gờ nút")
		t.eq(Tokens.text.button.size, tonumber(string.match(button, "font:%d+ (%d+)px")), "chữ nút")
		local cell = rule(source, "%.cell")
		t.eq(size.cell, px(cell, "width"), "cỡ ô")
		t.eq(size.cellCorner, px(cell, "border%-radius"), "bo ô")
		t.eq(size.stroke, px(cell, "border"), "viền ô")
		t.eq(size.cellSelectedStroke, px(rule(source, "%.cell%.sel"), "outline"), "viền ô đang chọn")
		local bar = rule(source, "%.bar")
		t.eq(size.barHeight, px(bar, "height"), "cao thanh")
		t.eq(size.barCorner, px(bar, "border%-radius"), "bo thanh")
	end)

	t.test("loại nút nào cũng đủ 4 trạng thái; bị khóa giống nhau ở mọi loại", function()
		for _, variant in Tokens.buttonVariants do
			for _, state in Style.buttonStates do
				local look = Style.button(variant, state)
				t.ok(string.match(look.top, "^#%x%x%x%x%x%x$"), `{variant} {state}`)
			end
			local disabled = Style.button(variant, "disabled")
			t.eq(disabled.top, Tokens.buttonDisabled.top)
			t.eq(disabled.text, Tokens.buttonDisabled.text)
			t.eq(disabled.outlined, false)
		end
	end)

	t.test("rê chuột sáng hơn; đang nhấn lún đúng bằng gờ và giấu gờ", function()
		local idle = Style.button("primary", "idle")
		local hover = Style.button("primary", "hover")
		local press = Style.button("primary", "press")
		local ir = Style.hexToRgb(idle.bottom)
		local hr = Style.hexToRgb(hover.bottom)
		t.ok(hr > ir, "nút rê chuột phải sáng hơn")
		t.eq(idle.sink, 0)
		t.eq(idle.lipVisible, true)
		t.eq(press.sink, Tokens.size.buttonLip)
		t.eq(press.lipVisible, false)
	end)

	t.test("brighten nhân từng kênh và chặn ở 255", function()
		t.eq(Style.brighten("#4A5060", 1.12), "#535A6C")
		t.eq(Style.brighten("#FFFFFF", 1.15), "#FFFFFF")
		t.eq(Style.brighten("#E0E0E0", 1.15), "#FFFFFF")
		t.eq(Style.rgbToHex(Style.hexToRgb("#3FC23F")), "#3FC23F")
	end)

	t.test("ô đồ: trống, có đồ, đang chọn, bị khóa", function()
		local empty = Style.cell({ filled = false, hovered = false, selected = false, locked = false })
		t.eq(empty.background, Tokens.color.cellEmpty)
		t.eq(empty.backgroundTransparency, Tokens.color.cellEmptyTransparency)
		t.eq(empty.label, Tokens.color.frameTextDim)
		local filled = Style.cell({ filled = true, hovered = false, selected = true, locked = false })
		t.eq(filled.background, Tokens.color.cell)
		t.eq(filled.backgroundTransparency, 0)
		t.eq(filled.selected, true)
		t.eq(filled.transparency, 0)
		local locked = Style.cell({ filled = false, hovered = true, selected = false, locked = true })
		t.eq(locked.background, Tokens.color.cell, "ô bị khóa giữ nền trắng như bản vẽ")
		t.eq(locked.transparency, 0.5)
		t.eq(locked.showLock, true)
		t.eq(locked.stroke, Tokens.color.outline, "ô bị khóa không sáng lên khi rê chuột")
		local hovered = Style.cell({ filled = true, hovered = true, selected = false, locked = false })
		t.eq(hovered.stroke, Style.brighten(Tokens.color.outline, Tokens.motion.cellHoverBrightness))
		t.eq(Style.fade(0, 0.5), 0.5)
		t.eq(Style.fade(0.7, 0.5), 0.85)
	end)

	t.test("chỗ bấm từ 44 trở lên, trên máy cảm ứng không bị thu nhỏ dưới 1", function()
		local size = Tokens.size
		t.ok(size.buttonHeight >= size.touchMin, "nút")
		t.ok(size.cell >= size.touchMin, "ô")
		t.ok(size.cellQuick >= size.touchMin, "ô dùng nhanh")
		t.eq(Style.buttonWidth(0, nil, nil), size.touchMin, "nút chữ rỗng vẫn rộng 44")
		t.eq(Style.buttonWidth(40, nil, nil), 2 * (size.stroke + size.buttonPaddingX) + 40)
		t.eq(Style.buttonWidth(40, 20, nil), 2 * (size.stroke + size.buttonPaddingX) + 40 + size.buttonGap + 20)
		t.eq(Style.buttonWidth(40, nil, 118), 118)
		for _, height in { 320, 390, 600, 900, 1440 } do
			t.ok(Style.scaleFor(height, true) >= 1, `màn cao {height} trên cảm ứng`)
		end
		t.eq(Style.scaleFor(360, false), Tokens.scale.min)
		t.eq(Style.scaleFor(900, false), 1)
		t.eq(Style.scaleFor(2160, false), Tokens.scale.max)
	end)

	t.test("cỡ chữ Roblox theo cỡ chữ bản vẽ và chiều cao dòng của Kanit", function()
		t.eq(Style.textSize(18), 27)
		t.eq(Style.textSize(12), 18)
		for name, style in Tokens.text do
			t.ok(style.weight >= 500 and style.weight <= 800, `độ đậm {name}`)
		end
	end)

	-- Bug Studio 19/12: tên món chồng lên số chồng và chữ góc ("Sample ri120", "Backpack" đè tên).
	t.test("tên món trong ô không chồng lên chữ góc và số chồng", function()
		local size = Tokens.size
		local cornerBaseline = size.stroke
			+ size.cellCornerY
			+ Style.textSize(Tokens.text.tiny.size) * Tokens.font.baseline
		local countLine = Style.textSize(Tokens.text.count.size)
		local countDigitTop = size.stroke + size.cellCountY + countLine * (1 - Tokens.font.digitTop) + size.textOutline
		for _, height in { size.cell, size.cellQuick } do
			for _, corner in { false, true } do
				for _, count in { false, true } do
					local box = Style.cellNameBox(height, corner, count)
					local label = `ô {height}, góc {corner}, số {count}`
					if corner then
						t.ok(box.top > cornerBaseline, `{label}: tên dưới chữ góc`)
					end
					if count then
						t.ok(box.bottom > countDigitTop, `{label}: tên trên số chồng`)
					end
					t.ok(box.top >= box.side and box.bottom >= box.side, `{label}: không sát viền`)
				end
			end
		end
		t.eq(Style.cellNameBox(size.cell, false, true).visible, true, "ô balo có số chồng vẫn hiện tên")
		t.eq(Style.cellNameBox(size.cell, true, false).visible, true, "ô trang bị có nhãn ô vẫn hiện tên")
		t.eq(Style.cellNameBox(size.cellQuick, true, true).visible, false, "ô dùng nhanh quá chật thì ẩn tên")
		-- Bug Studio 19/12 lần 2: TextScaled chỉ giữ dòng đầu ("Sample" thay vì "Sample backpack").
		-- Lần 3: cỡ theo chỗ trống làm cỡ chữ không đều giữa các ô. Hai dòng phải vừa, cùng một cỡ.
		local sizes: { [number]: boolean } = {}
		for _, case in { { size.cell, false, true }, { size.cell, true, false }, { size.cell, false, false } } do
			local box = Style.cellNameBox(case[1], case[2], case[3])
			local free = case[1] - box.top - box.bottom
			t.ok(box.textSize * 2 <= free, `ô {case[1]}: hai dòng cỡ {box.textSize} vừa {free} px`)
			sizes[box.textSize] = true
		end
		local distinct = 0
		for _ in sizes do
			distinct += 1
		end
		t.eq(distinct, 1, "mọi ô cùng một cỡ tên")
	end)

	t.test("bộ màu 7 bậc là bộ Tuán chọn trong nguồn bản vẽ GĐ1.6", function()
		local drawing = fs.readFile(TIER_SOURCE)
		local function colors(pattern: string, what: string): { string }
			local line = string.match(drawing, pattern)
			assert(line, `không thấy {what} trong {TIER_SOURCE}`)
			local out = {}
			for color in string.gmatch(line, '"(#%x%x%x%x%x%x)"') do
				table.insert(out, upper(color))
			end
			return out
		end
		local rainbow = colors("const RAINBOW = %[[^\n]*", "RAINBOW")
		local chosen = colors("TIERSETS%.T7 = {[^\n]*\n[^\n]*", "TIERSETS.T7")
		t.eq(#chosen, 6, "bản vẽ có 6 màu đơn cho bậc 1..6")
		t.eq(Tokens.tierCount, 7)
		for i = 1, 6 do
			t.eq(Style.tierColors(i)[1], chosen[i], `bậc {i}`)
			t.eq(#Style.tierColors(i), 1, `bậc {i} một màu`)
		end
		local seven = Style.tierColors(7)
		t.eq(#seven, #rainbow, "bậc 7 đủ mốc cầu vồng")
		for i, color in rainbow do
			t.eq(seven[i], color, `mốc cầu vồng {i}`)
		end
		t.ok(not pcall(Style.tierColors, 0), "bậc 0 bị từ chối")
		t.ok(not pcall(Style.tierColors, 8), "bậc 8 bị từ chối")
		t.ok(not pcall(Style.tierColors, 2.5), "bậc lẻ bị từ chối")
	end)
end
