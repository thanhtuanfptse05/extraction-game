--!strict
-- NPC căn cứ (phiếu docs/demos/GD4-npc-can-cu.md): model của từng vai, hướng đứng và động tác đứng. Mọi số là TẠM.
-- Góc theo độ quanh khớp, trục của thân: x dương là đưa tay ra trước hoặc ngẩng đầu, y dương là quay sang trái,
-- z dương là nghiêng sang trái (tay phải dang ra, tay trái khép vào). Cách đọc bảng: Shared/View/NpcIdle.
-- Module dùng chung giữa Studio và Lune.

local ConfigTypes = require("../Contracts/ConfigTypes")

type Track = ConfigTypes.NpcTrack

local Npcs = {}

-- Vị trí đã chốt (D-213) nên bật. Người chỉ hiện ở khối đã qua công cụ tools/base16/npc (có thuộc tính TalkRange); place
-- chưa chạy công cụ vẫn là các điểm có biển tên như cũ, không có người đứng nhầm chỗ cũ.
Npcs.enabled = true

-- NpcId trong căn cứ (Contracts/BaseMarkers) -> mã model (Models/NpcParts).
Npcs.models = {
	weapons = "n01",
	gear = "n02",
	medic_trader = "n03",
	supplies = "n04",
	materials = "n05",
	misc = "n06",
	buyer = "n07",
	healer = "n08",
	starter = "n09",
	tavern_keeper = "n10",
	event = "n11",
} :: { [string]: string }

-- Hướng mặt (độ quanh trục đứng, 0 là nhìn về -Z) cho khối NPC không có thuộc tính FaceYaw. Theo bản đồ 16B: hai hàng
-- quầy hai bên đường chợ quay mặt ra đường, các NPC khác quay về lối người chơi đi tới.
Npcs.faceYaw = {
	weapons = 180,
	misc = 180,
	gear = 0,
	supplies = 0,
	materials = 0,
	buyer = 0,
	medic_trader = 180,
	healer = 180,
	starter = 180,
	tavern_keeper = 209,
	event = 180,
} :: { [string]: number }

-- Phím F ở NPC có thuộc tính TalkRange (Shared/Systems/NpcTalk). Mọi số là TẠM.
Npcs.talk = {
	maxRange = 30, -- stud, TalkRange lớn hơn thì coi như đặt sai
	slack = 3, -- stud server cộng thêm cho lệch mạng
	frontCos = 0.17, -- phải đứng trước mặt NPC, lệch tối đa khoảng 80 độ sang mỗi bên
	lookAngle = 20, -- độ giữa hướng camera và NPC
	lookSlack = 6, -- độ được lệch thêm khi F đang hiện
	checkEvery = 0.1, -- giây
}

Npcs.standHeight = 2.7 -- stud từ mặt đất tới tâm khối NPC, dùng khi không dò được mặt đất
Npcs.groundProbe = 12 -- stud dò xuống tìm mặt đất
Npcs.animateDistance = 70 -- stud, xa hơn thì đứng yên cho nhẹ máy
Npcs.nearDistance = 14 -- stud, NPC khởi đầu vẫy tay khi có người trong khoảng này
Npcs.nearTime = 0.45 -- giây chuyển giữa hai tư thế khi người tới gần hoặc đi xa

-- Ai cũng thở nhẹ và thỉnh thoảng nhìn hai bên.
Npcs.common = {
	{ joint = "Dau", axis = "x", deg = 1.2, period = 3.6 },
	{ joint = "TayT", axis = "x", deg = 1.1, period = 3.6, phase = 0.1 },
	{ joint = "TayP", axis = "x", deg = 1.1, period = 3.6, phase = 0.1 },
} :: { Track }

