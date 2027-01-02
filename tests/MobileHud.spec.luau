--!strict
local M = require("../src/Shared/Systems/MobileHud")
local Settings = require("../src/Shared/Systems/Settings")
return function(t)
	t.test("HUD 19 nút và hai vòng nằm trong vùng an toàn", function()
		for _, d in
			{
				{ 550, 250 },
				{ 563, 272 },
				{ 593, 266 },
				{ 667, 339 },
				{ 750, 325 },
				{ 812, 348 },
				{ 844, 390 },
				{
					932,
					430,
				},
				{
					1024,
					720,
				},
			}
		do
			local w, h = d[1], d[2]
			local b = M.board(w, h)
			local n = 0
			for k, a in b.defaults do
				n += 1
				local reason = M.blocked(b, b.defaults, k, a)
				t.ok(not reason, tostring(w) .. " " .. k .. " " .. tostring(reason))
				local p = M.box(b, k, a)
				t.ok(p.w >= 44 and p.h >= 44)
				local x, y, r = M.wheel(b, a)
				t.ok(x - r >= 0 and x + r <= w and y - r >= 0 and y + r <= h and math.abs(x - w / 2) >= r + 32)
			end
			t.eq(n, 19)
		end
	end)
	t.test("Vòng mặc định không che số HP khi chọn đồ trên màn nhỏ", function()
		for _, w in { 550, 563, 666, 685, 749, 790 } do
			local b = M.board(w, 280)
			local hp = b.reserved.hp
			for _, k in { "reload", "quick" } do
				local x, _, r = M.wheel(b, b.defaults[k])
				t.ok(x - r >= hp.x + hp.w / 2 + 4, tostring(w) .. " " .. k)
			end
		end
	end)
	t.test("Vòng 1–7 ô, thứ tự, hủy giữa và ngoài", function()
		for n = 1, 7 do
			for i = 1, n do
				local angle = (i - 1) * math.pi * 2 / n
				t.eq(M.sector(64 * math.sin(angle), -64 * math.cos(angle), 92, n), i)
			end
			t.eq(M.sector(0, 0, 92, n), nil)
			t.eq(M.sector(0, 93, 92, n), nil)
		end
	end)
	t.test(
		"Mẫu lưu từ trước khi có nút kỹ năng vẫn giữ, nút mới tự tìm chỗ trống",
		function()
			for _, size in { { 550, 250 }, { 610, 280 }, { 750, 325 }, { 1024, 720 } } do
				local b = M.board(size[1], size[2])
				local old = table.clone(b.defaults)
				old.skills = nil
				old.fire = table.clone(old.fire)
				old.fire.fade = 20
				local clean = M.clean({ { w = b.w, h = b.h, buttons = old } })
				t.eq(#clean, 1)
				t.eq(clean[1].buttons.fire.fade, 20)
				t.eq(clean[1].buttons.skills.x, b.defaults.skills.x)
				-- Người chơi đã dời nút lăn vào đúng chỗ đó.
				old.roll = { x = b.defaults.skills.x, y = b.defaults.skills.y, size = 80, fade = 0 }
				local moved = M.clean({ { w = b.w, h = b.h, buttons = old } })
				t.eq(#moved, 1)
				local state = moved[1].buttons
				t.eq(state.roll.x, b.defaults.skills.x)
				t.eq(M.blocked(b, state, "skills", state.skills), nil)
				-- Thiếu một nút có từ đầu thì vẫn là mẫu hỏng.
				old.fire = nil
				t.eq(#M.clean({ { w = b.w, h = b.h, buttons = old } }), 0)
			end
		end
	)
	t.test("Settings giữ mẫu riêng và loại dữ liệu lỗi", function()
		local b = M.board(750, 325)
		local state = table.clone(b.defaults)
		state.fire = { x = 480, y = 106, fade = 37, size = 110 }
		t.eq(M.blocked(b, state, "fire", state.fire), nil)
		local raw = M.save(b, {}, state)
		local clean = Settings.sanitize({ hud = raw })
		t.eq(M.saved(b, clean.hud).fire.fade, 37)
		t.eq(M.saved(M.board(751, 325), clean.hud).fire.fade, 0)
		for _, a in
			{
				b.defaults.aim,
				{ x = 1, y = 1, size = 100, fade = 0 },
				{ x = 375, y = 150, size = 100, fade = 0 },
				{ x = 480, y = 106, size = 110, fade = 0 / 0 },
				{ x = 480, y = 106, size = 500, fade = 0 },
			}
		do
			state.fire = a
			t.eq(#M.clean(raw), 0)
		end
	end)
end
