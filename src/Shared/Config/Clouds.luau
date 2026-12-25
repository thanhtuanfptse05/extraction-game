--!strict
-- Mây khối của trận (Tuán 25/12: mây phải là khối thật, không phải hình vẽ trên ảnh trời). Mọi số ở đây là TẠM.

local CloudField = require("../Util/CloudField")

local Clouds: CloudField.Config = {
	folder = "MapSky", -- thư mục mẫu mây trong ReplicatedStorage, do công cụ dựng map đặt; không có thì không có mây
	rows = 6, -- số hàng và cột mây trên vùng trời
	span = 9000, -- cạnh vùng trời, stud; map rộng 2100 nằm ở giữa
	heightMin = 1200, -- đáy mây so với mặt sàn của map
	heightMax = 1500,
	scaleMin = 4, -- phóng to so với cỡ gốc của mẫu (rộng 87 đến 198 stud)
	scaleMax = 7,
	speed = 3, -- trôi về phía đông, stud mỗi giây
	fade = 900, -- mờ dần trong khoảng này ở hai mép trước khi vòng lại
	pull = 0.1, -- vẽ mây ở một phần mười quãng xa thật và nhỏ đi đúng bấy nhiêu: nhìn y hệt, mà máy đồ họa thấp không cắt mất
	color = { 155, 149, 146 }, -- nhân với màu tô sẵn; vật liệu tự sáng nên để trắng thì cháy, mất hết mảng tối
}

return Clouds
