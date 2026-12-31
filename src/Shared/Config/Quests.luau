--!strict
-- Cấu hình hệ thống nhiệm vụ (GĐ4.2, CX-020). Mọi số đều là TẠM, dễ chỉnh khi chơi thử.

local QuestsConfig = {
	-- Số nhiệm vụ ghim tối đa lên HUD cùng lúc (CX-020).
	maxPinned = 1,
	-- Khoảng bấm mở Bảng Nhiệm Vụ ở căn cứ (stud, TẠM).
	interactRange = 10,
	-- Cộng thêm khi server kiểm khoảng cách (lệch mạng, stud).
	interactSlack = 3,
	-- Đi xa quá chừng này thì Bảng Nhiệm Vụ tự đóng (stud, TẠM).
	closeDistance = 14,
	-- Chu kỳ kiểm tra người chơi bước vào khu nhiệm vụ trên map trận (giây, TẠM).
	zoneCheckInterval = 0.1,
	placeSeconds = 4, -- CX-030, TẠM
	visitSeconds = 3, -- CX-030, TẠM
	-- Mức quan hệ tối đa của từng thương nhân (D-015: 1 Xa lạ, 2 Quen thuộc, 3 Tin tưởng).
	standingMax = 3,
	-- Thứ tự tab trên Bảng Nhiệm Vụ chung ở căn cứ.
	boardTabs = {
		"starter",
		"weapons",
		"gear",
		"medic_trader",
		"supplies",
		"materials",
		"misc",
		"daily",
	},
	-- Tên tag và thuộc tính nhận diện Bảng Nhiệm Vụ tại căn cứ.
	boardNpcId = "quest_board",
	boardTag = "QuestBoard",
	-- Mục tiêu mặc định của nhiệm vụ nâng bàn cấp 3 (GĐ4.4, CX-010).
	benchMissionGoal = 3,
}

return table.freeze(QuestsConfig)
