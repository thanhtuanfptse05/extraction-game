--!strict
-- HUD dựng lại khi đổi kiểu máy (UI/HudSwap): bản mới nhận lại trạng thái gần nhất, không nhận lại báo ngắn.
local CallReplay = require("../src/Shared/Util/CallReplay")

local function fake(log: { string })
	return {
		gui = "gui",
		onClick = function(_fn: () -> ())
			table.insert(log, "onClick")
		end,
		update = function(value: number, extra: string?)
			table.insert(log, `update {value} {extra or "nil"}`)
		end,
		toast = function(key: string)
			table.insert(log, `toast {key}`)
		end,
		count = function(): number
			return 7
		end,
	}
end

return function(t)
	t.test("gọi qua proxy tới bản hiện tại, trả giá trị và trường thường", function()
		local log = {}
		local replay = CallReplay.new(fake(log), { "toast" })
		replay.proxy.update(1)
		t.eq(replay.proxy.count(), 7)
		t.eq(replay.proxy.gui, "gui")
		t.eq(log[1], "update 1 nil")
	end)

	t.test(
		"swap gọi lại lần gần nhất của mỗi hàm, theo thứ tự lần đầu, bỏ hàm transient",
		function()
			local first = {}
			local replay = CallReplay.new(fake(first), { "toast" })
			replay.proxy.onClick(function() end)
			replay.proxy.update(1)
			replay.proxy.toast("hello")
			replay.proxy.update(2, nil)
			replay.proxy.update(3, "x")
			local second = {}
			replay.swap(fake(second))
			t.eq(#second, 2, "toast không gọi lại")
			t.eq(second[1], "onClick")
			t.eq(second[2], "update 3 x")
		end
	)

	t.test("tham số nil ở giữa vẫn giữ đúng chỗ", function()
		local seen: { any } = {}
		local target = {
			set = function(a: any, b: any, c: any)
				seen = { a, b, c }
			end,
		}
		local replay = CallReplay.new(target)
		replay.proxy.set(1, nil, 3)
		seen = {}
		replay.swap(target)
		t.eq(seen[1], 1)
		t.eq(seen[2], nil)
		t.eq(seen[3], 3)
	end)

	t.test("sau swap, lời gọi mới đi tới bản mới", function()
		local first, second = {}, {}
		local replay = CallReplay.new(fake(first))
		replay.swap(fake(second))
		replay.proxy.update(9)
		t.eq(second[#second], "update 9 nil")
		t.eq(#first, 0)
	end)
end
