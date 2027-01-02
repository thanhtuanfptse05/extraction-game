--!strict
-- Nhãn và hệ số cộng dồn (docs/kien-truc.md nguyên lý 4, phiếu GĐ0.7 đợt 1).
local Modifiers = require("../src/Shared/Core/Modifiers")

local function near(t: any, actual: number, expected: number)
	t.ok(math.abs(actual - expected) < 1e-9, `nhận {actual}, cần {expected}`)
end

return function(t)
	t.test("không có hiệu ứng nào thì giá trị bằng gốc", function()
		local set = Modifiers.new()
		t.eq(Modifiers.value(set, "speed", 16), 16)
	end)

	t.test("công thức: (gốc + cộng thẳng) × (1 + tổng phần trăm) × tích hệ số nhân", function()
		near(t, Modifiers.compute(100, { add = 20, percent = 0.5, mul = 0.5 }), 90)
	end)

	t.test("phần trăm cộng dồn với nhau; hệ số nhân riêng thì nhân với nhau", function()
		local set = Modifiers.new()
		Modifiers.apply(set, { id = "a", mods = { { stat = "speed", kind = "percent", value = 0.3 } } })
		Modifiers.apply(set, { id = "b", mods = { { stat = "speed", kind = "percent", value = 0.3 } } })
		near(t, Modifiers.value(set, "speed", 10), 16)
		Modifiers.apply(set, { id = "c", mods = { { stat = "speed", kind = "mul", value = 0.8 } } })
		Modifiers.apply(set, { id = "d", mods = { { stat = "speed", kind = "mul", value = 0.8 } } })
		near(t, Modifiers.value(set, "speed", 10), 10 * 1.6 * 0.64)
	end)

	t.test("thứ tự gắn không đổi kết quả", function()
		local effects: { Modifiers.Effect } = {
			{ id = "armor", mods = { { stat = "speed", kind = "mul", value = 0.85 } } },
			{ id = "stim", mods = { { stat = "speed", kind = "percent", value = 0.2 } } },
			{ id = "boots", mods = { { stat = "speed", kind = "add", value = 2 } } },
			{ id = "wound", mods = { { stat = "speed", kind = "mul", value = 0.7 } } },
		}
		local forward = Modifiers.new()
		for index = 1, #effects do
			Modifiers.apply(forward, effects[index])
		end
		local backward = Modifiers.new()
		for index = #effects, 1, -1 do
			Modifiers.apply(backward, effects[index])
		end
		t.eq(Modifiers.value(forward, "speed", 16), Modifiers.value(backward, "speed", 16))
		near(t, Modifiers.value(forward, "speed", 16), (16 + 2) * 1.2 * 0.85 * 0.7)
	end)

	t.test("gắn rồi gỡ nhiều lần không để lại sai số tích lũy", function()
		local set = Modifiers.new()
		for _ = 1, 1000 do
			Modifiers.apply(set, { id = "stim", mods = { { stat = "speed", kind = "mul", value = 1.1 } } })
			Modifiers.remove(set, "stim")
		end
		t.eq(Modifiers.value(set, "speed", 16), 16)
	end)

	t.test("cùng id thì thay nhau, không chồng", function()
		local set = Modifiers.new()
		Modifiers.apply(set, { id = "stim", mods = { { stat = "speed", kind = "percent", value = 0.2 } } })
		Modifiers.apply(set, { id = "stim", mods = { { stat = "speed", kind = "percent", value = 0.2 } } })
		near(t, Modifiers.value(set, "speed", 10), 12)
	end)

	t.test("kẹp giá trị trong khoảng nhỏ nhất và lớn nhất", function()
		local set = Modifiers.new()
		Modifiers.apply(set, { id = "root", mods = { { stat = "speed", kind = "mul", value = 0 } } })
		t.eq(Modifiers.value(set, "speed", 16, 2, 30), 2)
		Modifiers.apply(set, { id = "root", mods = { { stat = "speed", kind = "mul", value = 10 } } })
		t.eq(Modifiers.value(set, "speed", 16, 2, 30), 30)
	end)

	t.test("một hiệu ứng sửa nhiều chỉ số; chỉ số khác không bị ảnh hưởng", function()
		local set = Modifiers.new()
		Modifiers.apply(set, {
			id = "heavy_armor",
			mods = {
				{ stat = "speed", kind = "mul", value = 0.9 },
				{ stat = "stamina_cost", kind = "percent", value = 0.25 },
			},
		})
		near(t, Modifiers.value(set, "speed", 10), 9)
		near(t, Modifiers.value(set, "stamina_cost", 8), 10)
		t.eq(Modifiers.value(set, "recoil", 3), 3)
	end)

	t.test("nhãn: nhiều hiệu ứng cùng mang một nhãn, gỡ hết mới mất nhãn", function()
		local set = Modifiers.new()
		Modifiers.apply(set, { id = "bleed_arm", tags = { "bleeding" } })
		Modifiers.apply(set, { id = "bleed_leg", tags = { "bleeding", "no_sprint" } })
		t.ok(Modifiers.hasTag(set, "bleeding"))
		t.ok(Modifiers.hasTag(set, "no_sprint"))
		Modifiers.remove(set, "bleed_leg")
		t.ok(Modifiers.hasTag(set, "bleeding"), "còn một vết chảy máu")
		t.ok(not Modifiers.hasTag(set, "no_sprint"))
		Modifiers.remove(set, "bleed_arm")
		t.ok(not Modifiers.hasTag(set, "bleeding"))
	end)

	t.test("danh sách nhãn không trùng và xếp theo tên", function()
		local set = Modifiers.new()
		Modifiers.apply(set, { id = "a", tags = { "stun", "bleeding" } })
		Modifiers.apply(set, { id = "b", tags = { "bleeding", "pain" } })
		t.eq(table.concat(Modifiers.tags(set), ","), "bleeding,pain,stun")
	end)

	t.test("hết hạn: gỡ đúng hiệu ứng tới giờ, giữ hiệu ứng không có hạn", function()
		local set = Modifiers.new()
		Modifiers.apply(
			set,
			{ id = "stim", expiresAt = 30, mods = { { stat = "speed", kind = "percent", value = 0.2 } } }
		)
		Modifiers.apply(set, { id = "stun", expiresAt = 5, tags = { "stun" } })
		Modifiers.apply(set, { id = "fracture", tags = { "fracture" } })
		t.eq(#Modifiers.expire(set, 4.9), 0)
		t.eq(table.concat(Modifiers.expire(set, 5), ","), "stun")
		t.ok(not Modifiers.hasTag(set, "stun"))
		t.eq(table.concat(Modifiers.expire(set, 100), ","), "stim")
		t.ok(Modifiers.has(set, "fracture"), "gãy xương không tự hết")
		t.eq(Modifiers.value(set, "speed", 10), 10)
	end)

	t.test("gỡ hiệu ứng không có trả về false", function()
		local set = Modifiers.new()
		t.eq(Modifiers.remove(set, "none"), false)
		Modifiers.apply(set, { id = "x" })
		t.eq(Modifiers.remove(set, "x"), true)
	end)

	t.test(
		"chuỗi hệ số nhân của tốc độ chạy hiện nay ra cùng số khi tính bằng công thức chung",
		function()
			-- MovementController đang tính: gốc × bậc cân nặng × trạng thái × súng × cúi. Cả bốn là hệ số nhân riêng.
			local base, weight, status, gun, crouch = 16, 0.85, 0.7, 0.92, 0.5
			local set = Modifiers.new()
			Modifiers.apply(
				set,
				{ id = "weight_tier", mods = { { stat = "walk_speed", kind = "mul", value = weight } } }
			)
			Modifiers.apply(set, { id = "status", mods = { { stat = "walk_speed", kind = "mul", value = status } } })
			Modifiers.apply(set, { id = "gun", mods = { { stat = "walk_speed", kind = "mul", value = gun } } })
			Modifiers.apply(set, { id = "crouch", mods = { { stat = "walk_speed", kind = "mul", value = crouch } } })
			near(t, Modifiers.value(set, "walk_speed", base), base * weight * status * gun * crouch)
		end
	)
end