Npcs.idle = {
	-- Vũ khí: lau súng, rồi ngẩng lên nhìn khách.
	n01 = {
		{ joint = "CangT", axis = "y", deg = 9, period = 0.9, on = 4.2, off = 2.6 },
		{ joint = "Dau", axis = "x", deg = -9, hold = true, on = 4.2, off = 2.6 },
		{ joint = "Dau", axis = "y", deg = -6, hold = true, on = 4.2, off = 2.6 },
	},
	-- Trang bị: khoanh tay, thỉnh thoảng gõ vào giáp.
	n02 = {
		{ joint = "CangT", axis = "x", deg = 7, period = 0.42, on = 0.9, off = 4.4 },
		{ joint = "Dau", axis = "y", deg = 16, hold = true, on = 1.8, off = 5.1 },
		{ joint = "Dau", axis = "y", deg = -16, hold = true, on = 1.8, off = 5.1, delay = 3.4 },
	},
	-- Y tế: nhìn bảng kẹp và ghi, rồi ngẩng lên.
	n03 = {
		{ joint = "Dau", axis = "x", deg = -12, hold = true, on = 4, off = 2.4 },
		{ joint = "Dau", axis = "y", deg = 8, hold = true, on = 4, off = 2.4 },
		{ joint = "CangP", axis = "y", deg = 4, period = 0.55, on = 3.2, off = 3.2, delay = 0.5 },
	},
	-- Nhu yếu phẩm: nâng giỏ lên mời.
	n04 = {
		{ joint = "TayT", axis = "x", deg = 9, hold = true, on = 1.6, off = 3.4 },
		{ joint = "TayP", axis = "x", deg = 9, hold = true, on = 1.6, off = 3.4 },
		{ joint = "Dau", axis = "z", deg = 7, hold = true, on = 1.6, off = 3.4 },
	},
	-- Vật liệu: xốc lại bó ống trên vai, ngó hai bên.
	n05 = {
		{ joint = "TayP", axis = "x", deg = 5, period = 0.7, on = 0.7, off = 4.6 },
		{ joint = "Dau", axis = "y", deg = 20, hold = true, on = 1.6, off = 4.8, delay = 1.2 },
		{ joint = "TayT", axis = "z", deg = -4, period = 2.4 },
	},
	-- Linh tinh: lắc cái đồng hồ rồi ghé tai nghe.
	n06 = {
		{ joint = "CangT", axis = "z", deg = 8, period = 0.28, on = 1.1, off = 3.6 },
		{ joint = "Dau", axis = "z", deg = -10, hold = true, on = 1.8, off = 2.9, delay = 1 },
		{ joint = "Dau", axis = "y", deg = 12, hold = true, on = 1.8, off = 2.9, delay = 1 },
	},
	-- Thu mua: xoay viên đá, nghiêng đầu soi.
	n07 = {
		{ joint = "CangT", axis = "y", deg = 9, period = 2.6 },
		{ joint = "Dau", axis = "y", deg = 9, hold = true, on = 3.4, off = 2 },
		{ joint = "Dau", axis = "z", deg = 5, hold = true, on = 3.4, off = 2 },
	},
	-- Chữa trị: kéo găng hai tay, rồi nhìn quanh chờ người.
	n08 = {
		{ joint = "CangT", axis = "x", deg = 6, period = 0.8, on = 1.6, off = 3.8 },
		{ joint = "CangP", axis = "x", deg = -6, period = 0.8, on = 1.6, off = 3.8 },
		{ joint = "Dau", axis = "y", deg = -15, hold = true, on = 1.6, off = 3.8, delay = 2.6 },
	},
	-- Nhiệm vụ khởi đầu: có người tới gần thì giơ tay vẫy, không thì buông tay xuống.
	n09 = {
		{ joint = "TayP", axis = "z", deg = -138, hold = true, when = "far" },
		{ joint = "TayP", axis = "z", deg = 10, period = 0.75, when = "near" },
		{ joint = "CangP", axis = "z", deg = 9, period = 0.75, phase = 0.12, when = "near" },
		{ joint = "Dau", axis = "y", deg = 18, hold = true, on = 2, off = 4.5, when = "far" },
	},
	-- Chủ quán rượu: đưa cốc lên ngắm, tay kia cầm khăn lau.
	n10 = {
		{ joint = "CangP", axis = "y", deg = 9, period = 0.8, on = 3.4, off = 2.2 },
		{ joint = "CangP", axis = "x", deg = 5, period = 0.8, phase = 0.25, on = 3.4, off = 2.2 },
		{ joint = "Dau", axis = "x", deg = -8, hold = true, on = 3.4, off = 2.2 },
		{ joint = "Dau", axis = "y", deg = 7, hold = true, on = 3.4, off = 2.2 },
	},
	-- Sự kiện: nâng hộp quà lên mời. Tay cầm gậy giữ yên vì gậy chống xuống đất.
	n11 = {
		{ joint = "TayT", axis = "x", deg = 6, hold = true, on = 1.5, off = 2.4 },
		{ joint = "CangT", axis = "z", deg = 5, period = 0.5, on = 1.1, off = 2.8, delay = 0.2 },
		{ joint = "Dau", axis = "z", deg = 8, hold = true, on = 1.5, off = 2.4 },
	},
} :: { [string]: { Track } }

-- Khớp không nhận động tác chung (tay cầm gậy của NPC sự kiện).
Npcs.still = { n11 = { TayP = true } } :: { [string]: { [string]: boolean } }

return Npcs
