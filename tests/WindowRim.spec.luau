--!strict
local Rim = require("../src/Client/UI/WindowRim")
return function(t)
	t.test("CX-065: độ dày khớp vai trái, phải và cạnh đứng", function()
		for _, inset in { true, false } do
			for y = 0, 5 do
				local left = Rim.sample(0.5, y, 190, inset)
				t.eq(left, y)
				if inset then
					local right = Rim.sample(189.5, y, 190, true)
					t.eq(right, y)
				end
			end
		end
	end)
	t.test("CX-064: rãnh giữa cân hai vai, rãnh góc chạm đúng cạnh phải", function()
		for _, width in { 300, 320, 350, 375, 435, 514, 649, 650, 860, 1080 } do
			local inset, x, w = Rim.layout(width)
			t.eq(inset, width >= 650)
			if inset then
				t.eq(math.abs(width - w - 2 * x) <= 1, true)
			else
				t.eq(x + w, width)
			end
			local count = 0
			local gold = false
			for i = 0, w - 1 do
				local _, cut, stripe = Rim.sample(i + 0.5, 10.5, w, inset)
				local painted = cut <= 0 and stripe <= 0
				if painted and not gold then
					count += 1
				end
				gold = painted
			end
			t.eq(count, if inset then 5 else 7)
		end
	end)
	t.test("CX-064: cạnh vát 45 độ, không có bậc dựng lên ở góc ngoài", function()
		for i = 1, 12 do
			local _, cut = Rim.sample(190 - i, 17 - i, 190, false)
			t.eq(cut, 0)
			local l = Rim.sample(i + 4, i, 320, true)
			local r = Rim.sample(316 - i, i, 320, true)
			t.eq(l, 0)
			t.eq(r, 0)
		end
		local shell, sky = Rim.sample(188, 8, 190, false)
		t.eq(sky > 0, true)
		t.eq(shell < 0, true)
		local _, solid = Rim.sample(189, 21, 190, false)
		t.eq(solid < 0, true)
	end)
end
