--!strict
-- Tán cây mờ đi khi nằm giữa camera và người chơi (Util/LeafFade, LeafFadeController). Mọi số TẠM, đơn vị stud.
-- Khối tán của từng loại cây, đo từ model: đáy, đỉnh, bán kính ở đáy và ở đỉnh. Cây không có ở đây thì không mờ.

return {
	trees = {
		pine_a = { from = 8, top = 33.6, radius = 8.3, tip = 0 },
		pine_b = { from = 8, top = 27.8, radius = 6.8, tip = 0 },
		tree_green = { from = 6.5, top = 16.9, radius = 6.9, tip = 4 },
		tree_gold = { from = 6.5, top = 19.9, radius = 8, tip = 4.5 },
		tree_red = { from = 6.5, top = 16.6, radius = 7.1, tip = 4 },
	},
	margin = 0.8, -- camera cách lá chừng này đã bắt đầu mờ
	transparency = 0.85,
	speed = 8, -- lần mỗi giây, tốc độ chuyển sang mờ và hiện lại
	cell = 24, -- cỡ ô chia map để tìm cây gần camera; phải lớn hơn bán kính tán cộng tầm camera
}
