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

	t.test("Approved tactical inventory palette", function()
		t.eq(Tokens.combo, "Tactical")
		t.eq(Tokens.color.frameTop, "#F2EFE7")
		t.eq(Tokens.color.frameBottom, "#F2EFE7")
		t.eq(Tokens.color.frameText, "#161920")
		t.eq(Tokens.color.frameTextDim, "#5C6270")
		t.eq(Tokens.color.cell, "#FFFFFF")
		t.eq(Tokens.color.cellEmpty, "#CCC8BC")
		t.eq(Tokens.color.outline, "#161A22")
		t.eq(Tokens.color.accent, "#F05D23")
	end)
	t.test("Flat button labels use the approved semantic colors", function()
		for kind, colors in
			{
				primary = { "#2F8A56", "#F5F5F0" },
				secondary = { "#F4B92A", "#161920" },
				danger = { "#C93737", "#F5F5F0" },
				neutral = { "#FAF9F6", "#161920" },
			}
		do
			local face = Style.button(kind, "idle")
			t.eq(face.text, colors[2])
			t.eq(face.bottom, colors[1])
			t.eq(face.outlined, false)
		end
		t.eq(Tokens.buttonDisabled.top, "#DFDCD2")
		t.eq(Tokens.buttonDisabled.text, "#5C6270")
	end)
	t.test("Status bar colors remain distinct", function()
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
		t.eq(size.stroke, 2)
		t.eq(size.panelCorner, 9)
		t.eq(size.panelPadding, px(panel, "padding"), "đệm bảng")
		t.eq(size.panelLip, tonumber(string.match(panel, "box%-shadow:0 (%d+)px")), "gờ bảng")
		local button = rule(source, "%.btn")
		t.eq(size.buttonHeight, px(button, "height"), "cao nút")
		t.eq(size.buttonCorner, 7)
		t.eq(size.buttonPaddingX, tonumber(string.match(button, "padding:0 (%d+)px")), "đệm nút")
		t.eq(size.buttonLip, tonumber(string.match(button, "box%-shadow:0 (%d+)px")), "gờ nút")
		t.eq(Tokens.text.button.size, tonumber(string.match(button, "font:%d+ (%d+)px")), "chữ nút")
		local cell = rule(source, "%.cell")
		t.eq(size.cell, px(cell, "width"), "cỡ ô")
		t.eq(size.cellCorner, 6)
		t.eq(size.stroke, 2)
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
