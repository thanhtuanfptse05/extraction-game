--!strict
-- Đồng đội còn trong trận (sống hay gục) phía máy người chơi. MateController (chỉ ở place trận) đặt; bản đồ nhỏ và
-- bản đồ toàn màn (MinimapController, chạy ở cả hai place) đọc để vẽ chấm xanh lam (bản vẽ GĐ3.1-3 mục 3).
-- Căn cứ không ai đặt nên danh sách luôn rỗng.

local MateRoster = {}

local current: { Player } = {}

function MateRoster.set(players: { Player })
	current = players
end

function MateRoster.get(): { Player }
	return current
end

return MateRoster
