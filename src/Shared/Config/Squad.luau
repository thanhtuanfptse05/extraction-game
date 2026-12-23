--!strict
-- Tổ đội, lời mời và điều kiện vào trận (phiếu GĐ3.2, GĐ3.4). Logic thuần ở Util/Squad, Util/SquadInvites,
-- Util/EntryRules. Trần, sàn giá trị, giới hạn cấp và số người tối đa của từng map và mức độ nằm ở Config/RaidMaps.

return {
	-- Lời mời vào tổ đội hết hạn sau chừng này giây (D-101, số của Tuán).
	inviteSeconds = 30,

	-- Điều kiện vào trận (GĐ3.4).
	entry = {
		-- Món mòn tính giá theo độ bền còn lại (D-020, Tuán chốt 23/12): giá = giá NPC mua lại nhân
		-- (sàn + (1 - sàn) x độ bền còn lại / độ bền khi mới). Món hết hẳn độ bền vẫn còn phần `wornMinFraction`
		-- của giá. Số TẠM: thiết kế để mức giảm là thông số tạm (D-053), GĐ4 (mua bán) dùng chung công thức này.
		wornMinFraction = 0.2,
	},
}
