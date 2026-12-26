--!strict
-- Cột sáng báo điểm rút của đội mình (Tuán 25/12: "như là becon"). Mọi số ở đây là TẠM.

return {
	color = { 66, 240, 178 }, -- bạc hà: màu chỉ dành cho dấu hiệu rút
	height = 420, -- stud, từ đèn hiệu lên
	-- Lõi rồi quầng: bề rộng, độ trong ở chân cột (lên tới ngọn thì mờ hẳn), và bề rộng nhỏ nhất theo quãng xa (stud mỗi
	-- stud) để đứng bên kia hồ cột không mảnh quá mức nhìn thấy.
	layers = {
		{ width = 0.8, transparency = 0.1, perStud = 0.003 },
		{ width = 3.2, transparency = 0.7, perStud = 0.009 },
	},
	refresh = 0.25, -- giây giữa hai lần tính lại bề rộng
}
