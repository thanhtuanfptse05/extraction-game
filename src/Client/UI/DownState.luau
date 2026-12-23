--!strict
-- Trạng thái gục và cứu phía máy người chơi, dùng chung giữa DownController (giữ phím F, X trên PC, gửi lệnh) và
-- cụm cảm ứng (TouchController: nút tương tác thành nút cứu, nút đỏ bỏ cuộc). Bản vẽ GĐ3.1-4. Logic thuần.
--   * downed: mình đang gục (ẩn nút bắn, ngắm, thay đạn, lăn, dùng nhanh; hiện nút bỏ cuộc).
--   * reviveName: tên đồng đội gục đang ở trong tầm cứu (hiện "Giữ để cứu {name}"); nil = không có.
--   * giveUp: phần đã giữ nút bỏ cuộc, 0..1 (vòng chạy quanh nút đỏ).
--   * revive(on), giveUpHold(on): cụm cảm ứng gọi khi chạm giữ, thả; DownController đặt hàm làm thật.

local DownState = {}

local downed = false
local reviveName: string? = nil
local giveUp = 0
local listeners: { () -> () } = {}
local reviveHandler: ((boolean) -> ())? = nil
local giveUpHandler: ((boolean) -> ())? = nil

local function notify()
	for _, listener in listeners do
		listener()
	end
end

function DownState.isDowned(): boolean
	return downed
end

function DownState.reviveName(): string?
	return reviveName
end

function DownState.giveUpProgress(): number
	return giveUp
end

function DownState.set(newDowned: boolean, newReviveName: string?)
	if newDowned == downed and newReviveName == reviveName then
		return
	end
	downed = newDowned
	reviveName = newReviveName
	notify()
end

function DownState.setGiveUp(fraction: number)
	giveUp = math.clamp(fraction, 0, 1)
end

function DownState.onChanged(listener: () -> ()): () -> ()
	table.insert(listeners, listener)
	return function()
		local index = table.find(listeners, listener)
		if index then
			table.remove(listeners, index)
		end
	end
end

function DownState.handle(revive: (boolean) -> (), giveUpHold: (boolean) -> ())
	reviveHandler = revive
	giveUpHandler = giveUpHold
end

function DownState.revive(on: boolean)
	local handler = reviveHandler
	if handler then
		handler(on)
	end
end

function DownState.giveUpHold(on: boolean)
	local handler = giveUpHandler
	if handler then
		handler(on)
	end
end

return DownState
