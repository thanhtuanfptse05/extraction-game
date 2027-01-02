--!strict
-- Người ngoại cảnh của căn cứ (phiếu docs/demos/GD4-npc-ngoai-canh.md, D-217): động tác đứng và dáng đi của N12 đến N41.
-- Chỗ đứng và tuyến đi: Data/NpcCrowdPlaces. Mọi số là TẠM. Cách đọc bảng động tác: Util/NpcIdle.
-- Module dùng chung giữa Studio và Lune.

local NpcIdle = require("../Util/NpcIdle")
local NpcWalk = require("../Util/NpcWalk")

type Track = NpcIdle.Track

local NpcCrowd = {}

NpcCrowd.enabled = true -- chỉ hiện khi model đã có mã asset (Models/NpcIds)

-- Số người hiện cùng lúc trên một máy. Một người khoảng 6.600 tam giác tính cả viền.
NpcCrowd.view = {
	full = { limit = 40, range = 150 }, -- máy tính
	light = { limit = 16, range = 80 }, -- điện thoại, máy tính bảng, hoặc đồ họa đặt ở mức thấp
	lightQuality = 3, -- mức đồ họa tự đặt (1 đến 10) từ đây trở xuống tính là máy yếu
	keep = 8, -- stud, người đang hiện được giữ thêm để không chớp ở ranh giới
	every = 0.4, -- giây giữa hai lần chọn lại
	perFrame = 2, -- người dựng mới tối đa mỗi khung hình
	spare = 2, -- bản chép để dành cho mỗi kiểu người
	groundSlack = 1.2, -- stud, mặt sàn lệch bảng quá mức này thì theo bảng
	probeStep = 0.2, -- stud, người đi lại đi thêm chừng này thì dò sàn lại
	probeReach = 0.8, -- stud, dò sàn ở trước và sau thân chừng này để biết độ dốc
	settle = 12, -- mỗi giây, tốc độ người đi lại nâng hạ theo mặt sàn
	warm = 0.5, -- giây, kiểu người mới gặp lần đầu nằm trong khung nhìn mà gần như trong suốt, cho máy vẽ xong mọi mảnh
	warmGhost = 0.99, -- độ trong suốt trong lúc đó (bằng 1 thì Roblox bỏ qua, không chuẩn bị gì)
	fade = 0.25, -- giây, hiện rõ dần
	clockSlack = 2, -- giây, giờ server lệch quá mức này thì nhận ngay, ít hơn thì đuổi dần
	clockRate = 0.1, -- đuổi dần nhanh hơn hay chậm hơn giờ thật tối đa chừng này
	texturePatience = 10, -- giây, chờ ảnh bề mặt của một kiểu người; quá thì vẫn cho hiện
}

-- Ngó hai bên: mỗi người một nhịp nên đám đông không quay đầu cùng lúc.
local function look(deg: number, on: number, off: number, delay: number?): Track
	return { joint = "Dau", axis = "y", deg = deg, hold = true, on = on, off = off, delay = delay }
end
local function sway(joint: string, axis: string, deg: number, period: number, on: number?, off: number?): Track
	return { joint = joint, axis = axis, deg = deg, period = period, on = on, off = off }
end
local function lean(joint: string, axis: string, deg: number, on: number, off: number, delay: number?): Track
	return { joint = joint, axis = axis, deg = deg, hold = true, on = on, off = off, delay = delay }
end

