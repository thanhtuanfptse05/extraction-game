--!strict
-- Thông số gục và cứu khi đi tổ đội (phiếu GĐ3.5, luật Tuán chốt 23/12: D-101, D-102).
-- Số có ghi "Tuán chốt" là luật thiết kế; số ghi TẠM là thông số test, chỉnh khi chơi thử
-- (ghi lại ở /trien-khai/GD3/GD3-can-quyet-dinh.md của thư mục dự án).

return table.freeze({
	bleedOut = 90, -- giây còn cứu được sau khi gục (Tuán chốt); tạm dừng khi đang được cứu
	reviveTime = 7, -- giây giữ F hoặc nút tương tác để cứu (Tuán chốt)
	reviveHealth = 0.25, -- phần máu tối đa còn lại khi được cứu dậy (Tuán chốt: 25%)
	maxDowns = 2, -- số lần gục tối đa một trận; hết máu lần thứ ba là chết ngay (Tuán chốt)
	giveUpHold = 2, -- TẠM: giây người gục giữ phím để bỏ cuộc (Tuán: "khoảng 2 giây")
	reviveRange = 5, -- TẠM: stud tối đa từ người cứu tới người gục để bắt đầu và giữ việc cứu
	reviveHeight = 6, -- TẠM: stud chênh cao tối đa giữa người cứu và người gục (không cứu xuyên sàn)
	reviveMove = 1, -- TẠM: stud người cứu được lệch khỏi chỗ đứng lúc bắt đầu; lệch hơn là "nhích đi", cứu lại từ đầu
	downedHealth = 1, -- máu giữ ở người gục: Humanoid không chết, người gục không mất máu thêm (kỹ thuật)
	metersPerStud = 0.28, -- TẠM: đổi stud ra mét cho dấu gục "42 s · 34 m" (cách quy đổi Roblox hay dùng)
	markBottom = 0.25, -- TẠM: phần chiều cao màn ở đáy mà dấu đồng đội gục không vào (cụm HUD đáy: thanh đồ, vũ khí)
	mateTagDistance = 250, -- TẠM: stud xa nhất còn thấy tên và máu trên đầu đồng đội (bản vẽ GĐ3.1-3 mục 2)
	-- Remote server bỏ qua khi người gửi đang gục. Tuán 23/12 (sửa G9): người gục chỉ chờ hoặc giữ bỏ cuộc, không mở
	-- balo, không xếp, vứt, lấy hay cất đồ; cùng với luật cũ: không bắn, không dùng đồ, không lăn, không bật đèn.
	blockedRemotes = table.freeze({
		"Fire",
		"Reload",
		"Melee",
		"Equip",
		"SwitchAmmo",
		"SwitchFireMode",
		"UseQuick",
		"UseItem",
		"Interact",
		"Roll",
		"Crouch",
		"EquipItem",
		"UnequipItem",
		"TakeItem",
		"TakeAll",
		"PutItem",
		"DropItem",
		"MoveItem",
		"SplitStack",
		"QuickMove",
		"ToggleLight",
	}),
})
