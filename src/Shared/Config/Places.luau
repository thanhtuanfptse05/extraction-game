--!strict
-- Các place trong một game (phiếu GĐ0.5). Cách dùng: docs/places.md.
--   * Place căn cứ (base): server chung, người chơi vào game là tới đây.
--   * Place trận (raid): mỗi trận một server riêng.
-- Vai của place đang chạy do Util/Place quyết, theo bảng này và PlaceRole trong file place.

return {
	-- PlaceId của từng place. 0 = chưa có.
	-- Game Dev: experience "Extraction Dev" Tuán tạo ngày 19/12/2026.
	-- Căn cứ là place bắt đầu của experience (người chơi vào game là tới đây, D-027; Roblox không cho đổi
	-- place bắt đầu). Trận là place "map". Place "base" 109547990432000 trong experience để thừa.
	dev = { base = 132677191436065, raid = 109272780454802 },
	-- Game chính: chưa tạo.
	main = { base = 0, raid = 0 },
	-- Vai khi không nhận ra place (file place cũ chưa có PlaceRole, PlaceId chưa ghi ở trên):
	-- chạy như place trận, đúng như chặng A chạy trong một place.
	fallbackRole = "raid",
	-- Khối xám tạm của place căn cứ trong GĐ0: cạnh sàn (stud). GĐ2.1 thay bằng căn cứ thật. TẠM.
	baseFloorSize = 120,

	-- Chuyển người chơi giữa hai place (đợt 2 của GĐ0.5). Mọi số dưới đây là thông số TẠM.
	-- Số lần thử lại sau lần teleport đầu bị lỗi (tổng cộng 1 + số này lần).
	teleportRetries = 3,
	-- Giây chờ trước khi thử lại.
	teleportRetryDelay = 2,
	-- Giây chờ khi Roblox báo gửi teleport quá dày (Flooded), theo ví dụ trong tài liệu Roblox.
	teleportFloodedDelay = 15,
	-- Studio: mặc định không chuyển place, place trận chơi thẳng như chặng A. Bật để thử teleport
	-- trong Studio (cần bật StudioUseRealData, vì kho giả không sang được server khác).
	travelInStudio = false,
	-- Cổng vào trận tạm trên sàn căn cứ: khối xám, nhắc bấm phím của Roblox (ProximityPrompt).
	gate = {
		tag = "RaidGate", -- tag CollectionService của ProximityPrompt; GĐ2 đặt tag này lên cổng thật
		position = { x = 0, z = -30 }, -- giữa đáy cổng, stud (điểm sinh ở giữa sàn)
		size = { x = 8, y = 10, z = 2 },
		promptDistance = 10, -- stud, khoảng bấm được
		serverSlack = 6, -- stud cộng thêm khi server kiểm khoảng cách (trễ mạng)
	},
}
