--!strict
-- Tên phím hiện trong ô gợi ý phím. UserInputService:GetStringForKeyCode trả chữ mà phím gõ ra theo bàn phím của
-- người chơi, nên phím không gõ ra chữ (Enter, Esc, Tab...) cho chuỗi rỗng và ô gợi ý bị trống (chạy thử GĐ2
-- ngày 22/12). Những phím đó lấy tên qua khóa chuỗi `key.*`. Logic thuần, test bằng Lune; client dùng UI/KeyLabel.

local KeyName = {}

-- Tên Enum.KeyCode -> khóa chuỗi. Chỉ thêm phím game có dùng làm gợi ý.
local SPECIAL: { [string]: string } = {
	Return = "key.enter",
	KeypadEnter = "key.enter",
	Escape = "key.escape",
	Tab = "key.tab",
	Space = "key.space",
	Backspace = "key.backspace",
	LeftShift = "key.shift",
	RightShift = "key.shift",
	LeftControl = "key.ctrl",
	RightControl = "key.ctrl",
}

-- Khóa chuỗi cho phím `codeName` (tên Enum.KeyCode) khi chữ phím gõ ra là `typed`; nil khi dùng được `typed`.
function KeyName.key(codeName: string, typed: string): string?
	if typed ~= "" then
		return nil
	end
	return SPECIAL[codeName]
end

return KeyName
