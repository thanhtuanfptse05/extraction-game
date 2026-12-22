--!strict
-- Bảng hành động dùng chung cho phím và cảm ứng (GĐ2.0, D-097).
local InputActions = require("../src/Shared/Util/InputActions")
local UIActions = require("../src/Shared/Contracts/UIActions")

return function(t)
	t.test("mỗi hành động có tên riêng và kiểu press hoặc hold", function()
		local seen = {}
		for _, def in UIActions.list do
			t.eq(seen[def.name], nil, def.name)
			seen[def.name] = true
			t.ok(def.kind == "press" or def.kind == "hold", def.name)
		end
	end)

	t.test("chưa ai làm thì gọi không có gì xảy ra", function()
		InputActions._reset()
		t.eq(InputActions.isAvailable("roll"), false)
		t.eq(InputActions.trigger("roll", "begin"), false)
	end)

	t.test("press chỉ nhận begin, có tham số", function()
		InputActions._reset()
		local got = {}
		InputActions.bind("quick_use", function(state, arg)
			table.insert(got, { state, arg })
		end)
		t.ok(InputActions.trigger("quick_use", "begin", 5))
		t.eq(InputActions.trigger("quick_use", "end"), false)
		t.eq(#got, 1)
		t.eq(got[1][2], 5)
	end)

	t.test("hold: begin rồi end, không nhận begin hai lần", function()
		InputActions._reset()
		local got = {}
		InputActions.bind("fire", function(state)
			table.insert(got, state)
		end)
		t.eq(InputActions.trigger("fire", "end"), false)
		t.ok(InputActions.trigger("fire", "begin"))
		t.eq(InputActions.trigger("fire", "begin"), false)
		t.ok(InputActions.isHolding("fire"))
		t.ok(InputActions.trigger("fire", "end"))
		t.eq(table.concat(got, ","), "begin,end")
	end)

	t.test("tắt khi đang giữ thì nhận end ngay, nút ẩn", function()
		InputActions._reset()
		local got = {}
		local changes = {}
		InputActions.onAvailableChanged(function(name, ok)
			table.insert(changes, `{name}={ok}`)
		end)
		InputActions.bind("sprint", function(state)
			table.insert(got, state)
		end)
		InputActions.trigger("sprint", "begin")
		InputActions.setAvailable("sprint", false)
		t.eq(table.concat(got, ","), "begin,end")
		t.eq(InputActions.trigger("sprint", "begin"), false)
		InputActions.setAvailable("sprint", true)
		t.ok(InputActions.trigger("sprint", "begin"))
		t.eq(table.concat(changes, ","), "sprint=true,sprint=false,sprint=true")
	end)

	t.test("hủy đăng ký khi đang giữ thì gửi end", function()
		InputActions._reset()
		local got = {}
		local unbind = InputActions.bind("aim", function(state)
			table.insert(got, state)
		end)
		InputActions.trigger("aim", "begin")
		unbind()
		t.eq(table.concat(got, ","), "begin,end")
		t.eq(InputActions.isAvailable("aim"), false)
	end)

	t.test("một hành động chỉ một bên làm; tên lạ báo lỗi", function()
		InputActions._reset()
		InputActions.bind("bag", function() end)
		t.ok(not pcall(InputActions.bind, "bag", function() end))
		t.ok(not pcall(InputActions.trigger, "jump", "begin"))
	end)
end
