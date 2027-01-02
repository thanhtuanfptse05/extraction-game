--!strict
-- Mây khối của trận (Tuán 25/12: mây phải là khối thật, không phải hình vẽ trên ảnh trời). Mọi số ở đây là TẠM.

local ConfigTypes = require("../Contracts/ConfigTypes")

local Clouds: ConfigTypes.CloudConfig = {
	folder = "MapSky", -- thư mục mẫu mây trong ReplicatedStorage, do công cụ dựng map đặt; không có thì không có mây
	rows = 7, -- số hàng và cột mây trong một ô trời
	span = 3600, -- cạnh ô trời, stud; ô lặp lại khắp nơi (Shared/View/CloudField)
	-- Cao độ và cỡ đi cùng nhau: hạ cả hai theo một tỷ lệ thì đứng yên nhìn vẫn vậy, nhưng khi chạy mây lùi lại nhanh hơn.
	-- Đáy mây từng ở 1200 đến 1500 stud: chạy cả đoạn dài mây vẫn đứng nguyên, trông như dính vào màn hình (Tuán 25/12).
	heightMin = 400, -- đáy mây so với mặt sàn của map
	heightMax = 520,
	scaleMin = 1.4, -- phóng to so với cỡ gốc của mẫu (rộng 87 đến 198 stud)
	scaleMax = 2.4,
	speed = 6, -- trôi về phía đông, stud mỗi giây
	fade = 900, -- mờ dần vào trời ở chừng này stud cuối của tầm thấy mây (nửa cạnh ô trời)
	-- 1: mây ở đúng chỗ thật, vật nào gần hơn thì che mây (cột sáng điểm rút). Dưới 1: vẽ gần lại và nhỏ đi theo cùng tỷ
	-- lệ, chỉ dùng khi đo thấy máy đồ họa thấp không vẽ được mây ở xa.
	pull = 1,
	color = { 155, 149, 146 }, -- nhân với màu tô sẵn; vật liệu tự sáng nên để trắng thì cháy, mất hết mảng tối
}

return Clouds
