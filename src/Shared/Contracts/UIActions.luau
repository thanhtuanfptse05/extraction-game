--!strict
-- Tên các hành động của người chơi mà bàn phím, chuột và nút cảm ứng cùng gọi (D-027, D-097; GĐ2.0, bản vẽ GĐ1.6-9a
-- đến 9d). Mỗi hành động có đúng một bên LÀM (controller đăng ký bằng Shared/View/InputActions.bind); bàn phím và màn cảm
-- ứng chỉ GỌI (InputActions.trigger), không gọi thẳng vào controller. Thêm hành động: thêm một dòng ở đây, nhắn
-- luồng điều phối GĐ2.
--
-- Kiểu:
--   "press": một lần bấm (state "begin").
--   "hold": giữ rồi thả (state "begin" rồi "end").
-- `arg`: tham số đi kèm, nếu có (ghi trong cột chú thích).

export type ActionKind = "press" | "hold"
export type ActionDef = { name: string, kind: ActionKind }

local UIActions = {}

UIActions.list = {
	{ name = "sprint", kind = "hold" }, -- chạy nhanh; cần di chuyển khóa chạy thì gửi "begin" và giữ tới khi mở khóa
	{ name = "roll", kind = "press" }, -- lăn né
	{ name = "crouch", kind = "press" }, -- ngồi xuống hoặc đứng lên (D-106)
	{ name = "fire", kind = "hold" }, -- bắn (súng) hoặc đánh (dao)
	{ name = "aim", kind = "hold" }, -- ngắm kỹ; trên điện thoại nút ngắm bật tắt thì gửi "begin" rồi "end" khi tắt
	{ name = "reload", kind = "press" }, -- thay đạn; arg = cấp đạn (number) khi kéo nút để chọn cấp, nil = cấp đang dùng
	{ name = "fire_mode", kind = "press" }, -- đổi chế độ bắn
	{ name = "ammo_tier", kind = "press" }, -- đổi cấp đạn cho lần thay đạn sau; arg = cấp (number), nil = cấp kế tiếp
	{ name = "weapon", kind = "press" }, -- cầm món ở ô trang bị; arg = "gun1" | "gun2" | "melee"
	{ name = "interact", kind = "hold" }, -- tương tác với vật gần nhất (phím F): lục đồ, NPC, xe, thang máy, giường
	{ name = "bag", kind = "press" }, -- mở hoặc đóng màn túi đồ
	{ name = "quick_use", kind = "press" }, -- dùng ngăn dùng nhanh; arg = số ngăn (4..9, 0), nil = món đang cần nhất
	{ name = "light", kind = "press" }, -- bật tắt đèn
	{ name = "cancel", kind = "press" }, -- hủy việc đang làm có thanh tiến độ (dùng đồ, thay đạn, lục đồ...)
	{ name = "map", kind = "press" }, -- mở hoặc đóng bản đồ toàn màn
	{ name = "inspect", kind = "press" }, -- ngắm nghía khẩu súng đang cầm; bấm lại để thôi
	{ name = "sight_mode", kind = "press" }, -- đổi nấc của kính hai nấc
	{ name = "ping", kind = "press" }, -- đánh dấu vị trí / nguy hiểm cho tổ đội (GĐ6, D-026)
	{ name = "settings", kind = "press" }, -- mở hoặc đóng màn Cài đặt (GĐ6, D-027)
	{ name = "skills", kind = "press" }, -- mở hoặc đóng màn Cây kỹ năng (GĐ4.3)
	{ name = "quests", kind = "press" }, -- mở hoặc đóng bảng nhiệm vụ đang nhận (GĐ4.2, phím J TẠM)
	{ name = "dev_menu", kind = "press" }, -- bật tắt menu dev (chỉ bản Dev và Studio, người được phép); GĐ4-SÚNG
} :: { ActionDef }

UIActions.byName = {} :: { [string]: ActionDef }
for _, def in UIActions.list do
	UIActions.byName[def.name] = def
end

return table.freeze(UIActions)
