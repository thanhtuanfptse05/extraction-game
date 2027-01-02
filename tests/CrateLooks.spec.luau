--!strict
-- Bảng mẫu hòm loot (Config/CrateLooks, sinh từ tools/models/hom): đủ mẫu cho bảy cấp, số liệu dùng được trong game.

local CrateLooks = require("../src/Shared/Config/CrateLooks")

return function(t: any)
	t.test("mẫu hòm: mỗi cấp 1 đến 7 có ba mẫu", function()
		local count: { [number]: number } = {}
		for _, look in CrateLooks do
			count[look.tier] = (count[look.tier] or 0) + 1
		end
		for tier = 1, 7 do
			t.eq(count[tier], 3)
		end
	end)

	t.test("mẫu hòm: đáy chạm sàn, cỡ hợp lý, có phần mở ra được", function()
		for name, look in CrateLooks do
			t.ok(math.abs(look.center[2] - look.size[2] / 2) < 0.05, `{name}: đáy không ở mặt sàn`)
			for i = 1, 3 do
				t.ok(look.size[i] > 1 and look.size[i] < 6, `{name}: cỡ {look.size[i]}`)
			end
			local moves = 0
			for part, lid in look.lids do
				t.eq(#lid.pivot, 3)
				t.ok(
					string.find(part, "_") == nil,
					`{name}: tên phần {part} có gạch dưới thì Shared/Core/CrateLook tách sai`
				)
				local axis = lid.axis
				if axis then
					t.ok(math.abs(axis[1] ^ 2 + axis[2] ^ 2 + axis[3] ^ 2 - 1) < 0.01, `{name}: trục của {part}`)
				end
				if lid.slide or (axis and lid.angle ~= 0) then
					moves += 1
				end
			end
			t.ok(moves > 0, `{name}: không có nắp mở`)
		end
	end)
end