NpcCrowd.idle = {
	n12 = { look(18, 2.4, 6), look(-18, 2.4, 6, 4.2), lean("TayT", "x", 6, 1.6, 6.8, 1) }, -- chỉ huy
	n13 = { lean("Dau", "x", -10, 4, 2.4), sway("CangP", "y", 5, 0.6, 2.6, 3.8) }, -- ghi lên bản đồ
	n14 = { lean("Dau", "z", 7, 3, 3), look(14, 2, 4.4, 3.4) }, -- nghe bộ đàm
	n15 = { look(24, 2.2, 5.2), look(-24, 2.2, 5.2, 3.7) }, -- gác cổng
	n16 = { look(28, 1.8, 3.4), look(-28, 1.8, 3.4, 2.6) },
	n17 = { { joint = "Than", axis = "y", deg = 22, period = 11 } }, -- đảo ống nhòm
	n18 = { lean("TayP", "x", 10, 1.4, 3.2), look(-16, 1.8, 4.6, 2) }, -- chỉ bia
	n19 = { sway("CangT", "x", 6, 0.7, 1.4, 2.6), lean("Dau", "x", -8, 3, 2.6) }, -- xóc chảo
	n20 = { lean("TayT", "x", 7, 1.5, 3.3), lean("TayP", "x", 7, 1.5, 3.3), lean("Dau", "z", 6, 1.5, 3.3) },
	n21 = { lean("TayT", "x", 9, 1.3, 3.1), lean("TayP", "x", 9, 1.3, 3.1), look(15, 1.6, 4.1, 1.8) },
	n22 = { lean("TayP", "x", 10, 1.6, 3.6), look(-14, 1.8, 3.8, 2.2) },
	n23 = { sway("CangP", "y", 5, 0.5, 2.2, 1.9), lean("Dau", "x", -11, 3.6, 2.2) }, -- chỉnh radio
	n24 = { look(18, 2, 4.2), lean("TayT", "x", 5, 1.4, 3.8, 1) },
	n25 = { lean("Dau", "x", -7, 2.6, 3.4), look(12, 2, 5, 3) },
	n26 = { look(20, 1.6, 3.8), sway("TayT", "x", 4, 2.4) },
	n27 = { sway("CangP", "x", 9, 0.7, 2.2, 1.6), look(16, 1.2, 2.8) }, -- đùa máy bay giấy
	n28 = { look(-15, 1.8, 4), lean("Dau", "x", -9, 2, 3.8, 2.2) },
	n29 = { sway("CangP", "y", 7, 0.8, 1.6, 3), lean("Dau", "z", -7, 2, 3.4, 1.4) },
	n30 = {
		sway("CangP", "x", 7, 0.45),
		{ joint = "Than", axis = "z", deg = 2.5, period = 1.8 },
		sway("Dau", "z", 6, 1.8),
	}, -- đàn
	n31 = { look(20, 2.2, 4.4), lean("Dau", "x", 10, 2, 5.2, 3) }, -- ngó trời
	n32 = { { joint = "Than", axis = "z", deg = 2, period = 2.2 }, look(14, 1.8, 4) },
	n33 = { { joint = "Than", axis = "z", deg = 2.6, period = 2.6 }, lean("Dau", "x", -12, 2.8, 2.6) }, -- ru con
	n34 = { { joint = "Than", axis = "y", deg = 7, period = 2 }, lean("Dau", "x", 10, 1.8, 2.8) },
	n35 = { look(-18, 1.5, 3.2), sway("TayP", "x", 3, 1.6) },
	n36 = { sway("TayP", "x", 10, 0.6, 1.2, 1.8), { joint = "Than", axis = "z", deg = 4, period = 1.1 } },
	n37 = { lean("Dau", "x", -9, 4.4, 2.4), look(10, 1.6, 6) }, -- đọc báo
	n38 = { sway("Dau", "x", 5, 0.9), { joint = "Than", axis = "z", deg = 1.6, period = 1.8 } }, -- gật theo nhạc
	n39 = { lean("CangT", "x", 16, 1.2, 4.6), look(-14, 2, 3.8, 2) }, -- uống trà
	n40 = { look(16, 1.8, 3.4), lean("Dau", "x", -8, 1.6, 3.6, 2.2) },
	n41 = { sway("CangP", "y", 13, 0.55, 3, 1.4), look(12, 2, 4.4) }, -- phe phẩy quạt
} :: { [string]: { Track } }

-- Dáng đi. Tay cầm đồ chỉ nhúc nhích nhẹ.
local ADULT: NpcWalk.Gait = { swing = 27, arms = 5 }
local CHILD: NpcWalk.Gait = { swing = 30, arms = 6 }
NpcCrowd.gait = {
	n16 = ADULT,
	n24 = { swing = 25, arms = 3 },
	n26 = ADULT,
	n27 = { swing = 38, arms = 12 }, -- chạy chơi
	n28 = { swing = 20, arms = 3 },
	n32 = { swing = 24, arms = 0 },
	n33 = { swing = 18, arms = 0 },
	n34 = CHILD,
	n35 = { swing = 27, arms = 5 },
	n38 = ADULT,
	n39 = { swing = 24, arms = 4 },
	n40 = { swing = 24, arms = 4 },
	n41 = { swing = 24, arms = 4 },
} :: { [string]: NpcWalk.Gait }

-- Khớp giữ yên: gậy của bà cụ chống xuống đất; chĩa của nông dân chống đất khi đứng; tay bố giữ chân con.
NpcCrowd.still = {
	n24 = { TayP = true },
	n25 = { TayP = true },
	n32 = { TayT = true, TayP = true },
	n33 = { TayT = true, TayP = true },
} :: { [string]: { [string]: boolean } }

-- Mã của bảng động tác: bản đổi màu (n32b) dùng chung với bản gốc.
function NpcCrowd.kind(id: string): string
	return string.match(id, "^n%d+") :: string
end

return NpcCrowd
