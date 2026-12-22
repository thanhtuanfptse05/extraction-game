--!strict
-- Ô gợi ý phím Enter, Esc, Tab trống khi chạy thử GĐ2 (22/12): GetStringForKeyCode trả chuỗi rỗng với phím không
-- gõ ra chữ. KeyName cho khóa chuỗi tên phím trong trường hợp đó.
local KeyName = require("../src/Shared/Util/KeyName")
local Strings = require("../src/Shared/Localization/Strings")

return function(t)
	t.test("phím không gõ ra chữ có khóa chuỗi tên phím", function()
		t.eq(KeyName.key("Return", ""), "key.enter")
		t.eq(KeyName.key("KeypadEnter", ""), "key.enter")
		t.eq(KeyName.key("Escape", ""), "key.escape")
		t.eq(KeyName.key("Tab", ""), "key.tab")
	end)

	t.test("phím gõ ra chữ dùng chữ đó", function()
		t.eq(KeyName.key("F", "F"), nil)
		t.eq(KeyName.key("Return", "↵"), nil)
	end)

	t.test("mọi khóa key.* đều có trong bảng chuỗi", function()
		for _, name in { "Return", "Escape", "Tab", "Space", "Backspace", "LeftShift", "LeftControl" } do
			local key = KeyName.key(name, "") :: string
			t.eq((Strings :: any)[key] ~= nil, true, key)
		end
	end)
end
