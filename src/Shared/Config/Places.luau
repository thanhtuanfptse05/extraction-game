--!strict
-- Các place trong một game (phiếu GĐ0.5). Cách dùng: docs/places.md.
--   * Place căn cứ (base): server chung, người chơi vào game là tới đây.
--   * Place trận (raid): mỗi trận một server riêng.
-- Vai của place đang chạy do Util/Place quyết, theo bảng này và PlaceRole trong file place.

local PlaceRole = require("../Util/PlaceRole")
local BaseMarkers = require("../Contracts/BaseMarkers")

local MARLOW = 136080559577270

return {
	-- PlaceId của từng place. 0 = chưa có.
	-- Game Dev: experience "Extraction Dev" Tuán tạo ngày 19/12/2026.
	-- Căn cứ là place bắt đầu của experience (người chơi vào game là tới đây, D-027; Roblox không cho đổi
	-- place bắt đầu). Trận là Marlow Lake (DM4).
	dev = {
		base = 132677191436065,
		raid = MARLOW,
		-- Đích do server tra theo mã đã duyệt ở bảng trận. Map thử dùng chung place đầu.
		raidByMap = { map08_new = MARLOW, test = MARLOW, marlow2 = 78227367823729 } :: { [string]: number },
	} :: PlaceRole.Ids,
	-- Game chính: chưa tạo.
	main = { base = 0, raid = 0 } :: PlaceRole.Ids,
	-- Vai khi không nhận ra place (file place cũ chưa có PlaceRole, PlaceId chưa ghi ở trên):
	-- chạy như place trận, đúng như chặng A chạy trong một place.
	fallbackRole = "raid",

	-- Chuyển người chơi giữa hai place (đợt 2 của GĐ0.5). Mọi số dưới đây là thông số TẠM.
	-- Số lần thử lại sau lần teleport đầu bị lỗi (tổng cộng 1 + số này lần).
	teleportRetries = 3,
	-- Giây chờ trước khi thử lại.
	teleportRetryDelay = 2,
	-- Giây chờ khi Roblox báo gửi teleport quá dày (Flooded), theo ví dụ trong tài liệu Roblox.
	teleportFloodedDelay = 15,
	-- Studio: mặc định không chuyển place. StudioRaidTravel trên Workspace cho phép thử bằng kho riêng.
	travelInStudio = false,
	-- Cổng vào trận ở căn cứ: mọi nhắc bấm phím (ProximityPrompt) mang tag này. GĐ2.1: nhắc nằm trên xe ở bãi xe
	-- (vị trí, cỡ xe, khoảng bấm ở Config/Base.car); căn cứ thật chỉ cần đặt tag này lên nhắc của xe.
	-- Thông tin trận server căn cứ gửi sang server trận (hợp đồng GĐ3.0, RaidTicketService). Số TẠM.
	ticket = {
		store = "RaidTicket", -- tên HashMap trong MemoryStore
		lifetime = 600, -- giây MemoryStore giữ bản trước khi tự xóa
		maxAge = 600, -- giây: bản cũ hơn thì server trận bỏ qua
		wait = 20, -- giây server trận chờ bản của một người vừa vào trước khi coi là không có
		retry = 1, -- giây giữa hai lần đọc khi chưa thấy bản
	},
	gate = {
		tag = BaseMarkers.Tags.RaidGate, -- tag CollectionService của ProximityPrompt (Contracts/BaseMarkers)
		serverSlack = 6, -- stud cộng thêm khi server kiểm khoảng cách (trễ mạng)
	},
}
