--!strict
-- Thông số HUD trong trận của GĐ1 (bản vẽ GĐ1.6 bản 3 và 4, docs/design/GD1/). Mọi số ở đây là TẠM, chỉnh khi
-- chơi thử; số nào có trên bản vẽ thì ghi rõ.

return table.freeze({
	-- Dấu trúng quanh tâm ngắm (GĐ1.6-3b ô 3): hiện rõ `show` giây từ lần trúng cuối rồi mờ dần trong `fade`
	-- giây. Viên chì súng săn trúng trong `mergeWindow` giây từ viên đầu gộp một dấu kèm số viên.
	-- Bắn liên tục thì dấu đứng yên tới khi ngừng trúng, không tắt bật (luật không nháy quá 3 lần một giây).
	hitMark = table.freeze({
		show = 0.25, -- bản vẽ: 0,25 giây
		fade = 0.15,
		mergeWindow = 0.1, -- bản vẽ: 0,1 giây
		size = 64, -- cạnh ô dấu trúng ở UIScale 1 (bản vẽ 3a)
	}),
	-- Bảng chọn cấp đạn (phím T, GĐ1.6-4a khung 2): tự ẩn sau `hideAfter` giây không nhấn (bản vẽ: 1,5 giây).
	ammoPanel = table.freeze({
		hideAfter = 1.5,
	}),
	-- Thanh vũ khí góc dưới phải (GĐ1.6 bản 8): băng dưới `lowMag` sức chứa thì số viên chuyển đỏ nhạt (bản vẽ:
	-- 25%, tạm). `ghosts`: món lấy hình mờ cho ô chưa có vũ khí.
	weaponBar = table.freeze({
		lowMag = 0.25,
		ghosts = table.freeze({ gun1 = "wpn_rifle_sample", gun2 = "wpn_smg_sample", melee = "wpn_knife" }),
	}),
	-- Thẻ giáp trên thanh máu (GĐ1.6 bản 8): độ bền dưới `lowFraction` thì vạch cam (bản vẽ: 25%, tạm).
	armorPill = table.freeze({
		lowFraction = 0.25,
		ghosts = table.freeze({ head = "gear_helmet_t1", armor = "gear_armor_t1" }),
	}),
	-- Báo ngắn góc trên trái: hiện `show` giây rồi mờ dần trong `fade` giây; tối đa `max` báo một lúc.
	toast = table.freeze({
		show = 2.5,
		fade = 0.3,
		max = 3,
	}),
})
