--!strict
-- Đang ngồi ghế giao dịch hay không (D-181), dùng chung giữa TradeController và cụm cảm ứng (TouchController: nút tương
-- tác thành nút Đứng dậy). Logic thuần, cùng kiểu với UI/DownState.

local SeatState = {}

local seated = false
local listeners: { () -> () } = {}
local standHandler: (() -> ())? = nil

function SeatState.isSeated(): boolean
	return seated
end

function SeatState.set(value: boolean)
	if value == seated then
		return
	end
	seated = value
	for _, listener in listeners do
		listener()
	end
end

function SeatState.onChanged(listener: () -> ())
	table.insert(listeners, listener)
end

function SeatState.handle(stand: () -> ())
	standHandler = stand
end

function SeatState.stand()
	if standHandler then
		standHandler()
	end
end

return SeatState
