--!strict
-- Menu chỉnh súng của bản Dev (GĐ4-SÚNG phần 3, bản vẽ docs/design/GD4/). Mọi số là TẠM.

return table.freeze({
	-- Ai mở được menu ở game Dev: chủ experience, và các UserId ghi thêm ở đây. Studio chỉ cho chủ game, danh sách này và hai người chơi mô phỏng.
	allowOwner = true,
	allowUserIds = {
		12146229636, -- MCG_LTB, tài khoản Studio (Tuán đồng ý 26/12/2026)
	} :: { number },

	maxSets = 5, -- số bản lưu của mỗi khẩu
	-- Kho riêng của game Dev, không nằm trong hồ sơ người chơi. Studio không ghi vào đây.
	storeName = "GunTuning_Dev_v1",
	storeKey = "sets_schema1",
	loadTries = 3,
	saveDelay = 2, -- giây, gom các lần lưu gần nhau thành một lần ghi

	trialAmmoTier = 4, -- cấp đạn nạp sẵn trong súng thử (nhóm súng không có cấp này thì lấy cấp gần nhất thấp hơn)

	holdDelay = 0.4, -- giây giữ nút trừ, cộng trước khi tự chạy
	holdEvery = 0.1, -- giây giữa hai bước khi giữ
	holdFastAfter = 12, -- sau bấy nhiêu bước thì mỗi lần đi 5 bước
})
