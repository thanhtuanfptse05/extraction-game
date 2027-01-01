--!strict
-- Chuỗi dịch cho cơ chế Phòng riêng, Nâng cấp phòng, Bàn Nâng Cấp, Sửa tại bàn, Bản vẽ & Hòm nhận đồ (CX-028).

local RoomMechanicsStrings: { [string]: { en: string, vi: string, context: string? } } = {
	["blueprint.short"] = { en = "Blueprint", vi = "Bản vẽ", context = "Locked recipe card" },
	["blueprint.already_learned"] = {
		en = "You already learned this blueprint — sell or trade it instead.",
		vi = "Bạn đã học bản vẽ này rồi — hãy bán NPC hoặc trao đổi ở quán rượu.",
		context = "Báo ngắn khi bấm dùng bản vẽ của công thức đã học (CX-028 A4)",
	},
	["blueprint.learned"] = {
		en = "Blueprint learned permanently.",
		vi = "Đã học vĩnh viễn bản vẽ chế tạo.",
		context = "Báo ngắn khi dùng bản vẽ thành công (D-018, CX-028 A4)",
	},
	["blueprint.locked"] = {
		en = "Requires a blueprint to craft this recipe.",
		vi = "Cần học Bản vẽ trước khi chế công thức này.",
		context = "Báo ngắn khi chế công thức yêu cầu bản vẽ nhưng chưa học",
	},
	["craft.bench_upgrade"] = {
		en = "Upgrade Bench",
		vi = "Bàn Nâng Cấp",
		context = "Tên Bàn Nâng Cấp trong phòng riêng (khung mở rộng CX-028 A2)",
	},
	["mailbox.badge"] = {
		en = "Mailbox ({count})",
		vi = "Hòm nhận đồ ({count})",
		context = "Chấm báo số món chưa lấy trong Hòm nhận đồ trên HUD căn cứ (CX-028 A5)",
	},
	["mailbox.new_items"] = {
		en = "{count} new item(s) delivered to your mailbox.",
		vi = "Có {count} món mới gửi vào Hòm nhận đồ trong phòng riêng.",
		context = "Báo ngắn (Toast) khi có món mới vừa gửi vào Hòm nhận đồ (CX-028 A5)",
	},
	["room.bench_repair_no_money"] = {
		en = "Not enough money to repair ({cost}).",
		vi = "Không đủ tiền để sửa tại bàn ({cost}).",
		context = "Báo ngắn khi sửa giáp/mũ tại Bàn trang bị nhưng thiếu tiền",
	},
	["room.bench_repaired"] = {
		en = "Repaired at Equipment Bench for {cost}.",
		vi = "Đã sửa tại Bàn trang bị với giá {cost}.",
		context = "Báo ngắn khi sửa giáp/mũ tại Bàn trang bị thành công (CX-028 A3)",
	},
	["room.upgrade_max"] = {
		en = "Your room is already at maximum level.",
		vi = "Phòng riêng đã đạt bậc tối đa.",
		context = "Báo ngắn khi bấm nâng cấp phòng đã đạt bậc 5",
	},
	["room.upgrade_no_money"] = {
		en = "Need {cost} to upgrade your room.",
		vi = "Cần {cost} tiền để nâng cấp phòng riêng.",
		context = "Báo ngắn khi thiếu tiền nâng cấp phòng (CX-028 A1)",
	},
	["room.upgraded"] = {
		en = "Room upgraded to level {level} ({w} × {d}).",
		vi = "Đã nâng phòng riêng lên bậc {level} ({w} × {d} ô).",
		context = "Báo ngắn khi nâng bậc phòng riêng thành công (CX-028 A1)",
	},
}

return RoomMechanicsStrings
