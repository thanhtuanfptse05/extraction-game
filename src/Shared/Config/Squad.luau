--!strict
-- Tổ đội, lời mời và điều kiện vào trận (phiếu GĐ3.2, GĐ3.4). Logic thuần ở Shared/Systems/Squad, Shared/Systems/SquadInvites,
-- Shared/Systems/EntryRules. Trần, sàn giá trị, giới hạn cấp và số người tối đa của từng map và mức độ nằm ở Config/RaidMaps.

return {
	-- Lời mời vào tổ đội hết hạn sau chừng này giây (D-101, số của Tuán).
	inviteSeconds = 30,

	-- Bản ghi tổ đội ở MemoryStore (SquadStoreService): sống qua các lần đổi server căn cứ, trận. Số TẠM.
	store = {
		map = "Squads", -- tên HashMap
		lifetime = 6 * 3600, -- giây giữ một bản ghi kể từ lần ghi cuối (trận PvE không có đồng hồ)
		-- Giây ít nhất giữa hai lần ghi và báo của một tổ đội. Lần đầu ghi ngay, các lần đổi sau gộp lại: bấm liên tục
		-- không làm cạn hạn mức MemoryStore, MessagingService của cả game.
		saveGap = 2,
		topic = "Squad", -- chủ đề MessagingService: lời mời sang căn cứ khác, tổ đội đổi
	},
	-- Số căn cứ ("Căn cứ" kèm số, D-013; BaseRegistryService). Số TẠM.
	registry = {
		map = "BaseRegistry", -- tên HashMap
		lifetime = 120, -- giây giữ số của một server căn cứ nếu nó không làm mới
		heartbeat = 45, -- giây giữa hai lần làm mới
		maxNumber = 999,
	},
	-- Giây giữ danh sách bạn bè đang online của một người (Player:GetFriendsOnline), để mở danh sách mời nhanh. TẠM.
	friendsCache = 15,
	-- Giây giữa hai lần xét lại điều kiện vào trận cho người đang mở bảng (đồ đổi thì bảng đổi theo). TẠM.
	viewRefresh = 1,
	-- Giây giữa hai lần xét người sẵn sàng còn đứng ở bãi xe không. TẠM.
	carParkCheck = 0.5,
	-- Giây giữ chỗ cho người nhận lời từ căn cứ khác đang được chuyển sang; quá hạn (họ thoát game giữa chừng) thì bỏ
	-- khỏi tổ đội, để tổ đội không kẹt một người không bao giờ tới. TẠM.
	arriveTimeout = 60,
	-- Khu được tính là bãi xe (khối khu của sảnh có thuộc tính ZoneId, docs/base-map.md). Không có khu này thì tính theo
	-- khoảng bấm của nhắc ở xe.
	carParkZone = "carpark",

	-- Điều kiện vào trận (GĐ3.4).
	entry = {
		-- Món mòn tính giá theo độ bền còn lại (D-020, Tuán chốt 23/12): giá = giá NPC mua lại nhân
		-- (sàn + (1 - sàn) x độ bền còn lại / độ bền khi mới). Món hết hẳn độ bền vẫn còn phần `wornMinFraction`
		-- của giá. Số TẠM: thiết kế để mức giảm là thông số tạm (D-053), GĐ4 (mua bán) dùng chung công thức này.
		wornMinFraction = 0.2,
	},
}
