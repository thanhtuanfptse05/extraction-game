--!strict
-- Logic thuần của xem theo đồng đội (phiếu GĐ3.6; bản vẽ GĐ3.1 bảng 5; D-023, D-051). Test bằng Lune.
--   * Người đã chết hoặc đã rút mà còn đồng đội trong trận (đang đứng hay đang gục) thì được chọn "Xem" hoặc
--     "Về căn cứ". Không còn ai trong trận thì không có bảng chọn.
--   * Người đang được xem ra khỏi trận (chết, rút) thì chuyển sang đồng đội khác còn trong trận, hết người thì thôi xem.
--   * Người xem không điều khiển camera và không mở bản đồ lớn (Tuán chốt 23/12): phần đó ở máy người chơi.

local Downed = require("./Downed")

local Watch = {}

local function inRaid(state: Downed.State?): boolean
	return state == "up" or state == "down"
end

-- Đồng đội còn trong trận mà `viewer` xem được, theo thứ tự tổ đội. Người xem phải đã chết hoặc đã rút.
function Watch.candidates(squad: Downed.Squad, viewer: string): { string }
	local list = {}
	local own = Downed.state(squad, viewer)
	if own ~= "dead" and own ~= "out" then
		return list
	end
	for _, id in squad.order do
		if id ~= viewer and inRaid(Downed.state(squad, id)) then
			table.insert(list, id)
		end
	end
	return list
end

-- Người sẽ hiện trong bảng chọn "Xem {name}", hoặc nil (không có bảng, vào thẳng tổng kết hay về căn cứ).
function Watch.offer(squad: Downed.Squad, viewer: string): string?
	return Watch.candidates(squad, viewer)[1]
end

-- Đang xem `current`: giữ nguyên nếu người đó còn trong trận, không thì chuyển sang người kế tiếp; nil là thôi xem.
function Watch.follow(squad: Downed.Squad, viewer: string, current: string?): string?
	local list = Watch.candidates(squad, viewer)
	if current and table.find(list, current) then
		return current
	end
	return list[1]
end

return Watch
