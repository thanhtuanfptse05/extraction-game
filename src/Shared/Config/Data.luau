--!strict
-- Lưu dữ liệu người chơi (phiếu G2.1, Tuán duyệt 16/12).
-- TẠM: các con số chỉnh khi chạy thật.

return {
	-- Tên kho dữ liệu: "<storePrefix>_Dev_v<storeVersion>" hoặc "<storePrefix>_Main_v<storeVersion>".
	-- Bản Dev và bản chính không bao giờ dùng chung kho.
	storePrefix = "ExtractionGame",
	storeVersion = 1,
	-- GameId (Universe Id) của game chính. 0 = chưa có game chính: mọi nơi đều dùng kho Dev.
	mainGameId = 0,
	-- Khóa hồ sơ trong kho: "<keyPrefix><UserId>".
	keyPrefix = "Player_",
	-- Giây chờ mở hồ sơ. Quá hạn thì đuổi người chơi, không cho chơi với hồ sơ trống.
	loadTimeout = 15,
}
