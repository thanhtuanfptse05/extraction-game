--!strict
-- Các trạng thái loại trừ của Lõi, khai ở một chỗ (docs/kien-truc.md mục 3.4, phiếu GĐ0.7 đợt 5). Logic thuần.
-- Mỗi bảng ghi đủ mũi tên được phép; nơi giữ trạng thái xét lần chuyển bằng `Fsm.change` trước khi ghi, rồi phát
-- `StateChanged` lên bus. Thêm một mũi tên mới là sửa bảng ở đây, không phải thêm một phép gán ở nơi khác.
local Fsm = require("./Fsm")

local States = {}

-- Vòng đời của một người trong trận: đứng, gục, chết, đã rút (D-101, D-102). Chết và đã rút là điểm cuối.
States.life = Fsm.define({
	name = "Life",
	initial = "up",
	transitions = {
		up = { "down", "dead", "out" },
		down = { "up", "dead" },
		dead = {},
		out = {},
	},
})

-- Trận của một người chơi: đang trong trận, rồi kết thúc đúng một lần bằng rút hoặc chết.
States.raid = Fsm.define({
	name = "Raid",
	initial = "in_raid",
	transitions = {
		in_raid = { "extracted", "dead" },
		extracted = {},
		dead = {},
	},
})

-- Việc có thanh tiến độ (băng bó, cứu, lục đồ): mỗi lúc một việc. Việc mới tới thì việc cũ về rảnh trước.
States.action = Fsm.define({
	name = "Action",
	initial = "idle",
	transitions = {
		idle = { "busy" },
		busy = { "idle" },
	},
})

-- Trận PvP của một server trận: chưa có trận, đồng hồ đang chạy, hết giờ (D-023). Ván mới thì về lại từ đầu.
States.pvp = Fsm.define({
	name = "PvpMatch",
	initial = "idle",
	transitions = {
		idle = { "running" },
		running = { "ended", "idle" },
		ended = { "idle" },
	},
})

return States
