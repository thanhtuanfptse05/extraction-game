--!strict
-- Phím và chuột trên PC cho từng hành động của Contracts/UIActions (GĐ2.8, bản vẽ GĐ1.6-9c). KeyboardController
-- đọc bảng này và chỉ gọi Shared/View/InputActions.trigger; chữ phím trên HUD (KeyLabel) cũng lấy từ đây.
-- `input`: tên trong Enum.KeyCode hoặc Enum.UserInputType (chuỗi để test Lune đọc được).
-- `arg`: tham số gửi kèm (ô vũ khí, số trên ô dùng nhanh).
-- `priority = "high"`: đăng ký ở mức ưu tiên cao của ContextActionService (đè phím mặc định của Roblox).
-- `sink`: "always" = luôn nuốt phím (Space không còn là nhảy); "handled" = nuốt khi có bên làm nhận;
--   bỏ trống = để phím đi tiếp cho bên khác (như trước GĐ2.8).

export type Binding = {
	action: string,
	input: string,
	arg: any?,
	priority: "high"?,
	sink: ("always" | "handled")?,
}

local Keys = {}

Keys.bindings = {
	{ action = "sprint", input = "LeftShift" },
	{ action = "roll", input = "Space", priority = "high", sink = "always" },
	{ action = "crouch", input = "C" }, -- TẠM: bấm để ngồi, bấm lại để đứng (GĐ3.10, D-106)
	{ action = "fire", input = "MouseButton1" },
	{ action = "aim", input = "MouseButton2" },
	{ action = "reload", input = "R" },
	{ action = "fire_mode", input = "B" },
	{ action = "ammo_tier", input = "T" },
	{ action = "weapon", input = "One", arg = "gun1" },
	{ action = "weapon", input = "Two", arg = "gun2" },
	{ action = "weapon", input = "Three", arg = "melee" },
	{ action = "interact", input = "F", sink = "handled" },
	{ action = "bag", input = "Tab", priority = "high", sink = "handled" },
	{ action = "quick_use", input = "Four", arg = 4 },
	{ action = "quick_use", input = "Five", arg = 5 },
	{ action = "quick_use", input = "Six", arg = 6 },
	{ action = "quick_use", input = "Seven", arg = 7 },
	{ action = "quick_use", input = "Eight", arg = 8 },
	{ action = "quick_use", input = "Nine", arg = 9 },
	{ action = "quick_use", input = "Zero", arg = 0 },
	{ action = "light", input = "L" },
	-- Bản vẽ GĐ1.6-9e, 9f, 9g (Tuán duyệt 22/12): X hủy việc đang có thanh tiến độ, M mở hay đóng bản đồ toàn màn.
	{ action = "cancel", input = "X" },
	{ action = "map", input = "M" },
	{ action = "ping", input = "Z" }, -- TẠM: đánh dấu vị trí cho tổ đội (GĐ6, D-026)
	{ action = "settings", input = "O" }, -- TẠM: mở / đóng màn Cài đặt (GĐ6, D-027)
	{ action = "inspect", input = "I" }, -- CX-073: cùng thao tác với nút mắt cảm ứng
	{ action = "sight_mode", input = "V" }, -- TẠM: nấc gần, nấc xa của kính hai nấc
	{ action = "skills", input = "K" }, -- TẠM: mở hoặc đóng Cây kỹ năng (GĐ4.3)
	{ action = "quests", input = "J" }, -- TẠM: mở hoặc đóng bảng nhiệm vụ đang nhận (GĐ4.2)
	{ action = "dev_menu", input = "F2" }, -- TẠM: menu dev, chỉ có ở bản Dev
} :: { Binding }

-- Phím (tên trong Enum.KeyCode) của một hành động, để vẽ chữ phím trên HUD. arg nil = dòng đầu tiên của hành động.
function Keys.inputFor(action: string, arg: any?): string?
	for _, binding in Keys.bindings do
		if binding.action == action and (arg == nil or binding.arg == arg) then
			return binding.input
		end
	end
	return nil
end

return table.freeze(Keys)
