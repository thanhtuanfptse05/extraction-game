--!strict
-- Ai đang ngồi ghế nào ở các bàn trao đổi của quán rượu (D-181). Logic thuần, kiểm bằng Lune (tests/TradeSeats.spec.luau).
-- Luật gốc: hai ghế đối diện đều có người thì bảng giao dịch mở, một người đứng dậy thì bảng đóng.

export type Place = { table: number, seat: number } -- seat: 1 hoặc 2
export type State = {
	tables: { { [number]: number } }, -- bàn -> ghế -> userId
	at: { [number]: Place }, -- userId -> chỗ đang ngồi
}

local TradeSeats = {}

function TradeSeats.new(count: number): State
	local tables = {}
	for index = 1, count do
		tables[index] = {}
	end
	return { tables = tables, at = {} }
end

-- Người ở một ghế; nil là ghế trống.
function TradeSeats.who(state: State, tableIndex: number, seat: number): number?
	local row = state.tables[tableIndex]
	return if row then row[seat] else nil
end

-- Người ngồi đối diện; nil là chưa có ai.
function TradeSeats.partner(state: State, userId: number): number?
	local place = state.at[userId]
	return if place then state.tables[place.table][3 - place.seat] else nil
end

-- Hai người của một bàn theo thứ tự ghế; nil khi bàn chưa đủ người.
function TradeSeats.pair(state: State, tableIndex: number): (number?, number?)
	local row = state.tables[tableIndex]
	if row and row[1] and row[2] then
		return row[1], row[2]
	end
	return nil, nil
end

function TradeSeats.sit(
	state: State,
	userId: number,
	tableIndex: number,
	seat: number
): (boolean, ("missing" | "seated" | "taken")?)
	local row = state.tables[tableIndex]
	if row == nil or (seat ~= 1 and seat ~= 2) then
		return false, "missing"
	end
	if state.at[userId] then
		return false, "seated"
	end
	if row[seat] then
		return false, "taken"
	end
	row[seat] = userId
	state.at[userId] = { table = tableIndex, seat = seat }
	return true, nil
end

-- Rời ghế. Trả về chỗ vừa rời; nil khi người này không ngồi ghế nào.
function TradeSeats.leave(state: State, userId: number): Place?
	local place = state.at[userId]
	if place == nil then
		return nil
	end
	state.at[userId] = nil
	state.tables[place.table][place.seat] = nil
	return place
end

return TradeSeats
