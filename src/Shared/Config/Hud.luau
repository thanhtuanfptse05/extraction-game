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
	-- Thanh vũ khí (GĐ1.6 bản 8): băng dưới `lowMag` sức chứa thì số viên chuyển đỏ nhạt (bản vẽ: 25%, tạm).
	-- `ghosts`: món lấy hình mờ cho ô chưa có vũ khí. `width`: rộng thanh trên PC ở góc dưới phải (bản vẽ 3a, 8:
	-- hai ô súng 124, ô dao 54, cách 6, đệm 6, viền 3).
	weaponBar = table.freeze({
		lowMag = 0.25,
		width = 332,
		ghosts = table.freeze({ gun1 = "wpn_rifle_sample", gun2 = "wpn_smg_sample", melee = "wpn_knife" }),
	}),
	-- Thẻ giáp trên thanh máu (GĐ1.6 bản 8): độ bền dưới `lowFraction` thì vạch cam (bản vẽ: 25%, tạm).
	armorPill = table.freeze({
		lowFraction = 0.25,
		ghosts = table.freeze({ head = "gear_helmet_t1", armor = "gear_armor_t1" }),
	}),
	-- Báo ngắn: hiện `show` giây rồi mờ dần trong `fade` giây; tối đa `max` báo một lúc. `top`: cách mép trên an
	-- toàn. PC ở góc trên trái, cách mép trái `left` (bản vẽ GĐ1.6-3a mục 7, Tuán chọn lại 23/12); điện thoại giữa
	-- mép trên (bản vẽ 9b).
	toast = table.freeze({
		show = 2.5,
		fade = 0.3,
		max = 3,
		top = 16,
		left = 14,
		belowChat = 8, -- khe giữa đáy khung chat của Roblox và nhãn khu, báo ngắn (GĐ2.8, TẠM)
	}),
	-- Cụm đáy màn (px ở UIScale 1, điện thoại theo màn 844 x 390).
	--   * PC (bản vẽ GĐ1.6-3a, Tuán chọn lại 23/12): thanh dùng nhanh và ô balo giữa đáy, rộng `width`, đáy cách
	--     `bottom`; cụm vũ khí và chỉ báo đèn ở góc dưới phải, cách mép phải `cornerRight`.
	--   * Điện thoại: dải trạng thái trên thanh vũ khí, rộng `phoneWidth`, đáy cách mép an toàn `phoneBottom`.
	--   * Nửa dưới mỗi bên rộng `reserveWidth`, cao `reserveHeight` (màn 1600 x 900) để trống (TẠM, bản vẽ 9a ô 6).
	dock = table.freeze({
		width = 512,
		gap = 6,
		bottom = 16,
		cornerRight = 16,
		phoneWidth = 316,
		phoneBottom = 2,
		reserveWidth = 500,
		reserveHeight = 450,
		bagGhost = "gear_backpack_sample", -- hình mờ của ô balo cuối thanh dùng nhanh
	}),
	-- Cụm trạng thái trên PC ở góc dưới trái (bản vẽ GĐ1.6-3a, Tuán chọn lại 23/12), cách mép trái `left`, mép
	-- dưới `bottom` của vùng an toàn.
	-- Điện thoại (bản vẽ 9b ô 11): đói, khát chỉ hiện ô nhỏ cạnh nút balo khi còn dưới `lowSurvival` (TẠM).
	status = table.freeze({
		left = 14,
		bottom = 16,
		phoneSurvivalLeft = 64,
		phoneSurvivalTop = 16,
		lowSurvival = 0.25,
	}),
	-- Bản đồ nhỏ tròn, người chơi ở giữa (bản vẽ GĐ1.6-9a, 9b, 9d): đường kính khung thấy bao nhiêu stud (160 tăng
	-- 20% theo Tuán 23/12).
	minimap = table.freeze({
		viewStuds = 192,
	}),
	-- Dấu người chơi trên hai bản đồ (docs/design/map-moi/mui-ten): ảnh vuông, tâm là chỗ đứng, mũi chỉ lên. Bản B (xanh dương viền trắng), Tuán chọn 25/12. `scale`: cạnh
	-- ảnh so với cỡ mũi tên. Để trống mã ảnh thì vẽ mũi tên bằng ký tự như cũ.
	playerMark = table.freeze({
		image = "rbxassetid://90328731815004",
		scale = 2.8,
		pixels = 256, -- cạnh ảnh
	}),
	-- Bản đồ nhỏ trên điện thoại (bản vẽ 9b ô 12): cạnh 84, cách mép phải và mép trên vùng an toàn.
	phoneMinimap = table.freeze({
		size = 84,
		right = 4,
		top = 6,
	}),
})
