--!strict
-- Tán cây mờ đi khi nằm giữa camera và người chơi (Shared/View/LeafFade, LeafFadeController). Mọi số TẠM, đơn vị stud.
-- Khối tán của từng loại cây: đỉnh, bán kính ở đáy và ở đỉnh đo từ model. Cây không có ở đây thì không mờ.
-- Đáy khối (`from`) cố ý thấp hơn đáy tán thật (thông 8, cây tròn 7,1 đến 8,5) và như nhau ở mọi cây: camera ở góc nhìn
-- thường cao khoảng 6 stud, nên lại gần cây nào thì cây đó mờ (Tuán 26/12: thông tán cao phải mờ như cây tán tròn).

return {
	trees = {
		pine_a = { from = 6.5, top = 33.6, radius = 8.3, tip = 0 },
		pine_b = { from = 6.5, top = 27.8, radius = 6.8, tip = 0 },
		tree_green = { from = 6.5, top = 16.9, radius = 6.9, tip = 4 },
		tree_gold = { from = 6.5, top = 19.9, radius = 8, tip = 4.5 },
		tree_red = { from = 6.5, top = 16.6, radius = 7.1, tip = 4 },
	},
	margin = 0.8, -- camera cách lá chừng này đã bắt đầu mờ
	transparency = 0.85,
	speed = 8, -- lần mỗi giây, tốc độ chuyển sang mờ và hiện lại
	cell = 24, -- cỡ ô chia map để tìm cây gần camera; phải lớn hơn bán kính tán cộng tầm camera
}
